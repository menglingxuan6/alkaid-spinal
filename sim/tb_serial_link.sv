`timescale 1ns/1ps

// 发送链路联合仿真：LinkTx 内部的异步 FIFO、编码器以及独立 Serializer20 模块。
// 从系统域输送一帧 246 字节，再从串行位流恢复 10 位符号并核对数据与 K28.5 空闲码。
module tb_serial_link;
  initial #2000000 $fatal(1, "FAIL: serial link timeout");
  // 一、测试常量：帧长度及期望的 10 位码字。
  // K28.5 有 RD- 和 RD+ 两种极性；D0_0 是 RD- 时输入 0x00 对应的普通数据码。
  localparam int FRAME_BYTES = 246;
  localparam logic [9:0] K285_RD_NEG = 10'b0011111010;
  localparam logic [9:0] K285_RD_POS = 10'b1100000101;
  localparam logic [9:0] D0_0       = 10'b1001110100;

  // 二、系统时钟域、发送时钟域及各级数据接口。
  logic       clk = 0;
  logic       txClk = 0;
  logic       reset = 1;
  logic       txReset = 1;
  // 测试台向 LinkTx 输入 8 位字节流，通过 valid/ready 完成握手。
  logic       bytes_valid;
  wire        bytes_ready;
  logic [7:0] bytes_payload_data;
  logic       bytes_payload_last;
  // LinkTx 输出的 20 位字直接交给 Serializer20，二者之间通过 Stream 握手。
  wire        words_valid;
  wire        words_ready;
  wire [19:0] words_payload;
  // 试验观测的是串行输出：数据有效、逐位数据及每个 20 位字的末位标志。
  wire        serialValid;
  wire        serialBit;
  wire        endOfWord;

  // 系统时钟周期 10 ns，发送时钟周期 7 ns；两个不同频率用于验证跨时钟传输。
  always #5   clk   = ~clk;
  always #3.5 txClk = ~txClk;

  // 三、例化 LinkTx 和 Serializer20，直接连接 20 位并行发送接口。
  LinkTx link_tx (
    .bytes_valid        (bytes_valid),
    .bytes_ready        (bytes_ready),
    .bytes_payload_data (bytes_payload_data),
    .bytes_payload_last (bytes_payload_last),
    .txClk              (txClk),
    .txReset            (txReset),
    .words_valid        (words_valid),
    .words_ready        (words_ready),
    .words_payload      (words_payload),
    .clk                (clk),
    .reset              (reset)
  );

  Serializer20 serializer (
    .words_valid   (words_valid),
    .words_ready   (words_ready),
    .words_payload (words_payload),
    .serialValid   (serialValid),
    .serialBit     (serialBit),
    .endOfWord     (endOfWord),
    .txClk         (txClk),
    .txReset       (txReset)
  );

  // 四、模拟串行接收端：将收到的比特拼成 10 位编码符号，并存入数组。
  logic [9:0] symbols [0:4095];
  integer     symbol_count = 0;
  // bit_in_word 记录一个 20 位字中的位位置；bit_in_symbol 记录一个 10 位符号中的位置。
  integer     bit_in_word = 0;
  logic [9:0] symbol_shift = 10'h000;
  integer     bit_in_symbol = 0;

  // 每个发送时钟上升沿延时 1 ns，等待 DUT 时序逻辑输出稳定后采样串行比特。
  always @(posedge txClk) begin
    #1;
    // 发送域复位期间清空字内及符号内计数。
    if (txReset) begin
      bit_in_word   = 0;
      bit_in_symbol = 0;
    end else if (serialValid) begin
      // 字内从 0 开始计数，要求 endOfWord 仅在第 20 位（索引 19）为 1。
      if (endOfWord !== (bit_in_word == 19)) begin
        $fatal(1, "FAIL: endOfWord misaligned at bit %0d", bit_in_word);
      end

      // 每接收一位，移位寄存器左移并在最低位加入新比特，恢复 MSB first 的码字。
      symbol_shift = {symbol_shift[8:0], serialBit};
      bit_in_word = (bit_in_word == 19) ? 0 : bit_in_word + 1;
      bit_in_symbol = bit_in_symbol + 1;
      // 收到 10 位时，将完整符号写入接收数组，符号内计数重新开始。
      if (bit_in_symbol == 10) begin
        symbols[symbol_count] = symbol_shift;
        symbol_count = symbol_count + 1;
        bit_in_symbol = 0;
      end
    // 允许在字边界等待，但一个 20 位字的发送中途 serialValid 拉低即报错。
    end else if (bit_in_word != 0 || bit_in_symbol != 0) begin
      $fatal(1, "FAIL: serialValid dropped in the middle of a 20-bit word");
    end
  end

  // 五、主测试流程：输入字节，等待发送完成，再逐个比较捕获的编码符号。
  initial begin
    integer i;
    integer first_data;
    integer last_data;

    bytes_valid        = 1'b0;
    bytes_payload_data = 8'h00;
    bytes_payload_last = 1'b0;

    // 先释放系统复位，再在发送时钟下降沿释放发送域复位。
    repeat (6) @(posedge clk);
    @(negedge clk);
    reset = 1'b0;
    @(negedge txClk);
    txReset = 1'b0;

    // 送入一整帧 246 个全 0 数据字节，并在最后一个字节设置 last。
    // D0.0 是中性码，帧前成对 K28.5 使帧开始时 RD 为负，后续状态保持，期望恒为 D0_0。
    for (i = 0; i < FRAME_BYTES; i = i + 1) begin
      @(negedge clk);
      bytes_valid        = 1'b1;
      bytes_payload_data = 8'h00;
      bytes_payload_last = (i == FRAME_BYTES - 1);
      // 保持当前字节，直到 LinkTx 的输入 ready 有效并完成握手，再发送下一个。
      do @(posedge clk); while (!bytes_ready);
    end
    @(negedge clk);
    bytes_valid        = 1'b0;
    bytes_payload_last = 1'b0;

    // 六、等待帧数据以及帧后的第一对 K28.5 空闲码被串行发出。
    // 最多循环 200000 个发送时钟；找到首个数据符号并收到足够符号后提前退出。
    for (i = 0; i < 200000; i = i + 1) begin
      @(posedge txClk);
      if (symbol_count > 0) begin
        // 找到首个数据符号后再多等两个尾随空闲码。
        for (int j = 0; j < symbol_count; j++) begin
          if (symbols[j] != K285_RD_NEG && symbols[j] != K285_RD_POS) begin
            if (symbol_count >= j + FRAME_BYTES + 2) i = 200000;
            break;
          end
        end
      end
    end

    // 七、验证帧前空闲：首个非 K28.5 符号确定数据帧起点。
    // 起点前应至少有一对、且始终是 RD- / RD+ 交替的 K28.5。
    first_data = -1;
    for (i = 0; i < symbol_count; i = i + 1) begin
      if (symbols[i] != K285_RD_NEG && symbols[i] != K285_RD_POS) begin
        first_data = i;
        break;
      end
    end
    if (first_data < 2 || (first_data % 2) != 0) begin
      $fatal(1, "FAIL: unexpected idle K28.5 prefix length %0d", first_data);
    end
    for (i = 0; i < first_data; i = i + 2) begin
      if (symbols[i] !== K285_RD_NEG || symbols[i+1] !== K285_RD_POS) begin
        $fatal(1, "FAIL: bad K28.5 pair at symbol %0d", i);
      end
    end

    // 八、验证帧内容：LinkTx 将输入的 246 个 0x00 字节全部作为数据码编码。
    // 根据首个数据符号的位置，后续 246 个符号应连续与 D0_0 完全一致。
    last_data = first_data + FRAME_BYTES - 1;
    for (i = first_data; i <= last_data; i = i + 1) begin
      if (symbols[i] !== D0_0) begin
        $fatal(1, "FAIL: frame symbol %0d expected D0.0 %010b got %010b",
               i - first_data, D0_0, symbols[i]);
      end
    end
    // 帧结束后应紧接一对 K28.5 空闲符号，验证数据帧能够正确结束。
    if (symbols[last_data + 1] !== K285_RD_NEG ||
        symbols[last_data + 2] !== K285_RD_POS) begin
      $fatal(1, "FAIL: link did not return to K28.5 idle after frame");
    end

    // 九、全部位边界、数据符号及帧间空闲码检查通过后正常结束仿真。
    $display("PASS: LinkTx + Serializer20 sent %0d 8b/10b frame symbols MSB-first with K28.5 idle",
             FRAME_BYTES);
    $finish;
  end
endmodule
