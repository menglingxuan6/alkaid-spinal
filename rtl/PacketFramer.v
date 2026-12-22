// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : PacketFramer
// Git hash  : 0c2cd1765ec87bb542e7dc0a5e8ff514c3dceeb9

`timescale 1ns/1ps 
module PacketFramer (
  input  wire          sample_valid,
  output reg           sample_ready,
  input  wire [15:0]   sample_payload_data,
  input  wire          sample_payload_last,
  output reg           bytes_valid,
  input  wire          bytes_ready,
  output reg  [7:0]    bytes_payload_data,
  output wire          bytes_payload_last,
  input  wire          clk,
  input  wire          reset
);
  localparam Phase_1_HeaderFirst = 3'd0;
  localparam Phase_1_HeaderSecond = 3'd1;
  localparam Phase_1_SampleHigh = 3'd2;
  localparam Phase_1_SampleLow = 3'd3;
  localparam Phase_1_TailFirst = 3'd4;
  localparam Phase_1_TailSecond = 3'd5;
  localparam Phase_1_CrcHigh = 3'd6;
  localparam Phase_1_CrcLow = 3'd7;

  reg        [2:0]    phase_2;
  reg        [7:0]    lowByte;
  reg                 lastSample;
  reg        [15:0]   crc;
  wire                bytes_fire;
  wire                sample_fire;
  wire                when_PacketFramer_l112;
  wire       [15:0]   _zz_crc;
  wire       [15:0]   _zz_crc_1;
  wire       [15:0]   _zz_crc_2;
  wire       [15:0]   _zz_crc_3;
  wire       [15:0]   _zz_crc_4;
  wire       [15:0]   _zz_crc_5;
  wire       [15:0]   _zz_crc_6;
  wire                when_PacketFramer_l115;
  `ifndef SYNTHESIS
  reg [95:0] phase_2_string;
  `endif


  `ifndef SYNTHESIS
  always @(*) begin
    case(phase_2)
      Phase_1_HeaderFirst : phase_2_string = "HeaderFirst ";
      Phase_1_HeaderSecond : phase_2_string = "HeaderSecond";
      Phase_1_SampleHigh : phase_2_string = "SampleHigh  ";
      Phase_1_SampleLow : phase_2_string = "SampleLow   ";
      Phase_1_TailFirst : phase_2_string = "TailFirst   ";
      Phase_1_TailSecond : phase_2_string = "TailSecond  ";
      Phase_1_CrcHigh : phase_2_string = "CrcHigh     ";
      Phase_1_CrcLow : phase_2_string = "CrcLow      ";
      default : phase_2_string = "????????????";
    endcase
  end
  `endif

  always @(*) begin
    sample_ready = 1'b0;
    case(phase_2)
      Phase_1_HeaderFirst : begin
      end
      Phase_1_HeaderSecond : begin
      end
      Phase_1_SampleHigh : begin
        sample_ready = bytes_ready;
      end
      Phase_1_SampleLow : begin
      end
      Phase_1_TailFirst : begin
      end
      Phase_1_TailSecond : begin
      end
      Phase_1_CrcHigh : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    bytes_valid = 1'b1;
    case(phase_2)
      Phase_1_HeaderFirst : begin
        bytes_valid = sample_valid;
      end
      Phase_1_HeaderSecond : begin
      end
      Phase_1_SampleHigh : begin
        bytes_valid = sample_valid;
      end
      Phase_1_SampleLow : begin
      end
      Phase_1_TailFirst : begin
      end
      Phase_1_TailSecond : begin
      end
      Phase_1_CrcHigh : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    bytes_payload_data = 8'h0;
    case(phase_2)
      Phase_1_HeaderFirst : begin
        bytes_payload_data = 8'hbc;
      end
      Phase_1_HeaderSecond : begin
        bytes_payload_data = 8'hbc;
      end
      Phase_1_SampleHigh : begin
        bytes_payload_data = sample_payload_data[15 : 8];
      end
      Phase_1_SampleLow : begin
        bytes_payload_data = lowByte;
      end
      Phase_1_TailFirst : begin
        bytes_payload_data = 8'h3c;
      end
      Phase_1_TailSecond : begin
        bytes_payload_data = 8'h3c;
      end
      Phase_1_CrcHigh : begin
        bytes_payload_data = crc[15 : 8];
      end
      default : begin
        bytes_payload_data = crc[7 : 0];
      end
    endcase
  end

  assign bytes_payload_last = (phase_2 == Phase_1_CrcLow);
  assign bytes_fire = (bytes_valid && bytes_ready);
  assign sample_fire = (sample_valid && sample_ready);
  assign when_PacketFramer_l112 = (phase_2 == Phase_1_CrcLow);
  assign _zz_crc = ({crc[14 : 0],1'b0} ^ ((crc[15] ^ bytes_payload_data[7]) ? 16'h1021 : 16'h0));
  assign _zz_crc_1 = ({_zz_crc[14 : 0],1'b0} ^ ((_zz_crc[15] ^ bytes_payload_data[6]) ? 16'h1021 : 16'h0));
  assign _zz_crc_2 = ({_zz_crc_1[14 : 0],1'b0} ^ ((_zz_crc_1[15] ^ bytes_payload_data[5]) ? 16'h1021 : 16'h0));
  assign _zz_crc_3 = ({_zz_crc_2[14 : 0],1'b0} ^ ((_zz_crc_2[15] ^ bytes_payload_data[4]) ? 16'h1021 : 16'h0));
  assign _zz_crc_4 = ({_zz_crc_3[14 : 0],1'b0} ^ ((_zz_crc_3[15] ^ bytes_payload_data[3]) ? 16'h1021 : 16'h0));
  assign _zz_crc_5 = ({_zz_crc_4[14 : 0],1'b0} ^ ((_zz_crc_4[15] ^ bytes_payload_data[2]) ? 16'h1021 : 16'h0));
  assign _zz_crc_6 = ({_zz_crc_5[14 : 0],1'b0} ^ ((_zz_crc_5[15] ^ bytes_payload_data[1]) ? 16'h1021 : 16'h0));
  assign when_PacketFramer_l115 = (phase_2 != Phase_1_CrcHigh);
  always @(posedge clk) begin
    if(reset) begin
      phase_2 <= Phase_1_HeaderFirst;
      lowByte <= 8'h0;
      lastSample <= 1'b0;
      crc <= 16'hffff;
    end else begin
      case(phase_2)
        Phase_1_HeaderFirst : begin
          if(bytes_fire) begin
            phase_2 <= Phase_1_HeaderSecond;
          end
        end
        Phase_1_HeaderSecond : begin
          if(bytes_fire) begin
            phase_2 <= Phase_1_SampleHigh;
          end
        end
        Phase_1_SampleHigh : begin
          if(sample_fire) begin
            lowByte <= sample_payload_data[7 : 0];
            lastSample <= sample_payload_last;
            phase_2 <= Phase_1_SampleLow;
          end
        end
        Phase_1_SampleLow : begin
          if(bytes_fire) begin
            phase_2 <= Phase_1_SampleHigh;
            if(lastSample) begin
              phase_2 <= Phase_1_TailFirst;
            end
          end
        end
        Phase_1_TailFirst : begin
          if(bytes_fire) begin
            phase_2 <= Phase_1_TailSecond;
          end
        end
        Phase_1_TailSecond : begin
          if(bytes_fire) begin
            phase_2 <= Phase_1_CrcHigh;
          end
        end
        Phase_1_CrcHigh : begin
          if(bytes_fire) begin
            phase_2 <= Phase_1_CrcLow;
          end
        end
        default : begin
          if(bytes_fire) begin
            phase_2 <= Phase_1_HeaderFirst;
          end
        end
      endcase
      if(bytes_fire) begin
        if(when_PacketFramer_l112) begin
          crc <= 16'hffff;
        end else begin
          if(when_PacketFramer_l115) begin
            crc <= ({_zz_crc_6[14 : 0],1'b0} ^ ((_zz_crc_6[15] ^ bytes_payload_data[0]) ? 16'h1021 : 16'h0));
          end
        end
      end
    end
  end


endmodule
