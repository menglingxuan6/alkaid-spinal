// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : ConfigRegisters

`timescale 1ns/1ps 
module ConfigRegisters (
  input  wire          request_valid,
  output wire          request_ready,
  input  wire          request_payload_write,
  input  wire [7:0]    request_payload_address,
  input  wire [15:0]   request_payload_data,
  output wire          response_valid,
  input  wire          response_ready,
  output wire [15:0]   response_payload_data,
  output wire          response_payload_error,
  input  wire          busy,
  input  wire          timeout,
  input  wire          captureError,
  input  wire          buffersFull,
  output wire          softTrigger_valid,
  input  wire          softTrigger_ready,
  output wire          cancelPulse,
  output wire          acquisitionEnable,
  output wire          biasEnable,
  output wire [15:0]   integrationCycles,
  output wire [15:0]   settleCycles,
  output wire [15:0]   watchdogCycles,
  output wire [15:0]   resetWidthCycles,
  output wire [11:0]   gainMasks_0,
  output wire [11:0]   gainMasks_1,
  output wire [11:0]   gainMasks_2,
  output wire [11:0]   gainMasks_3,
  output wire [11:0]   gainMasks_4,
  output wire [11:0]   gainMasks_5,
  output wire [11:0]   gainMasks_6,
  output wire [11:0]   gainMasks_7,
  output wire [11:0]   gainMasks_8,
  output wire [11:0]   gainMasks_9,
  output wire [9:0]    globalBias,
  output wire [9:0]    groupBias_0,
  output wire [9:0]    groupBias_1,
  output wire [9:0]    groupBias_2,
  output wire [9:0]    groupBias_3,
  output wire [9:0]    groupBias_4,
  output wire [9:0]    groupBias_5,
  output wire [9:0]    groupBias_6,
  output wire [9:0]    groupBias_7,
  output wire [9:0]    groupBias_8,
  output wire [9:0]    groupBias_9,
  output wire [7:0]    statusByte,
  output wire [15:0]   statusWord,
  input  wire          clk,
  input  wire          reset
);

  reg        [15:0]   control;
  reg        [15:0]   integrationShadow;
  reg        [15:0]   settleShadow;
  reg        [15:0]   watchdogShadow;
  reg        [15:0]   resetWidthShadow;
  reg        [11:0]   gainShadow_0;
  reg        [11:0]   gainShadow_1;
  reg        [11:0]   gainShadow_2;
  reg        [11:0]   gainShadow_3;
  reg        [11:0]   gainShadow_4;
  reg        [11:0]   gainShadow_5;
  reg        [11:0]   gainShadow_6;
  reg        [11:0]   gainShadow_7;
  reg        [11:0]   gainShadow_8;
  reg        [11:0]   gainShadow_9;
  reg        [9:0]    globalBiasShadow;
  reg        [9:0]    groupBiasShadow_0;
  reg        [9:0]    groupBiasShadow_1;
  reg        [9:0]    groupBiasShadow_2;
  reg        [9:0]    groupBiasShadow_3;
  reg        [9:0]    groupBiasShadow_4;
  reg        [9:0]    groupBiasShadow_5;
  reg        [9:0]    groupBiasShadow_6;
  reg        [9:0]    groupBiasShadow_7;
  reg        [9:0]    groupBiasShadow_8;
  reg        [9:0]    groupBiasShadow_9;
  reg        [15:0]   integrationActive;
  reg        [15:0]   settleActive;
  reg        [15:0]   watchdogActive;
  reg        [15:0]   resetWidthActive;
  reg        [11:0]   gainActive_0;
  reg        [11:0]   gainActive_1;
  reg        [11:0]   gainActive_2;
  reg        [11:0]   gainActive_3;
  reg        [11:0]   gainActive_4;
  reg        [11:0]   gainActive_5;
  reg        [11:0]   gainActive_6;
  reg        [11:0]   gainActive_7;
  reg        [11:0]   gainActive_8;
  reg        [11:0]   gainActive_9;
  reg        [9:0]    globalBiasActive;
  reg        [9:0]    groupBiasActive_0;
  reg        [9:0]    groupBiasActive_1;
  reg        [9:0]    groupBiasActive_2;
  reg        [9:0]    groupBiasActive_3;
  reg        [9:0]    groupBiasActive_4;
  reg        [9:0]    groupBiasActive_5;
  reg        [9:0]    groupBiasActive_6;
  reg        [9:0]    groupBiasActive_7;
  reg        [9:0]    groupBiasActive_8;
  reg        [9:0]    groupBiasActive_9;
  reg                 timeoutSticky;
  reg                 captureErrorSticky;
  reg                 accessErrorSticky;
  reg                 triggerPending;
  reg        [15:0]   scratch;
  reg        [15:0]   response_data;
  reg                 response_error;
  reg                 responseValid;
  wire                commitRequest;
  wire                commitAccepted;
  reg        [15:0]   readData;
  reg                 badAddress;
  wire                request_fire;
  wire                when_ConfigRegisters_l110;
  wire                when_ConfigRegisters_l120;
  wire                when_ConfigRegisters_l121;
  wire                when_ConfigRegisters_l122;
  wire                when_ConfigRegisters_l123;
  wire                when_ConfigRegisters_l131;
  wire                when_ConfigRegisters_l141;
  wire                when_ConfigRegisters_l146;
  wire                when_ConfigRegisters_l151;
  wire                when_ConfigRegisters_l156;
  wire                when_ConfigRegisters_l177;
  wire                when_ConfigRegisters_l186;
  wire                when_ConfigRegisters_l196;
  wire                when_ConfigRegisters_l207;
  wire                when_ConfigRegisters_l196_1;
  wire                when_ConfigRegisters_l207_1;
  wire                when_ConfigRegisters_l196_2;
  wire                when_ConfigRegisters_l207_2;
  wire                when_ConfigRegisters_l196_3;
  wire                when_ConfigRegisters_l207_3;
  wire                when_ConfigRegisters_l196_4;
  wire                when_ConfigRegisters_l207_4;
  wire                when_ConfigRegisters_l196_5;
  wire                when_ConfigRegisters_l207_5;
  wire                when_ConfigRegisters_l196_6;
  wire                when_ConfigRegisters_l207_6;
  wire                when_ConfigRegisters_l196_7;
  wire                when_ConfigRegisters_l207_7;
  wire                when_ConfigRegisters_l196_8;
  wire                when_ConfigRegisters_l207_8;
  wire                when_ConfigRegisters_l196_9;
  wire                when_ConfigRegisters_l207_9;
  wire                when_ConfigRegisters_l224;
  wire                when_ConfigRegisters_l242;
  wire                response_fire;
  wire       [15:0]   status;

  assign acquisitionEnable = control[0];
  assign biasEnable = control[1];
  assign response_valid = responseValid;
  assign response_payload_data = response_data;
  assign response_payload_error = response_error;
  assign commitRequest = (((request_valid && request_payload_write) && (request_payload_address == 8'h02)) && request_payload_data[0]);
  assign commitAccepted = (commitRequest && (! busy));
  assign request_ready = ((! responseValid) || response_ready);
  always @(*) begin
    readData = 16'h0;
    case(request_payload_address)
      8'h0 : begin
        readData = control;
      end
      8'h01 : begin
        readData[0] = busy;
        readData[1] = timeoutSticky;
        readData[2] = captureErrorSticky;
        readData[3] = accessErrorSticky;
        readData[4] = triggerPending;
        readData[5] = buffersFull;
      end
      8'h10 : begin
        readData = integrationShadow;
      end
      8'h11 : begin
        readData = settleShadow;
      end
      8'h12 : begin
        readData = watchdogShadow;
      end
      8'h13 : begin
        readData = resetWidthShadow;
      end
      8'h14 : begin
        readData = integrationActive;
      end
      8'h15 : begin
        readData = settleActive;
      end
      8'h16 : begin
        readData = watchdogActive;
      end
      8'h17 : begin
        readData = resetWidthActive;
      end
      8'h30 : begin
        readData = {6'h0,globalBiasShadow};
      end
      8'h7e : begin
        readData = 16'ha11d;
      end
      8'h7f : begin
        readData = scratch;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h20 : begin
        readData = {4'b0000,gainShadow_0};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h31 : begin
        readData = {6'h0,groupBiasShadow_0};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h21 : begin
        readData = {4'b0000,gainShadow_1};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h32 : begin
        readData = {6'h0,groupBiasShadow_1};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h22 : begin
        readData = {4'b0000,gainShadow_2};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h33 : begin
        readData = {6'h0,groupBiasShadow_2};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h23 : begin
        readData = {4'b0000,gainShadow_3};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h34 : begin
        readData = {6'h0,groupBiasShadow_3};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h24 : begin
        readData = {4'b0000,gainShadow_4};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h35 : begin
        readData = {6'h0,groupBiasShadow_4};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h25 : begin
        readData = {4'b0000,gainShadow_5};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h36 : begin
        readData = {6'h0,groupBiasShadow_5};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h26 : begin
        readData = {4'b0000,gainShadow_6};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h37 : begin
        readData = {6'h0,groupBiasShadow_6};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h27 : begin
        readData = {4'b0000,gainShadow_7};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h38 : begin
        readData = {6'h0,groupBiasShadow_7};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h28 : begin
        readData = {4'b0000,gainShadow_8};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h39 : begin
        readData = {6'h0,groupBiasShadow_8};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h29 : begin
        readData = {4'b0000,gainShadow_9};
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h3a : begin
        readData = {6'h0,groupBiasShadow_9};
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    badAddress = 1'b1;
    case(request_payload_address)
      8'h0 : begin
        badAddress = 1'b0;
      end
      8'h01 : begin
        badAddress = 1'b0;
      end
      8'h02 : begin
        badAddress = (! request_payload_write);
      end
      8'h03 : begin
        badAddress = (! request_payload_write);
      end
      8'h04 : begin
        badAddress = (! request_payload_write);
      end
      8'h10 : begin
        badAddress = 1'b0;
      end
      8'h11 : begin
        badAddress = 1'b0;
      end
      8'h12 : begin
        badAddress = 1'b0;
      end
      8'h13 : begin
        badAddress = 1'b0;
      end
      8'h14 : begin
        badAddress = request_payload_write;
      end
      8'h15 : begin
        badAddress = request_payload_write;
      end
      8'h16 : begin
        badAddress = request_payload_write;
      end
      8'h17 : begin
        badAddress = request_payload_write;
      end
      8'h30 : begin
        badAddress = 1'b0;
      end
      8'h7e : begin
        badAddress = request_payload_write;
      end
      8'h7f : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h20 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h31 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h21 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h32 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h22 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h33 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h23 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h34 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h24 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h35 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h25 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h36 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h26 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h37 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h27 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h38 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h28 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h39 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h29 : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
    case(request_payload_address)
      8'h3a : begin
        badAddress = 1'b0;
      end
      default : begin
      end
    endcase
  end

  assign request_fire = (request_valid && request_ready);
  assign when_ConfigRegisters_l110 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l120 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l121 = request_payload_data[1];
  assign when_ConfigRegisters_l122 = request_payload_data[2];
  assign when_ConfigRegisters_l123 = request_payload_data[3];
  assign when_ConfigRegisters_l131 = ((request_fire && request_payload_write) && request_payload_data[0]);
  assign when_ConfigRegisters_l141 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l146 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l151 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l156 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l177 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l186 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l196 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l207 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l196_1 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l207_1 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l196_2 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l207_2 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l196_3 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l207_3 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l196_4 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l207_4 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l196_5 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l207_5 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l196_6 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l207_6 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l196_7 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l207_7 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l196_8 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l207_8 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l196_9 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l207_9 = (request_fire && request_payload_write);
  assign when_ConfigRegisters_l224 = (commitRequest && busy);
  assign softTrigger_valid = triggerPending;
  assign cancelPulse = (((request_fire && request_payload_write) && (request_payload_address == 8'h04)) && request_payload_data[0]);
  assign when_ConfigRegisters_l242 = (request_fire && badAddress);
  assign response_fire = (response_valid && response_ready);
  assign integrationCycles = integrationActive;
  assign settleCycles = settleActive;
  assign watchdogCycles = watchdogActive;
  assign resetWidthCycles = resetWidthActive;
  assign gainMasks_0 = gainActive_0;
  assign gainMasks_1 = gainActive_1;
  assign gainMasks_2 = gainActive_2;
  assign gainMasks_3 = gainActive_3;
  assign gainMasks_4 = gainActive_4;
  assign gainMasks_5 = gainActive_5;
  assign gainMasks_6 = gainActive_6;
  assign gainMasks_7 = gainActive_7;
  assign gainMasks_8 = gainActive_8;
  assign gainMasks_9 = gainActive_9;
  assign globalBias = globalBiasActive;
  assign groupBias_0 = groupBiasActive_0;
  assign groupBias_1 = groupBiasActive_1;
  assign groupBias_2 = groupBiasActive_2;
  assign groupBias_3 = groupBiasActive_3;
  assign groupBias_4 = groupBiasActive_4;
  assign groupBias_5 = groupBiasActive_5;
  assign groupBias_6 = groupBiasActive_6;
  assign groupBias_7 = groupBiasActive_7;
  assign groupBias_8 = groupBiasActive_8;
  assign groupBias_9 = groupBiasActive_9;
  assign status = {{{{{{10'h0,buffersFull},triggerPending},accessErrorSticky},captureErrorSticky},timeoutSticky},busy};
  assign statusWord = status;
  assign statusByte = status[7 : 0];
  always @(posedge clk) begin
    if(reset) begin
      control <= 16'h0;
      integrationShadow <= 16'h0001;
      settleShadow <= 16'h0001;
      watchdogShadow <= 16'h0400;
      resetWidthShadow <= 16'h0001;
      gainShadow_0 <= 12'h0;
      gainShadow_1 <= 12'h0;
      gainShadow_2 <= 12'h0;
      gainShadow_3 <= 12'h0;
      gainShadow_4 <= 12'h0;
      gainShadow_5 <= 12'h0;
      gainShadow_6 <= 12'h0;
      gainShadow_7 <= 12'h0;
      gainShadow_8 <= 12'h0;
      gainShadow_9 <= 12'h0;
      globalBiasShadow <= 10'h0;
      groupBiasShadow_0 <= 10'h0;
      groupBiasShadow_1 <= 10'h0;
      groupBiasShadow_2 <= 10'h0;
      groupBiasShadow_3 <= 10'h0;
      groupBiasShadow_4 <= 10'h0;
      groupBiasShadow_5 <= 10'h0;
      groupBiasShadow_6 <= 10'h0;
      groupBiasShadow_7 <= 10'h0;
      groupBiasShadow_8 <= 10'h0;
      groupBiasShadow_9 <= 10'h0;
      integrationActive <= 16'h0001;
      settleActive <= 16'h0001;
      watchdogActive <= 16'h0400;
      resetWidthActive <= 16'h0001;
      gainActive_0 <= 12'h0;
      gainActive_1 <= 12'h0;
      gainActive_2 <= 12'h0;
      gainActive_3 <= 12'h0;
      gainActive_4 <= 12'h0;
      gainActive_5 <= 12'h0;
      gainActive_6 <= 12'h0;
      gainActive_7 <= 12'h0;
      gainActive_8 <= 12'h0;
      gainActive_9 <= 12'h0;
      globalBiasActive <= 10'h0;
      groupBiasActive_0 <= 10'h0;
      groupBiasActive_1 <= 10'h0;
      groupBiasActive_2 <= 10'h0;
      groupBiasActive_3 <= 10'h0;
      groupBiasActive_4 <= 10'h0;
      groupBiasActive_5 <= 10'h0;
      groupBiasActive_6 <= 10'h0;
      groupBiasActive_7 <= 10'h0;
      groupBiasActive_8 <= 10'h0;
      groupBiasActive_9 <= 10'h0;
      timeoutSticky <= 1'b0;
      captureErrorSticky <= 1'b0;
      accessErrorSticky <= 1'b0;
      triggerPending <= 1'b0;
      scratch <= 16'h5aa5;
      responseValid <= 1'b0;
    end else begin
      case(request_payload_address)
        8'h0 : begin
          if(when_ConfigRegisters_l110) begin
            control <= request_payload_data;
          end
        end
        8'h01 : begin
          if(when_ConfigRegisters_l120) begin
            if(when_ConfigRegisters_l121) begin
              timeoutSticky <= 1'b0;
            end
            if(when_ConfigRegisters_l122) begin
              captureErrorSticky <= 1'b0;
            end
            if(when_ConfigRegisters_l123) begin
              accessErrorSticky <= 1'b0;
            end
          end
        end
        8'h03 : begin
          if(when_ConfigRegisters_l131) begin
            triggerPending <= 1'b1;
          end
        end
        8'h10 : begin
          if(when_ConfigRegisters_l141) begin
            integrationShadow <= request_payload_data;
          end
        end
        8'h11 : begin
          if(when_ConfigRegisters_l146) begin
            settleShadow <= request_payload_data;
          end
        end
        8'h12 : begin
          if(when_ConfigRegisters_l151) begin
            watchdogShadow <= request_payload_data;
          end
        end
        8'h13 : begin
          if(when_ConfigRegisters_l156) begin
            resetWidthShadow <= request_payload_data;
          end
        end
        8'h30 : begin
          if(when_ConfigRegisters_l177) begin
            globalBiasShadow <= request_payload_data[9 : 0];
          end
        end
        8'h7f : begin
          if(when_ConfigRegisters_l186) begin
            scratch <= request_payload_data;
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h20 : begin
          if(when_ConfigRegisters_l196) begin
            gainShadow_0 <= request_payload_data[11 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h31 : begin
          if(when_ConfigRegisters_l207) begin
            groupBiasShadow_0 <= request_payload_data[9 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h21 : begin
          if(when_ConfigRegisters_l196_1) begin
            gainShadow_1 <= request_payload_data[11 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h32 : begin
          if(when_ConfigRegisters_l207_1) begin
            groupBiasShadow_1 <= request_payload_data[9 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h22 : begin
          if(when_ConfigRegisters_l196_2) begin
            gainShadow_2 <= request_payload_data[11 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h33 : begin
          if(when_ConfigRegisters_l207_2) begin
            groupBiasShadow_2 <= request_payload_data[9 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h23 : begin
          if(when_ConfigRegisters_l196_3) begin
            gainShadow_3 <= request_payload_data[11 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h34 : begin
          if(when_ConfigRegisters_l207_3) begin
            groupBiasShadow_3 <= request_payload_data[9 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h24 : begin
          if(when_ConfigRegisters_l196_4) begin
            gainShadow_4 <= request_payload_data[11 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h35 : begin
          if(when_ConfigRegisters_l207_4) begin
            groupBiasShadow_4 <= request_payload_data[9 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h25 : begin
          if(when_ConfigRegisters_l196_5) begin
            gainShadow_5 <= request_payload_data[11 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h36 : begin
          if(when_ConfigRegisters_l207_5) begin
            groupBiasShadow_5 <= request_payload_data[9 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h26 : begin
          if(when_ConfigRegisters_l196_6) begin
            gainShadow_6 <= request_payload_data[11 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h37 : begin
          if(when_ConfigRegisters_l207_6) begin
            groupBiasShadow_6 <= request_payload_data[9 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h27 : begin
          if(when_ConfigRegisters_l196_7) begin
            gainShadow_7 <= request_payload_data[11 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h38 : begin
          if(when_ConfigRegisters_l207_7) begin
            groupBiasShadow_7 <= request_payload_data[9 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h28 : begin
          if(when_ConfigRegisters_l196_8) begin
            gainShadow_8 <= request_payload_data[11 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h39 : begin
          if(when_ConfigRegisters_l207_8) begin
            groupBiasShadow_8 <= request_payload_data[9 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h29 : begin
          if(when_ConfigRegisters_l196_9) begin
            gainShadow_9 <= request_payload_data[11 : 0];
          end
        end
        default : begin
        end
      endcase
      case(request_payload_address)
        8'h3a : begin
          if(when_ConfigRegisters_l207_9) begin
            groupBiasShadow_9 <= request_payload_data[9 : 0];
          end
        end
        default : begin
        end
      endcase
      if(commitAccepted) begin
        integrationActive <= integrationShadow;
        settleActive <= settleShadow;
        watchdogActive <= watchdogShadow;
        resetWidthActive <= resetWidthShadow;
        gainActive_0 <= gainShadow_0;
        gainActive_1 <= gainShadow_1;
        gainActive_2 <= gainShadow_2;
        gainActive_3 <= gainShadow_3;
        gainActive_4 <= gainShadow_4;
        gainActive_5 <= gainShadow_5;
        gainActive_6 <= gainShadow_6;
        gainActive_7 <= gainShadow_7;
        gainActive_8 <= gainShadow_8;
        gainActive_9 <= gainShadow_9;
        globalBiasActive <= globalBiasShadow;
        groupBiasActive_0 <= groupBiasShadow_0;
        groupBiasActive_1 <= groupBiasShadow_1;
        groupBiasActive_2 <= groupBiasShadow_2;
        groupBiasActive_3 <= groupBiasShadow_3;
        groupBiasActive_4 <= groupBiasShadow_4;
        groupBiasActive_5 <= groupBiasShadow_5;
        groupBiasActive_6 <= groupBiasShadow_6;
        groupBiasActive_7 <= groupBiasShadow_7;
        groupBiasActive_8 <= groupBiasShadow_8;
        groupBiasActive_9 <= groupBiasShadow_9;
      end
      if(when_ConfigRegisters_l224) begin
        accessErrorSticky <= 1'b1;
      end
      if(softTrigger_ready) begin
        triggerPending <= 1'b0;
      end
      if(timeout) begin
        timeoutSticky <= 1'b1;
      end
      if(captureError) begin
        captureErrorSticky <= 1'b1;
      end
      if(when_ConfigRegisters_l242) begin
        accessErrorSticky <= 1'b1;
      end
      if(response_fire) begin
        responseValid <= 1'b0;
      end
      if(request_fire) begin
        responseValid <= 1'b1;
      end
    end
  end

  always @(posedge clk) begin
    if(request_fire) begin
      response_data <= (request_payload_write ? 16'h0 : readData);
      response_error <= badAddress;
    end
  end


endmodule
