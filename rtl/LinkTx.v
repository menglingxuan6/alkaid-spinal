// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : LinkTx
// Git hash  : 0c2cd1765ec87bb542e7dc0a5e8ff514c3dceeb9

`timescale 1ns/1ps 
module LinkTx (
  input  wire          bytes_valid,
  output wire          bytes_ready,
  input  wire [7:0]    bytes_payload_data,
  input  wire          bytes_payload_last,
  input  wire          txClk,
  input  wire          txReset,
  output wire          words_valid,
  input  wire          words_ready,
  output wire [19:0]   words_payload,
  input  wire          clk,
  input  wire          reset
);

  wire                pairs_io_push_valid;
  wire       [15:0]   pairs_io_push_payload_data;
  wire                pairs_io_pop_ready;
  wire                tx_encoder_bytes_valid;
  reg        [7:0]    tx_encoder_bytes_payload_data;
  wire                tx_encoder_bytes_payload_isK;
  wire                tx_encoder_symbols_ready;
  wire                pairs_io_push_ready;
  wire                pairs_io_pop_valid;
  wire       [15:0]   pairs_io_pop_payload_data;
  wire                pairs_io_pop_payload_last;
  wire       [7:0]    pairs_io_pushOccupancy;
  wire       [7:0]    pairs_io_popOccupancy;
  wire                tx_encoder_bytes_ready;
  wire                tx_encoder_symbols_valid;
  wire       [9:0]    tx_encoder_symbols_payload;
  reg        [7:0]    firstByte;
  reg                 haveFirstByte;
  wire                bytes_fire;
  wire                when_LinkTx_l50;
  reg                 tx_sendingFrame;
  reg                 tx_secondByte;
  wire                tx_encoder_bytes_fire;
  wire                when_LinkTx_l89;
  reg        [9:0]    tx_firstSymbol;
  reg                 tx_secondSymbol;
  wire                tx_encoder_symbols_fire;
  wire                when_LinkTx_l109;

  StreamFifoCC pairs (
    .io_push_valid        (pairs_io_push_valid             ), //i
    .io_push_ready        (pairs_io_push_ready             ), //o
    .io_push_payload_data (pairs_io_push_payload_data[15:0]), //i
    .io_push_payload_last (bytes_payload_last              ), //i
    .io_pop_valid         (pairs_io_pop_valid              ), //o
    .io_pop_ready         (pairs_io_pop_ready              ), //i
    .io_pop_payload_data  (pairs_io_pop_payload_data[15:0] ), //o
    .io_pop_payload_last  (pairs_io_pop_payload_last       ), //o
    .io_pushOccupancy     (pairs_io_pushOccupancy[7:0]     ), //o
    .io_popOccupancy      (pairs_io_popOccupancy[7:0]      ), //o
    .clk                  (clk                             ), //i
    .reset                (reset                           ), //i
    .txClk                (txClk                           ), //i
    .txReset              (txReset                         )  //i
  );
  LineEncoder tx_encoder (
    .bytes_valid        (tx_encoder_bytes_valid            ), //i
    .bytes_ready        (tx_encoder_bytes_ready            ), //o
    .bytes_payload_data (tx_encoder_bytes_payload_data[7:0]), //i
    .bytes_payload_isK  (tx_encoder_bytes_payload_isK      ), //i
    .symbols_valid      (tx_encoder_symbols_valid          ), //o
    .symbols_ready      (tx_encoder_symbols_ready          ), //i
    .symbols_payload    (tx_encoder_symbols_payload[9:0]   ), //o
    .txClk              (txClk                             ), //i
    .txReset            (txReset                           )  //i
  );
  assign bytes_ready = ((! haveFirstByte) || pairs_io_push_ready);
  assign pairs_io_push_valid = (haveFirstByte && bytes_valid);
  assign pairs_io_push_payload_data = {firstByte,bytes_payload_data};
  assign bytes_fire = (bytes_valid && bytes_ready);
  assign when_LinkTx_l50 = (! haveFirstByte);
  assign tx_encoder_bytes_valid = ((! tx_sendingFrame) || pairs_io_pop_valid);
  always @(*) begin
    tx_encoder_bytes_payload_data = 8'hbc;
    if(tx_sendingFrame) begin
      tx_encoder_bytes_payload_data = (tx_secondByte ? pairs_io_pop_payload_data[7 : 0] : pairs_io_pop_payload_data[15 : 8]);
    end
  end

  assign tx_encoder_bytes_payload_isK = (! tx_sendingFrame);
  assign pairs_io_pop_ready = ((tx_sendingFrame && tx_secondByte) && tx_encoder_bytes_ready);
  assign tx_encoder_bytes_fire = (tx_encoder_bytes_valid && tx_encoder_bytes_ready);
  assign when_LinkTx_l89 = (8'h7b <= pairs_io_popOccupancy);
  assign tx_encoder_symbols_ready = ((! tx_secondSymbol) || words_ready);
  assign words_valid = (tx_secondSymbol && tx_encoder_symbols_valid);
  assign words_payload = {tx_firstSymbol,tx_encoder_symbols_payload};
  assign tx_encoder_symbols_fire = (tx_encoder_symbols_valid && tx_encoder_symbols_ready);
  assign when_LinkTx_l109 = (! tx_secondSymbol);
  always @(posedge clk) begin
    if(reset) begin
      firstByte <= 8'h0;
      haveFirstByte <= 1'b0;
    end else begin
      if(bytes_fire) begin
        if(when_LinkTx_l50) begin
          firstByte <= bytes_payload_data;
        end
        haveFirstByte <= (! haveFirstByte);
      end
    end
  end

  always @(posedge txClk) begin
    if(txReset) begin
      tx_sendingFrame <= 1'b0;
      tx_secondByte <= 1'b0;
      tx_firstSymbol <= 10'h0;
      tx_secondSymbol <= 1'b0;
    end else begin
      if(tx_encoder_bytes_fire) begin
        tx_secondByte <= (! tx_secondByte);
        if(tx_secondByte) begin
          if(tx_sendingFrame) begin
            if(pairs_io_pop_payload_last) begin
              tx_sendingFrame <= 1'b0;
            end
          end else begin
            if(when_LinkTx_l89) begin
              tx_sendingFrame <= 1'b1;
            end
          end
        end
      end
      if(tx_encoder_symbols_fire) begin
        if(when_LinkTx_l109) begin
          tx_firstSymbol <= tx_encoder_symbols_payload;
        end
        tx_secondSymbol <= (! tx_secondSymbol);
      end
    end
  end


endmodule
