// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : FrameStore
// Git hash  : 0c2cd1765ec87bb542e7dc0a5e8ff514c3dceeb9

`timescale 1ns/1ps 
module FrameStore (
  input  wire          start_valid,
  output wire          start_ready,
  input  wire          abort,
  output wire          captureActive,
  output wire          captureError,
  output wire          bothFull,
  input  wire          groups_0_valid,
  output wire          groups_0_ready,
  input  wire [3:0]    groups_0_payload_channel,
  input  wire [11:0]   groups_0_payload_adc,
  input  wire          groups_0_payload_gain,
  input  wire          groups_1_valid,
  output wire          groups_1_ready,
  input  wire [3:0]    groups_1_payload_channel,
  input  wire [11:0]   groups_1_payload_adc,
  input  wire          groups_1_payload_gain,
  input  wire          groups_2_valid,
  output wire          groups_2_ready,
  input  wire [3:0]    groups_2_payload_channel,
  input  wire [11:0]   groups_2_payload_adc,
  input  wire          groups_2_payload_gain,
  input  wire          groups_3_valid,
  output wire          groups_3_ready,
  input  wire [3:0]    groups_3_payload_channel,
  input  wire [11:0]   groups_3_payload_adc,
  input  wire          groups_3_payload_gain,
  input  wire          groups_4_valid,
  output wire          groups_4_ready,
  input  wire [3:0]    groups_4_payload_channel,
  input  wire [11:0]   groups_4_payload_adc,
  input  wire          groups_4_payload_gain,
  input  wire          groups_5_valid,
  output wire          groups_5_ready,
  input  wire [3:0]    groups_5_payload_channel,
  input  wire [11:0]   groups_5_payload_adc,
  input  wire          groups_5_payload_gain,
  input  wire          groups_6_valid,
  output wire          groups_6_ready,
  input  wire [3:0]    groups_6_payload_channel,
  input  wire [11:0]   groups_6_payload_adc,
  input  wire          groups_6_payload_gain,
  input  wire          groups_7_valid,
  output wire          groups_7_ready,
  input  wire [3:0]    groups_7_payload_channel,
  input  wire [11:0]   groups_7_payload_adc,
  input  wire          groups_7_payload_gain,
  input  wire          groups_8_valid,
  output wire          groups_8_ready,
  input  wire [3:0]    groups_8_payload_channel,
  input  wire [11:0]   groups_8_payload_adc,
  input  wire          groups_8_payload_gain,
  input  wire          groups_9_valid,
  output wire          groups_9_ready,
  input  wire [3:0]    groups_9_payload_channel,
  input  wire [11:0]   groups_9_payload_adc,
  input  wire          groups_9_payload_gain,
  output wire          sample_valid,
  input  wire          sample_ready,
  output wire [15:0]   sample_payload_data,
  output wire          sample_payload_last,
  input  wire          clk,
  input  wire          reset
);

  reg        [15:0]   _zz_1_spinal_port1;
  reg        [15:0]   _zz_4_spinal_port1;
  reg        [15:0]   _zz_7_spinal_port1;
  reg        [15:0]   _zz_10_spinal_port1;
  reg        [15:0]   _zz_13_spinal_port1;
  reg        [15:0]   _zz_16_spinal_port1;
  reg        [15:0]   _zz_19_spinal_port1;
  reg        [15:0]   _zz_22_spinal_port1;
  reg        [15:0]   _zz_25_spinal_port1;
  reg        [15:0]   _zz_28_spinal_port1;
  reg                 _zz_start_ready;
  wire       [0:0]    _zz_start_ready_1;
  reg                 _zz_issueRead;
  wire       [0:0]    _zz_issueRead_1;
  wire       [4:0]    _zz_readAddress;
  wire       [4:0]    _zz__zz_1_port;
  wire       [4:0]    _zz__zz_1_port_1;
  wire       [15:0]   _zz__zz_1_port_2;
  wire                _zz__zz_1_port_3;
  wire       [4:0]    _zz__zz_4_port;
  wire       [4:0]    _zz__zz_4_port_1;
  wire       [15:0]   _zz__zz_4_port_2;
  wire                _zz__zz_4_port_3;
  wire       [4:0]    _zz__zz_7_port;
  wire       [4:0]    _zz__zz_7_port_1;
  wire       [15:0]   _zz__zz_7_port_2;
  wire                _zz__zz_7_port_3;
  wire       [4:0]    _zz__zz_10_port;
  wire       [4:0]    _zz__zz_10_port_1;
  wire       [15:0]   _zz__zz_10_port_2;
  wire                _zz__zz_10_port_3;
  wire       [4:0]    _zz__zz_13_port;
  wire       [4:0]    _zz__zz_13_port_1;
  wire       [15:0]   _zz__zz_13_port_2;
  wire                _zz__zz_13_port_3;
  wire       [4:0]    _zz__zz_16_port;
  wire       [4:0]    _zz__zz_16_port_1;
  wire       [15:0]   _zz__zz_16_port_2;
  wire                _zz__zz_16_port_3;
  wire       [4:0]    _zz__zz_19_port;
  wire       [4:0]    _zz__zz_19_port_1;
  wire       [15:0]   _zz__zz_19_port_2;
  wire                _zz__zz_19_port_3;
  wire       [4:0]    _zz__zz_22_port;
  wire       [4:0]    _zz__zz_22_port_1;
  wire       [15:0]   _zz__zz_22_port_2;
  wire                _zz__zz_22_port_3;
  wire       [4:0]    _zz__zz_25_port;
  wire       [4:0]    _zz__zz_25_port_1;
  wire       [15:0]   _zz__zz_25_port_2;
  wire                _zz__zz_25_port_3;
  wire       [4:0]    _zz__zz_28_port;
  wire       [4:0]    _zz__zz_28_port_1;
  wire       [15:0]   _zz__zz_28_port_2;
  wire                _zz__zz_28_port_3;
  reg        [15:0]   _zz_sample_payload_data;
  reg                 full_0;
  reg                 full_1;
  reg                 writeBank;
  reg                 readBank;
  reg                 capturing;
  reg        [3:0]    expectedChannels_0;
  reg        [3:0]    expectedChannels_1;
  reg        [3:0]    expectedChannels_2;
  reg        [3:0]    expectedChannels_3;
  reg        [3:0]    expectedChannels_4;
  reg        [3:0]    expectedChannels_5;
  reg        [3:0]    expectedChannels_6;
  reg        [3:0]    expectedChannels_7;
  reg        [3:0]    expectedChannels_8;
  reg        [3:0]    expectedChannels_9;
  reg        [9:0]    accepted;
  reg        [9:0]    invalid;
  reg        [9:0]    done;
  wire                groups_0_fire;
  wire                start_fire;
  wire                when_FrameStore_l66;
  wire                groups_1_fire;
  wire                when_FrameStore_l66_1;
  wire                groups_2_fire;
  wire                when_FrameStore_l66_2;
  wire                groups_3_fire;
  wire                when_FrameStore_l66_3;
  wire                groups_4_fire;
  wire                when_FrameStore_l66_4;
  wire                groups_5_fire;
  wire                when_FrameStore_l66_5;
  wire                groups_6_fire;
  wire                when_FrameStore_l66_6;
  wire                groups_7_fire;
  wire                when_FrameStore_l66_7;
  wire                groups_8_fire;
  wire                when_FrameStore_l66_8;
  wire                groups_9_fire;
  wire                when_FrameStore_l66_9;
  wire                captureComplete;
  reg                 _zz_captureError;
  wire                when_FrameStore_l80;
  reg        [3:0]    readGroup;
  reg        [3:0]    readChannel;
  reg                 sampleValid;
  reg                 sampleLast;
  reg        [3:0]    sampleGroup;
  wire                canRead;
  wire                issueRead;
  wire                endOfRow;
  wire                endOfFrame;
  wire                sample_fire;
  wire                releaseBank;
  wire                when_FrameStore_l132;
  wire                when_FrameStore_l134;
  wire                when_FrameStore_l132_1;
  wire                when_FrameStore_l134_1;
  wire       [4:0]    readAddress;
  wire       [15:0]   outputs_0;
  wire       [15:0]   outputs_1;
  wire       [15:0]   outputs_2;
  wire       [15:0]   outputs_3;
  wire       [15:0]   outputs_4;
  wire       [15:0]   outputs_5;
  wire       [15:0]   outputs_6;
  wire       [15:0]   outputs_7;
  wire       [15:0]   outputs_8;
  wire       [15:0]   outputs_9;
  wire                _zz_outputs_0;
  wire                _zz_outputs_1;
  wire                _zz_outputs_2;
  wire                _zz_outputs_3;
  wire                _zz_outputs_4;
  wire                _zz_outputs_5;
  wire                _zz_outputs_6;
  wire                _zz_outputs_7;
  wire                _zz_outputs_8;
  wire                _zz_outputs_9;
  reg [15:0] _zz_1 [0:23];
  reg [15:0] _zz_4 [0:23];
  reg [15:0] _zz_7 [0:23];
  reg [15:0] _zz_10 [0:23];
  reg [15:0] _zz_13 [0:23];
  reg [15:0] _zz_16 [0:23];
  reg [15:0] _zz_19 [0:23];
  reg [15:0] _zz_22 [0:23];
  reg [15:0] _zz_25 [0:23];
  reg [15:0] _zz_28 [0:23];

  assign _zz_readAddress = {1'd0, readChannel};
  assign _zz__zz_1_port = (_zz__zz_1_port_1 + (writeBank ? 5'h0c : 5'h0));
  assign _zz__zz_1_port_1 = {1'd0, expectedChannels_0};
  assign _zz__zz_4_port = (_zz__zz_4_port_1 + (writeBank ? 5'h0c : 5'h0));
  assign _zz__zz_4_port_1 = {1'd0, expectedChannels_1};
  assign _zz__zz_7_port = (_zz__zz_7_port_1 + (writeBank ? 5'h0c : 5'h0));
  assign _zz__zz_7_port_1 = {1'd0, expectedChannels_2};
  assign _zz__zz_10_port = (_zz__zz_10_port_1 + (writeBank ? 5'h0c : 5'h0));
  assign _zz__zz_10_port_1 = {1'd0, expectedChannels_3};
  assign _zz__zz_13_port = (_zz__zz_13_port_1 + (writeBank ? 5'h0c : 5'h0));
  assign _zz__zz_13_port_1 = {1'd0, expectedChannels_4};
  assign _zz__zz_16_port = (_zz__zz_16_port_1 + (writeBank ? 5'h0c : 5'h0));
  assign _zz__zz_16_port_1 = {1'd0, expectedChannels_5};
  assign _zz__zz_19_port = (_zz__zz_19_port_1 + (writeBank ? 5'h0c : 5'h0));
  assign _zz__zz_19_port_1 = {1'd0, expectedChannels_6};
  assign _zz__zz_22_port = (_zz__zz_22_port_1 + (writeBank ? 5'h0c : 5'h0));
  assign _zz__zz_22_port_1 = {1'd0, expectedChannels_7};
  assign _zz__zz_25_port = (_zz__zz_25_port_1 + (writeBank ? 5'h0c : 5'h0));
  assign _zz__zz_25_port_1 = {1'd0, expectedChannels_8};
  assign _zz__zz_28_port = (_zz__zz_28_port_1 + (writeBank ? 5'h0c : 5'h0));
  assign _zz__zz_28_port_1 = {1'd0, expectedChannels_9};
  assign _zz__zz_1_port_2 = {{groups_0_payload_adc,groups_0_payload_gain},3'b000};
  assign _zz__zz_1_port_3 = (accepted[0] && (! invalid[0]));
  assign _zz__zz_4_port_2 = {{groups_1_payload_adc,groups_1_payload_gain},3'b000};
  assign _zz__zz_4_port_3 = (accepted[1] && (! invalid[1]));
  assign _zz__zz_7_port_2 = {{groups_2_payload_adc,groups_2_payload_gain},3'b000};
  assign _zz__zz_7_port_3 = (accepted[2] && (! invalid[2]));
  assign _zz__zz_10_port_2 = {{groups_3_payload_adc,groups_3_payload_gain},3'b000};
  assign _zz__zz_10_port_3 = (accepted[3] && (! invalid[3]));
  assign _zz__zz_13_port_2 = {{groups_4_payload_adc,groups_4_payload_gain},3'b000};
  assign _zz__zz_13_port_3 = (accepted[4] && (! invalid[4]));
  assign _zz__zz_16_port_2 = {{groups_5_payload_adc,groups_5_payload_gain},3'b000};
  assign _zz__zz_16_port_3 = (accepted[5] && (! invalid[5]));
  assign _zz__zz_19_port_2 = {{groups_6_payload_adc,groups_6_payload_gain},3'b000};
  assign _zz__zz_19_port_3 = (accepted[6] && (! invalid[6]));
  assign _zz__zz_22_port_2 = {{groups_7_payload_adc,groups_7_payload_gain},3'b000};
  assign _zz__zz_22_port_3 = (accepted[7] && (! invalid[7]));
  assign _zz__zz_25_port_2 = {{groups_8_payload_adc,groups_8_payload_gain},3'b000};
  assign _zz__zz_25_port_3 = (accepted[8] && (! invalid[8]));
  assign _zz__zz_28_port_2 = {{groups_9_payload_adc,groups_9_payload_gain},3'b000};
  assign _zz__zz_28_port_3 = (accepted[9] && (! invalid[9]));
  assign _zz_start_ready_1 = writeBank;
  assign _zz_issueRead_1 = readBank;
  always @(posedge clk) begin
    if(_zz__zz_1_port_3) begin
      _zz_1[_zz__zz_1_port] <= _zz__zz_1_port_2;
    end
  end

  always @(posedge clk) begin
    if(_zz_outputs_0) begin
      _zz_1_spinal_port1 <= _zz_1[readAddress];
    end
  end

  always @(posedge clk) begin
    if(_zz__zz_4_port_3) begin
      _zz_4[_zz__zz_4_port] <= _zz__zz_4_port_2;
    end
  end

  always @(posedge clk) begin
    if(_zz_outputs_1) begin
      _zz_4_spinal_port1 <= _zz_4[readAddress];
    end
  end

  always @(posedge clk) begin
    if(_zz__zz_7_port_3) begin
      _zz_7[_zz__zz_7_port] <= _zz__zz_7_port_2;
    end
  end

  always @(posedge clk) begin
    if(_zz_outputs_2) begin
      _zz_7_spinal_port1 <= _zz_7[readAddress];
    end
  end

  always @(posedge clk) begin
    if(_zz__zz_10_port_3) begin
      _zz_10[_zz__zz_10_port] <= _zz__zz_10_port_2;
    end
  end

  always @(posedge clk) begin
    if(_zz_outputs_3) begin
      _zz_10_spinal_port1 <= _zz_10[readAddress];
    end
  end

  always @(posedge clk) begin
    if(_zz__zz_13_port_3) begin
      _zz_13[_zz__zz_13_port] <= _zz__zz_13_port_2;
    end
  end

  always @(posedge clk) begin
    if(_zz_outputs_4) begin
      _zz_13_spinal_port1 <= _zz_13[readAddress];
    end
  end

  always @(posedge clk) begin
    if(_zz__zz_16_port_3) begin
      _zz_16[_zz__zz_16_port] <= _zz__zz_16_port_2;
    end
  end

  always @(posedge clk) begin
    if(_zz_outputs_5) begin
      _zz_16_spinal_port1 <= _zz_16[readAddress];
    end
  end

  always @(posedge clk) begin
    if(_zz__zz_19_port_3) begin
      _zz_19[_zz__zz_19_port] <= _zz__zz_19_port_2;
    end
  end

  always @(posedge clk) begin
    if(_zz_outputs_6) begin
      _zz_19_spinal_port1 <= _zz_19[readAddress];
    end
  end

  always @(posedge clk) begin
    if(_zz__zz_22_port_3) begin
      _zz_22[_zz__zz_22_port] <= _zz__zz_22_port_2;
    end
  end

  always @(posedge clk) begin
    if(_zz_outputs_7) begin
      _zz_22_spinal_port1 <= _zz_22[readAddress];
    end
  end

  always @(posedge clk) begin
    if(_zz__zz_25_port_3) begin
      _zz_25[_zz__zz_25_port] <= _zz__zz_25_port_2;
    end
  end

  always @(posedge clk) begin
    if(_zz_outputs_8) begin
      _zz_25_spinal_port1 <= _zz_25[readAddress];
    end
  end

  always @(posedge clk) begin
    if(_zz__zz_28_port_3) begin
      _zz_28[_zz__zz_28_port] <= _zz__zz_28_port_2;
    end
  end

  always @(posedge clk) begin
    if(_zz_outputs_9) begin
      _zz_28_spinal_port1 <= _zz_28[readAddress];
    end
  end

  always @(*) begin
    case(_zz_start_ready_1)
      1'b0 : _zz_start_ready = full_0;
      default : _zz_start_ready = full_1;
    endcase
  end

  always @(*) begin
    case(_zz_issueRead_1)
      1'b0 : _zz_issueRead = full_0;
      default : _zz_issueRead = full_1;
    endcase
  end

  always @(*) begin
    case(sampleGroup)
      4'b0000 : _zz_sample_payload_data = outputs_0;
      4'b0001 : _zz_sample_payload_data = outputs_1;
      4'b0010 : _zz_sample_payload_data = outputs_2;
      4'b0011 : _zz_sample_payload_data = outputs_3;
      4'b0100 : _zz_sample_payload_data = outputs_4;
      4'b0101 : _zz_sample_payload_data = outputs_5;
      4'b0110 : _zz_sample_payload_data = outputs_6;
      4'b0111 : _zz_sample_payload_data = outputs_7;
      4'b1000 : _zz_sample_payload_data = outputs_8;
      default : _zz_sample_payload_data = outputs_9;
    endcase
  end

  assign start_ready = (((! capturing) && (! _zz_start_ready)) && (! abort));
  assign captureActive = capturing;
  assign bothFull = (full_0 && full_1);
  assign groups_0_ready = ((capturing && (! abort)) && (expectedChannels_0 != 4'b1100));
  assign groups_0_fire = (groups_0_valid && groups_0_ready);
  always @(*) begin
    accepted[0] = groups_0_fire;
    accepted[1] = groups_1_fire;
    accepted[2] = groups_2_fire;
    accepted[3] = groups_3_fire;
    accepted[4] = groups_4_fire;
    accepted[5] = groups_5_fire;
    accepted[6] = groups_6_fire;
    accepted[7] = groups_7_fire;
    accepted[8] = groups_8_fire;
    accepted[9] = groups_9_fire;
  end

  always @(*) begin
    invalid[0] = (groups_0_fire && (groups_0_payload_channel != expectedChannels_0));
    invalid[1] = (groups_1_fire && (groups_1_payload_channel != expectedChannels_1));
    invalid[2] = (groups_2_fire && (groups_2_payload_channel != expectedChannels_2));
    invalid[3] = (groups_3_fire && (groups_3_payload_channel != expectedChannels_3));
    invalid[4] = (groups_4_fire && (groups_4_payload_channel != expectedChannels_4));
    invalid[5] = (groups_5_fire && (groups_5_payload_channel != expectedChannels_5));
    invalid[6] = (groups_6_fire && (groups_6_payload_channel != expectedChannels_6));
    invalid[7] = (groups_7_fire && (groups_7_payload_channel != expectedChannels_7));
    invalid[8] = (groups_8_fire && (groups_8_payload_channel != expectedChannels_8));
    invalid[9] = (groups_9_fire && (groups_9_payload_channel != expectedChannels_9));
  end

  always @(*) begin
    done[0] = ((expectedChannels_0 == 4'b1100) || (accepted[0] && (expectedChannels_0 == 4'b1011)));
    done[1] = ((expectedChannels_1 == 4'b1100) || (accepted[1] && (expectedChannels_1 == 4'b1011)));
    done[2] = ((expectedChannels_2 == 4'b1100) || (accepted[2] && (expectedChannels_2 == 4'b1011)));
    done[3] = ((expectedChannels_3 == 4'b1100) || (accepted[3] && (expectedChannels_3 == 4'b1011)));
    done[4] = ((expectedChannels_4 == 4'b1100) || (accepted[4] && (expectedChannels_4 == 4'b1011)));
    done[5] = ((expectedChannels_5 == 4'b1100) || (accepted[5] && (expectedChannels_5 == 4'b1011)));
    done[6] = ((expectedChannels_6 == 4'b1100) || (accepted[6] && (expectedChannels_6 == 4'b1011)));
    done[7] = ((expectedChannels_7 == 4'b1100) || (accepted[7] && (expectedChannels_7 == 4'b1011)));
    done[8] = ((expectedChannels_8 == 4'b1100) || (accepted[8] && (expectedChannels_8 == 4'b1011)));
    done[9] = ((expectedChannels_9 == 4'b1100) || (accepted[9] && (expectedChannels_9 == 4'b1011)));
  end

  assign start_fire = (start_valid && start_ready);
  assign when_FrameStore_l66 = (accepted[0] && (! invalid[0]));
  assign groups_1_ready = ((capturing && (! abort)) && (expectedChannels_1 != 4'b1100));
  assign groups_1_fire = (groups_1_valid && groups_1_ready);
  assign when_FrameStore_l66_1 = (accepted[1] && (! invalid[1]));
  assign groups_2_ready = ((capturing && (! abort)) && (expectedChannels_2 != 4'b1100));
  assign groups_2_fire = (groups_2_valid && groups_2_ready);
  assign when_FrameStore_l66_2 = (accepted[2] && (! invalid[2]));
  assign groups_3_ready = ((capturing && (! abort)) && (expectedChannels_3 != 4'b1100));
  assign groups_3_fire = (groups_3_valid && groups_3_ready);
  assign when_FrameStore_l66_3 = (accepted[3] && (! invalid[3]));
  assign groups_4_ready = ((capturing && (! abort)) && (expectedChannels_4 != 4'b1100));
  assign groups_4_fire = (groups_4_valid && groups_4_ready);
  assign when_FrameStore_l66_4 = (accepted[4] && (! invalid[4]));
  assign groups_5_ready = ((capturing && (! abort)) && (expectedChannels_5 != 4'b1100));
  assign groups_5_fire = (groups_5_valid && groups_5_ready);
  assign when_FrameStore_l66_5 = (accepted[5] && (! invalid[5]));
  assign groups_6_ready = ((capturing && (! abort)) && (expectedChannels_6 != 4'b1100));
  assign groups_6_fire = (groups_6_valid && groups_6_ready);
  assign when_FrameStore_l66_6 = (accepted[6] && (! invalid[6]));
  assign groups_7_ready = ((capturing && (! abort)) && (expectedChannels_7 != 4'b1100));
  assign groups_7_fire = (groups_7_valid && groups_7_ready);
  assign when_FrameStore_l66_7 = (accepted[7] && (! invalid[7]));
  assign groups_8_ready = ((capturing && (! abort)) && (expectedChannels_8 != 4'b1100));
  assign groups_8_fire = (groups_8_valid && groups_8_ready);
  assign when_FrameStore_l66_8 = (accepted[8] && (! invalid[8]));
  assign groups_9_ready = ((capturing && (! abort)) && (expectedChannels_9 != 4'b1100));
  assign groups_9_fire = (groups_9_valid && groups_9_ready);
  assign when_FrameStore_l66_9 = (accepted[9] && (! invalid[9]));
  assign captureComplete = (((capturing && (&done)) && (! (|invalid))) && (! abort));
  assign captureError = _zz_captureError;
  assign when_FrameStore_l80 = ((abort || (|invalid)) || captureComplete);
  assign canRead = ((! sampleValid) || sample_ready);
  assign issueRead = ((_zz_issueRead && canRead) && (! (sampleValid && sampleLast)));
  assign endOfRow = (readGroup == 4'b1001);
  assign endOfFrame = (endOfRow && (readChannel == 4'b1011));
  assign sample_fire = (sample_valid && sample_ready);
  assign releaseBank = (sample_fire && sampleLast);
  assign when_FrameStore_l132 = (captureComplete && (writeBank == 1'b0));
  assign when_FrameStore_l134 = (releaseBank && (readBank == 1'b0));
  assign when_FrameStore_l132_1 = (captureComplete && (writeBank == 1'b1));
  assign when_FrameStore_l134_1 = (releaseBank && (readBank == 1'b1));
  assign readAddress = (_zz_readAddress + (readBank ? 5'h0c : 5'h0));
  assign _zz_outputs_0 = (issueRead && (readGroup == 4'b0000));
  assign outputs_0 = _zz_1_spinal_port1;
  assign _zz_outputs_1 = (issueRead && (readGroup == 4'b0001));
  assign outputs_1 = _zz_4_spinal_port1;
  assign _zz_outputs_2 = (issueRead && (readGroup == 4'b0010));
  assign outputs_2 = _zz_7_spinal_port1;
  assign _zz_outputs_3 = (issueRead && (readGroup == 4'b0011));
  assign outputs_3 = _zz_10_spinal_port1;
  assign _zz_outputs_4 = (issueRead && (readGroup == 4'b0100));
  assign outputs_4 = _zz_13_spinal_port1;
  assign _zz_outputs_5 = (issueRead && (readGroup == 4'b0101));
  assign outputs_5 = _zz_16_spinal_port1;
  assign _zz_outputs_6 = (issueRead && (readGroup == 4'b0110));
  assign outputs_6 = _zz_19_spinal_port1;
  assign _zz_outputs_7 = (issueRead && (readGroup == 4'b0111));
  assign outputs_7 = _zz_22_spinal_port1;
  assign _zz_outputs_8 = (issueRead && (readGroup == 4'b1000));
  assign outputs_8 = _zz_25_spinal_port1;
  assign _zz_outputs_9 = (issueRead && (readGroup == 4'b1001));
  assign outputs_9 = _zz_28_spinal_port1;
  assign sample_valid = sampleValid;
  assign sample_payload_data = _zz_sample_payload_data;
  assign sample_payload_last = sampleLast;
  always @(posedge clk) begin
    if(reset) begin
      full_0 <= 1'b0;
      full_1 <= 1'b0;
      writeBank <= 1'b0;
      readBank <= 1'b0;
      capturing <= 1'b0;
      expectedChannels_0 <= 4'b0000;
      expectedChannels_1 <= 4'b0000;
      expectedChannels_2 <= 4'b0000;
      expectedChannels_3 <= 4'b0000;
      expectedChannels_4 <= 4'b0000;
      expectedChannels_5 <= 4'b0000;
      expectedChannels_6 <= 4'b0000;
      expectedChannels_7 <= 4'b0000;
      expectedChannels_8 <= 4'b0000;
      expectedChannels_9 <= 4'b0000;
      _zz_captureError <= 1'b0;
      readGroup <= 4'b0000;
      readChannel <= 4'b0000;
      sampleValid <= 1'b0;
      sampleLast <= 1'b0;
      sampleGroup <= 4'b0000;
    end else begin
      if(start_fire) begin
        expectedChannels_0 <= 4'b0000;
      end else begin
        if(when_FrameStore_l66) begin
          expectedChannels_0 <= (expectedChannels_0 + 4'b0001);
        end
      end
      if(start_fire) begin
        expectedChannels_1 <= 4'b0000;
      end else begin
        if(when_FrameStore_l66_1) begin
          expectedChannels_1 <= (expectedChannels_1 + 4'b0001);
        end
      end
      if(start_fire) begin
        expectedChannels_2 <= 4'b0000;
      end else begin
        if(when_FrameStore_l66_2) begin
          expectedChannels_2 <= (expectedChannels_2 + 4'b0001);
        end
      end
      if(start_fire) begin
        expectedChannels_3 <= 4'b0000;
      end else begin
        if(when_FrameStore_l66_3) begin
          expectedChannels_3 <= (expectedChannels_3 + 4'b0001);
        end
      end
      if(start_fire) begin
        expectedChannels_4 <= 4'b0000;
      end else begin
        if(when_FrameStore_l66_4) begin
          expectedChannels_4 <= (expectedChannels_4 + 4'b0001);
        end
      end
      if(start_fire) begin
        expectedChannels_5 <= 4'b0000;
      end else begin
        if(when_FrameStore_l66_5) begin
          expectedChannels_5 <= (expectedChannels_5 + 4'b0001);
        end
      end
      if(start_fire) begin
        expectedChannels_6 <= 4'b0000;
      end else begin
        if(when_FrameStore_l66_6) begin
          expectedChannels_6 <= (expectedChannels_6 + 4'b0001);
        end
      end
      if(start_fire) begin
        expectedChannels_7 <= 4'b0000;
      end else begin
        if(when_FrameStore_l66_7) begin
          expectedChannels_7 <= (expectedChannels_7 + 4'b0001);
        end
      end
      if(start_fire) begin
        expectedChannels_8 <= 4'b0000;
      end else begin
        if(when_FrameStore_l66_8) begin
          expectedChannels_8 <= (expectedChannels_8 + 4'b0001);
        end
      end
      if(start_fire) begin
        expectedChannels_9 <= 4'b0000;
      end else begin
        if(when_FrameStore_l66_9) begin
          expectedChannels_9 <= (expectedChannels_9 + 4'b0001);
        end
      end
      _zz_captureError <= (|invalid);
      if(start_fire) begin
        capturing <= 1'b1;
      end else begin
        if(when_FrameStore_l80) begin
          capturing <= 1'b0;
        end
      end
      if(captureComplete) begin
        writeBank <= (! writeBank);
      end
      if(canRead) begin
        sampleValid <= issueRead;
      end
      if(issueRead) begin
        sampleLast <= endOfFrame;
        sampleGroup <= readGroup;
        if(endOfRow) begin
          readGroup <= 4'b0000;
          if(endOfFrame) begin
            readChannel <= 4'b0000;
          end else begin
            readChannel <= (readChannel + 4'b0001);
          end
        end else begin
          readGroup <= (readGroup + 4'b0001);
        end
      end
      if(releaseBank) begin
        readBank <= (! readBank);
      end
      if(when_FrameStore_l132) begin
        full_0 <= 1'b1;
      end else begin
        if(when_FrameStore_l134) begin
          full_0 <= 1'b0;
        end
      end
      if(when_FrameStore_l132_1) begin
        full_1 <= 1'b1;
      end else begin
        if(when_FrameStore_l134_1) begin
          full_1 <= 1'b0;
        end
      end
    end
  end


endmodule
