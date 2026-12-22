// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : DigitalReadout
// Git hash  : 0c2cd1765ec87bb542e7dc0a5e8ff514c3dceeb9

`timescale 1ns/1ps 
module DigitalReadout (
  input  wire          start_valid,
  output wire          start_ready,
  input  wire          abort,
  output wire          captureActive,
  output wire          captureError,
  output wire          buffersFull,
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
  output wire          bytes_valid,
  input  wire          bytes_ready,
  output wire [7:0]    bytes_payload_data,
  output wire          bytes_payload_last,
  input  wire          clk,
  input  wire          reset
);

  wire                frameStore_1_start_ready;
  wire                frameStore_1_captureActive;
  wire                frameStore_1_captureError;
  wire                frameStore_1_bothFull;
  wire                frameStore_1_groups_0_ready;
  wire                frameStore_1_groups_1_ready;
  wire                frameStore_1_groups_2_ready;
  wire                frameStore_1_groups_3_ready;
  wire                frameStore_1_groups_4_ready;
  wire                frameStore_1_groups_5_ready;
  wire                frameStore_1_groups_6_ready;
  wire                frameStore_1_groups_7_ready;
  wire                frameStore_1_groups_8_ready;
  wire                frameStore_1_groups_9_ready;
  wire                frameStore_1_sample_valid;
  wire       [15:0]   frameStore_1_sample_payload_data;
  wire                frameStore_1_sample_payload_last;
  wire                framer_sample_ready;
  wire                framer_bytes_valid;
  wire       [7:0]    framer_bytes_payload_data;
  wire                framer_bytes_payload_last;

  FrameStore frameStore_1 (
    .start_valid              (start_valid                           ), //i
    .start_ready              (frameStore_1_start_ready              ), //o
    .abort                    (abort                                 ), //i
    .captureActive            (frameStore_1_captureActive            ), //o
    .captureError             (frameStore_1_captureError             ), //o
    .bothFull                 (frameStore_1_bothFull                 ), //o
    .groups_0_valid           (groups_0_valid                        ), //i
    .groups_0_ready           (frameStore_1_groups_0_ready           ), //o
    .groups_0_payload_channel (groups_0_payload_channel[3:0]         ), //i
    .groups_0_payload_adc     (groups_0_payload_adc[11:0]            ), //i
    .groups_0_payload_gain    (groups_0_payload_gain                 ), //i
    .groups_1_valid           (groups_1_valid                        ), //i
    .groups_1_ready           (frameStore_1_groups_1_ready           ), //o
    .groups_1_payload_channel (groups_1_payload_channel[3:0]         ), //i
    .groups_1_payload_adc     (groups_1_payload_adc[11:0]            ), //i
    .groups_1_payload_gain    (groups_1_payload_gain                 ), //i
    .groups_2_valid           (groups_2_valid                        ), //i
    .groups_2_ready           (frameStore_1_groups_2_ready           ), //o
    .groups_2_payload_channel (groups_2_payload_channel[3:0]         ), //i
    .groups_2_payload_adc     (groups_2_payload_adc[11:0]            ), //i
    .groups_2_payload_gain    (groups_2_payload_gain                 ), //i
    .groups_3_valid           (groups_3_valid                        ), //i
    .groups_3_ready           (frameStore_1_groups_3_ready           ), //o
    .groups_3_payload_channel (groups_3_payload_channel[3:0]         ), //i
    .groups_3_payload_adc     (groups_3_payload_adc[11:0]            ), //i
    .groups_3_payload_gain    (groups_3_payload_gain                 ), //i
    .groups_4_valid           (groups_4_valid                        ), //i
    .groups_4_ready           (frameStore_1_groups_4_ready           ), //o
    .groups_4_payload_channel (groups_4_payload_channel[3:0]         ), //i
    .groups_4_payload_adc     (groups_4_payload_adc[11:0]            ), //i
    .groups_4_payload_gain    (groups_4_payload_gain                 ), //i
    .groups_5_valid           (groups_5_valid                        ), //i
    .groups_5_ready           (frameStore_1_groups_5_ready           ), //o
    .groups_5_payload_channel (groups_5_payload_channel[3:0]         ), //i
    .groups_5_payload_adc     (groups_5_payload_adc[11:0]            ), //i
    .groups_5_payload_gain    (groups_5_payload_gain                 ), //i
    .groups_6_valid           (groups_6_valid                        ), //i
    .groups_6_ready           (frameStore_1_groups_6_ready           ), //o
    .groups_6_payload_channel (groups_6_payload_channel[3:0]         ), //i
    .groups_6_payload_adc     (groups_6_payload_adc[11:0]            ), //i
    .groups_6_payload_gain    (groups_6_payload_gain                 ), //i
    .groups_7_valid           (groups_7_valid                        ), //i
    .groups_7_ready           (frameStore_1_groups_7_ready           ), //o
    .groups_7_payload_channel (groups_7_payload_channel[3:0]         ), //i
    .groups_7_payload_adc     (groups_7_payload_adc[11:0]            ), //i
    .groups_7_payload_gain    (groups_7_payload_gain                 ), //i
    .groups_8_valid           (groups_8_valid                        ), //i
    .groups_8_ready           (frameStore_1_groups_8_ready           ), //o
    .groups_8_payload_channel (groups_8_payload_channel[3:0]         ), //i
    .groups_8_payload_adc     (groups_8_payload_adc[11:0]            ), //i
    .groups_8_payload_gain    (groups_8_payload_gain                 ), //i
    .groups_9_valid           (groups_9_valid                        ), //i
    .groups_9_ready           (frameStore_1_groups_9_ready           ), //o
    .groups_9_payload_channel (groups_9_payload_channel[3:0]         ), //i
    .groups_9_payload_adc     (groups_9_payload_adc[11:0]            ), //i
    .groups_9_payload_gain    (groups_9_payload_gain                 ), //i
    .sample_valid             (frameStore_1_sample_valid             ), //o
    .sample_ready             (framer_sample_ready                   ), //i
    .sample_payload_data      (frameStore_1_sample_payload_data[15:0]), //o
    .sample_payload_last      (frameStore_1_sample_payload_last      ), //o
    .clk                      (clk                                   ), //i
    .reset                    (reset                                 )  //i
  );
  PacketFramer framer (
    .sample_valid        (frameStore_1_sample_valid             ), //i
    .sample_ready        (framer_sample_ready                   ), //o
    .sample_payload_data (frameStore_1_sample_payload_data[15:0]), //i
    .sample_payload_last (frameStore_1_sample_payload_last      ), //i
    .bytes_valid         (framer_bytes_valid                    ), //o
    .bytes_ready         (bytes_ready                           ), //i
    .bytes_payload_data  (framer_bytes_payload_data[7:0]        ), //o
    .bytes_payload_last  (framer_bytes_payload_last             ), //o
    .clk                 (clk                                   ), //i
    .reset               (reset                                 )  //i
  );
  assign start_ready = frameStore_1_start_ready;
  assign captureActive = frameStore_1_captureActive;
  assign captureError = frameStore_1_captureError;
  assign buffersFull = frameStore_1_bothFull;
  assign groups_0_ready = frameStore_1_groups_0_ready;
  assign groups_1_ready = frameStore_1_groups_1_ready;
  assign groups_2_ready = frameStore_1_groups_2_ready;
  assign groups_3_ready = frameStore_1_groups_3_ready;
  assign groups_4_ready = frameStore_1_groups_4_ready;
  assign groups_5_ready = frameStore_1_groups_5_ready;
  assign groups_6_ready = frameStore_1_groups_6_ready;
  assign groups_7_ready = frameStore_1_groups_7_ready;
  assign groups_8_ready = frameStore_1_groups_8_ready;
  assign groups_9_ready = frameStore_1_groups_9_ready;
  assign bytes_valid = framer_bytes_valid;
  assign bytes_payload_data = framer_bytes_payload_data;
  assign bytes_payload_last = framer_bytes_payload_last;

endmodule
