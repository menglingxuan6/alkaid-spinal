// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : LineEncoder
// Git hash  : b0a618e1bfd1e51b168f34b120bf234907710783

`timescale 1ns/1ps 
module LineEncoder (
  input  wire          bytes_valid,
  output wire          bytes_ready,
  input  wire [7:0]    bytes_payload_data,
  input  wire          bytes_payload_isK,
  output wire          symbols_valid,
  input  wire          symbols_ready,
  output wire [9:0]    symbols_payload,
  input  wire          txClk,
  input  wire          txReset
);

  wire       [2:0]    _zz__zz_out4_8;
  reg        [2:0]    _zz__zz_out4_8_1;
  wire       [2:0]    _zz__zz_out4_8_2;
  reg        [2:0]    _zz__zz_out4_8_3;
  wire       [2:0]    _zz__zz_out4_8_4;
  wire       [2:0]    _zz_rdAfter6_14;
  reg        [2:0]    _zz_rdAfter6_15;
  wire       [2:0]    _zz_rdAfter6_16;
  reg        [2:0]    _zz_rdAfter6_17;
  wire       [2:0]    _zz_rdAfter6_18;
  wire       [2:0]    _zz_rdAfter4_8;
  reg        [2:0]    _zz_rdAfter4_9;
  wire       [2:0]    _zz_rdAfter4_10;
  reg        [2:0]    _zz_rdAfter4_11;
  wire       [2:0]    _zz_rdAfter4_12;
  wire       [0:0]    _zz_rdAfter4_13;
  reg                 rd;
  wire       [4:0]    raw5;
  wire       [2:0]    raw3;
  reg        [5:0]    out6;
  reg        [3:0]    out4;
  wire                _zz_rdAfter6;
  wire                _zz_rdAfter6_1;
  wire                _zz_rdAfter6_2;
  wire                _zz_rdAfter6_3;
  wire                _zz_rdAfter6_4;
  wire                _zz_rdAfter6_5;
  wire       [2:0]    _zz_out4;
  wire       [2:0]    _zz_out4_1;
  wire       [2:0]    _zz_out4_2;
  wire       [2:0]    _zz_out4_3;
  wire       [2:0]    _zz_out4_4;
  wire       [2:0]    _zz_out4_5;
  wire       [2:0]    _zz_out4_6;
  wire       [2:0]    _zz_out4_7;
  wire                _zz_out4_8;
  wire                when_LineEncoder_l82;
  wire       [2:0]    _zz_rdAfter6_6;
  wire       [2:0]    _zz_rdAfter6_7;
  wire       [2:0]    _zz_rdAfter6_8;
  wire       [2:0]    _zz_rdAfter6_9;
  wire       [2:0]    _zz_rdAfter6_10;
  wire       [2:0]    _zz_rdAfter6_11;
  wire       [2:0]    _zz_rdAfter6_12;
  wire       [2:0]    _zz_rdAfter6_13;
  wire                rdAfter6;
  wire       [2:0]    _zz_rdAfter4;
  wire       [2:0]    _zz_rdAfter4_1;
  wire       [2:0]    _zz_rdAfter4_2;
  wire       [2:0]    _zz_rdAfter4_3;
  wire       [2:0]    _zz_rdAfter4_4;
  wire       [2:0]    _zz_rdAfter4_5;
  wire       [2:0]    _zz_rdAfter4_6;
  wire       [2:0]    _zz_rdAfter4_7;
  wire                rdAfter4;
  wire                bytes_fire;

  assign _zz__zz_out4_8 = (_zz__zz_out4_8_1 + _zz__zz_out4_8_3);
  assign _zz_rdAfter6_14 = (_zz_rdAfter6_15 + _zz_rdAfter6_17);
  assign _zz_rdAfter4_8 = (_zz_rdAfter4_9 + _zz_rdAfter4_11);
  assign _zz_rdAfter4_13 = out4[3];
  assign _zz_rdAfter4_12 = {2'd0, _zz_rdAfter4_13};
  assign _zz__zz_out4_8_2 = {_zz_rdAfter6_2,{_zz_rdAfter6_1,_zz_rdAfter6}};
  assign _zz__zz_out4_8_4 = {_zz_rdAfter6_5,{_zz_rdAfter6_4,_zz_rdAfter6_3}};
  assign _zz_rdAfter6_16 = {_zz_rdAfter6_2,{_zz_rdAfter6_1,_zz_rdAfter6}};
  assign _zz_rdAfter6_18 = {_zz_rdAfter6_5,{_zz_rdAfter6_4,_zz_rdAfter6_3}};
  assign _zz_rdAfter4_10 = {out4[2],{out4[1],out4[0]}};
  always @(*) begin
    case(_zz__zz_out4_8_2)
      3'b000 : _zz__zz_out4_8_1 = _zz_out4;
      3'b001 : _zz__zz_out4_8_1 = _zz_out4_1;
      3'b010 : _zz__zz_out4_8_1 = _zz_out4_2;
      3'b011 : _zz__zz_out4_8_1 = _zz_out4_3;
      3'b100 : _zz__zz_out4_8_1 = _zz_out4_4;
      3'b101 : _zz__zz_out4_8_1 = _zz_out4_5;
      3'b110 : _zz__zz_out4_8_1 = _zz_out4_6;
      default : _zz__zz_out4_8_1 = _zz_out4_7;
    endcase
  end

  always @(*) begin
    case(_zz__zz_out4_8_4)
      3'b000 : _zz__zz_out4_8_3 = _zz_out4;
      3'b001 : _zz__zz_out4_8_3 = _zz_out4_1;
      3'b010 : _zz__zz_out4_8_3 = _zz_out4_2;
      3'b011 : _zz__zz_out4_8_3 = _zz_out4_3;
      3'b100 : _zz__zz_out4_8_3 = _zz_out4_4;
      3'b101 : _zz__zz_out4_8_3 = _zz_out4_5;
      3'b110 : _zz__zz_out4_8_3 = _zz_out4_6;
      default : _zz__zz_out4_8_3 = _zz_out4_7;
    endcase
  end

  always @(*) begin
    case(_zz_rdAfter6_16)
      3'b000 : _zz_rdAfter6_15 = _zz_rdAfter6_6;
      3'b001 : _zz_rdAfter6_15 = _zz_rdAfter6_7;
      3'b010 : _zz_rdAfter6_15 = _zz_rdAfter6_8;
      3'b011 : _zz_rdAfter6_15 = _zz_rdAfter6_9;
      3'b100 : _zz_rdAfter6_15 = _zz_rdAfter6_10;
      3'b101 : _zz_rdAfter6_15 = _zz_rdAfter6_11;
      3'b110 : _zz_rdAfter6_15 = _zz_rdAfter6_12;
      default : _zz_rdAfter6_15 = _zz_rdAfter6_13;
    endcase
  end

  always @(*) begin
    case(_zz_rdAfter6_18)
      3'b000 : _zz_rdAfter6_17 = _zz_rdAfter6_6;
      3'b001 : _zz_rdAfter6_17 = _zz_rdAfter6_7;
      3'b010 : _zz_rdAfter6_17 = _zz_rdAfter6_8;
      3'b011 : _zz_rdAfter6_17 = _zz_rdAfter6_9;
      3'b100 : _zz_rdAfter6_17 = _zz_rdAfter6_10;
      3'b101 : _zz_rdAfter6_17 = _zz_rdAfter6_11;
      3'b110 : _zz_rdAfter6_17 = _zz_rdAfter6_12;
      default : _zz_rdAfter6_17 = _zz_rdAfter6_13;
    endcase
  end

  always @(*) begin
    case(_zz_rdAfter4_10)
      3'b000 : _zz_rdAfter4_9 = _zz_rdAfter4;
      3'b001 : _zz_rdAfter4_9 = _zz_rdAfter4_1;
      3'b010 : _zz_rdAfter4_9 = _zz_rdAfter4_2;
      3'b011 : _zz_rdAfter4_9 = _zz_rdAfter4_3;
      3'b100 : _zz_rdAfter4_9 = _zz_rdAfter4_4;
      3'b101 : _zz_rdAfter4_9 = _zz_rdAfter4_5;
      3'b110 : _zz_rdAfter4_9 = _zz_rdAfter4_6;
      default : _zz_rdAfter4_9 = _zz_rdAfter4_7;
    endcase
  end

  always @(*) begin
    case(_zz_rdAfter4_12)
      3'b000 : _zz_rdAfter4_11 = _zz_rdAfter4;
      3'b001 : _zz_rdAfter4_11 = _zz_rdAfter4_1;
      3'b010 : _zz_rdAfter4_11 = _zz_rdAfter4_2;
      3'b011 : _zz_rdAfter4_11 = _zz_rdAfter4_3;
      3'b100 : _zz_rdAfter4_11 = _zz_rdAfter4_4;
      3'b101 : _zz_rdAfter4_11 = _zz_rdAfter4_5;
      3'b110 : _zz_rdAfter4_11 = _zz_rdAfter4_6;
      default : _zz_rdAfter4_11 = _zz_rdAfter4_7;
    endcase
  end

  assign raw5 = bytes_payload_data[4 : 0];
  assign raw3 = bytes_payload_data[7 : 5];
  always @(*) begin
    out6 = 6'h0;
    if(bytes_payload_isK) begin
      out6 = (rd ? 6'h30 : 6'h0f);
    end else begin
      case(raw5)
        5'h0 : begin
          out6 = (rd ? 6'h18 : 6'h27);
        end
        5'h01 : begin
          out6 = (rd ? 6'h22 : 6'h1d);
        end
        5'h02 : begin
          out6 = (rd ? 6'h12 : 6'h2d);
        end
        5'h03 : begin
          out6 = 6'h31;
        end
        5'h04 : begin
          out6 = (rd ? 6'h0a : 6'h35);
        end
        5'h05 : begin
          out6 = 6'h29;
        end
        5'h06 : begin
          out6 = 6'h19;
        end
        5'h07 : begin
          out6 = (rd ? 6'h07 : 6'h38);
        end
        5'h08 : begin
          out6 = (rd ? 6'h06 : 6'h39);
        end
        5'h09 : begin
          out6 = 6'h25;
        end
        5'h0a : begin
          out6 = 6'h15;
        end
        5'h0b : begin
          out6 = 6'h34;
        end
        5'h0c : begin
          out6 = 6'h0d;
        end
        5'h0d : begin
          out6 = 6'h2c;
        end
        5'h0e : begin
          out6 = 6'h1c;
        end
        5'h0f : begin
          out6 = (rd ? 6'h28 : 6'h17);
        end
        5'h10 : begin
          out6 = (rd ? 6'h24 : 6'h1b);
        end
        5'h11 : begin
          out6 = 6'h23;
        end
        5'h12 : begin
          out6 = 6'h13;
        end
        5'h13 : begin
          out6 = 6'h32;
        end
        5'h14 : begin
          out6 = 6'h0b;
        end
        5'h15 : begin
          out6 = 6'h2a;
        end
        5'h16 : begin
          out6 = 6'h1a;
        end
        5'h17 : begin
          out6 = (rd ? 6'h05 : 6'h3a);
        end
        5'h18 : begin
          out6 = (rd ? 6'h0c : 6'h33);
        end
        5'h19 : begin
          out6 = 6'h26;
        end
        5'h1a : begin
          out6 = 6'h16;
        end
        5'h1b : begin
          out6 = (rd ? 6'h09 : 6'h36);
        end
        5'h1c : begin
          out6 = 6'h0e;
        end
        5'h1d : begin
          out6 = (rd ? 6'h11 : 6'h2e);
        end
        5'h1e : begin
          out6 = (rd ? 6'h21 : 6'h1e);
        end
        default : begin
          out6 = (rd ? 6'h14 : 6'h2b);
        end
      endcase
    end
  end

  always @(*) begin
    out4 = 4'b0000;
    if(bytes_payload_isK) begin
      out4 = (rd ? 4'b0101 : 4'b1010);
    end else begin
      case(raw3)
        3'b000 : begin
          out4 = (_zz_out4_8 ? 4'b0100 : 4'b1011);
        end
        3'b001 : begin
          out4 = 4'b1001;
        end
        3'b010 : begin
          out4 = 4'b0101;
        end
        3'b011 : begin
          out4 = (_zz_out4_8 ? 4'b0011 : 4'b1100);
        end
        3'b100 : begin
          out4 = (_zz_out4_8 ? 4'b0010 : 4'b1101);
        end
        3'b101 : begin
          out4 = 4'b1010;
        end
        3'b110 : begin
          out4 = 4'b0110;
        end
        default : begin
          if(when_LineEncoder_l82) begin
            out4 = (_zz_out4_8 ? 4'b0001 : 4'b0111);
          end else begin
            out4 = (_zz_out4_8 ? 4'b1000 : 4'b1110);
          end
        end
      endcase
    end
  end

  assign _zz_rdAfter6 = out6[0];
  assign _zz_rdAfter6_1 = out6[1];
  assign _zz_rdAfter6_2 = out6[2];
  assign _zz_rdAfter6_3 = out6[3];
  assign _zz_rdAfter6_4 = out6[4];
  assign _zz_rdAfter6_5 = out6[5];
  assign _zz_out4 = 3'b000;
  assign _zz_out4_1 = 3'b001;
  assign _zz_out4_2 = 3'b001;
  assign _zz_out4_3 = 3'b010;
  assign _zz_out4_4 = 3'b001;
  assign _zz_out4_5 = 3'b010;
  assign _zz_out4_6 = 3'b010;
  assign _zz_out4_7 = 3'b011;
  assign _zz_out4_8 = ((_zz__zz_out4_8 == 3'b011) ? rd : (! rd));
  assign when_LineEncoder_l82 = out6[0];
  assign _zz_rdAfter6_6 = 3'b000;
  assign _zz_rdAfter6_7 = 3'b001;
  assign _zz_rdAfter6_8 = 3'b001;
  assign _zz_rdAfter6_9 = 3'b010;
  assign _zz_rdAfter6_10 = 3'b001;
  assign _zz_rdAfter6_11 = 3'b010;
  assign _zz_rdAfter6_12 = 3'b010;
  assign _zz_rdAfter6_13 = 3'b011;
  assign rdAfter6 = ((_zz_rdAfter6_14 == 3'b011) ? rd : (! rd));
  assign _zz_rdAfter4 = 3'b000;
  assign _zz_rdAfter4_1 = 3'b001;
  assign _zz_rdAfter4_2 = 3'b001;
  assign _zz_rdAfter4_3 = 3'b010;
  assign _zz_rdAfter4_4 = 3'b001;
  assign _zz_rdAfter4_5 = 3'b010;
  assign _zz_rdAfter4_6 = 3'b010;
  assign _zz_rdAfter4_7 = 3'b011;
  assign rdAfter4 = ((_zz_rdAfter4_8 == 3'b010) ? rdAfter6 : (! rdAfter6));
  assign symbols_valid = bytes_valid;
  assign bytes_ready = symbols_ready;
  assign symbols_payload = {out6,out4};
  assign bytes_fire = (bytes_valid && bytes_ready);
  always @(posedge txClk) begin
    if(txReset) begin
      rd <= 1'b0;
    end else begin
      if(bytes_fire) begin
        rd <= rdAfter4;
      end
    end
  end


endmodule
