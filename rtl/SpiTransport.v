// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : SpiTransport
// Git hash  : 0c2cd1765ec87bb542e7dc0a5e8ff514c3dceeb9

`timescale 1ns/1ps 
module SpiTransport (
  input  wire          sclk,
  input  wire          mosi,
  input  wire          csN,
  output wire          miso,
  output wire          misoEnable,
  output wire          rx_valid,
  output wire [7:0]    rx_payload,
  input  wire          rxAccept,
  output wire          rxOverflow,
  input  wire          tx_valid,
  output wire          tx_ready,
  input  wire [7:0]    tx_payload,
  output wire          txUnderflow,
  output wire          selected,
  output wire          transactionStart,
  output wire          transactionEnd,
  output wire          partialByte,
  input  wire          clk,
  input  wire          reset
);

  wire                sclk_buffercc_io_dataOut;
  wire                mosi_buffercc_io_dataOut;
  wire                csN_buffercc_io_dataOut;
  wire                sclkSync;
  wire                mosiSync;
  wire                csSync;
  reg                 previousSclk;
  reg                 previousCsN;
  wire                start;
  wire                end_1;
  wire                sample;
  wire                falling;
  reg        [2:0]    bitIndex;
  reg        [7:0]    rxShift;
  reg        [7:0]    txShift;
  reg                 txAvailable;
  reg                 finishingByte;
  wire                firstBit;
  wire                lastBit;
  wire       [7:0]    received;
  wire                when_SpiTransport_l106;

  (* keep_hierarchy = "TRUE" *) BufferCC sclk_buffercc (
    .io_dataIn  (sclk                    ), //i
    .io_dataOut (sclk_buffercc_io_dataOut), //o
    .clk        (clk                     ), //i
    .reset      (reset                   )  //i
  );
  (* keep_hierarchy = "TRUE" *) BufferCC mosi_buffercc (
    .io_dataIn  (mosi                    ), //i
    .io_dataOut (mosi_buffercc_io_dataOut), //o
    .clk        (clk                     ), //i
    .reset      (reset                   )  //i
  );
  (* keep_hierarchy = "TRUE" *) BufferCC_2 csN_buffercc (
    .io_dataIn  (csN                    ), //i
    .io_dataOut (csN_buffercc_io_dataOut), //o
    .clk        (clk                    ), //i
    .reset      (reset                  )  //i
  );
  assign sclkSync = sclk_buffercc_io_dataOut;
  assign mosiSync = mosi_buffercc_io_dataOut;
  assign csSync = csN_buffercc_io_dataOut;
  assign start = (previousCsN && (! csSync));
  assign end_1 = ((! previousCsN) && csSync);
  assign sample = ((((! csSync) && (! start)) && sclkSync) && (! previousSclk));
  assign falling = (((! csSync) && (! sclkSync)) && previousSclk);
  assign firstBit = (sample && (bitIndex == 3'b000));
  assign lastBit = (sample && (bitIndex == 3'b111));
  assign received = {rxShift[6 : 0],mosiSync};
  assign selected = (! csSync);
  assign transactionStart = start;
  assign transactionEnd = end_1;
  assign partialByte = (end_1 && (bitIndex != 3'b000));
  assign misoEnable = ((! csSync) && (! csN));
  assign miso = txShift[7];
  assign rx_valid = (lastBit && rxAccept);
  assign rx_payload = received;
  assign rxOverflow = (lastBit && (! rxAccept));
  assign tx_ready = (firstBit && txAvailable);
  assign txUnderflow = (firstBit && (! txAvailable));
  assign when_SpiTransport_l106 = (start || (falling && finishingByte));
  always @(posedge clk) begin
    if(reset) begin
      previousSclk <= 1'b0;
      previousCsN <= 1'b1;
      bitIndex <= 3'b000;
      rxShift <= 8'h0;
      txShift <= 8'h0;
      txAvailable <= 1'b0;
      finishingByte <= 1'b0;
    end else begin
      previousSclk <= sclkSync;
      previousCsN <= csSync;
      if(csSync) begin
        bitIndex <= 3'b000;
        finishingByte <= 1'b0;
      end else begin
        if(sample) begin
          bitIndex <= (bitIndex + 3'b001);
          rxShift <= received;
          finishingByte <= lastBit;
        end
        if(falling) begin
          finishingByte <= 1'b0;
        end
      end
      if(when_SpiTransport_l106) begin
        txShift <= (tx_valid ? tx_payload : 8'h0);
        txAvailable <= tx_valid;
      end else begin
        if(falling) begin
          txShift <= {txShift[6 : 0],1'b0};
        end
      end
    end
  end


endmodule
