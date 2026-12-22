// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : SpiConfigProtocol
// Git hash  : 0c2cd1765ec87bb542e7dc0a5e8ff514c3dceeb9

`timescale 1ns/1ps 
module SpiConfigProtocol (
  input  wire          rx_valid,
  input  wire [7:0]    rx_payload,
  output wire          rxAccept,
  output wire          tx_valid,
  input  wire          tx_ready,
  output reg  [7:0]    tx_payload,
  input  wire          transactionStart,
  input  wire          transactionEnd,
  input  wire          partialByte,
  input  wire          selected,
  input  wire [7:0]    status,
  output wire          frameError,
  output wire [7:0]    readAddress,
  input  wire [15:0]   readData,
  output wire          configRequest_valid,
  input  wire          configRequest_ready,
  output wire          configRequest_payload_write,
  output wire [7:0]    configRequest_payload_address,
  output wire [15:0]   configRequest_payload_data,
  input  wire          clk,
  input  wire          reset
);

  reg        [3:0]    byteIndex;
  reg        [7:0]    cmd;
  reg        [7:0]    addr;
  reg        [7:0]    dataHigh;
  reg        [7:0]    dataLow;
  reg                 frameError_1;
  reg        [7:0]    statusLatch;
  reg        [2:0]    txIndex;
  wire                when_SpiConfigProtocol_l75;
  wire                reservedBitsError;
  wire                validFrame;
  wire                tx_fire;
  wire                when_SpiConfigProtocol_l116;

  assign rxAccept = 1'b1;
  assign readAddress = addr;
  assign when_SpiConfigProtocol_l75 = (byteIndex != 4'b1111);
  assign reservedBitsError = (cmd[6 : 0] != 7'h0);
  assign validFrame = (((byteIndex == 4'b0100) && (! partialByte)) && (! reservedBitsError));
  assign configRequest_valid = (transactionEnd && validFrame);
  assign configRequest_payload_write = (! cmd[7]);
  assign configRequest_payload_address = addr;
  assign configRequest_payload_data = {dataHigh,dataLow};
  assign tx_valid = (selected && (txIndex < 3'b100));
  always @(*) begin
    tx_payload = 8'ha5;
    case(txIndex)
      3'b000 : begin
        tx_payload = 8'ha5;
      end
      3'b001 : begin
        tx_payload = statusLatch;
      end
      3'b010 : begin
        tx_payload = (cmd[7] ? readData[15 : 8] : 8'h0);
      end
      3'b011 : begin
        tx_payload = (cmd[7] ? readData[7 : 0] : 8'h0);
      end
      default : begin
      end
    endcase
  end

  assign tx_fire = (tx_valid && tx_ready);
  assign when_SpiConfigProtocol_l116 = (txIndex != 3'b100);
  assign frameError = frameError_1;
  always @(posedge clk) begin
    if(reset) begin
      byteIndex <= 4'b0000;
      cmd <= 8'h0;
      addr <= 8'h0;
      dataHigh <= 8'h0;
      dataLow <= 8'h0;
      frameError_1 <= 1'b0;
      statusLatch <= 8'h0;
      txIndex <= 3'b000;
    end else begin
      if(transactionStart) begin
        byteIndex <= 4'b0000;
        frameError_1 <= 1'b0;
        statusLatch <= status;
      end
      if(rx_valid) begin
        case(byteIndex)
          4'b0000 : begin
            cmd <= rx_payload;
          end
          4'b0001 : begin
            addr <= rx_payload;
          end
          4'b0010 : begin
            dataHigh <= rx_payload;
          end
          4'b0011 : begin
            dataLow <= rx_payload;
          end
          default : begin
          end
        endcase
        if(when_SpiConfigProtocol_l75) begin
          byteIndex <= (byteIndex + 4'b0001);
        end
      end
      if(transactionEnd) begin
        frameError_1 <= (! validFrame);
        txIndex <= 3'b000;
      end
      if(tx_fire) begin
        if(when_SpiConfigProtocol_l116) begin
          txIndex <= (txIndex + 3'b001);
        end
      end
    end
  end


endmodule
