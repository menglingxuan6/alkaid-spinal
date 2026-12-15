// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : Serializer20
// Git hash  : b0a618e1bfd1e51b168f34b120bf234907710783

`timescale 1ns/1ps 
module Serializer20 (
  input  wire          words_valid,
  output wire          words_ready,
  input  wire [19:0]   words_payload,
  output wire          serialValid,
  output wire          serialBit,
  output wire          endOfWord,
  input  wire          txClk,
  input  wire          txReset
);

  reg        [19:0]   shift;
  reg        [4:0]    remaining;
  wire                active;
  wire                last;
  wire                words_fire;

  assign active = (remaining != 5'h0);
  assign last = (remaining == 5'h01);
  assign words_ready = ((! active) || last);
  assign serialValid = active;
  assign serialBit = shift[19];
  assign endOfWord = last;
  assign words_fire = (words_valid && words_ready);
  always @(posedge txClk) begin
    if(txReset) begin
      shift <= 20'h0;
      remaining <= 5'h0;
    end else begin
      if(words_fire) begin
        shift <= words_payload;
        remaining <= 5'h14;
      end else begin
        if(active) begin
          shift <= {shift[18 : 0],1'b0};
          remaining <= (remaining - 5'h01);
        end
      end
    end
  end


endmodule
