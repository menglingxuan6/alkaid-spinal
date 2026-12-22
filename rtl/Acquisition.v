// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : Acquisition
// Git hash  : 0c2cd1765ec87bb542e7dc0a5e8ff514c3dceeb9

`timescale 1ns/1ps 
module Acquisition (
  input  wire          trigger_valid,
  output wire          trigger_ready,
  input  wire          cancel,
  input  wire          enable,
  input  wire [15:0]   integrationCycles,
  input  wire [15:0]   settleCycles,
  input  wire [15:0]   watchdogCycles,
  input  wire [15:0]   resetWidthCycles,
  input  wire [11:0]   gainMasks_0,
  input  wire [11:0]   gainMasks_1,
  input  wire [11:0]   gainMasks_2,
  input  wire [11:0]   gainMasks_3,
  input  wire [11:0]   gainMasks_4,
  input  wire [11:0]   gainMasks_5,
  input  wire [11:0]   gainMasks_6,
  input  wire [11:0]   gainMasks_7,
  input  wire [11:0]   gainMasks_8,
  input  wire [11:0]   gainMasks_9,
  output wire          captureStart_valid,
  input  wire          captureStart_ready,
  output wire          captureAbort,
  input  wire          captureError,
  output wire          afeReset,
  output wire          integrate,
  output wire          sampleHold,
  output wire [3:0]    scanChannel,
  output wire          convert_valid,
  input  wire          convert_ready,
  input  wire          results_0_valid,
  output wire          results_0_ready,
  input  wire [11:0]   results_0_payload,
  input  wire          results_1_valid,
  output wire          results_1_ready,
  input  wire [11:0]   results_1_payload,
  input  wire          results_2_valid,
  output wire          results_2_ready,
  input  wire [11:0]   results_2_payload,
  input  wire          results_3_valid,
  output wire          results_3_ready,
  input  wire [11:0]   results_3_payload,
  input  wire          results_4_valid,
  output wire          results_4_ready,
  input  wire [11:0]   results_4_payload,
  input  wire          results_5_valid,
  output wire          results_5_ready,
  input  wire [11:0]   results_5_payload,
  input  wire          results_6_valid,
  output wire          results_6_ready,
  input  wire [11:0]   results_6_payload,
  input  wire          results_7_valid,
  output wire          results_7_ready,
  input  wire [11:0]   results_7_payload,
  input  wire          results_8_valid,
  output wire          results_8_ready,
  input  wire [11:0]   results_8_payload,
  input  wire          results_9_valid,
  output wire          results_9_ready,
  input  wire [11:0]   results_9_payload,
  output wire          groups_0_valid,
  input  wire          groups_0_ready,
  output wire [3:0]    groups_0_payload_channel,
  output wire [11:0]   groups_0_payload_adc,
  output wire          groups_0_payload_gain,
  output wire          groups_1_valid,
  input  wire          groups_1_ready,
  output wire [3:0]    groups_1_payload_channel,
  output wire [11:0]   groups_1_payload_adc,
  output wire          groups_1_payload_gain,
  output wire          groups_2_valid,
  input  wire          groups_2_ready,
  output wire [3:0]    groups_2_payload_channel,
  output wire [11:0]   groups_2_payload_adc,
  output wire          groups_2_payload_gain,
  output wire          groups_3_valid,
  input  wire          groups_3_ready,
  output wire [3:0]    groups_3_payload_channel,
  output wire [11:0]   groups_3_payload_adc,
  output wire          groups_3_payload_gain,
  output wire          groups_4_valid,
  input  wire          groups_4_ready,
  output wire [3:0]    groups_4_payload_channel,
  output wire [11:0]   groups_4_payload_adc,
  output wire          groups_4_payload_gain,
  output wire          groups_5_valid,
  input  wire          groups_5_ready,
  output wire [3:0]    groups_5_payload_channel,
  output wire [11:0]   groups_5_payload_adc,
  output wire          groups_5_payload_gain,
  output wire          groups_6_valid,
  input  wire          groups_6_ready,
  output wire [3:0]    groups_6_payload_channel,
  output wire [11:0]   groups_6_payload_adc,
  output wire          groups_6_payload_gain,
  output wire          groups_7_valid,
  input  wire          groups_7_ready,
  output wire [3:0]    groups_7_payload_channel,
  output wire [11:0]   groups_7_payload_adc,
  output wire          groups_7_payload_gain,
  output wire          groups_8_valid,
  input  wire          groups_8_ready,
  output wire [3:0]    groups_8_payload_channel,
  output wire [11:0]   groups_8_payload_adc,
  output wire          groups_8_payload_gain,
  output wire          groups_9_valid,
  input  wire          groups_9_ready,
  output wire [3:0]    groups_9_payload_channel,
  output wire [11:0]   groups_9_payload_adc,
  output wire          groups_9_payload_gain,
  output wire          flush,
  input  wire          flushDone,
  output wire          busy,
  output wire          timeout,
  input  wire          clk,
  input  wire          reset
);
  localparam Phase_Clean = 3'd0;
  localparam Phase_Idle = 3'd1;
  localparam Phase_ResetFrontend = 3'd2;
  localparam Phase_Integrate = 3'd3;
  localparam Phase_Settle = 3'd4;
  localparam Phase_Request = 3'd5;
  localparam Phase_Results = 3'd6;

  reg        [2:0]    phase_2;
  reg        [11:0]   gain_0;
  reg        [11:0]   gain_1;
  reg        [11:0]   gain_2;
  reg        [11:0]   gain_3;
  reg        [11:0]   gain_4;
  reg        [11:0]   gain_5;
  reg        [11:0]   gain_6;
  reg        [11:0]   gain_7;
  reg        [11:0]   gain_8;
  reg        [11:0]   gain_9;
  reg        [15:0]   resetLeft;
  reg        [15:0]   integrationLeft;
  reg        [15:0]   settleLeft;
  reg        [15:0]   watchdog;
  reg        [15:0]   rowCycles;
  reg        [3:0]    channel;
  reg        [9:0]    received;
  reg        [9:0]    forwarded;
  reg        [11:0]   samples_0;
  reg        [11:0]   samples_1;
  reg        [11:0]   samples_2;
  reg        [11:0]   samples_3;
  reg        [11:0]   samples_4;
  reg        [11:0]   samples_5;
  reg        [11:0]   samples_6;
  reg        [11:0]   samples_7;
  reg        [11:0]   samples_8;
  reg        [11:0]   samples_9;
  wire                idle;
  wire                cleaning;
  wire                active;
  wire                requesting;
  wire                returning;
  wire                expired;
  wire                fault;
  wire                mayStart;
  reg                 _zz_timeout;
  reg        [9:0]    rowDone;
  wire                trigger_fire;
  wire                groups_0_fire;
  wire                convert_fire;
  wire                results_0_fire;
  wire                groups_1_fire;
  wire                results_1_fire;
  wire                groups_2_fire;
  wire                results_2_fire;
  wire                groups_3_fire;
  wire                results_3_fire;
  wire                groups_4_fire;
  wire                results_4_fire;
  wire                groups_5_fire;
  wire                results_5_fire;
  wire                groups_6_fire;
  wire                results_6_fire;
  wire                groups_7_fire;
  wire                results_7_fire;
  wire                groups_8_fire;
  wire                results_8_fire;
  wire                groups_9_fire;
  wire                results_9_fire;
  wire                when_Acquisition_l169;
  wire                when_Acquisition_l177;
  wire                when_Acquisition_l186;
  wire                when_Acquisition_l204;
  wire                when_Acquisition_l206;
  `ifndef SYNTHESIS
  reg [103:0] phase_2_string;
  `endif


  `ifndef SYNTHESIS
  always @(*) begin
    case(phase_2)
      Phase_Clean : phase_2_string = "Clean        ";
      Phase_Idle : phase_2_string = "Idle         ";
      Phase_ResetFrontend : phase_2_string = "ResetFrontend";
      Phase_Integrate : phase_2_string = "Integrate    ";
      Phase_Settle : phase_2_string = "Settle       ";
      Phase_Request : phase_2_string = "Request      ";
      Phase_Results : phase_2_string = "Results      ";
      default : phase_2_string = "?????????????";
    endcase
  end
  `endif

  assign idle = (phase_2 == Phase_Idle);
  assign cleaning = (phase_2 == Phase_Clean);
  assign active = ((! idle) && (! cleaning));
  assign requesting = (phase_2 == Phase_Request);
  assign returning = (phase_2 == Phase_Results);
  assign expired = ((requesting || returning) && (rowCycles == watchdog));
  assign fault = (captureError || (active && (cancel || expired)));
  assign mayStart = (((idle && enable) && (! cancel)) && (! captureError));
  assign captureStart_valid = (mayStart && trigger_valid);
  assign trigger_ready = (mayStart && captureStart_ready);
  assign captureAbort = (active && fault);
  assign afeReset = ((phase_2 == Phase_ResetFrontend) && (! fault));
  assign integrate = ((phase_2 == Phase_Integrate) && (! fault));
  assign sampleHold = ((((phase_2 == Phase_Settle) || requesting) || returning) && (! fault));
  assign scanChannel = channel;
  assign convert_valid = (requesting && (! fault));
  assign flush = cleaning;
  assign busy = (! idle);
  assign timeout = _zz_timeout;
  assign trigger_fire = (trigger_valid && trigger_ready);
  assign results_0_ready = ((returning && (! received[0])) && (! fault));
  assign groups_0_valid = (((returning && received[0]) && (! forwarded[0])) && (! fault));
  assign groups_0_payload_channel = channel;
  assign groups_0_payload_adc = samples_0;
  assign groups_0_payload_gain = gain_0[channel];
  assign groups_0_fire = (groups_0_valid && groups_0_ready);
  always @(*) begin
    rowDone[0] = (forwarded[0] || groups_0_fire);
    rowDone[1] = (forwarded[1] || groups_1_fire);
    rowDone[2] = (forwarded[2] || groups_2_fire);
    rowDone[3] = (forwarded[3] || groups_3_fire);
    rowDone[4] = (forwarded[4] || groups_4_fire);
    rowDone[5] = (forwarded[5] || groups_5_fire);
    rowDone[6] = (forwarded[6] || groups_6_fire);
    rowDone[7] = (forwarded[7] || groups_7_fire);
    rowDone[8] = (forwarded[8] || groups_8_fire);
    rowDone[9] = (forwarded[9] || groups_9_fire);
  end

  assign convert_fire = (convert_valid && convert_ready);
  assign results_0_fire = (results_0_valid && results_0_ready);
  assign results_1_ready = ((returning && (! received[1])) && (! fault));
  assign groups_1_valid = (((returning && received[1]) && (! forwarded[1])) && (! fault));
  assign groups_1_payload_channel = channel;
  assign groups_1_payload_adc = samples_1;
  assign groups_1_payload_gain = gain_1[channel];
  assign groups_1_fire = (groups_1_valid && groups_1_ready);
  assign results_1_fire = (results_1_valid && results_1_ready);
  assign results_2_ready = ((returning && (! received[2])) && (! fault));
  assign groups_2_valid = (((returning && received[2]) && (! forwarded[2])) && (! fault));
  assign groups_2_payload_channel = channel;
  assign groups_2_payload_adc = samples_2;
  assign groups_2_payload_gain = gain_2[channel];
  assign groups_2_fire = (groups_2_valid && groups_2_ready);
  assign results_2_fire = (results_2_valid && results_2_ready);
  assign results_3_ready = ((returning && (! received[3])) && (! fault));
  assign groups_3_valid = (((returning && received[3]) && (! forwarded[3])) && (! fault));
  assign groups_3_payload_channel = channel;
  assign groups_3_payload_adc = samples_3;
  assign groups_3_payload_gain = gain_3[channel];
  assign groups_3_fire = (groups_3_valid && groups_3_ready);
  assign results_3_fire = (results_3_valid && results_3_ready);
  assign results_4_ready = ((returning && (! received[4])) && (! fault));
  assign groups_4_valid = (((returning && received[4]) && (! forwarded[4])) && (! fault));
  assign groups_4_payload_channel = channel;
  assign groups_4_payload_adc = samples_4;
  assign groups_4_payload_gain = gain_4[channel];
  assign groups_4_fire = (groups_4_valid && groups_4_ready);
  assign results_4_fire = (results_4_valid && results_4_ready);
  assign results_5_ready = ((returning && (! received[5])) && (! fault));
  assign groups_5_valid = (((returning && received[5]) && (! forwarded[5])) && (! fault));
  assign groups_5_payload_channel = channel;
  assign groups_5_payload_adc = samples_5;
  assign groups_5_payload_gain = gain_5[channel];
  assign groups_5_fire = (groups_5_valid && groups_5_ready);
  assign results_5_fire = (results_5_valid && results_5_ready);
  assign results_6_ready = ((returning && (! received[6])) && (! fault));
  assign groups_6_valid = (((returning && received[6]) && (! forwarded[6])) && (! fault));
  assign groups_6_payload_channel = channel;
  assign groups_6_payload_adc = samples_6;
  assign groups_6_payload_gain = gain_6[channel];
  assign groups_6_fire = (groups_6_valid && groups_6_ready);
  assign results_6_fire = (results_6_valid && results_6_ready);
  assign results_7_ready = ((returning && (! received[7])) && (! fault));
  assign groups_7_valid = (((returning && received[7]) && (! forwarded[7])) && (! fault));
  assign groups_7_payload_channel = channel;
  assign groups_7_payload_adc = samples_7;
  assign groups_7_payload_gain = gain_7[channel];
  assign groups_7_fire = (groups_7_valid && groups_7_ready);
  assign results_7_fire = (results_7_valid && results_7_ready);
  assign results_8_ready = ((returning && (! received[8])) && (! fault));
  assign groups_8_valid = (((returning && received[8]) && (! forwarded[8])) && (! fault));
  assign groups_8_payload_channel = channel;
  assign groups_8_payload_adc = samples_8;
  assign groups_8_payload_gain = gain_8[channel];
  assign groups_8_fire = (groups_8_valid && groups_8_ready);
  assign results_8_fire = (results_8_valid && results_8_ready);
  assign results_9_ready = ((returning && (! received[9])) && (! fault));
  assign groups_9_valid = (((returning && received[9]) && (! forwarded[9])) && (! fault));
  assign groups_9_payload_channel = channel;
  assign groups_9_payload_adc = samples_9;
  assign groups_9_payload_gain = gain_9[channel];
  assign groups_9_fire = (groups_9_valid && groups_9_ready);
  assign results_9_fire = (results_9_valid && results_9_ready);
  assign when_Acquisition_l169 = (resetLeft == 16'h0001);
  assign when_Acquisition_l177 = (integrationLeft == 16'h0001);
  assign when_Acquisition_l186 = (settleLeft == 16'h0001);
  assign when_Acquisition_l204 = (&rowDone);
  assign when_Acquisition_l206 = (channel == 4'b1011);
  always @(posedge clk) begin
    if(reset) begin
      phase_2 <= Phase_Clean;
      gain_0 <= 12'h0;
      gain_1 <= 12'h0;
      gain_2 <= 12'h0;
      gain_3 <= 12'h0;
      gain_4 <= 12'h0;
      gain_5 <= 12'h0;
      gain_6 <= 12'h0;
      gain_7 <= 12'h0;
      gain_8 <= 12'h0;
      gain_9 <= 12'h0;
      resetLeft <= 16'h0001;
      integrationLeft <= 16'h0001;
      settleLeft <= 16'h0001;
      watchdog <= 16'h0400;
      rowCycles <= 16'h0;
      channel <= 4'b0000;
      received <= 10'h0;
      forwarded <= 10'h0;
      samples_0 <= 12'h0;
      samples_1 <= 12'h0;
      samples_2 <= 12'h0;
      samples_3 <= 12'h0;
      samples_4 <= 12'h0;
      samples_5 <= 12'h0;
      samples_6 <= 12'h0;
      samples_7 <= 12'h0;
      samples_8 <= 12'h0;
      samples_9 <= 12'h0;
      _zz_timeout <= 1'b0;
    end else begin
      _zz_timeout <= ((expired && (! cancel)) && (! captureError));
      if(trigger_fire) begin
        gain_0 <= gainMasks_0;
      end
      if(convert_fire) begin
        received[0] <= 1'b0;
        forwarded[0] <= 1'b0;
      end else begin
        if(results_0_fire) begin
          received[0] <= 1'b1;
          samples_0 <= results_0_payload;
        end
        if(groups_0_fire) begin
          forwarded[0] <= 1'b1;
        end
      end
      if(trigger_fire) begin
        gain_1 <= gainMasks_1;
      end
      if(convert_fire) begin
        received[1] <= 1'b0;
        forwarded[1] <= 1'b0;
      end else begin
        if(results_1_fire) begin
          received[1] <= 1'b1;
          samples_1 <= results_1_payload;
        end
        if(groups_1_fire) begin
          forwarded[1] <= 1'b1;
        end
      end
      if(trigger_fire) begin
        gain_2 <= gainMasks_2;
      end
      if(convert_fire) begin
        received[2] <= 1'b0;
        forwarded[2] <= 1'b0;
      end else begin
        if(results_2_fire) begin
          received[2] <= 1'b1;
          samples_2 <= results_2_payload;
        end
        if(groups_2_fire) begin
          forwarded[2] <= 1'b1;
        end
      end
      if(trigger_fire) begin
        gain_3 <= gainMasks_3;
      end
      if(convert_fire) begin
        received[3] <= 1'b0;
        forwarded[3] <= 1'b0;
      end else begin
        if(results_3_fire) begin
          received[3] <= 1'b1;
          samples_3 <= results_3_payload;
        end
        if(groups_3_fire) begin
          forwarded[3] <= 1'b1;
        end
      end
      if(trigger_fire) begin
        gain_4 <= gainMasks_4;
      end
      if(convert_fire) begin
        received[4] <= 1'b0;
        forwarded[4] <= 1'b0;
      end else begin
        if(results_4_fire) begin
          received[4] <= 1'b1;
          samples_4 <= results_4_payload;
        end
        if(groups_4_fire) begin
          forwarded[4] <= 1'b1;
        end
      end
      if(trigger_fire) begin
        gain_5 <= gainMasks_5;
      end
      if(convert_fire) begin
        received[5] <= 1'b0;
        forwarded[5] <= 1'b0;
      end else begin
        if(results_5_fire) begin
          received[5] <= 1'b1;
          samples_5 <= results_5_payload;
        end
        if(groups_5_fire) begin
          forwarded[5] <= 1'b1;
        end
      end
      if(trigger_fire) begin
        gain_6 <= gainMasks_6;
      end
      if(convert_fire) begin
        received[6] <= 1'b0;
        forwarded[6] <= 1'b0;
      end else begin
        if(results_6_fire) begin
          received[6] <= 1'b1;
          samples_6 <= results_6_payload;
        end
        if(groups_6_fire) begin
          forwarded[6] <= 1'b1;
        end
      end
      if(trigger_fire) begin
        gain_7 <= gainMasks_7;
      end
      if(convert_fire) begin
        received[7] <= 1'b0;
        forwarded[7] <= 1'b0;
      end else begin
        if(results_7_fire) begin
          received[7] <= 1'b1;
          samples_7 <= results_7_payload;
        end
        if(groups_7_fire) begin
          forwarded[7] <= 1'b1;
        end
      end
      if(trigger_fire) begin
        gain_8 <= gainMasks_8;
      end
      if(convert_fire) begin
        received[8] <= 1'b0;
        forwarded[8] <= 1'b0;
      end else begin
        if(results_8_fire) begin
          received[8] <= 1'b1;
          samples_8 <= results_8_payload;
        end
        if(groups_8_fire) begin
          forwarded[8] <= 1'b1;
        end
      end
      if(trigger_fire) begin
        gain_9 <= gainMasks_9;
      end
      if(convert_fire) begin
        received[9] <= 1'b0;
        forwarded[9] <= 1'b0;
      end else begin
        if(results_9_fire) begin
          received[9] <= 1'b1;
          samples_9 <= results_9_payload;
        end
        if(groups_9_fire) begin
          forwarded[9] <= 1'b1;
        end
      end
      if(fault) begin
        phase_2 <= Phase_Clean;
      end else begin
        case(phase_2)
          Phase_Clean : begin
            if(flushDone) begin
              phase_2 <= Phase_Idle;
            end
          end
          Phase_Idle : begin
            if(trigger_fire) begin
              channel <= 4'b0000;
              resetLeft <= ((resetWidthCycles == 16'h0) ? 16'h0001 : resetWidthCycles);
              integrationLeft <= ((integrationCycles == 16'h0) ? 16'h0001 : integrationCycles);
              watchdog <= ((watchdogCycles == 16'h0) ? 16'h0001 : watchdogCycles);
              phase_2 <= Phase_ResetFrontend;
            end
          end
          Phase_ResetFrontend : begin
            if(when_Acquisition_l169) begin
              phase_2 <= Phase_Integrate;
            end else begin
              resetLeft <= (resetLeft - 16'h0001);
            end
          end
          Phase_Integrate : begin
            if(when_Acquisition_l177) begin
              settleLeft <= ((settleCycles == 16'h0) ? 16'h0001 : settleCycles);
              phase_2 <= Phase_Settle;
            end else begin
              integrationLeft <= (integrationLeft - 16'h0001);
            end
          end
          Phase_Settle : begin
            if(when_Acquisition_l186) begin
              rowCycles <= 16'h0;
              phase_2 <= Phase_Request;
            end else begin
              settleLeft <= (settleLeft - 16'h0001);
            end
          end
          Phase_Request : begin
            rowCycles <= (rowCycles + 16'h0001);
            if(convert_fire) begin
              phase_2 <= Phase_Results;
            end
          end
          default : begin
            rowCycles <= (rowCycles + 16'h0001);
            if(when_Acquisition_l204) begin
              if(when_Acquisition_l206) begin
                phase_2 <= Phase_Idle;
              end else begin
                channel <= (channel + 4'b0001);
                settleLeft <= ((settleCycles == 16'h0) ? 16'h0001 : settleCycles);
                phase_2 <= Phase_Settle;
              end
            end
          end
        endcase
      end
    end
  end


endmodule
