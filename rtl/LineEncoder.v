// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : LineEncoder

`timescale 1ns/1ps 
module LineEncoder (
  input  wire          bytes_valid,
  output wire          bytes_ready,
  input  wire [7:0]    bytes_payload_data,
  input  wire          bytes_payload_isK,
  output wire          symbols_valid,
  input  wire          symbols_ready,
  output wire [9:0]    symbols_payload
);


  assign symbols_valid = bytes_valid;
  assign bytes_ready = symbols_ready;
  assign symbols_payload = {2'b00,bytes_payload_data};

endmodule
