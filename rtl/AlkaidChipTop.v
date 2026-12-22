// Generator : SpinalHDL v1.12.3    git head : 591e64062329e5e2e2b81f4d52422948053edb97
// Component : AlkaidChipTop
// Git hash  : 0c2cd1765ec87bb542e7dc0a5e8ff514c3dceeb9

`timescale 1ns/1ps 
module AlkaidChipTop (
  input  wire          spiSclk,
  input  wire          spiMosi,
  input  wire          spiCsN,
  output wire          spiMiso,
  output wire          spiMisoEnable,
  input  wire          txClk,
  input  wire          txReset,
  input  wire          externalTrigger_valid,
  output wire          externalTrigger_ready,
  input  wire          cancel,
  output wire          afeReset,
  output wire          integrate,
  output wire          sampleHold,
  output wire [3:0]    scanChannel,
  output wire          convert_valid,
  input  wire          convert_ready,
  input  wire          flushDone,
  output wire [11:0]   afeGainMasks_0,
  output wire [11:0]   afeGainMasks_1,
  output wire [11:0]   afeGainMasks_2,
  output wire [11:0]   afeGainMasks_3,
  output wire [11:0]   afeGainMasks_4,
  output wire [11:0]   afeGainMasks_5,
  output wire [11:0]   afeGainMasks_6,
  output wire [11:0]   afeGainMasks_7,
  output wire [11:0]   afeGainMasks_8,
  output wire [11:0]   afeGainMasks_9,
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
  output wire          biasEnable,
  input  wire          adcResults_0_valid,
  output wire          adcResults_0_ready,
  input  wire [11:0]   adcResults_0_payload,
  input  wire          adcResults_1_valid,
  output wire          adcResults_1_ready,
  input  wire [11:0]   adcResults_1_payload,
  input  wire          adcResults_2_valid,
  output wire          adcResults_2_ready,
  input  wire [11:0]   adcResults_2_payload,
  input  wire          adcResults_3_valid,
  output wire          adcResults_3_ready,
  input  wire [11:0]   adcResults_3_payload,
  input  wire          adcResults_4_valid,
  output wire          adcResults_4_ready,
  input  wire [11:0]   adcResults_4_payload,
  input  wire          adcResults_5_valid,
  output wire          adcResults_5_ready,
  input  wire [11:0]   adcResults_5_payload,
  input  wire          adcResults_6_valid,
  output wire          adcResults_6_ready,
  input  wire [11:0]   adcResults_6_payload,
  input  wire          adcResults_7_valid,
  output wire          adcResults_7_ready,
  input  wire [11:0]   adcResults_7_payload,
  input  wire          adcResults_8_valid,
  output wire          adcResults_8_ready,
  input  wire [11:0]   adcResults_8_payload,
  input  wire          adcResults_9_valid,
  output wire          adcResults_9_ready,
  input  wire [11:0]   adcResults_9_payload,
  output wire          busy,
  output wire          timeout,
  output wire          captureError,
  output wire          flush,
  output wire          serialValid,
  output wire          serialBit,
  output wire          endOfWord,
  input  wire          clk,
  input  wire          reset
);

  wire                config_1_spiError;
  wire                config_1_softTrigger_ready;
  wire                acquisition_1_trigger_valid;
  wire                acquisition_1_cancel;
  wire                acquisition_1_enable;
  wire                spiTransport_1_miso;
  wire                spiTransport_1_misoEnable;
  wire                spiTransport_1_rx_valid;
  wire       [7:0]    spiTransport_1_rx_payload;
  wire                spiTransport_1_rxOverflow;
  wire                spiTransport_1_tx_ready;
  wire                spiTransport_1_txUnderflow;
  wire                spiTransport_1_selected;
  wire                spiTransport_1_transactionStart;
  wire                spiTransport_1_transactionEnd;
  wire                spiTransport_1_partialByte;
  wire                spiProtocol_rxAccept;
  wire                spiProtocol_tx_valid;
  wire       [7:0]    spiProtocol_tx_payload;
  wire                spiProtocol_frameError;
  wire       [7:0]    spiProtocol_readAddress;
  wire                spiProtocol_configRequest_valid;
  wire                spiProtocol_configRequest_payload_write;
  wire       [7:0]    spiProtocol_configRequest_payload_address;
  wire       [15:0]   spiProtocol_configRequest_payload_data;
  wire                config_1_request_ready;
  wire       [15:0]   config_1_readData;
  wire                config_1_committing;
  wire                config_1_softTrigger_valid;
  wire                config_1_cancelPulse;
  wire                config_1_acquisitionEnable;
  wire                config_1_biasEnable;
  wire       [15:0]   config_1_integrationCycles;
  wire       [15:0]   config_1_settleCycles;
  wire       [15:0]   config_1_watchdogCycles;
  wire       [15:0]   config_1_resetWidthCycles;
  wire       [11:0]   config_1_gainMasks_0;
  wire       [11:0]   config_1_gainMasks_1;
  wire       [11:0]   config_1_gainMasks_2;
  wire       [11:0]   config_1_gainMasks_3;
  wire       [11:0]   config_1_gainMasks_4;
  wire       [11:0]   config_1_gainMasks_5;
  wire       [11:0]   config_1_gainMasks_6;
  wire       [11:0]   config_1_gainMasks_7;
  wire       [11:0]   config_1_gainMasks_8;
  wire       [11:0]   config_1_gainMasks_9;
  wire       [9:0]    config_1_globalBias;
  wire       [9:0]    config_1_groupBias_0;
  wire       [9:0]    config_1_groupBias_1;
  wire       [9:0]    config_1_groupBias_2;
  wire       [9:0]    config_1_groupBias_3;
  wire       [9:0]    config_1_groupBias_4;
  wire       [9:0]    config_1_groupBias_5;
  wire       [9:0]    config_1_groupBias_6;
  wire       [9:0]    config_1_groupBias_7;
  wire       [9:0]    config_1_groupBias_8;
  wire       [9:0]    config_1_groupBias_9;
  wire       [7:0]    config_1_statusByte;
  wire       [15:0]   config_1_statusWord;
  wire                acquisition_1_trigger_ready;
  wire                acquisition_1_captureStart_valid;
  wire                acquisition_1_captureAbort;
  wire                acquisition_1_afeReset;
  wire                acquisition_1_integrate;
  wire                acquisition_1_sampleHold;
  wire       [3:0]    acquisition_1_scanChannel;
  wire                acquisition_1_convert_valid;
  wire                acquisition_1_results_0_ready;
  wire                acquisition_1_results_1_ready;
  wire                acquisition_1_results_2_ready;
  wire                acquisition_1_results_3_ready;
  wire                acquisition_1_results_4_ready;
  wire                acquisition_1_results_5_ready;
  wire                acquisition_1_results_6_ready;
  wire                acquisition_1_results_7_ready;
  wire                acquisition_1_results_8_ready;
  wire                acquisition_1_results_9_ready;
  wire                acquisition_1_groups_0_valid;
  wire       [3:0]    acquisition_1_groups_0_payload_channel;
  wire       [11:0]   acquisition_1_groups_0_payload_adc;
  wire                acquisition_1_groups_0_payload_gain;
  wire                acquisition_1_groups_1_valid;
  wire       [3:0]    acquisition_1_groups_1_payload_channel;
  wire       [11:0]   acquisition_1_groups_1_payload_adc;
  wire                acquisition_1_groups_1_payload_gain;
  wire                acquisition_1_groups_2_valid;
  wire       [3:0]    acquisition_1_groups_2_payload_channel;
  wire       [11:0]   acquisition_1_groups_2_payload_adc;
  wire                acquisition_1_groups_2_payload_gain;
  wire                acquisition_1_groups_3_valid;
  wire       [3:0]    acquisition_1_groups_3_payload_channel;
  wire       [11:0]   acquisition_1_groups_3_payload_adc;
  wire                acquisition_1_groups_3_payload_gain;
  wire                acquisition_1_groups_4_valid;
  wire       [3:0]    acquisition_1_groups_4_payload_channel;
  wire       [11:0]   acquisition_1_groups_4_payload_adc;
  wire                acquisition_1_groups_4_payload_gain;
  wire                acquisition_1_groups_5_valid;
  wire       [3:0]    acquisition_1_groups_5_payload_channel;
  wire       [11:0]   acquisition_1_groups_5_payload_adc;
  wire                acquisition_1_groups_5_payload_gain;
  wire                acquisition_1_groups_6_valid;
  wire       [3:0]    acquisition_1_groups_6_payload_channel;
  wire       [11:0]   acquisition_1_groups_6_payload_adc;
  wire                acquisition_1_groups_6_payload_gain;
  wire                acquisition_1_groups_7_valid;
  wire       [3:0]    acquisition_1_groups_7_payload_channel;
  wire       [11:0]   acquisition_1_groups_7_payload_adc;
  wire                acquisition_1_groups_7_payload_gain;
  wire                acquisition_1_groups_8_valid;
  wire       [3:0]    acquisition_1_groups_8_payload_channel;
  wire       [11:0]   acquisition_1_groups_8_payload_adc;
  wire                acquisition_1_groups_8_payload_gain;
  wire                acquisition_1_groups_9_valid;
  wire       [3:0]    acquisition_1_groups_9_payload_channel;
  wire       [11:0]   acquisition_1_groups_9_payload_adc;
  wire                acquisition_1_groups_9_payload_gain;
  wire                acquisition_1_flush;
  wire                acquisition_1_busy;
  wire                acquisition_1_timeout;
  wire                readout_start_ready;
  wire                readout_captureActive;
  wire                readout_captureError;
  wire                readout_buffersFull;
  wire                readout_groups_0_ready;
  wire                readout_groups_1_ready;
  wire                readout_groups_2_ready;
  wire                readout_groups_3_ready;
  wire                readout_groups_4_ready;
  wire                readout_groups_5_ready;
  wire                readout_groups_6_ready;
  wire                readout_groups_7_ready;
  wire                readout_groups_8_ready;
  wire                readout_groups_9_ready;
  wire                readout_bytes_valid;
  wire       [7:0]    readout_bytes_payload_data;
  wire                readout_bytes_payload_last;
  wire                linkTx_1_bytes_ready;
  wire                linkTx_1_words_valid;
  wire       [19:0]   linkTx_1_words_payload;
  wire                serializer_core_words_ready;
  wire                serializer_core_serialValid;
  wire                serializer_core_serialBit;
  wire                serializer_core_endOfWord;

  SpiTransport spiTransport_1 (
    .sclk             (spiSclk                        ), //i
    .mosi             (spiMosi                        ), //i
    .csN              (spiCsN                         ), //i
    .miso             (spiTransport_1_miso            ), //o
    .misoEnable       (spiTransport_1_misoEnable      ), //o
    .rx_valid         (spiTransport_1_rx_valid        ), //o
    .rx_payload       (spiTransport_1_rx_payload[7:0] ), //o
    .rxAccept         (spiProtocol_rxAccept           ), //i
    .rxOverflow       (spiTransport_1_rxOverflow      ), //o
    .tx_valid         (spiProtocol_tx_valid           ), //i
    .tx_ready         (spiTransport_1_tx_ready        ), //o
    .tx_payload       (spiProtocol_tx_payload[7:0]    ), //i
    .txUnderflow      (spiTransport_1_txUnderflow     ), //o
    .selected         (spiTransport_1_selected        ), //o
    .transactionStart (spiTransport_1_transactionStart), //o
    .transactionEnd   (spiTransport_1_transactionEnd  ), //o
    .partialByte      (spiTransport_1_partialByte     ), //o
    .clk              (clk                            ), //i
    .reset            (reset                          )  //i
  );
  SpiConfigProtocol spiProtocol (
    .rx_valid                      (spiTransport_1_rx_valid                       ), //i
    .rx_payload                    (spiTransport_1_rx_payload[7:0]                ), //i
    .rxAccept                      (spiProtocol_rxAccept                          ), //o
    .tx_valid                      (spiProtocol_tx_valid                          ), //o
    .tx_ready                      (spiTransport_1_tx_ready                       ), //i
    .tx_payload                    (spiProtocol_tx_payload[7:0]                   ), //o
    .transactionStart              (spiTransport_1_transactionStart               ), //i
    .transactionEnd                (spiTransport_1_transactionEnd                 ), //i
    .partialByte                   (spiTransport_1_partialByte                    ), //i
    .selected                      (spiTransport_1_selected                       ), //i
    .status                        (config_1_statusByte[7:0]                      ), //i
    .frameError                    (spiProtocol_frameError                        ), //o
    .readAddress                   (spiProtocol_readAddress[7:0]                  ), //o
    .readData                      (config_1_readData[15:0]                       ), //i
    .configRequest_valid           (spiProtocol_configRequest_valid               ), //o
    .configRequest_ready           (config_1_request_ready                        ), //i
    .configRequest_payload_write   (spiProtocol_configRequest_payload_write       ), //o
    .configRequest_payload_address (spiProtocol_configRequest_payload_address[7:0]), //o
    .configRequest_payload_data    (spiProtocol_configRequest_payload_data[15:0]  ), //o
    .clk                           (clk                                           ), //i
    .reset                         (reset                                         )  //i
  );
  ConfigRegisters config_1 (
    .request_valid           (spiProtocol_configRequest_valid               ), //i
    .request_ready           (config_1_request_ready                        ), //o
    .request_payload_write   (spiProtocol_configRequest_payload_write       ), //i
    .request_payload_address (spiProtocol_configRequest_payload_address[7:0]), //i
    .request_payload_data    (spiProtocol_configRequest_payload_data[15:0]  ), //i
    .readAddress             (spiProtocol_readAddress[7:0]                  ), //i
    .readData                (config_1_readData[15:0]                       ), //o
    .busy                    (acquisition_1_busy                            ), //i
    .timeout                 (acquisition_1_timeout                         ), //i
    .captureError            (readout_captureError                          ), //i
    .buffersFull             (readout_buffersFull                           ), //i
    .spiError                (config_1_spiError                             ), //i
    .committing              (config_1_committing                           ), //o
    .softTrigger_valid       (config_1_softTrigger_valid                    ), //o
    .softTrigger_ready       (config_1_softTrigger_ready                    ), //i
    .cancelPulse             (config_1_cancelPulse                          ), //o
    .acquisitionEnable       (config_1_acquisitionEnable                    ), //o
    .biasEnable              (config_1_biasEnable                           ), //o
    .integrationCycles       (config_1_integrationCycles[15:0]              ), //o
    .settleCycles            (config_1_settleCycles[15:0]                   ), //o
    .watchdogCycles          (config_1_watchdogCycles[15:0]                 ), //o
    .resetWidthCycles        (config_1_resetWidthCycles[15:0]               ), //o
    .gainMasks_0             (config_1_gainMasks_0[11:0]                    ), //o
    .gainMasks_1             (config_1_gainMasks_1[11:0]                    ), //o
    .gainMasks_2             (config_1_gainMasks_2[11:0]                    ), //o
    .gainMasks_3             (config_1_gainMasks_3[11:0]                    ), //o
    .gainMasks_4             (config_1_gainMasks_4[11:0]                    ), //o
    .gainMasks_5             (config_1_gainMasks_5[11:0]                    ), //o
    .gainMasks_6             (config_1_gainMasks_6[11:0]                    ), //o
    .gainMasks_7             (config_1_gainMasks_7[11:0]                    ), //o
    .gainMasks_8             (config_1_gainMasks_8[11:0]                    ), //o
    .gainMasks_9             (config_1_gainMasks_9[11:0]                    ), //o
    .globalBias              (config_1_globalBias[9:0]                      ), //o
    .groupBias_0             (config_1_groupBias_0[9:0]                     ), //o
    .groupBias_1             (config_1_groupBias_1[9:0]                     ), //o
    .groupBias_2             (config_1_groupBias_2[9:0]                     ), //o
    .groupBias_3             (config_1_groupBias_3[9:0]                     ), //o
    .groupBias_4             (config_1_groupBias_4[9:0]                     ), //o
    .groupBias_5             (config_1_groupBias_5[9:0]                     ), //o
    .groupBias_6             (config_1_groupBias_6[9:0]                     ), //o
    .groupBias_7             (config_1_groupBias_7[9:0]                     ), //o
    .groupBias_8             (config_1_groupBias_8[9:0]                     ), //o
    .groupBias_9             (config_1_groupBias_9[9:0]                     ), //o
    .statusByte              (config_1_statusByte[7:0]                      ), //o
    .statusWord              (config_1_statusWord[15:0]                     ), //o
    .clk                     (clk                                           ), //i
    .reset                   (reset                                         )  //i
  );
  Acquisition acquisition_1 (
    .trigger_valid            (acquisition_1_trigger_valid                ), //i
    .trigger_ready            (acquisition_1_trigger_ready                ), //o
    .cancel                   (acquisition_1_cancel                       ), //i
    .enable                   (acquisition_1_enable                       ), //i
    .integrationCycles        (config_1_integrationCycles[15:0]           ), //i
    .settleCycles             (config_1_settleCycles[15:0]                ), //i
    .watchdogCycles           (config_1_watchdogCycles[15:0]              ), //i
    .resetWidthCycles         (config_1_resetWidthCycles[15:0]            ), //i
    .gainMasks_0              (config_1_gainMasks_0[11:0]                 ), //i
    .gainMasks_1              (config_1_gainMasks_1[11:0]                 ), //i
    .gainMasks_2              (config_1_gainMasks_2[11:0]                 ), //i
    .gainMasks_3              (config_1_gainMasks_3[11:0]                 ), //i
    .gainMasks_4              (config_1_gainMasks_4[11:0]                 ), //i
    .gainMasks_5              (config_1_gainMasks_5[11:0]                 ), //i
    .gainMasks_6              (config_1_gainMasks_6[11:0]                 ), //i
    .gainMasks_7              (config_1_gainMasks_7[11:0]                 ), //i
    .gainMasks_8              (config_1_gainMasks_8[11:0]                 ), //i
    .gainMasks_9              (config_1_gainMasks_9[11:0]                 ), //i
    .captureStart_valid       (acquisition_1_captureStart_valid           ), //o
    .captureStart_ready       (readout_start_ready                        ), //i
    .captureAbort             (acquisition_1_captureAbort                 ), //o
    .captureError             (readout_captureError                       ), //i
    .afeReset                 (acquisition_1_afeReset                     ), //o
    .integrate                (acquisition_1_integrate                    ), //o
    .sampleHold               (acquisition_1_sampleHold                   ), //o
    .scanChannel              (acquisition_1_scanChannel[3:0]             ), //o
    .convert_valid            (acquisition_1_convert_valid                ), //o
    .convert_ready            (convert_ready                              ), //i
    .results_0_valid          (adcResults_0_valid                         ), //i
    .results_0_ready          (acquisition_1_results_0_ready              ), //o
    .results_0_payload        (adcResults_0_payload[11:0]                 ), //i
    .results_1_valid          (adcResults_1_valid                         ), //i
    .results_1_ready          (acquisition_1_results_1_ready              ), //o
    .results_1_payload        (adcResults_1_payload[11:0]                 ), //i
    .results_2_valid          (adcResults_2_valid                         ), //i
    .results_2_ready          (acquisition_1_results_2_ready              ), //o
    .results_2_payload        (adcResults_2_payload[11:0]                 ), //i
    .results_3_valid          (adcResults_3_valid                         ), //i
    .results_3_ready          (acquisition_1_results_3_ready              ), //o
    .results_3_payload        (adcResults_3_payload[11:0]                 ), //i
    .results_4_valid          (adcResults_4_valid                         ), //i
    .results_4_ready          (acquisition_1_results_4_ready              ), //o
    .results_4_payload        (adcResults_4_payload[11:0]                 ), //i
    .results_5_valid          (adcResults_5_valid                         ), //i
    .results_5_ready          (acquisition_1_results_5_ready              ), //o
    .results_5_payload        (adcResults_5_payload[11:0]                 ), //i
    .results_6_valid          (adcResults_6_valid                         ), //i
    .results_6_ready          (acquisition_1_results_6_ready              ), //o
    .results_6_payload        (adcResults_6_payload[11:0]                 ), //i
    .results_7_valid          (adcResults_7_valid                         ), //i
    .results_7_ready          (acquisition_1_results_7_ready              ), //o
    .results_7_payload        (adcResults_7_payload[11:0]                 ), //i
    .results_8_valid          (adcResults_8_valid                         ), //i
    .results_8_ready          (acquisition_1_results_8_ready              ), //o
    .results_8_payload        (adcResults_8_payload[11:0]                 ), //i
    .results_9_valid          (adcResults_9_valid                         ), //i
    .results_9_ready          (acquisition_1_results_9_ready              ), //o
    .results_9_payload        (adcResults_9_payload[11:0]                 ), //i
    .groups_0_valid           (acquisition_1_groups_0_valid               ), //o
    .groups_0_ready           (readout_groups_0_ready                     ), //i
    .groups_0_payload_channel (acquisition_1_groups_0_payload_channel[3:0]), //o
    .groups_0_payload_adc     (acquisition_1_groups_0_payload_adc[11:0]   ), //o
    .groups_0_payload_gain    (acquisition_1_groups_0_payload_gain        ), //o
    .groups_1_valid           (acquisition_1_groups_1_valid               ), //o
    .groups_1_ready           (readout_groups_1_ready                     ), //i
    .groups_1_payload_channel (acquisition_1_groups_1_payload_channel[3:0]), //o
    .groups_1_payload_adc     (acquisition_1_groups_1_payload_adc[11:0]   ), //o
    .groups_1_payload_gain    (acquisition_1_groups_1_payload_gain        ), //o
    .groups_2_valid           (acquisition_1_groups_2_valid               ), //o
    .groups_2_ready           (readout_groups_2_ready                     ), //i
    .groups_2_payload_channel (acquisition_1_groups_2_payload_channel[3:0]), //o
    .groups_2_payload_adc     (acquisition_1_groups_2_payload_adc[11:0]   ), //o
    .groups_2_payload_gain    (acquisition_1_groups_2_payload_gain        ), //o
    .groups_3_valid           (acquisition_1_groups_3_valid               ), //o
    .groups_3_ready           (readout_groups_3_ready                     ), //i
    .groups_3_payload_channel (acquisition_1_groups_3_payload_channel[3:0]), //o
    .groups_3_payload_adc     (acquisition_1_groups_3_payload_adc[11:0]   ), //o
    .groups_3_payload_gain    (acquisition_1_groups_3_payload_gain        ), //o
    .groups_4_valid           (acquisition_1_groups_4_valid               ), //o
    .groups_4_ready           (readout_groups_4_ready                     ), //i
    .groups_4_payload_channel (acquisition_1_groups_4_payload_channel[3:0]), //o
    .groups_4_payload_adc     (acquisition_1_groups_4_payload_adc[11:0]   ), //o
    .groups_4_payload_gain    (acquisition_1_groups_4_payload_gain        ), //o
    .groups_5_valid           (acquisition_1_groups_5_valid               ), //o
    .groups_5_ready           (readout_groups_5_ready                     ), //i
    .groups_5_payload_channel (acquisition_1_groups_5_payload_channel[3:0]), //o
    .groups_5_payload_adc     (acquisition_1_groups_5_payload_adc[11:0]   ), //o
    .groups_5_payload_gain    (acquisition_1_groups_5_payload_gain        ), //o
    .groups_6_valid           (acquisition_1_groups_6_valid               ), //o
    .groups_6_ready           (readout_groups_6_ready                     ), //i
    .groups_6_payload_channel (acquisition_1_groups_6_payload_channel[3:0]), //o
    .groups_6_payload_adc     (acquisition_1_groups_6_payload_adc[11:0]   ), //o
    .groups_6_payload_gain    (acquisition_1_groups_6_payload_gain        ), //o
    .groups_7_valid           (acquisition_1_groups_7_valid               ), //o
    .groups_7_ready           (readout_groups_7_ready                     ), //i
    .groups_7_payload_channel (acquisition_1_groups_7_payload_channel[3:0]), //o
    .groups_7_payload_adc     (acquisition_1_groups_7_payload_adc[11:0]   ), //o
    .groups_7_payload_gain    (acquisition_1_groups_7_payload_gain        ), //o
    .groups_8_valid           (acquisition_1_groups_8_valid               ), //o
    .groups_8_ready           (readout_groups_8_ready                     ), //i
    .groups_8_payload_channel (acquisition_1_groups_8_payload_channel[3:0]), //o
    .groups_8_payload_adc     (acquisition_1_groups_8_payload_adc[11:0]   ), //o
    .groups_8_payload_gain    (acquisition_1_groups_8_payload_gain        ), //o
    .groups_9_valid           (acquisition_1_groups_9_valid               ), //o
    .groups_9_ready           (readout_groups_9_ready                     ), //i
    .groups_9_payload_channel (acquisition_1_groups_9_payload_channel[3:0]), //o
    .groups_9_payload_adc     (acquisition_1_groups_9_payload_adc[11:0]   ), //o
    .groups_9_payload_gain    (acquisition_1_groups_9_payload_gain        ), //o
    .flush                    (acquisition_1_flush                        ), //o
    .flushDone                (flushDone                                  ), //i
    .busy                     (acquisition_1_busy                         ), //o
    .timeout                  (acquisition_1_timeout                      ), //o
    .clk                      (clk                                        ), //i
    .reset                    (reset                                      )  //i
  );
  DigitalReadout readout (
    .start_valid              (acquisition_1_captureStart_valid           ), //i
    .start_ready              (readout_start_ready                        ), //o
    .abort                    (acquisition_1_captureAbort                 ), //i
    .captureActive            (readout_captureActive                      ), //o
    .captureError             (readout_captureError                       ), //o
    .buffersFull              (readout_buffersFull                        ), //o
    .groups_0_valid           (acquisition_1_groups_0_valid               ), //i
    .groups_0_ready           (readout_groups_0_ready                     ), //o
    .groups_0_payload_channel (acquisition_1_groups_0_payload_channel[3:0]), //i
    .groups_0_payload_adc     (acquisition_1_groups_0_payload_adc[11:0]   ), //i
    .groups_0_payload_gain    (acquisition_1_groups_0_payload_gain        ), //i
    .groups_1_valid           (acquisition_1_groups_1_valid               ), //i
    .groups_1_ready           (readout_groups_1_ready                     ), //o
    .groups_1_payload_channel (acquisition_1_groups_1_payload_channel[3:0]), //i
    .groups_1_payload_adc     (acquisition_1_groups_1_payload_adc[11:0]   ), //i
    .groups_1_payload_gain    (acquisition_1_groups_1_payload_gain        ), //i
    .groups_2_valid           (acquisition_1_groups_2_valid               ), //i
    .groups_2_ready           (readout_groups_2_ready                     ), //o
    .groups_2_payload_channel (acquisition_1_groups_2_payload_channel[3:0]), //i
    .groups_2_payload_adc     (acquisition_1_groups_2_payload_adc[11:0]   ), //i
    .groups_2_payload_gain    (acquisition_1_groups_2_payload_gain        ), //i
    .groups_3_valid           (acquisition_1_groups_3_valid               ), //i
    .groups_3_ready           (readout_groups_3_ready                     ), //o
    .groups_3_payload_channel (acquisition_1_groups_3_payload_channel[3:0]), //i
    .groups_3_payload_adc     (acquisition_1_groups_3_payload_adc[11:0]   ), //i
    .groups_3_payload_gain    (acquisition_1_groups_3_payload_gain        ), //i
    .groups_4_valid           (acquisition_1_groups_4_valid               ), //i
    .groups_4_ready           (readout_groups_4_ready                     ), //o
    .groups_4_payload_channel (acquisition_1_groups_4_payload_channel[3:0]), //i
    .groups_4_payload_adc     (acquisition_1_groups_4_payload_adc[11:0]   ), //i
    .groups_4_payload_gain    (acquisition_1_groups_4_payload_gain        ), //i
    .groups_5_valid           (acquisition_1_groups_5_valid               ), //i
    .groups_5_ready           (readout_groups_5_ready                     ), //o
    .groups_5_payload_channel (acquisition_1_groups_5_payload_channel[3:0]), //i
    .groups_5_payload_adc     (acquisition_1_groups_5_payload_adc[11:0]   ), //i
    .groups_5_payload_gain    (acquisition_1_groups_5_payload_gain        ), //i
    .groups_6_valid           (acquisition_1_groups_6_valid               ), //i
    .groups_6_ready           (readout_groups_6_ready                     ), //o
    .groups_6_payload_channel (acquisition_1_groups_6_payload_channel[3:0]), //i
    .groups_6_payload_adc     (acquisition_1_groups_6_payload_adc[11:0]   ), //i
    .groups_6_payload_gain    (acquisition_1_groups_6_payload_gain        ), //i
    .groups_7_valid           (acquisition_1_groups_7_valid               ), //i
    .groups_7_ready           (readout_groups_7_ready                     ), //o
    .groups_7_payload_channel (acquisition_1_groups_7_payload_channel[3:0]), //i
    .groups_7_payload_adc     (acquisition_1_groups_7_payload_adc[11:0]   ), //i
    .groups_7_payload_gain    (acquisition_1_groups_7_payload_gain        ), //i
    .groups_8_valid           (acquisition_1_groups_8_valid               ), //i
    .groups_8_ready           (readout_groups_8_ready                     ), //o
    .groups_8_payload_channel (acquisition_1_groups_8_payload_channel[3:0]), //i
    .groups_8_payload_adc     (acquisition_1_groups_8_payload_adc[11:0]   ), //i
    .groups_8_payload_gain    (acquisition_1_groups_8_payload_gain        ), //i
    .groups_9_valid           (acquisition_1_groups_9_valid               ), //i
    .groups_9_ready           (readout_groups_9_ready                     ), //o
    .groups_9_payload_channel (acquisition_1_groups_9_payload_channel[3:0]), //i
    .groups_9_payload_adc     (acquisition_1_groups_9_payload_adc[11:0]   ), //i
    .groups_9_payload_gain    (acquisition_1_groups_9_payload_gain        ), //i
    .bytes_valid              (readout_bytes_valid                        ), //o
    .bytes_ready              (linkTx_1_bytes_ready                       ), //i
    .bytes_payload_data       (readout_bytes_payload_data[7:0]            ), //o
    .bytes_payload_last       (readout_bytes_payload_last                 ), //o
    .clk                      (clk                                        ), //i
    .reset                    (reset                                      )  //i
  );
  LinkTx linkTx_1 (
    .bytes_valid        (readout_bytes_valid            ), //i
    .bytes_ready        (linkTx_1_bytes_ready           ), //o
    .bytes_payload_data (readout_bytes_payload_data[7:0]), //i
    .bytes_payload_last (readout_bytes_payload_last     ), //i
    .txClk              (txClk                          ), //i
    .txReset            (txReset                        ), //i
    .words_valid        (linkTx_1_words_valid           ), //o
    .words_ready        (serializer_core_words_ready    ), //i
    .words_payload      (linkTx_1_words_payload[19:0]   ), //o
    .clk                (clk                            ), //i
    .reset              (reset                          )  //i
  );
  Serializer20 serializer_core (
    .words_valid   (linkTx_1_words_valid        ), //i
    .words_ready   (serializer_core_words_ready ), //o
    .words_payload (linkTx_1_words_payload[19:0]), //i
    .serialValid   (serializer_core_serialValid ), //o
    .serialBit     (serializer_core_serialBit   ), //o
    .endOfWord     (serializer_core_endOfWord   ), //o
    .txClk         (txClk                       ), //i
    .txReset       (txReset                     )  //i
  );
  assign spiMiso = spiTransport_1_miso;
  assign spiMisoEnable = spiTransport_1_misoEnable;
  assign config_1_spiError = ((spiProtocol_frameError || spiTransport_1_rxOverflow) || spiTransport_1_txUnderflow);
  assign acquisition_1_trigger_valid = (externalTrigger_valid || config_1_softTrigger_valid);
  assign externalTrigger_ready = acquisition_1_trigger_ready;
  assign config_1_softTrigger_ready = (acquisition_1_trigger_ready && (! externalTrigger_valid));
  assign acquisition_1_cancel = (cancel || config_1_cancelPulse);
  assign acquisition_1_enable = (config_1_acquisitionEnable && (! config_1_committing));
  assign adcResults_0_ready = acquisition_1_results_0_ready;
  assign adcResults_1_ready = acquisition_1_results_1_ready;
  assign adcResults_2_ready = acquisition_1_results_2_ready;
  assign adcResults_3_ready = acquisition_1_results_3_ready;
  assign adcResults_4_ready = acquisition_1_results_4_ready;
  assign adcResults_5_ready = acquisition_1_results_5_ready;
  assign adcResults_6_ready = acquisition_1_results_6_ready;
  assign adcResults_7_ready = acquisition_1_results_7_ready;
  assign adcResults_8_ready = acquisition_1_results_8_ready;
  assign adcResults_9_ready = acquisition_1_results_9_ready;
  assign serialValid = serializer_core_serialValid;
  assign serialBit = serializer_core_serialBit;
  assign endOfWord = serializer_core_endOfWord;
  assign afeReset = acquisition_1_afeReset;
  assign integrate = acquisition_1_integrate;
  assign sampleHold = acquisition_1_sampleHold;
  assign scanChannel = acquisition_1_scanChannel;
  assign convert_valid = acquisition_1_convert_valid;
  assign flush = acquisition_1_flush;
  assign busy = acquisition_1_busy;
  assign timeout = acquisition_1_timeout;
  assign captureError = readout_captureError;
  assign afeGainMasks_0 = config_1_gainMasks_0;
  assign afeGainMasks_1 = config_1_gainMasks_1;
  assign afeGainMasks_2 = config_1_gainMasks_2;
  assign afeGainMasks_3 = config_1_gainMasks_3;
  assign afeGainMasks_4 = config_1_gainMasks_4;
  assign afeGainMasks_5 = config_1_gainMasks_5;
  assign afeGainMasks_6 = config_1_gainMasks_6;
  assign afeGainMasks_7 = config_1_gainMasks_7;
  assign afeGainMasks_8 = config_1_gainMasks_8;
  assign afeGainMasks_9 = config_1_gainMasks_9;
  assign globalBias = config_1_globalBias;
  assign groupBias_0 = config_1_groupBias_0;
  assign groupBias_1 = config_1_groupBias_1;
  assign groupBias_2 = config_1_groupBias_2;
  assign groupBias_3 = config_1_groupBias_3;
  assign groupBias_4 = config_1_groupBias_4;
  assign groupBias_5 = config_1_groupBias_5;
  assign groupBias_6 = config_1_groupBias_6;
  assign groupBias_7 = config_1_groupBias_7;
  assign groupBias_8 = config_1_groupBias_8;
  assign groupBias_9 = config_1_groupBias_9;
  assign biasEnable = config_1_biasEnable;

endmodule
