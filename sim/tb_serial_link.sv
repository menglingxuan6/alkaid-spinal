`timescale 1ns/1ps

module tb_serial_link;
  localparam int FRAME_BYTES = 246;
  localparam logic [9:0] K285_RD_NEG = 10'b0011111010;
  localparam logic [9:0] K285_RD_POS = 10'b1100000101;
  localparam logic [9:0] D0_0       = 10'b1001110100;

  logic       clk = 0;
  logic       txClk = 0;
  logic       reset = 1;
  logic       txReset = 1;
  logic       bytes_valid;
  wire        bytes_ready;
  logic [7:0] bytes_payload_data;
  logic       bytes_payload_last;
  wire        words_valid;
  wire        words_ready;
  wire [19:0] words_payload;
  wire        serialValid;
  wire        serialBit;
  wire        endOfWord;

  always #5   clk   = ~clk;
  always #3.5 txClk = ~txClk;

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

  logic [9:0] symbols [0:4095];
  integer     symbol_count = 0;
  integer     bit_in_word = 0;
  logic [9:0] symbol_shift = 10'h000;
  integer     bit_in_symbol = 0;

  always @(posedge txClk) begin
    #1;
    if (txReset) begin
      bit_in_word   = 0;
      bit_in_symbol = 0;
    end else if (serialValid) begin
      if (endOfWord !== (bit_in_word == 19)) begin
        $fatal(1, "FAIL: endOfWord misaligned at bit %0d", bit_in_word);
      end

      symbol_shift = {symbol_shift[8:0], serialBit};
      bit_in_word = (bit_in_word == 19) ? 0 : bit_in_word + 1;
      bit_in_symbol = bit_in_symbol + 1;
      if (bit_in_symbol == 10) begin
        symbols[symbol_count] = symbol_shift;
        symbol_count = symbol_count + 1;
        bit_in_symbol = 0;
      end
    end else if (bit_in_word != 0 || bit_in_symbol != 0) begin
      $fatal(1, "FAIL: serialValid dropped in the middle of a 20-bit word");
    end
  end

  initial begin
    integer i;
    integer first_data;
    integer last_data;

    bytes_valid        = 1'b0;
    bytes_payload_data = 8'h00;
    bytes_payload_last = 1'b0;

    repeat (6) @(posedge clk);
    @(negedge clk);
    reset = 1'b0;
    @(negedge txClk);
    txReset = 1'b0;

    // 送入一整帧 246 个全 0 数据字节；D0.0 在任意 RD 下都是中性码，便于逐符号检查。
    for (i = 0; i < FRAME_BYTES; i = i + 1) begin
      @(negedge clk);
      bytes_valid        = 1'b1;
      bytes_payload_data = 8'h00;
      bytes_payload_last = (i == FRAME_BYTES - 1);
      do @(posedge clk); while (!bytes_ready);
    end
    @(negedge clk);
    bytes_valid        = 1'b0;
    bytes_payload_last = 1'b0;

    // 等待帧数据以及帧后的第一对 K28.5 空闲码被串行发出。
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

    // 定位首个数据符号并验证它之前的空闲码总是 RD- / RD+ 交替的 K28.5 对。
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

    // LinkTx 不区分帧内容；这里送入的 246 个 0x00 应连续对应 246 个 D0.0 符号。
    last_data = first_data + FRAME_BYTES - 1;
    for (i = first_data; i <= last_data; i = i + 1) begin
      if (symbols[i] !== D0_0) begin
        $fatal(1, "FAIL: frame symbol %0d expected D0.0 %010b got %010b",
               i - first_data, D0_0, symbols[i]);
      end
    end
    if (symbols[last_data + 1] !== K285_RD_NEG ||
        symbols[last_data + 2] !== K285_RD_POS) begin
      $fatal(1, "FAIL: link did not return to K28.5 idle after frame");
    end

    $display("PASS: LinkTx + Serializer20 sent %0d 8b/10b frame symbols MSB-first with K28.5 idle",
             FRAME_BYTES);
    $finish;
  end
endmodule
