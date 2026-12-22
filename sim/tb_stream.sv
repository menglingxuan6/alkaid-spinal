`timescale 1ns/1fs

// 连续采集：固定节拍 128 帧，随后尽快触发 128 帧，逐码比较 Python 参考结果。
// 两域共同清空、分别释放，另在一帧已开始发送时注入共同复位并重新配置。
module tb_stream;
  localparam int FRAMES = 256;
  logic clk = 0, txClk = 0, reset = 1, txReset = 1;
  logic trigger = 0, sclk = 0, mosi = 0, cs = 1;
  wire ready, convert, busy, timeout_flag, error, serial_valid, serial_bit, word_end;
  wire [3:0] channel;
  wire [9:0] adc_ready;
  logic [9:0] adc_valid = 0;
  logic [11:0] adc_data [0:9];
  logic [11:0] stimulus [0:FRAMES*120-1];
  logic [10:0] expected [0:FRAMES*246-1];
  int accepted = 0, completed = 0, offset = 0, blocked = 0, full_cycles = 0;
  int trigger_wait = 0, adc_count = 0;
  integer timing_file;
  realtime sent_at [0:FRAMES-1];
  realtime first_stamp, steady_end, burst_start, burst_end, max_latency;

  always #8.333333 clk = ~clk;
  always begin
    #0.976562 txClk = 1;
    #0.976563 txClk = 0;
  end
  initial #8000000 $fatal(1, "FAIL: stream timeout accepted=%0d completed=%0d", accepted, completed);

  AlkaidChipTop dut(
    .clk(clk), .reset(reset), .txClk(txClk), .txReset(txReset),
    .spiSclk(sclk), .spiMosi(mosi), .spiCsN(cs), .externalTrigger_valid(trigger),
    .externalTrigger_ready(ready), .cancel(1'b0), .flushDone(1'b1),
    .convert_ready(1'b1), .convert_valid(convert), .scanChannel(channel),
    .adcResults_0_valid(adc_valid[0]), .adcResults_0_ready(adc_ready[0]), .adcResults_0_payload(adc_data[0]),
    .adcResults_1_valid(adc_valid[1]), .adcResults_1_ready(adc_ready[1]), .adcResults_1_payload(adc_data[1]),
    .adcResults_2_valid(adc_valid[2]), .adcResults_2_ready(adc_ready[2]), .adcResults_2_payload(adc_data[2]),
    .adcResults_3_valid(adc_valid[3]), .adcResults_3_ready(adc_ready[3]), .adcResults_3_payload(adc_data[3]),
    .adcResults_4_valid(adc_valid[4]), .adcResults_4_ready(adc_ready[4]), .adcResults_4_payload(adc_data[4]),
    .adcResults_5_valid(adc_valid[5]), .adcResults_5_ready(adc_ready[5]), .adcResults_5_payload(adc_data[5]),
    .adcResults_6_valid(adc_valid[6]), .adcResults_6_ready(adc_ready[6]), .adcResults_6_payload(adc_data[6]),
    .adcResults_7_valid(adc_valid[7]), .adcResults_7_ready(adc_ready[7]), .adcResults_7_payload(adc_data[7]),
    .adcResults_8_valid(adc_valid[8]), .adcResults_8_ready(adc_ready[8]), .adcResults_8_payload(adc_data[8]),
    .adcResults_9_valid(adc_valid[9]), .adcResults_9_ready(adc_ready[9]), .adcResults_9_payload(adc_data[9]),
    .busy(busy), .timeout(timeout_flag), .captureError(error),
    .serialValid(serial_valid), .serialBit(serial_bit), .endOfWord(word_end)
  );

  task automatic write_spi(input logic [7:0] address, input logic [15:0] value);
    logic [31:0] word;
    word = {8'h00, address, value};
    @(negedge clk);
    cs = 0;
    for (int i = 31; i >= 0; i--) begin
      mosi = word[i];
      repeat (6) @(negedge clk);
      sclk = 1;
      repeat (6) @(negedge clk);
      sclk = 0;
    end
    repeat (6) @(negedge clk);
    cs = 1;
    repeat (6) @(negedge clk);
  endtask

  task automatic configure;
    for (int g = 0; g < 10; g++) write_spi(8'h20+g[7:0], 16'h0AAA);
    write_spi(8'h10, 16'd32);
    write_spi(8'h11, 16'd2);
    write_spi(8'h02, 16'd1);
    write_spi(8'h00, 16'd1);
  endtask

  // 每次转换给十组独立分配 0～7 拍伪随机等待，valid 维持到对应 ready。
  int delay_left [0:9];
  logic [15:0] lfsr;
  always @(posedge clk) begin
    if (reset) begin
      accepted = 0;
      adc_count = 0;
      blocked = 0;
      full_cycles = 0;
      trigger_wait = 0;
      adc_valid <= 0;
      lfsr = 16'hACE1;
    end else begin
      if (timeout_flag || error) $fatal(1, "FAIL: acquisition fault");
      if (dut.readout_bytes_valid && !dut.linkTx_1_bytes_ready) blocked++;
      if (dut.readout_buffersFull) full_cycles++;
      if (trigger && !ready) trigger_wait++;
      if (trigger && ready) begin
        sent_at[accepted] = $realtime;
        accepted++;
      end
      for (int g = 0; g < 10; g++) begin
        if (convert) begin
          adc_data[g] <= stimulus[(accepted-1)*120 + 12*g + int'(channel)];
          delay_left[g] = int'(lfsr[2:0]);
          lfsr = {lfsr[14:0], ^(lfsr & 16'hB400)};
          adc_valid[g] <= delay_left[g] == 0;
        end else if (adc_ready[g] && adc_valid[g]) begin
          adc_valid[g] <= 0;
          adc_count++;
        end else if (adc_ready[g] && delay_left[g] > 0) begin
          delay_left[g]--;
          adc_valid[g] <= delay_left[g] == 0;
        end
      end
    end
  end

  // 从串行输出恢复符号。帧间必须出现成对空闲码，帧中不得插入空闲或断流。
  logic [9:0] symbol;
  logic rd, started;
  int bit_count, idle_count;
  always @(negedge txClk) begin
    logic [10:0] golden;
    realtime latency;
    if (txReset) begin
      bit_count = 0;
      completed = 0;
      idle_count = 0;
      offset = 0;
      rd = 0;
      started = 0;
      symbol = 0;
      max_latency = 0;
    end else if (serial_valid) begin
      started = 1;
      if (word_end !== (bit_count == 19)) $fatal(1, "FAIL: word alignment");
      bit_count = (bit_count+1)%20;
      symbol = {symbol[8:0], serial_bit};
      if (bit_count%10 == 0) begin
        if (symbol == 10'h0FA || symbol == 10'h305) begin
          if (offset != 0 || symbol !== (rd ? 10'h305 : 10'h0FA)) $fatal(1, "FAIL: idle/RD");
          idle_count++;
          rd = !rd;
        end else begin
          if (completed >= accepted || completed >= FRAMES) $fatal(1, "FAIL: unexpected frame");
          if (offset == 0 && (idle_count < 2 || idle_count%2 != 0)) $fatal(1, "FAIL: prefix");
          idle_count = 0;
          golden = expected[completed*246+offset];
          if (symbol !== golden[9:0])
            $fatal(1, "FAIL: frame=%0d index=%0d expected=%h got=%h", completed, offset, golden[9:0], symbol);
          rd = golden[10];
          offset++;
          if (offset == 246) begin
            latency = $realtime - sent_at[completed];
            $fdisplay(timing_file, "%0d,%.3f,%.3f,%.3f", completed, sent_at[completed], $realtime, latency);
            if (completed < 128 && latency > max_latency) max_latency = latency;
            if (completed == 0) first_stamp = $realtime;
            if (completed == 127) steady_end = $realtime;
            if (completed == 128) burst_start = $realtime;
            if (completed == 255) burst_end = $realtime;
            completed++;
            offset = 0;
          end
        end
      end
    end else if (started) $fatal(1, "FAIL: serial gap");
  end

  initial begin
    timing_file = $fopen("build/frame_timing.csv", "w");
    if (timing_file == 0) $fatal(1, "FAIL: timing output");
    $fdisplay(timing_file, "frame,trigger_ns,completion_ns,latency_ns");
    $readmemh("build/adc.hex", stimulus);
    $readmemh("build/stream.hex", expected);
    repeat (10) @(negedge clk);
    reset = 0;
    repeat (5) @(posedge txClk);
    #0.1 txReset = 0;
    configure();
    trigger = 1;
    @(negedge clk);
    trigger = 0;
    wait (offset == 30);
    // 发送中断。复位跨过两个域的多个采样沿，第二次先释放发送域。
    @(negedge clk);
    reset = 1;
    txReset = 1;
    repeat (8) @(negedge clk);
    if (serial_valid) $fatal(1, "FAIL: reset output");
    @(posedge txClk);
    #0.1 txReset = 0;
    repeat (8) @(negedge clk);
    reset = 0;
    configure();
    for (int f = 0; f < 128; f++) begin
      trigger = 1;
      @(posedge clk);
      if (!ready) $fatal(1, "FAIL: missed 10us slot %0d", f);
      @(negedge clk);
      trigger = 0;
      repeat (599) @(negedge clk);
    end
    wait (completed == 128);
    // ADC 错峰会影响首末帧延迟，平均间隔允许首末差一个通道的裕量。
    if (trigger_wait != 0 || steady_end-first_stamp > 1270250.0) $fatal(1, "FAIL: throughput");
    $display("RATE: 128 paced frames, accepted=128, wait=%0d, output_span_ns=%.3f, max_latency_ns=%.3f", trigger_wait, steady_end-first_stamp, max_latency);
    @(negedge clk);
    trigger = 1;
    wait (accepted == FRAMES);
    @(negedge clk);
    trigger = 0;
    wait (completed == FRAMES);
    repeat (3000) @(negedge txClk);
    if (busy || offset != 0 || idle_count < 2 || adc_count != 30720 || blocked == 0 || full_cycles == 0)
      $fatal(1, "FAIL: drain ADC=%0d blocked=%0d full=%0d", adc_count, blocked, full_cycles);
    $fclose(timing_file);
    $display("BURST: 128 saturated frames, output_span_ns=%.3f, wait=%0d, full=%0d, stalled_bytes_cycles=%0d", burst_end-burst_start, trigger_wait, full_cycles, blocked);
    $display("PASS: stream frames=%0d ADC=%0d symbols=%0d, reset mid-frame and restart", completed, adc_count, completed*246);
    $finish;
  end
endmodule
