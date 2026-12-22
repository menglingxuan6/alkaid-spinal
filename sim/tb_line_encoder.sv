`timescale 1ns/1ps

// 8b/10b 编码器的模块级自检查仿真。
// 测试台直接向 LineEncoder 送入 8 位数据和 isK 标志，逐个检查实际的 10 位码字。
// 连续发送测试数据以检查 RD 状态的变化及其对下一次编码的影响。
module tb_line_encoder;
  // 一、产生发送时钟、复位以及 DUT 的输入输出信号。
  // logic 用于测试台主动驱动的信号，wire 用于接收 DUT 输出。
  logic       txClk = 0;
  logic       txReset = 1;
  // 编码器输入接口：valid 为数据有效，ready 为编码器能够接收。
  logic       bytes_valid;
  wire        bytes_ready;
  logic [7:0] bytes_payload_data;
  // isK=1 选择 K 控制码，isK=0 选择 D 数据码。
  logic       bytes_payload_isK;
  // 编码器输出接口：symbols_payload 是实际得到的 10 位编码，symbols_ready 由测试台驱动。
  wire        symbols_valid;
  logic       symbols_ready;
  wire  [9:0] symbols_payload;

  // 每 5 ns 翻转时钟一次，周期 10 ns，频率 100 MHz。
  always #5 txClk = ~txClk;

  // 二、例化被测模块（DUT），将测试台信号接到 LineEncoder 的端口。
  LineEncoder dut (
    .bytes_valid        (bytes_valid),
    .bytes_ready        (bytes_ready),
    .bytes_payload_data (bytes_payload_data),
    .bytes_payload_isK  (bytes_payload_isK),
    .symbols_valid      (symbols_valid),
    .symbols_ready      (symbols_ready),
    .symbols_payload    (symbols_payload),
    .txClk              (txClk),
    .txReset            (txReset)
  );

  // 三、测试任务：每调用一次，发送一个输入字节并比较一次编码结果。
  // 参数顺序：data 为 8 位原始数据，is_k 为 1 位类型标志，expected 为理想的 10 位输出。
  task automatic expect_symbol(
    input logic [7:0] data,
    input logic       is_k,
    input logic [9:0] expected
  );
    // 在时钟下降沿设置输入，留出半个时钟周期供组合编码逻辑计算。
    @(negedge txClk);
    bytes_valid       = 1'b1;
    bytes_payload_data = data;
    bytes_payload_isK  = is_k;
    // 等待 1 ns 让信号稳定，再同时检查输出 valid 和编码值。
    #1;
    // !== 为四态不等比较，实际输出包含 X 或 Z 也会被判为失败。
    if (symbols_valid !== 1'b1 || symbols_payload !== expected) begin
      $display("FAIL: data=%02h isK=%0d expected=%010b got=%010b valid=%0d",
               data, is_k, expected, symbols_payload, symbols_valid);
      // 打印实际值、期望值和输入激励后立即终止仿真。
      $fatal(1);
    end
    // 下游 ready 始终为 1，下一上升沿完成传输并更新 DUT 内部的 RD 寄存器。
    @(posedge txClk);
    #1;
    // 单次激励结束，撤销输入 valid，等待下一组数据。
    bytes_valid = 1'b0;
  endtask

  // 四、初始化和复位：下游持续准备好接收编码结果，复位四个时钟周期后开始测试。
  initial begin
    bytes_valid        = 1'b0;
    bytes_payload_data = 8'h00;
    bytes_payload_isK  = 1'b0;
    symbols_ready      = 1'b1;

    repeat (4) @(posedge txClk);
    @(negedge txClk);
    txReset = 1'b0;

    // 五、顺序执行 20 组测试向量，RD 在相邻调用之间连续保存。
    // 数字格式：8'hBC 表示 8 位十六进制 BC，1'b1 表示 1 位二进制 1，10'b... 表示 10 位期望码字。
    // D.x.y 中 x 为输入低 5 位的十进制值，y 为高 3 位的十进制值；K.x.y 为控制码。
    // 先发送两个 K28.5，验证 RD-→RD+→RD- 的空闲码极性变化。
    expect_symbol(8'hBC, 1'b1, 10'b0011111010); // K28.5, RD-
    expect_symbol(8'hBC, 1'b1, 10'b1100000101); // K28.5, RD+
    // 0x00 对应 D0.0，0xFF 对应 D31.7，这些期望码字均含 5 个 1 和 5 个 0。
    // 重复输入以验证中性码使当前 RD 保持，从而得到相同的输出。
    expect_symbol(8'h00, 1'b0, 10'b1001110100); // D0.0
    expect_symbol(8'h00, 1'b0, 10'b1001110100);
    expect_symbol(8'hFF, 1'b0, 10'b1010110001); // D31.7
    expect_symbol(8'hFF, 1'b0, 10'b1010110001);
    // 使用不同的低 5 位、高 3 位组合，覆盖 5b/6b 和 3b/4b 查表逻辑。
    expect_symbol(8'h55, 1'b0, 10'b1010100101);
    expect_symbol(8'hAA, 1'b0, 10'b0101011010);
    expect_symbol(8'h0F, 1'b0, 10'b0101110100);
    expect_symbol(8'hF0, 1'b0, 10'b0110110001);
    expect_symbol(8'h27, 1'b0, 10'b1110001001);
    // 普通 D 数据码也会改变 RD：D8 的编码含 6 个 1，下一条 28 必须按 RD+ 编码。
    expect_symbol(8'hD8, 1'b0, 10'b1100110110); // 输出后 RD 变为 +
    expect_symbol(8'h28, 1'b0, 10'b0001101001); // 在 RD+ 下编码
    // 后续数据继续检查当前实现的编码映射及 RD 更新。
    expect_symbol(8'hD7, 1'b0, 10'b1110100110);
    expect_symbol(8'h1C, 1'b0, 10'b0011100100);
    expect_symbol(8'hE3, 1'b0, 10'b1100011110); // D3.7，RD- 使用 P7
    expect_symbol(8'h07, 1'b0, 10'b0001110100);
    expect_symbol(8'hF8, 1'b0, 10'b1100110001);
    // 相同的 0xBC 输入分别以 isK=0 和 isK=1 测试，验证普通数据与控制码的区别。
    expect_symbol(8'hBC, 1'b0, 10'b0011101010); // 数据 D28.5，不是控制码
    expect_symbol(8'hBC, 1'b1, 10'b0011111010); // 回到 RD- 后再次 K28.5

    // 六、全部测试都完成且未触发 $fatal 时，打印 PASS 并正常结束仿真。
    $display("PASS: LineEncoder 8b/10b vectors passed");
    $finish;
  end
endmodule
//向 LineEncoder 连续施加 20 组测试码，包括 K28.5 控制码、D0.0、D31.7、D28.5 以及多种不平衡数据码。
//每组都要求 symbols_valid 为高且 symbols_payload 与硬编码的 10 位期望码完全相等，同时核验 RD- 与 RD+ 极性的
//切换。
