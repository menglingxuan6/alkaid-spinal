`timescale 1ns/1ps

module tb_line_encoder;
  logic       txClk = 0;
  logic       txReset = 1;
  logic       bytes_valid;
  wire        bytes_ready;
  logic [7:0] bytes_payload_data;
  logic       bytes_payload_isK;
  wire        symbols_valid;
  logic       symbols_ready;
  wire  [9:0] symbols_payload;

  always #5 txClk = ~txClk;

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

  task automatic expect_symbol(
    input logic [7:0] data,
    input logic       is_k,
    input logic [9:0] expected
  );
    @(negedge txClk);
    bytes_valid       = 1'b1;
    bytes_payload_data = data;
    bytes_payload_isK  = is_k;
    #1;
    if (symbols_valid !== 1'b1 || symbols_payload !== expected) begin
      $display("FAIL: data=%02h isK=%0d expected=%010b got=%010b valid=%0d",
               data, is_k, expected, symbols_payload, symbols_valid);
      $fatal(1);
    end
    @(posedge txClk);
    #1;
    bytes_valid = 1'b0;
  endtask

  initial begin
    bytes_valid        = 1'b0;
    bytes_payload_data = 8'h00;
    bytes_payload_isK  = 1'b0;
    symbols_ready      = 1'b1;

    repeat (4) @(posedge txClk);
    @(negedge txClk);
    txReset = 1'b0;

    // 连续符号覆盖 RD- / RD+、K28.5、D.x.0、D.x.7 和若干不平移数据码。
    expect_symbol(8'hBC, 1'b1, 10'b0011111010); // K28.5, RD-
    expect_symbol(8'hBC, 1'b1, 10'b1100000101); // K28.5, RD+
    expect_symbol(8'h00, 1'b0, 10'b1001110100); // D0.0
    expect_symbol(8'h00, 1'b0, 10'b1001110100);
    expect_symbol(8'hFF, 1'b0, 10'b1010110001); // D31.7
    expect_symbol(8'hFF, 1'b0, 10'b1010110001);
    expect_symbol(8'h55, 1'b0, 10'b1010100101);
    expect_symbol(8'hAA, 1'b0, 10'b0101011010);
    expect_symbol(8'h0F, 1'b0, 10'b0101110100);
    expect_symbol(8'hF0, 1'b0, 10'b0110110001);
    expect_symbol(8'h27, 1'b0, 10'b1110001001);
    expect_symbol(8'hD8, 1'b0, 10'b1100110110); // 输出后 RD 变为 +
    expect_symbol(8'h28, 1'b0, 10'b0001101001); // 在 RD+ 下编码
    expect_symbol(8'hD7, 1'b0, 10'b1110100110);
    expect_symbol(8'h1C, 1'b0, 10'b0011100100);
    expect_symbol(8'hE3, 1'b0, 10'b1100010111);
    expect_symbol(8'h07, 1'b0, 10'b0001110100);
    expect_symbol(8'hF8, 1'b0, 10'b1100110001);
    expect_symbol(8'hBC, 1'b0, 10'b0011101010); // 数据 D28.5，不是控制码
    expect_symbol(8'hBC, 1'b1, 10'b0011111010); // 回到 RD- 后再次 K28.5

    $display("PASS: LineEncoder 8b/10b vectors passed");
    $finish;
  end
endmodule
