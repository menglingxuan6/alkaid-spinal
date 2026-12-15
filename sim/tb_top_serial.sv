`timescale 1ns/1ps

module tb_top_serial;
  localparam int FRAME_BYTES = 246;
  localparam logic [9:0] K285_RD_NEG = 10'b0011111010; // 0x0FA
  localparam logic [9:0] K285_RD_POS = 10'b1100000101; // 0x305

  logic clk = 0;
  logic txClk = 0;
  logic reset = 1;
  logic txReset = 1;
  logic spiSclk = 0;
  logic spiMosi = 0;
  logic spiCsN = 1;
  wire  spiMiso;
  wire  spiMisoEnable;
  wire  externalTriggerReady;
  wire  flush;
  wire  busy;
  wire  biasEnable;
  wire [9:0] adcReady;
  logic [9:0] adcValid = 10'h000;
  logic [11:0] adcPayload [0:9];
  wire [3:0] scanChannel;
  wire  serialValid;
  wire  serialBit;
  wire  endOfWord;
  logic [9:0] expected [0:245];

  always #5   clk   = ~clk;
  always #3.5 txClk = ~txClk;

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
    .busy                  (busy),
    .biasEnable            (biasEnable),
    .flush                 (flush),
    .serialValid           (serialValid),
    .serialBit             (serialBit),
    .endOfWord             (endOfWord),
    .clk                   (clk),
    .reset                 (reset)
  );

  // 当十组 ADC 同时拉高 ready 时，在下一拍返回对应的 12 位转换结果。
  always @(negedge clk) begin
    if (reset) adcValid <= 10'h000;
    else if (&adcReady) adcValid <= 10'h3FF;
    else adcValid <= 10'h000;
  end

  // 每组、每通道返回不同的 12 位 ADC 码，用于验证数据打包与组间顺序。
  always @(*) begin
    integer g;
    integer code;
    for (g = 0; g < 10; g = g + 1) begin
      code = 512 + g * 12 + int'(scanChannel);
      adcPayload[g] = code[11:0];
    end
  end

  task automatic spi_transfer(input logic [31:0] host_word);
    integer bit_index;
    begin
      @(negedge clk);
      spiCsN  = 1'b0;
      spiSclk = 1'b0;
      spiMosi = 1'b0;
      repeat (12) @(posedge clk);
      for (bit_index = 31; bit_index >= 0; bit_index = bit_index - 1) begin
        @(negedge clk);
        spiMosi = host_word[bit_index];
        repeat (8) @(posedge clk);
        @(negedge clk);
        spiSclk = 1'b1;
        repeat (8) @(posedge clk);
        @(negedge clk);
        spiSclk = 1'b0;
        repeat (8) @(posedge clk);
      end
      @(negedge clk);
      spiCsN = 1'b1;
      spiMosi = 1'b0;
      repeat (16) @(posedge clk);
    end
  endtask

  logic [9:0] symbols [0:4095];
  integer symbol_count = 0;
  integer bit_in_word = 0;
  integer bit_in_symbol = 0;
  logic [9:0] symbol_shift = 10'h000;

  always @(posedge txClk) begin
    #1;
    if (txReset) begin
      bit_in_word   = 0;
      bit_in_symbol = 0;
    end else if (serialValid) begin
      if (endOfWord !== (bit_in_word == 19)) begin
        $fatal(1, "FAIL: top serial endOfWord misaligned");
      end
      symbol_shift = {symbol_shift[8:0], serialBit};
      bit_in_word = (bit_in_word == 19) ? 0 : bit_in_word + 1;
      bit_in_symbol = bit_in_symbol + 1;
      if (bit_in_symbol == 10) begin
        symbols[symbol_count] = symbol_shift;
        symbol_count = symbol_count + 1;
        bit_in_symbol = 0;
      end
    end
  end

  initial begin
    integer i;
    integer first_data;

    repeat (6) @(posedge clk);
    @(negedge clk);
    reset = 1'b0;
    repeat (8) @(posedge clk);

    $readmemh("sim/expected_frame_symbols.hex", expected);

    // 偶数组装入 0xAAA 增益掩码，奇数组装入 0x555，然后提交到活动配置。
    for (int g = 0; g < 10; g++) begin
      spi_transfer({8'h00, 8'h20 + g[7:0],
                    (g % 2 == 0) ? 16'h0AAA : 16'h0555});
    end
    spi_transfer({8'h00, 8'h02, 16'h0001});

    // 打开采集总使能，然后写入软件触发寄存器。
    spi_transfer({8'h00, 8'h00, 16'h0001});
    spi_transfer({8'h00, 8'h03, 16'h0001});

    // 等待 12 个通道采集完成并回到空闲。
    wait (busy === 1'b1);
    wait (busy === 1'b0);
    repeat (600) @(posedge clk);
    if (symbol_count != 0 || serialValid !== 1'b0) begin
      $fatal(1, "FAIL: tx side should still be held in reset");
    end

    // 释放发送域复位，开始输出 K28.5 空闲码和完整帧。
    @(negedge txClk);
    txReset = 1'b0;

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

    first_data = -1;
    for (i = 0; i < symbol_count; i = i + 1) begin
      if (symbols[i] != K285_RD_NEG && symbols[i] != K285_RD_POS) begin
        first_data = i;
        break;
      end
    end
    if (first_data < 2 || (first_data % 2) != 0) begin
      $fatal(1, "FAIL: unexpected idle prefix length %0d", first_data);
    end
    for (i = 0; i < first_data; i = i + 2) begin
      if (symbols[i] !== K285_RD_NEG || symbols[i+1] !== K285_RD_POS) begin
        $fatal(1, "FAIL: non-alternating idle K28.5 at symbol %0d", i);
      end
    end

    // 逐符号核对 120 个非零样本、增益位、帧头/帧尾及 CRC = 0x061E 的完整 8b/10b 码流。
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

    $display("PASS: top SPI trigger -> acquisition -> framer -> CRC -> 8b/10b -> serial stream verified");
    $finish;
  end
endmodule
