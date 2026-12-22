`timescale 1ns/1ps

// 遍历 256 个数据字节 × 两种初始 RD，在反压期间及握手后均检查码字。
module tb_encoder_sweep;
  logic clk = 0, reset = 1, is_k = 0, ready = 0;
  logic [7:0] data = 0;
  wire valid, accepted;
  wire [9:0] symbol;
  logic [10:0] reference [0:511];
  always #5 clk = ~clk;
  LineEncoder dut(
    .txClk(clk), .txReset(reset), .bytes_valid(1'b1), .bytes_ready(accepted),
    .bytes_payload_data(data), .bytes_payload_isK(is_k),
    .symbols_valid(valid), .symbols_ready(ready), .symbols_payload(symbol)
  );

  task automatic check_symbol(input logic [9:0] expected);
    #1;
    if (!valid || accepted !== ready || symbol !== expected)
      $fatal(1, "FAIL: data=%h isK=%b expected=%b actual=%b", data, is_k, expected, symbol);
  endtask

  initial begin
    logic [10:0] entry;
    $readmemh("build/codes.hex", reference);
    for (int i = 0; i < 512; i++) begin
      // 复位后为 RD-，先送一个 K28.5 可将状态推进到 RD+。
      @(negedge clk);
      reset = 1;
      @(negedge clk);
      reset = 0;
      ready = 1;
      if (i[8]) begin
        is_k = 1;
        data = 8'hBC;
        check_symbol(10'h0FA);
        @(negedge clk);
      end
      data = i[7:0];
      is_k = 0;
      entry = reference[i];
      ready = 0;
      repeat (2) begin
        check_symbol(entry[9:0]);
        @(negedge clk);
      end
      ready = 1;
      check_symbol(entry[9:0]);
      @(negedge clk);
      // 用后续 K 码的极性从模块端口观察 RD 更新。
      data = 8'hBC;
      is_k = 1;
      check_symbol(entry[10] ? 10'h305 : 10'h0FA);
    end
    $display("PASS: encoder 512/512, stalls=1024, post-data RD checks=512");
    $finish;
  end
endmodule
