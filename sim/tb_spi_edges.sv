`timescale 1ns/1fs

// 60 MHz 系统时钟。按 Mode 0 在 SCLK 上升沿直接采样 MISO，并改变相位和半周期。
module tb_spi_edges;
  logic clk = 0, reset = 1, sclk = 0, cs_n = 1, mosi = 0;
  logic trigger = 0, cancel = 0;
  wire miso, oe, ready, busy, convert;
  wire [11:0] mask;
  logic [31:0] response;
  integer half_cycles = 6;
  always #8.333333 clk = ~clk;
  initial #5000000 $fatal(1, "FAIL: SPI watchdog");

  AlkaidChipTop dut(
    .clk(clk), .reset(reset), .txClk(clk), .txReset(reset),
    .spiSclk(sclk), .spiCsN(cs_n), .spiMosi(mosi), .spiMiso(miso), .spiMisoEnable(oe),
    .externalTrigger_valid(trigger), .externalTrigger_ready(ready), .cancel(cancel),
    .flushDone(1'b1), .convert_ready(1'b0), .convert_valid(convert),
    .busy(busy), .afeGainMasks_0(mask)
  );

  // bits 可少于或多于 32，用于注入短帧、残缺字节和超长帧。
  task automatic transfer(input logic [31:0] word, input int bits);
    response = 0;
    cs_n = 0;
    for (int i = 0; i < bits; i++) begin
      mosi = word[31-(i%32)];
      repeat (half_cycles) #16.666666;
      sclk = 1;
      if (!oe) $fatal(1, "FAIL: MISO disabled at bit %0d", i);
      response = {response[30:0], miso};
      repeat (half_cycles) #16.666666;
      sclk = 0;
    end
    repeat (half_cycles) #16.666666;
    cs_n = 1;
    #1;
    if (oe) $fatal(1, "FAIL: MISO still driven");
    repeat (half_cycles) #16.666666;
  endtask

  task automatic verify(input logic [31:0] word, input logic [31:0] expected);
    transfer(word, 32);
    if (response !== expected)
      $fatal(1, "FAIL: host=%h expected=%h got=%h", word, expected, response);
  endtask

  task automatic malformed(input logic [31:0] word, input int bits);
    transfer(word, bits);
    // 故障置位且 scratch 未被改写。随后清错，确认下一次合法读写正常。
    verify(32'h807F0000, 32'hA5085AA5);
    verify(32'h00010008, 32'hA5080000);
    verify(32'h80010000, 32'hA5000000);
  endtask

  initial begin
    repeat (8) @(negedge clk);
    reset = 0;
    repeat (5) @(negedge clk);
    for (half_cycles = 8; half_cycles >= 4; half_cycles--) begin
      for (int phase = 0; phase < 8; phase++) begin
        @(posedge clk);
        #0.5;
        repeat (phase) #2;
        verify(32'h807E0000, 32'hA500A11D);
      end
    end
    half_cycles = 6;
    malformed(32'h007FDEAD, 0);
    malformed(32'h007FDEAD, 24);
    malformed(32'h007FDEAD, 31);
    malformed(32'h007FDEAD, 33);
    malformed(32'h007FDEAD, 40);
    malformed(32'h007FDEAD, 160);
    malformed(32'h017FDEAD, 32);
    // 只读设备 ID 禁止写，错误状态允许写 1 清除。
    verify(32'h007E1234, 32'hA5000000);
    verify(32'h807E0000, 32'hA508A11D);
    verify(32'h00010008, 32'hA5080000);
    for (int g = 0; g < 10; g++) begin
      verify({8'h00, 8'h20+g[7:0], 16'hF800+g[15:0]}, 32'hA5000000);
      verify({8'h80, 8'h20+g[7:0], 16'h0000}, 32'hA5000800+g);
      verify({8'h00, 8'h31+g[7:0], 16'hFC01+g[15:0]}, 32'hA5000000);
      verify({8'h80, 8'h31+g[7:0], 16'h0000}, 32'hA5000001+g);
    end
    verify(32'h0030FFFF, 32'hA5000000);
    verify(32'h80300000, 32'hA50003FF);
    verify(32'h00200FFF, 32'hA5000000);
    verify(32'h0012FFFF, 32'hA5000000);
    verify(32'h00000001, 32'hA5000000);
    // 将外部触发准确放在提交握手所在的时钟拍，确认只延后一拍。
    fork
      begin
        transfer(32'h00020001, 32);
      end
      begin
        wait (dut.config_1_committing);
        @(negedge clk);
        trigger = 1;
        @(posedge clk);
        if (ready || busy || mask !== 0) $fatal(1, "FAIL: trigger during commit");
        @(posedge clk);
        if (!ready || mask !== 12'hFFF) $fatal(1, "FAIL: trigger deferred");
        @(negedge clk);
        trigger = 0;
      end
    join
    wait (convert);
    if (!busy || dut.acquisition_1.gain_0 !== mask || !dut.acquisition_1_groups_0_payload_gain)
      $fatal(1, "FAIL: stale digital gain tag");
    // 忙时写入影子值再提交，活动配置必须保持。
    verify(32'h00200000, 32'hA5010000);
    verify(32'h00020001, 32'hA5010000);
    verify(32'h80010000, 32'hA5090009);
    if (mask !== 12'hFFF) $fatal(1, "FAIL: accepted busy commit");
    verify(32'h00040001, 32'hA5090000);
    verify(32'h00010008, 32'hA5080000);
    verify(32'h80010000, 32'hA5000000);
    $display("PASS: SPI 5 rates x 8 phases, 7 malformed, RO/W1C, 10 masks/biases, commit+trigger FFF/FFF, busy reject and cancel");
    $finish;
  end
endmodule
