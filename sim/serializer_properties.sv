// 独立的按位索引参考模型。输入字、valid 和后续复位任意，首拍强制同步复位。
// 包括旧字最后一位与新字握手同拍的连续发送情形。
module serializer_properties(
  input wire clk, reset, valid,
  input wire [19:0] payload,
  output wire mismatch
);
  wire ready, serial_valid, serial_bit, last;
  Serializer20 dut(
    .txClk(clk), .txReset(reset), .words_valid(valid), .words_ready(ready),
    .words_payload(payload), .serialValid(serial_valid), .serialBit(serial_bit), .endOfWord(last)
  );
  reg [19:0] saved;
  reg [4:0] position;
  reg active;
  wire final_bit = active && position == 19;
  wire can_load = !active || final_bit;
  assign mismatch = (ready != can_load) || (serial_valid != active) ||
                    (last != final_bit) || (active && serial_bit != saved[19-position]);
  always @(posedge clk) begin
    if (reset) begin
      active <= 0;
      position <= 0;
    end else if (can_load) begin
      active <= valid;
      position <= 0;
      saved <= payload;
    end else begin
      position <= position + 1;
    end
  end
endmodule
