`timescale 1ns/1ps

// 直接驱动十组写口。写满两块后随机暂停读取，检查有效数据和末样本标志。
module tb_frame_store;
  logic clk = 0, reset = 1, start = 0, abort_frame = 0, read_ready = 0;
  logic [9:0] valid = 0;
  logic [3:0] channel = 0;
  logic [11:0] base = 0;
  wire [9:0] ready;
  wire [15:0] sample;
  wire available, capturing, error, full, read_valid, last;
  int count = 0, stalls = 0;
  logic [15:0] random_state = 16'hACE1;
  bit drain = 0;
  always #5 clk = ~clk;
  initial #200000 $fatal(1, "FAIL: frame store watchdog");

  FrameStore dut(
    .clk(clk), .reset(reset), .start_valid(start), .start_ready(available),
    .abort(abort_frame), .captureActive(capturing), .captureError(error), .bothFull(full),
    .groups_0_valid(valid[0]), .groups_0_ready(ready[0]), .groups_0_payload_channel(channel),
    .groups_0_payload_adc(base + 12'd0 + {8'b0, channel}), .groups_0_payload_gain(1'b0 ^ channel[0]),
    .groups_1_valid(valid[1]), .groups_1_ready(ready[1]), .groups_1_payload_channel(channel),
    .groups_1_payload_adc(base + 12'd12 + {8'b0, channel}), .groups_1_payload_gain(1'b1 ^ channel[0]),
    .groups_2_valid(valid[2]), .groups_2_ready(ready[2]), .groups_2_payload_channel(channel),
    .groups_2_payload_adc(base + 12'd24 + {8'b0, channel}), .groups_2_payload_gain(1'b0 ^ channel[0]),
    .groups_3_valid(valid[3]), .groups_3_ready(ready[3]), .groups_3_payload_channel(channel),
    .groups_3_payload_adc(base + 12'd36 + {8'b0, channel}), .groups_3_payload_gain(1'b1 ^ channel[0]),
    .groups_4_valid(valid[4]), .groups_4_ready(ready[4]), .groups_4_payload_channel(channel),
    .groups_4_payload_adc(base + 12'd48 + {8'b0, channel}), .groups_4_payload_gain(1'b0 ^ channel[0]),
    .groups_5_valid(valid[5]), .groups_5_ready(ready[5]), .groups_5_payload_channel(channel),
    .groups_5_payload_adc(base + 12'd60 + {8'b0, channel}), .groups_5_payload_gain(1'b1 ^ channel[0]),
    .groups_6_valid(valid[6]), .groups_6_ready(ready[6]), .groups_6_payload_channel(channel),
    .groups_6_payload_adc(base + 12'd72 + {8'b0, channel}), .groups_6_payload_gain(1'b0 ^ channel[0]),
    .groups_7_valid(valid[7]), .groups_7_ready(ready[7]), .groups_7_payload_channel(channel),
    .groups_7_payload_adc(base + 12'd84 + {8'b0, channel}), .groups_7_payload_gain(1'b1 ^ channel[0]),
    .groups_8_valid(valid[8]), .groups_8_ready(ready[8]), .groups_8_payload_channel(channel),
    .groups_8_payload_adc(base + 12'd96 + {8'b0, channel}), .groups_8_payload_gain(1'b0 ^ channel[0]),
    .groups_9_valid(valid[9]), .groups_9_ready(ready[9]), .groups_9_payload_channel(channel),
    .groups_9_payload_adc(base + 12'd108 + {8'b0, channel}), .groups_9_payload_gain(1'b1 ^ channel[0]),
    .sample_valid(read_valid), .sample_ready(read_ready),
    .sample_payload_data(sample), .sample_payload_last(last)
  );

  task automatic reserve;
    while (!available) @(negedge clk);
    start = 1;
    @(negedge clk);
    start = 0;
    if (!capturing) $fatal(1, "FAIL: no reservation");
  endtask

  task automatic write_frame(input int index);
    reserve();
    base = 12'(index * 128);
    for (int ch = 0; ch < 12; ch++) begin
      channel = ch[3:0];
      valid = '1;
      @(posedge clk);
      if (!(&ready)) $fatal(1, "FAIL: groups blocked");
      @(negedge clk);
    end
    valid = 0;
    if (capturing || error) $fatal(1, "FAIL: commit");
  endtask

  always @(negedge clk) begin
    random_state = {random_state[14:0], ^(random_state & 16'hB400)};
    read_ready = drain && random_state[0];
  end

  // 计数器只在读握手时推进，因此暂停期间也会逐拍核对同一项数据。
  always @(posedge clk) begin
    int group_index, ch;
    logic [15:0] expected;
    if (!reset && read_valid) begin
      group_index = count % 10;
      ch = (count / 10) % 12;
      expected = {12'((count/120)*128 + group_index*12 + ch), group_index[0]^ch[0], 3'b0};
      if (sample !== expected || last !== (count%120 == 119))
        $fatal(1, "FAIL: at %0d expected=%h got=%h last=%b", count, expected, sample, last);
      if (read_ready) count++;
      else stalls++;
    end
  end

  initial begin
    repeat (5) @(negedge clk);
    reset = 0;
    @(negedge clk);
    reserve();
    channel = 1;
    valid = 1;
    @(negedge clk);
    valid = 0;
    if (!error || capturing || read_valid) $fatal(1, "FAIL: skipped channel");
    @(negedge clk);
    if (error) $fatal(1, "FAIL: error pulse");
    write_frame(0);
    // 保留已提交帧，取消另一块正在写入的帧，再重新申请。
    reserve();
    valid = '1;
    channel = 0;
    base = 12'hFFF;
    @(negedge clk);
    abort_frame = 1;
    @(negedge clk);
    abort_frame = 0;
    valid = 0;
    @(negedge clk);
    write_frame(1);
    repeat (20) begin
      @(negedge clk);
      if (!full || available || !read_valid) $fatal(1, "FAIL: bank overwrite");
    end
    drain = 1;
    for (int index = 2; index < 16; index++) write_frame(index);
    wait (count == 1920);
    repeat (8) @(negedge clk);
    if (count != 1920 || !available || full || read_valid || stalls == 0) $fatal(1, "FAIL: drain");
    $display("PASS: frame store frames=16 samples=%0d stalled_cycles=%0d order error, abort, both full, overlap", count, stalls);
    $finish;
  end
endmodule
