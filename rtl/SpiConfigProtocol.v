// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : SpiConfigProtocol

`timescale 1ns/1ps 
module SpiConfigProtocol (
  input  wire          rx_valid,
  input  wire [7:0]    rx_payload,
  output wire          rxAccept,
  output wire          tx_valid,
  input  wire          tx_ready,
  output wire [7:0]    tx_payload,
  input  wire          transactionStart,
  input  wire          transactionEnd,
  input  wire          partialByte,
  input  wire          selected,
  input  wire [7:0]    status,
  output wire          frameError,
  output wire          configRequest_valid,
  input  wire          configRequest_ready,
  output wire          configRequest_payload_write,
  output wire [7:0]    configRequest_payload_address,
  output wire [15:0]   configRequest_payload_data,
  input  wire          configResponse_valid,
  output wire          configResponse_ready,
  input  wire [15:0]   configResponse_payload_data,
  input  wire          configResponse_payload_error,
  input  wire          clk,
  input  wire          reset
);

  wire                rxFifo_io_pop_ready;
  reg                 txFifo_io_push_valid;
  reg        [7:0]    txFifo_io_push_payload;
  wire                rxFifo_io_push_ready;
  wire                rxFifo_io_pop_valid;
  wire       [7:0]    rxFifo_io_pop_payload;
  wire       [3:0]    rxFifo_io_occupancy;
  wire       [3:0]    rxFifo_io_availability;
  wire                txFifo_io_push_ready;
  wire                txFifo_io_pop_valid;
  wire       [7:0]    txFifo_io_pop_payload;
  wire       [3:0]    txFifo_io_occupancy;
  wire       [3:0]    txFifo_io_availability;
  reg        [2:0]    byteIndex;
  reg                 inFrame;
  reg        [7:0]    cmd;
  reg        [7:0]    addr;
  reg        [7:0]    dataHigh;
  reg        [7:0]    dataLow;
  reg                 frameError_1;
  reg                 requestPending;
  reg                 readRequest;
  reg        [15:0]   responseData;
  reg                 responseValid;
  wire                rxFifo_io_pop_fire;
  wire                reservedBitsError;
  wire                when_SpiConfigProtocol_l79;
  wire                configRequest_fire;
  reg        [1:0]    pushPhase;
  reg                 pushing;
  wire                when_SpiConfigProtocol_l112;
  wire                when_SpiConfigProtocol_l121;

  StreamFifo rxFifo (
    .io_push_valid   (rx_valid                   ), //i
    .io_push_ready   (rxFifo_io_push_ready       ), //o
    .io_push_payload (rx_payload[7:0]            ), //i
    .io_pop_valid    (rxFifo_io_pop_valid        ), //o
    .io_pop_ready    (rxFifo_io_pop_ready        ), //i
    .io_pop_payload  (rxFifo_io_pop_payload[7:0] ), //o
    .io_flush        (1'b0                       ), //i
    .io_occupancy    (rxFifo_io_occupancy[3:0]   ), //o
    .io_availability (rxFifo_io_availability[3:0]), //o
    .clk             (clk                        ), //i
    .reset           (reset                      )  //i
  );
  StreamFifo txFifo (
    .io_push_valid   (txFifo_io_push_valid       ), //i
    .io_push_ready   (txFifo_io_push_ready       ), //o
    .io_push_payload (txFifo_io_push_payload[7:0]), //i
    .io_pop_valid    (txFifo_io_pop_valid        ), //o
    .io_pop_ready    (tx_ready                   ), //i
    .io_pop_payload  (txFifo_io_pop_payload[7:0] ), //o
    .io_flush        (1'b0                       ), //i
    .io_occupancy    (txFifo_io_occupancy[3:0]   ), //o
    .io_availability (txFifo_io_availability[3:0]), //o
    .clk             (clk                        ), //i
    .reset           (reset                      )  //i
  );
  assign rxAccept = rxFifo_io_push_ready;
  assign rxFifo_io_pop_ready = 1'b1;
  assign tx_valid = txFifo_io_pop_valid;
  assign tx_payload = txFifo_io_pop_payload;
  assign configResponse_ready = 1'b1;
  assign rxFifo_io_pop_fire = (rxFifo_io_pop_valid && rxFifo_io_pop_ready);
  assign reservedBitsError = (cmd[6 : 0] != 7'h0);
  assign when_SpiConfigProtocol_l79 = ((((byteIndex == 3'b100) && (! partialByte)) && (! reservedBitsError)) && (! requestPending));
  assign configRequest_valid = requestPending;
  assign configRequest_payload_write = (! cmd[7]);
  assign configRequest_payload_address = addr;
  assign configRequest_payload_data = {dataHigh,dataLow};
  assign configRequest_fire = (configRequest_valid && configRequest_ready);
  always @(*) begin
    txFifo_io_push_valid = 1'b0;
    if(when_SpiConfigProtocol_l112) begin
      txFifo_io_push_valid = 1'b1;
    end
  end

  always @(*) begin
    txFifo_io_push_payload = 8'h0;
    if(when_SpiConfigProtocol_l112) begin
      case(pushPhase)
        2'b00 : begin
          txFifo_io_push_payload = 8'ha5;
        end
        2'b01 : begin
          txFifo_io_push_payload = status;
        end
        2'b10 : begin
          txFifo_io_push_payload = ((readRequest && responseValid) ? responseData[15 : 8] : 8'h0);
        end
        default : begin
          txFifo_io_push_payload = ((readRequest && responseValid) ? responseData[7 : 0] : 8'h0);
        end
      endcase
    end
  end

  assign when_SpiConfigProtocol_l112 = (pushing && txFifo_io_push_ready);
  assign when_SpiConfigProtocol_l121 = (pushPhase == 2'b11);
  assign frameError = frameError_1;
  always @(posedge clk) begin
    if(reset) begin
      byteIndex <= 3'b000;
      inFrame <= 1'b0;
      cmd <= 8'h0;
      addr <= 8'h0;
      dataHigh <= 8'h0;
      dataLow <= 8'h0;
      frameError_1 <= 1'b0;
      requestPending <= 1'b0;
      readRequest <= 1'b0;
      responseData <= 16'h0;
      responseValid <= 1'b0;
      pushPhase <= 2'b00;
      pushing <= 1'b0;
    end else begin
      if(transactionStart) begin
        byteIndex <= 3'b000;
        inFrame <= 1'b1;
        frameError_1 <= 1'b0;
      end
      if(rxFifo_io_pop_fire) begin
        case(byteIndex)
          3'b000 : begin
            cmd <= rxFifo_io_pop_payload;
          end
          3'b001 : begin
            addr <= rxFifo_io_pop_payload;
          end
          3'b010 : begin
            dataHigh <= rxFifo_io_pop_payload;
          end
          3'b011 : begin
            dataLow <= rxFifo_io_pop_payload;
          end
          default : begin
          end
        endcase
        byteIndex <= (byteIndex + 3'b001);
      end
      if(transactionEnd) begin
        inFrame <= 1'b0;
        frameError_1 <= ((partialByte || (byteIndex != 3'b100)) || reservedBitsError);
        if(when_SpiConfigProtocol_l79) begin
          requestPending <= 1'b1;
          readRequest <= cmd[7];
        end
      end
      if(configRequest_fire) begin
        requestPending <= 1'b0;
      end
      if(configResponse_valid) begin
        responseData <= configResponse_payload_data;
        responseValid <= 1'b1;
      end
      if(transactionStart) begin
        responseValid <= 1'b0;
      end
      if(transactionStart) begin
        pushPhase <= 2'b00;
        pushing <= 1'b1;
      end
      if(when_SpiConfigProtocol_l112) begin
        pushPhase <= (pushPhase + 2'b01);
        if(when_SpiConfigProtocol_l121) begin
          pushing <= 1'b0;
        end
      end
    end
  end


endmodule
