`timescale 1ns/1ps

// ALKAID 数字顶层的 SPI 控制通路自检查仿真。
// 验证 32 位 SPI 全双工读写、配置提交、偏置使能、错误状态及软件触发。
module tb_spi_top;
  // 一、时钟复位及外部 SPI 引脚。
  // SPI 模式 0：SCLK 空闲为低，CS_N 空闲为高；MOSI 由测试台驱动，MISO 由 DUT 输出。
  logic clk = 0;
  logic txClk;
  logic reset = 1;
  logic txReset;
  logic spiSclk = 0;
  logic spiMosi = 0;
  logic spiCsN = 1;
  wire  spiMiso;
  wire  spiMisoEnable;
  // biasEnable 和 busy 用于直接检查 SPI 操作对芯片外部控制状态的影响。
  wire  biasEnable;
  wire  busy;

  // 系统时钟周期 10 ns；本测试将发送域时钟/复位与系统域连接到相同信号。
  always #5 clk = ~clk;
  assign txClk = clk;
  assign txReset = reset;

  // 二、例化完整数字顶层，固定外部触发和取消为 0，仅通过 SPI 发起软件触发。
  // flushDone 恒为 1 表示模拟前端已完成清理；convert_ready 恒为 0，暂不模拟 ADC 转换。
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

  // 三、SPI 主机传输任务：一次 CS 低电平期间发送 32 位并同时收回 32 位。
  // host_word 为输入命令帧，布局为 [CMD 8 位][ADDR 8 位][DATA 16 位]。
  // chip_word 为实际收到的帧，通常布局为 [A5 8 位][状态 8 位][读数据 16 位]。
  task automatic spi_transfer(
    input  logic [31:0] host_word,
    output logic [31:0] chip_word
  );
    integer bit_index;
    begin
      // 拉低片选并保持 SCLK 为低，等待 12 个系统时钟让片选同步稳定。
      @(negedge clk);
      spiCsN  = 1'b0;
      spiSclk = 1'b0;
      spiMosi = 1'b0;
      repeat (12) @(posedge clk);

      // 清空返回字，按 bit31→bit0 的顺序逐位传输，高位先发。
      chip_word = 32'h0;
      for (bit_index = 31; bit_index >= 0; bit_index = bit_index - 1) begin
        @(negedge clk);
        // SCLK 为低时提前放置 MOSI 下一位，并等待 8 个系统时钟。
        spiMosi = host_word[bit_index];
        repeat (8) @(posedge clk);

        @(negedge clk);
        // SCLK 上升沿触发从机采样 MOSI；等待同步逻辑稳定后读取当前 MISO。
        spiSclk = 1'b1;
        repeat (8) @(posedge clk);
        chip_word[bit_index] = spiMiso;

        @(negedge clk);
        // SCLK 下降沿允许从机准备下一位返回数据，并留出同步等待时间。
        spiSclk = 1'b0;
        repeat (8) @(posedge clk);
      end

      @(negedge clk);
      // 32 位传输完成后拉高片选，结束事务并等待寄存器访问生效。
      spiCsN  = 1'b1;
      spiMosi = 1'b0;
      repeat (16) @(posedge clk);
    end
  endtask

  // 四、32 位响应比较任务：actual 是实际响应，expected 是事先给出的理想值。
  // label 标识当前用例，若任意比特不一致则打印错误并立即终止仿真。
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

  // 五、主测试流程：复位后应完成清理并进入非忙状态。
  initial begin
    logic [31:0] rsp;
    logic [31:0] host;

    repeat (6) @(posedge clk);
    @(negedge clk);
    reset = 1'b0;
    repeat (6) @(posedge clk);

    if (busy !== 1'b0) $fatal(1, "FAIL: acquisition should be idle after flushDone");

    // 用例 1：写 scratch（地址 0x7F），再用单独的 SPI 读帧读回 BEEF。
    // CMD=00 表示写，CMD=80 表示读；{...} 表示将命令、地址、数据拼成 32 位。
    // 写操作期望 A5 标识、当前状态 00 以及写帧数据区返回 0000。
    spi_transfer({8'h00, 8'h7F, 16'hBEEF}, rsp);
    expect_word(rsp, 32'hA5000000, "write scratch response");

    // 读操作同时返回 A5、状态 00 和之前写入的 BEEF。
    spi_transfer({8'h80, 8'h7F, 16'h0000}, rsp);
    expect_word(rsp, 32'hA500BEEF, "read scratch response");

    // 用例 2：向控制寄存器 0x00 写 0002，检查 bit1 使能偏置而 bit0 仍禁用采集。
    spi_transfer({8'h00, 8'h00, 16'h0002}, rsp);
    expect_word(rsp, 32'hA5000000, "write control response");
    repeat (2) @(posedge clk);
    if (biasEnable !== 1'b1) $fatal(1, "FAIL: biasEnable output is not set");

    spi_transfer({8'h80, 8'h00, 16'h0000}, rsp);
    expect_word(rsp, 32'hA5000002, "read control response");

    // 用例 3：积分影子寄存器 0x10 写 1234，活动积分寄存器 0x14 此时仍应为默认 0001。
    spi_transfer({8'h00, 8'h10, 16'h1234}, rsp);
    expect_word(rsp, 32'hA5000000, "write integration shadow response");
    spi_transfer({8'h80, 8'h14, 16'h0000}, rsp);
    expect_word(rsp, 32'hA5000001, "active value before commit");
    // 向提交寄存器 0x02 写 bit0=1，再读 0x14 验证活动配置变为 1234。
    spi_transfer({8'h00, 8'h02, 16'h0001}, rsp);
    expect_word(rsp, 32'hA5000000, "commit response");
    spi_transfer({8'h80, 8'h14, 16'h0000}, rsp);
    expect_word(rsp, 32'hA5001234, "active value after commit");

    // 用例 4：读取非法地址 0x55，访问错误记录在本次事务结束时置位。
    // 后续状态读帧的 rsp[23:16] 是状态字节，bit3 置 1 对应 0x08。
    spi_transfer({8'h80, 8'h55, 16'h0000}, rsp);
    expect_word(rsp, 32'hA5000000, "invalid read response");
    spi_transfer({8'h80, 8'h01, 16'h0000}, rsp);
    if (rsp[23:16] !== 8'h08) begin
      $fatal(1, "FAIL: accessError status expected 08 got %02h", rsp[23:16]);
    end
    // 状态寄存器使用 W1C（写 1 清除）：写 0008 清除 bit3，再读取状态确认回到 00。
    spi_transfer({8'h00, 8'h01, 16'h0008}, rsp);
    spi_transfer({8'h80, 8'h01, 16'h0000}, rsp);
    if (rsp[23:16] !== 8'h00) begin
      $fatal(1, "FAIL: accessError did not clear, status=%02h", rsp[23:16]);
    end

    // 用例 5：采集还未使能时向软件触发寄存器 0x03 写 0001。
    // 请求应保持 pending（状态 bit4），所以读取到的状态字节应为 0x10。
    spi_transfer({8'h00, 8'h03, 16'h0001}, rsp);
    spi_transfer({8'h80, 8'h01, 16'h0000}, rsp);
    if (rsp[23:16] !== 8'h10) begin
      $fatal(1, "FAIL: triggerPending expected 10 got %02h", rsp[23:16]);
    end

    // 将系统控制写为 0003，使能采集和偏置。挂起的软触发应被采集模块接受。
    // pending(bit4) 清零，busy(bit0) 置位，状态字节应为 0x01，外部 busy 输出也应为 1。
    spi_transfer({8'h00, 8'h00, 16'h0003}, rsp);
    repeat (2) @(posedge clk);
    spi_transfer({8'h80, 8'h01, 16'h0000}, rsp);
    if (rsp[23:16] !== 8'h01 || busy !== 1'b1) begin
      $fatal(1, "FAIL: software trigger was not accepted, status=%02h busy=%0d",
             rsp[23:16], busy);
    end

    // 六、全部 SPI 响应和控制状态检查通过后输出 PASS。
    $display("PASS: full-duplex SPI write/read, commit, status, trigger and biasEnable passed");
    $finish;
  end
endmodule
