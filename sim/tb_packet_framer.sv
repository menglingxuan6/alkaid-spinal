`timescale 1ns/1ps

// 组帧器模块级自检查仿真。
// 输入一帧 120 个 16 位样本，收集并核对 246 个输出字节、末字节标志和 CRC。
module tb_packet_framer;
  initial #100000 $fatal(1, "FAIL: packet framer timeout");
  // 一、时钟复位及组帧器的输入样本接口、输出字节接口。
  logic        clk = 0;
  logic        reset = 1;
  // 输入为 16 位样本及最后一个样本的 last 标志，通过 valid/ready 握手提供。
  logic        sample_valid;
  wire         sample_ready;
  logic [15:0] sample_payload_data;
  logic        sample_payload_last;
  // 输出为 8 位字节及帧末标志，测试台驱动 bytes_ready 并接收输出。
  wire         bytes_valid;
  logic        bytes_ready;
  wire  [7:0]  bytes_payload_data;
  wire         bytes_payload_last;

  // 测试台中的数组用于保存捕获到的 246 个字节和每个字节的 last 标志。
  logic [7:0] captured [0:245];
  logic       captured_last [0:245];
  integer     out_count = 0;

  // 系统时钟 100 MHz，周期 10 ns。
  always #5 clk = ~clk;

  // 二、单独例化 PacketFramer，模拟输入帧缓存并检查组帧结果。
  PacketFramer dut (
    .sample_valid         (sample_valid),
    .sample_ready         (sample_ready),
    .sample_payload_data  (sample_payload_data),
    .sample_payload_last  (sample_payload_last),
    .bytes_valid          (bytes_valid),
    .bytes_ready          (bytes_ready),
    .bytes_payload_data   (bytes_payload_data),
    .bytes_payload_last   (bytes_payload_last),
    .clk                  (clk),
    .reset                (reset)
  );

  // 三、测试台独立计算 CRC-16/CCITT-FALSE 的参考函数。
  // 输入为此前的 16 位 CRC 和新收到的字节，返回处理该字节后的期望 CRC。
  function automatic logic [15:0] crc_update(
    input logic [15:0] crc_in,
    input logic [7:0]  data
  );
    logic [15:0] c;
    logic        feedback;
    integer      bit_index;
    begin
      c = crc_in;
      // 从 MSB 到 LSB 逐位处理一个字节，按生成多项式 0x1021 更新。
      for (bit_index = 7; bit_index >= 0; bit_index = bit_index - 1) begin
        // CRC 最高位与当前数据位异或产生反馈，左移后按反馈决定是否异或多项式。
        feedback = c[15] ^ data[bit_index];
        c = {c[14:0], 1'b0} ^ (feedback ? 16'h1021 : 16'h0000);
      end
      crc_update = c;
    end
  endfunction

  // 四、主测试流程：初始化后等待四个系统时钟周期，释放复位。
  initial begin
    sample_valid        = 1'b0;
    sample_payload_data = 16'h0000;
    sample_payload_last = 1'b0;
    bytes_ready         = 1'b1;

    repeat (4) @(posedge clk);
    @(negedge clk);
    reset = 1'b0;

    // fork...join 让输入样本和收集输出同时进行，模拟缓存与下游的独立接口。
    fork
      begin : drive_samples
        integer i;
        // 按顺序产生 0xA000～0xA077 共 120 个样本，末样本的 last=1。
        for (i = 0; i < 120; i = i + 1) begin
          @(negedge clk);
          sample_valid        = 1'b1;
          sample_payload_data = 16'hA000 + i[15:0];
          sample_payload_last = (i == 119);
          // 输入保持稳定，直到采样上升沿发现 sample_ready=1，完成当前样本握手。
          do @(posedge clk); while (!sample_ready);
        end
        @(negedge clk);
        sample_valid        = 1'b0;
        sample_payload_last = 1'b0;
      end
      begin : capture_bytes
        // 只在 bytes_valid 与 bytes_ready 同时有效的上升沿记录字节。
        while (out_count < 246) begin
          @(posedge clk);
          if (!reset && bytes_valid && bytes_ready) begin
            captured[out_count]      = bytes_payload_data;
            captured_last[out_count] = bytes_payload_last;
            out_count                = out_count + 1;
          end
        end
      end
    join

    // 五、逐项检查帧格式：第 0、1 字节应为 BC BC 帧头。
    if (captured[0] !== 8'hBC || captured[1] !== 8'hBC) begin
      $fatal(1, "FAIL: bad frame header %02h %02h", captured[0], captured[1]);
    end
    // 第 2～241 字节是样本区，第 i 个样本占索引 2+2*i（高位）、3+2*i（低位）。
    for (int i = 0; i < 120; i++) begin
      logic [15:0] expected_sample;
      expected_sample = 16'hA000 + i[15:0];
      if (captured[2 + 2*i] !== expected_sample[15:8] ||
          captured[3 + 2*i] !== expected_sample[7:0]) begin
        $fatal(1, "FAIL: sample %0d mismatch", i);
      end
    end
    // 第 242、243 字节应为 3C 3C 帧尾，紧接着为两字节 CRC。
    if (captured[242] !== 8'h3C || captured[243] !== 8'h3C) begin
      $fatal(1, "FAIL: bad frame tail %02h %02h", captured[242], captured[243]);
    end
    // 验证 last 只在第 245 个索引（整帧最后一个字节）为 1。
    for (int i = 0; i < 246; i++) begin
      if (captured_last[i] !== (i == 245)) begin
        $fatal(1, "FAIL: last flag wrong at byte %0d", i);
      end
    end

    // 六、独立核算 CRC：从 0xFFFF 开始累计前 244 个已捕获字节。
    begin
      logic [15:0] expected_crc;
      expected_crc = 16'hFFFF;
      for (int i = 0; i < 244; i++) begin
        expected_crc = crc_update(expected_crc, captured[i]);
      end
      // 将 DUT 返回的 CRC 高低字节拼成 16 位，与参考函数计算结果比较。
      if ({captured[244], captured[245]} !== expected_crc) begin
        $fatal(1, "FAIL: CRC expected %04h got %04h",
               expected_crc, {captured[244], captured[245]});
      end
      if (expected_crc !== 16'h4FCB) $fatal(1, "FAIL: ramp reference CRC");
    end
    // 紧接着送全零样本帧，在每一个字节上施加一拍反压，核验 CRC 重新装载及字节保持。
    @(negedge clk);
    bytes_ready = 0;
    fork
      begin
        for (int i = 0; i < 120; i++) begin
          @(negedge clk);
          sample_valid = 1;
          sample_payload_data = 0;
          sample_payload_last = i == 119;
          do @(posedge clk); while (!sample_ready);
        end
        @(negedge clk);
        sample_valid = 0;
        sample_payload_last = 0;
      end
      begin
        for (int i = 0; i < 246; i++) begin
          logic [7:0] expected_byte;
          case (i)
            0, 1: expected_byte = 8'hBC;
            242, 243: expected_byte = 8'h3C;
            244: expected_byte = 8'h9E;
            245: expected_byte = 8'h45;
            default: expected_byte = 0;
          endcase
          do @(posedge clk); while (!bytes_valid);
          if (bytes_payload_data !== expected_byte || bytes_payload_last !== (i == 245))
            $fatal(1, "FAIL: second frame stalled byte %0d", i);
          @(negedge clk);
          bytes_ready = 1;
          @(posedge clk);
          if (!bytes_valid || bytes_payload_data !== expected_byte || bytes_payload_last !== (i == 245))
            $fatal(1, "FAIL: second frame accepted byte %0d", i);
          @(negedge clk);
          bytes_ready = 0;
        end
      end
    join
    $display("PASS: PacketFramer 2 x 246 bytes, CRC 4FCB/9E45, 246 stalled bytes");
    $finish;
  end
endmodule
