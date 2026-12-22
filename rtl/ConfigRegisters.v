// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : ConfigRegisters
// Git hash  : 0c2cd1765ec87bb542e7dc0a5e8ff514c3dceeb9

`timescale 1ns/1ps 
module ConfigRegisters (
  input  wire          request_valid,
  output wire          request_ready,
  input  wire          request_payload_write,
  input  wire [7:0]    request_payload_address,
  input  wire [15:0]   request_payload_data,
  input  wire [7:0]    readAddress,
  output wire [15:0]   readData,
  input  wire          busy,
  input  wire          timeout,
  input  wire          captureError,
  input  wire          buffersFull,
  input  wire          spiError,
  output wire          committing,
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
  wire       [15:0]   liveStatus;
  reg        [15:0]   _zz_readData;
  wire                accessFire;
  wire                readable;
  wire                writable;
  wire                badAddress;
  wire                commitRequest;
  wire                commitAccepted;
  wire                softTrigger_fire;
  wire                when_ConfigRegisters_l190;
  wire                when_ConfigRegisters_l198;
  wire                when_ConfigRegisters_l199;
  wire                when_ConfigRegisters_l200;
  wire                when_ConfigRegisters_l204;
  wire                when_ConfigRegisters_l242;
  wire                when_ConfigRegisters_l254;

  assign acquisitionEnable = control[0];
  assign biasEnable = control[1];
  assign liveStatus = {{{{{{10'h0,buffersFull},triggerPending},accessErrorSticky},captureErrorSticky},timeoutSticky},busy};
  assign statusWord = liveStatus;
  assign statusByte = liveStatus[7 : 0];
  always @(*) begin
    _zz_readData = 16'h0;
    case(readAddress)
      8'h0 : begin
        _zz_readData = control;
      end
      8'h01 : begin
        _zz_readData = liveStatus;
      end
      8'h10 : begin
        _zz_readData = integrationShadow;
      end
      8'h11 : begin
        _zz_readData = settleShadow;
      end
      8'h12 : begin
        _zz_readData = watchdogShadow;
      end
      8'h13 : begin
        _zz_readData = resetWidthShadow;
      end
      8'h14 : begin
        _zz_readData = integrationActive;
      end
      8'h15 : begin
        _zz_readData = settleActive;
      end
      8'h16 : begin
        _zz_readData = watchdogActive;
      end
      8'h17 : begin
        _zz_readData = resetWidthActive;
      end
      8'h30 : begin
        _zz_readData = {6'h0,globalBiasShadow};
      end
      8'h7e : begin
        _zz_readData = 16'ha11d;
      end
      8'h7f : begin
        _zz_readData = scratch;
      end
      default : begin
      end
    endcase
    case(readAddress)
      8'h20 : begin
        _zz_readData = {4'b0000,gainShadow_0};
      end
      8'h31 : begin
        _zz_readData = {6'h0,groupBiasShadow_0};
      end
      default : begin
      end
    endcase
    case(readAddress)
      8'h21 : begin
        _zz_readData = {4'b0000,gainShadow_1};
      end
      8'h32 : begin
        _zz_readData = {6'h0,groupBiasShadow_1};
      end
      default : begin
      end
    endcase
    case(readAddress)
      8'h22 : begin
        _zz_readData = {4'b0000,gainShadow_2};
      end
      8'h33 : begin
        _zz_readData = {6'h0,groupBiasShadow_2};
      end
      default : begin
      end
    endcase
    case(readAddress)
      8'h23 : begin
        _zz_readData = {4'b0000,gainShadow_3};
      end
      8'h34 : begin
        _zz_readData = {6'h0,groupBiasShadow_3};
      end
      default : begin
      end
    endcase
    case(readAddress)
      8'h24 : begin
        _zz_readData = {4'b0000,gainShadow_4};
      end
      8'h35 : begin
        _zz_readData = {6'h0,groupBiasShadow_4};
      end
      default : begin
      end
    endcase
    case(readAddress)
      8'h25 : begin
        _zz_readData = {4'b0000,gainShadow_5};
      end
      8'h36 : begin
        _zz_readData = {6'h0,groupBiasShadow_5};
      end
      default : begin
      end
    endcase
    case(readAddress)
      8'h26 : begin
        _zz_readData = {4'b0000,gainShadow_6};
      end
      8'h37 : begin
        _zz_readData = {6'h0,groupBiasShadow_6};
      end
      default : begin
      end
    endcase
    case(readAddress)
      8'h27 : begin
        _zz_readData = {4'b0000,gainShadow_7};
      end
      8'h38 : begin
        _zz_readData = {6'h0,groupBiasShadow_7};
      end
      default : begin
      end
    endcase
    case(readAddress)
      8'h28 : begin
        _zz_readData = {4'b0000,gainShadow_8};
      end
      8'h39 : begin
        _zz_readData = {6'h0,groupBiasShadow_8};
      end
      default : begin
      end
    endcase
    case(readAddress)
      8'h29 : begin
        _zz_readData = {4'b0000,gainShadow_9};
      end
      8'h3a : begin
        _zz_readData = {6'h0,groupBiasShadow_9};
      end
      default : begin
      end
    endcase
  end

  assign readData = _zz_readData;
  assign request_ready = 1'b1;
  assign accessFire = (request_valid && request_ready);
  assign readable = (((((((request_payload_address == 8'h0) || (request_payload_address == 8'h01)) || ((8'h10 <= request_payload_address) && (request_payload_address <= 8'h17))) || ((8'h20 <= request_payload_address) && (request_payload_address <= 8'h29))) || ((8'h30 <= request_payload_address) && (request_payload_address <= 8'h3a))) || (request_payload_address == 8'h7e)) || (request_payload_address == 8'h7f));
  assign writable = (((((request_payload_address <= 8'h04) || ((8'h10 <= request_payload_address) && (request_payload_address <= 8'h13))) || ((8'h20 <= request_payload_address) && (request_payload_address <= 8'h29))) || ((8'h30 <= request_payload_address) && (request_payload_address <= 8'h3a))) || (request_payload_address == 8'h7f));
  assign badAddress = (request_payload_write ? (! writable) : (! readable));
  assign commitRequest = (((accessFire && request_payload_write) && (request_payload_address == 8'h02)) && request_payload_data[0]);
  assign commitAccepted = (commitRequest && (! busy));
  assign committing = commitAccepted;
  assign softTrigger_valid = triggerPending;
  assign softTrigger_fire = (softTrigger_valid && softTrigger_ready);
  assign when_ConfigRegisters_l190 = (accessFire && request_payload_write);
  assign when_ConfigRegisters_l198 = request_payload_data[1];
  assign when_ConfigRegisters_l199 = request_payload_data[2];
  assign when_ConfigRegisters_l200 = request_payload_data[3];
  assign when_ConfigRegisters_l204 = request_payload_data[0];
  assign when_ConfigRegisters_l242 = (commitRequest && busy);
  assign cancelPulse = (((accessFire && request_payload_write) && (request_payload_address == 8'h04)) && request_payload_data[0]);
  assign when_ConfigRegisters_l254 = (spiError || (accessFire && badAddress));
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
    end else begin
      if(softTrigger_fire) begin
        triggerPending <= 1'b0;
      end
      if(when_ConfigRegisters_l190) begin
        case(request_payload_address)
          8'h0 : begin
            control <= request_payload_data;
          end
          8'h01 : begin
            if(when_ConfigRegisters_l198) begin
              timeoutSticky <= 1'b0;
            end
            if(when_ConfigRegisters_l199) begin
              captureErrorSticky <= 1'b0;
            end
            if(when_ConfigRegisters_l200) begin
              accessErrorSticky <= 1'b0;
            end
          end
          8'h03 : begin
            if(when_ConfigRegisters_l204) begin
              triggerPending <= 1'b1;
            end
          end
          8'h10 : begin
            integrationShadow <= request_payload_data;
          end
          8'h11 : begin
            settleShadow <= request_payload_data;
          end
          8'h12 : begin
            watchdogShadow <= request_payload_data;
          end
          8'h13 : begin
            resetWidthShadow <= request_payload_data;
          end
          8'h30 : begin
            globalBiasShadow <= request_payload_data[9 : 0];
          end
          8'h7f : begin
            scratch <= request_payload_data;
          end
          default : begin
          end
        endcase
        case(request_payload_address)
          8'h20 : begin
            gainShadow_0 <= request_payload_data[11 : 0];
          end
          8'h31 : begin
            groupBiasShadow_0 <= request_payload_data[9 : 0];
          end
          default : begin
          end
        endcase
        case(request_payload_address)
          8'h21 : begin
            gainShadow_1 <= request_payload_data[11 : 0];
          end
          8'h32 : begin
            groupBiasShadow_1 <= request_payload_data[9 : 0];
          end
          default : begin
          end
        endcase
        case(request_payload_address)
          8'h22 : begin
            gainShadow_2 <= request_payload_data[11 : 0];
          end
          8'h33 : begin
            groupBiasShadow_2 <= request_payload_data[9 : 0];
          end
          default : begin
          end
        endcase
        case(request_payload_address)
          8'h23 : begin
            gainShadow_3 <= request_payload_data[11 : 0];
          end
          8'h34 : begin
            groupBiasShadow_3 <= request_payload_data[9 : 0];
          end
          default : begin
          end
        endcase
        case(request_payload_address)
          8'h24 : begin
            gainShadow_4 <= request_payload_data[11 : 0];
          end
          8'h35 : begin
            groupBiasShadow_4 <= request_payload_data[9 : 0];
          end
          default : begin
          end
        endcase
        case(request_payload_address)
          8'h25 : begin
            gainShadow_5 <= request_payload_data[11 : 0];
          end
          8'h36 : begin
            groupBiasShadow_5 <= request_payload_data[9 : 0];
          end
          default : begin
          end
        endcase
        case(request_payload_address)
          8'h26 : begin
            gainShadow_6 <= request_payload_data[11 : 0];
          end
          8'h37 : begin
            groupBiasShadow_6 <= request_payload_data[9 : 0];
          end
          default : begin
          end
        endcase
        case(request_payload_address)
          8'h27 : begin
            gainShadow_7 <= request_payload_data[11 : 0];
          end
          8'h38 : begin
            groupBiasShadow_7 <= request_payload_data[9 : 0];
          end
          default : begin
          end
        endcase
        case(request_payload_address)
          8'h28 : begin
            gainShadow_8 <= request_payload_data[11 : 0];
          end
          8'h39 : begin
            groupBiasShadow_8 <= request_payload_data[9 : 0];
          end
          default : begin
          end
        endcase
        case(request_payload_address)
          8'h29 : begin
            gainShadow_9 <= request_payload_data[11 : 0];
          end
          8'h3a : begin
            groupBiasShadow_9 <= request_payload_data[9 : 0];
          end
          default : begin
          end
        endcase
      end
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
      if(when_ConfigRegisters_l242) begin
        accessErrorSticky <= 1'b1;
      end
      if(timeout) begin
        timeoutSticky <= 1'b1;
      end
      if(captureError) begin
        captureErrorSticky <= 1'b1;
      end
      if(when_ConfigRegisters_l254) begin
        accessErrorSticky <= 1'b1;
      end
    end
  end


endmodule
