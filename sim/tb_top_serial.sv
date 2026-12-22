`timescale 1ns/1ps

// ALKAID 数字顶层端到端自检查仿真。
// SPI 设置增益、提交配置并发出软触发 → 模拟十组 ADC 数据 → 采集和缓存 → 组帧/CRC → 8b/10b → 串行输出。
// 测试台按位接收串行数据，将实际 10 位符号与黄金参考文件逐一比较。
module tb_top_serial;
  initial #2000000 $fatal(1, "FAIL: top serial timeout");
  // 一、基本常量：一帧 246 个字节编码为 246 个 10 位符号，另有帧间 K28.5 空闲码。
  localparam int FRAME_BYTES = 246;
  localparam logic [9:0] K285_RD_NEG = 10'b0011111010; // 0x0FA
  localparam logic [9:0] K285_RD_POS = 10'b1100000101; // 0x305

  // 二、两个时钟域和数字顶层各接口的观测信号。
  logic clk = 0;
  logic txClk = 0;
  logic reset = 1;
  logic txReset = 1;
  // SPI 模式 0 引脚，SCLK 初值为 0，低有效片选初值为 1。
  logic spiSclk = 0;
  logic spiMosi = 0;
  logic spiCsN = 1;
  wire  spiMiso;
  wire  spiMisoEnable;
  wire  externalTriggerReady;
  wire  flush;
  wire  busy;
  wire  biasEnable;
  // 十组 ADC 接口：ADC 模型提供每组 12 位结果及 valid，采集模块输出各组 ready。
  wire [9:0] adcReady;
  logic [9:0] adcValid = 10'h000;
  logic [11:0] adcPayload [0:9];
  // scanChannel 表示当前十组正在共同扫描的通道号，范围为 0～11。
  wire [3:0] scanChannel;
  // 串行数据的有效标志、数据位和每个 20 位字的末位标志。
  wire  serialValid;
  wire  serialBit;
  wire  endOfWord;
  // 黄金参考数组：用于保存 expected_frame_symbols.hex 中的 246 个期望码字。
  logic [9:0] expected [0:245];

  // 系统时钟周期 10 ns，发送时钟周期 7 ns；用不同频率验证跨时钟数据传递。
  always #5   clk   = ~clk;
  always #3.5 txClk = ~txClk;

  // 三、例化整个数字顶层，连接 SPI、十组 ADC、状态和串行输出。
  // 外部触发和取消固定为 0；转换请求随时可以被接受，flushDone 始终表示清理完成。
  AlkaidChipTop dut (
    .spiSclk               (spiSclk),
    .spiMosi               (spiMosi),
    .spiCsN                (spiCsN),
    .spiMiso               (spiMiso),
    .spiMisoEnable         (spiMisoEnable),
    .txClk                 (txClk),
    .txReset               (txReset),
    .externalTrigger_valid (1'b0),
    .externalTrigger_ready (externalTriggerReady),
    .cancel                (1'b0),
    .scanChannel           (scanChannel),
    .convert_ready         (1'b1),
    .flushDone             (1'b1),
    // 以下十组接口分别对应该组 ADC 的 valid、ready 和 12 位 payload。
    .adcResults_0_valid    (adcValid[0]),
    .adcResults_0_ready    (adcReady[0]),
    .adcResults_0_payload  (adcPayload[0]),
    .adcResults_1_valid    (adcValid[1]),
    .adcResults_1_ready    (adcReady[1]),
    .adcResults_1_payload  (adcPayload[1]),
    .adcResults_2_valid    (adcValid[2]),
    .adcResults_2_ready    (adcReady[2]),
    .adcResults_2_payload  (adcPayload[2]),
    .adcResults_3_valid    (adcValid[3]),
    .adcResults_3_ready    (adcReady[3]),
    .adcResults_3_payload  (adcPayload[3]),
    .adcResults_4_valid    (adcValid[4]),
    .adcResults_4_ready    (adcReady[4]),
    .adcResults_4_payload  (adcPayload[4]),
    .adcResults_5_valid    (adcValid[5]),
    .adcResults_5_ready    (adcReady[5]),
    .adcResults_5_payload  (adcPayload[5]),
    .adcResults_6_valid    (adcValid[6]),
    .adcResults_6_ready    (adcReady[6]),
    .adcResults_6_payload  (adcPayload[6]),
    .adcResults_7_valid    (adcValid[7]),
    .adcResults_7_ready    (adcReady[7]),
    .adcResults_7_payload  (adcPayload[7]),
    .adcResults_8_valid    (adcValid[8]),
    .adcResults_8_ready    (adcReady[8]),
    .adcResults_8_payload  (adcPayload[8]),
    .adcResults_9_valid    (adcValid[9]),
    .adcResults_9_ready    (adcReady[9]),
    .adcResults_9_payload  (adcPayload[9]),
    // 采集状态与串行发送的芯片外部输出端口。
    .busy                  (busy),
    .biasEnable            (biasEnable),
    .flush                 (flush),
    .serialValid           (serialValid),
    .serialBit             (serialBit),
    .endOfWord             (endOfWord),
    .clk                   (clk),
    .reset                 (reset)
  );

  // 四、模拟 ADC 返回时序：在系统时钟下降沿查看十组 ready 是否全部为 1。
  // &adcReady 为与归约运算，十组均准备接收时将全部 valid 置 1，供下一上升沿接收结果。
  // 这是一个确定性的数字 ADC 行为模型，转换结果在十组之间同步返回。
  always @(negedge clk) begin
    if (reset) adcValid <= 10'h000;
    else if (&adcReady) adcValid <= 10'h3FF;
    else adcValid <= 10'h000;
  end

  // 五、模拟 ADC 转换数值：每组、每通道返回不同的 12 位测试数据。
  // 数值公式为 512 + 12×组号 + 通道号，能检查样本值及实际的读出顺序。
  always @(*) begin
    integer g;
    integer code;
    for (g = 0; g < 10; g = g + 1) begin
      // 将 scanChannel 转为整数参与计算，然后截取结果的低 12 位送入 ADC 接口。
      code = 512 + g * 12 + int'(scanChannel);
      adcPayload[g] = code[11:0];
    end
  end

  // 六、SPI 主机发送任务：host_word 包含 8 位命令、8 位地址及 16 位数据。
  // 此端到端测试通过写命令配置和触发数字顶层，SPI 读回检查已由 tb_spi_top 单独覆盖。
  task automatic spi_transfer(input logic [31:0] host_word);
    integer bit_index;
    begin
      @(negedge clk);
      // 拉低 CS，保持 SCLK 和 MOSI 初值，等待片选同步。
      spiCsN  = 1'b0;
      spiSclk = 1'b0;
      spiMosi = 1'b0;
      repeat (12) @(posedge clk);
      // 按 bit31→bit0 高位先发，下降沿准备 MOSI，上升沿让从机采样。
      for (bit_index = 31; bit_index >= 0; bit_index = bit_index - 1) begin
        @(negedge clk);
        spiMosi = host_word[bit_index];
        // 每个阶段等待 8 个系统时钟，使 SPI 输入同步逻辑有足够的处理时间。
        repeat (8) @(posedge clk);
        @(negedge clk);
        spiSclk = 1'b1;
        repeat (8) @(posedge clk);
        @(negedge clk);
        spiSclk = 1'b0;
        repeat (8) @(posedge clk);
      end
      @(negedge clk);
      // 一帧 32 位发送结束，拉高 CS 并等待 16 个系统时钟使寄存器写入生效。
      spiCsN = 1'b1;
      spiMosi = 1'b0;
      repeat (16) @(posedge clk);
    end
  endtask

  // 七、串行接收模型：将每 10 个有效的串行比特重组为一个 10 位符号并存入数组。
  logic [9:0] symbols [0:4095];
  integer symbol_count = 0;
  // 分别维护 20 位字边界、10 位编码符号边界，以及接收移位寄存器。
  integer bit_in_word = 0;
  integer bit_in_symbol = 0;
  logic [9:0] symbol_shift = 10'h000;

  // 发送时钟上升沿之后延迟 1 ns 采样稳定的 DUT 输出。
  always @(posedge txClk) begin
    #1;
    // 发送域复位时清空字内和符号内计数。
    if (txReset) begin
      bit_in_word   = 0;
      bit_in_symbol = 0;
    end else if (serialValid) begin
      // endOfWord 必须与每个 20 位发送字的最后一位对齐。
      if (endOfWord !== (bit_in_word == 19)) begin
        $fatal(1, "FAIL: top serial endOfWord misaligned");
      end
      // 将新比特移入最低位；接收满 10 位后按原来的 MSB first 顺序重组符号。
      symbol_shift = {symbol_shift[8:0], serialBit};
      bit_in_word = (bit_in_word == 19) ? 0 : bit_in_word + 1;
      bit_in_symbol = bit_in_symbol + 1;
      // 保存实际符号，并开始接收下一个 10 位码字。
      if (bit_in_symbol == 10) begin
        symbols[symbol_count] = symbol_shift;
        symbol_count = symbol_count + 1;
        bit_in_symbol = 0;
      end
    end
  end

  // 八、主测试流程：系统域先运行，发送域保持复位，直到一帧采集和缓存完成。
  initial begin
    integer i;
    integer first_data;

    repeat (6) @(posedge clk);
    @(negedge clk);
    reset = 1'b0;
    repeat (8) @(posedge clk);

    // 加载工程中的黄金参考文件，每项为一个预期的 10 位编码符号，以十六进制记录。
    $readmemh("sim/expected_frame_symbols.hex", expected);

    // 用 SPI 配置十组增益掩码：组寄存器地址为 0x20+组号。
    // 偶数组值 0xAAA（1010_1010_1010），奇数组值 0x555（0101_0101_0101），用于区分各组及通道的增益位。
    for (int g = 0; g < 10; g++) begin
      spi_transfer({8'h00, 8'h20 + g[7:0],
                    (g % 2 == 0) ? 16'h0AAA : 16'h0555});
    end
    // 向 0x02 写 0001，统一提交十组影子增益配置至活动寄存器。
    spi_transfer({8'h00, 8'h02, 16'h0001});

    // 向系统控制 0x00 写 0001 打开采集总使能，再向 0x03 写 0001 发出软件触发。
    spi_transfer({8'h00, 8'h00, 16'h0001});
    spi_transfer({8'h00, 8'h03, 16'h0001});

    // 等待 busy 先置 1 再回到 0，表示一帧 12 轮、每轮十组的采集结束。
    wait (busy === 1'b1);
    wait (busy === 1'b0);
    // 留出 600 个系统时钟供组帧和跨时钟 FIFO 写入；发送域仍保持复位。
    // 如果此时出现有效串行输出或已接收符号，说明发送复位行为错误。
    repeat (600) @(posedge clk);
    if (symbol_count != 0 || serialValid !== 1'b0) begin
      $fatal(1, "FAIL: tx side should still be held in reset");
    end

    // 九、释放发送域复位，开始输出 K28.5 空闲码和完整帧。
    @(negedge txClk);
    txReset = 1'b0;

    // 最多等待 200000 个发送时钟，找到第一个数据符号后，等到一帧及两个尾随空闲符号全部收到。
    for (i = 0; i < 200000; i = i + 1) begin
      @(posedge txClk);
      if (symbol_count > 0) begin
        for (int j = 0; j < symbol_count; j++) begin
          if (symbols[j] != K285_RD_NEG && symbols[j] != K285_RD_POS) begin
            if (symbol_count >= j + FRAME_BYTES + 2) i = 200000;
            break;
          end
        end
      end
    end

    // 十、确定数据帧起点并验证前缀空闲码：起点是第一个非 K28.5 符号。
    first_data = -1;
    for (i = 0; i < symbol_count; i = i + 1) begin
      if (symbols[i] != K285_RD_NEG && symbols[i] != K285_RD_POS) begin
        first_data = i;
        break;
      end
    end
    // 帧前至少出现一对 K28.5 空闲符号，且符号总数应为偶数以保证 20 位字对齐。
    if (first_data < 2 || (first_data % 2) != 0) begin
      $fatal(1, "FAIL: unexpected idle prefix length %0d", first_data);
    end
    // 每对空闲符号应依次为 RD-、RD+ 的 K28.5 码字。
    for (i = 0; i < first_data; i = i + 2) begin
      if (symbols[i] !== K285_RD_NEG || symbols[i+1] !== K285_RD_POS) begin
        $fatal(1, "FAIL: non-alternating idle K28.5 at symbol %0d", i);
      end
    end

    // 十一、逐符号比较一整帧黄金向量，覆盖 120 个非零样本、增益位、帧头/帧尾及 CRC=0x061E。
    // 实际符号从 first_data 开始，与参考数组 0～245 一一对应；任何一处不匹配都会终止仿真。
    for (i = 0; i < FRAME_BYTES; i = i + 1) begin
      if (symbols[first_data + i] !== expected[i]) begin
        $fatal(1, "FAIL: frame symbol %0d expected %03h got %03h",
               i, expected[i], symbols[first_data + i]);
      end
    end
    // 本帧最后一个 CRC 字节结束后 RD 为 +，因此回到空闲时先发 RD+ 的 K28.5。
    if (symbols[first_data + 246] !== K285_RD_POS ||
        symbols[first_data + 247] !== K285_RD_NEG) begin
      $fatal(1, "FAIL: did not return to K28.5 idle after frame");
    end

    // 十二、SPI 触发到串行位流的完整路径及帧间空闲码检查全部通过，结束仿真。
    $display("PASS: top SPI trigger -> acquisition -> framer -> CRC -> 8b/10b -> serial stream verified");
    $finish;
  end
endmodule
