`timescale 1ns/1ps

module tb_spi_top;
  logic clk = 0;
  logic txClk;
  logic reset = 1;
  logic txReset;
  logic spiSclk = 0;
  logic spiMosi = 0;
  logic spiCsN = 1;
  wire  spiMiso;
  wire  spiMisoEnable;
  wire  biasEnable;
  wire  busy;

  always #5 clk = ~clk;
  assign txClk = clk;
  assign txReset = reset;

  AlkaidChipTop dut (
    .spiSclk            (spiSclk),
    .spiMosi            (spiMosi),
    .spiCsN             (spiCsN),
    .spiMiso            (spiMiso),
    .spiMisoEnable      (spiMisoEnable),
    .txClk              (txClk),
    .txReset            (txReset),
    .externalTrigger_valid (1'b0),
    .cancel             (1'b0),
    .convert_ready      (1'b0),
    .flushDone          (1'b1),
    .biasEnable         (biasEnable),
    .busy               (busy),
    .clk                (clk),
    .reset              (reset)
  );

  task automatic spi_transfer(
    input  logic [31:0] host_word,
    output logic [31:0] chip_word
  );
    integer bit_index;
    begin
      @(negedge clk);
      spiCsN  = 1'b0;
      spiSclk = 1'b0;
      spiMosi = 1'b0;
      repeat (12) @(posedge clk);

      chip_word = 32'h0;
      for (bit_index = 31; bit_index >= 0; bit_index = bit_index - 1) begin
        @(negedge clk);
        spiMosi = host_word[bit_index];
        repeat (8) @(posedge clk);

        @(negedge clk);
        spiSclk = 1'b1;
        repeat (8) @(posedge clk);
        chip_word[bit_index] = spiMiso;

        @(negedge clk);
        spiSclk = 1'b0;
        repeat (8) @(posedge clk);
      end

      @(negedge clk);
      spiCsN  = 1'b1;
      spiMosi = 1'b0;
      repeat (16) @(posedge clk);
    end
  endtask

  task automatic expect_word(
    input logic [31:0] actual,
    input logic [31:0] expected,
    input string       label
  );
    if (actual !== expected) begin
      $display("FAIL: %s expected=%08h got=%08h", label, expected, actual);
      $fatal(1);
    end
  endtask

  initial begin
    logic [31:0] rsp;
    logic [31:0] host;

    repeat (6) @(posedge clk);
    @(negedge clk);
    reset = 1'b0;
    repeat (6) @(posedge clk);

    if (busy !== 1'b0) $fatal(1, "FAIL: acquisition should be idle after flushDone");

    // 写 scratch，再在同一帧返回模式读回；写帧的数据字节应返回 0。
    spi_transfer({8'h00, 8'h7F, 16'hBEEF}, rsp);
    expect_word(rsp, 32'hA5000000, "write scratch response");

    spi_transfer({8'h80, 8'h7F, 16'h0000}, rsp);
    expect_word(rsp, 32'hA500BEEF, "read scratch response");

    // 模拟偏置使能位应真正送到顶层输出；此时不打开采集总使能。
    spi_transfer({8'h00, 8'h00, 16'h0002}, rsp);
    expect_word(rsp, 32'hA5000000, "write control response");
    repeat (2) @(posedge clk);
    if (biasEnable !== 1'b1) $fatal(1, "FAIL: biasEnable output is not set");

    spi_transfer({8'h80, 8'h00, 16'h0000}, rsp);
    expect_word(rsp, 32'hA5000002, "read control response");

    // 影子配置先写入，提交前活动值保持 1，提交后立即变为 0x1234。
    spi_transfer({8'h00, 8'h10, 16'h1234}, rsp);
    expect_word(rsp, 32'hA5000000, "write integration shadow response");
    spi_transfer({8'h80, 8'h14, 16'h0000}, rsp);
    expect_word(rsp, 32'hA5000001, "active value before commit");
    spi_transfer({8'h00, 8'h02, 16'h0001}, rsp);
    expect_word(rsp, 32'hA5000000, "commit response");
    spi_transfer({8'h80, 8'h14, 16'h0000}, rsp);
    expect_word(rsp, 32'hA5001234, "active value after commit");

    // 非法地址产生访问错误，状态字节 bit3 可见并可通过写状态寄存器清除。
    spi_transfer({8'h80, 8'h55, 16'h0000}, rsp);
    expect_word(rsp, 32'hA5000000, "invalid read response");
    spi_transfer({8'h80, 8'h01, 16'h0000}, rsp);
    if (rsp[23:16] !== 8'h08) begin
      $fatal(1, "FAIL: accessError status expected 08 got %02h", rsp[23:16]);
    end
    spi_transfer({8'h00, 8'h01, 16'h0008}, rsp);
    spi_transfer({8'h80, 8'h01, 16'h0000}, rsp);
    if (rsp[23:16] !== 8'h00) begin
      $fatal(1, "FAIL: accessError did not clear, status=%02h", rsp[23:16]);
    end

    // 采集未使能时软件触发应保持 pending(bit4)。
    spi_transfer({8'h00, 8'h03, 16'h0001}, rsp);
    spi_transfer({8'h80, 8'h01, 16'h0000}, rsp);
    if (rsp[23:16] !== 8'h10) begin
      $fatal(1, "FAIL: triggerPending expected 10 got %02h", rsp[23:16]);
    end

    // 打开采集后触发应被接受：pending 清 0，采集进入 busy(bit0)。
    spi_transfer({8'h00, 8'h00, 16'h0003}, rsp);
    repeat (2) @(posedge clk);
    spi_transfer({8'h80, 8'h01, 16'h0000}, rsp);
    if (rsp[23:16] !== 8'h01 || busy !== 1'b1) begin
      $fatal(1, "FAIL: software trigger was not accepted, status=%02h busy=%0d",
             rsp[23:16], busy);
    end

    $display("PASS: full-duplex SPI write/read, commit, status, trigger and biasEnable passed");
    $finish;
  end
endmodule
