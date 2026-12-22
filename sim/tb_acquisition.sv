`timescale 1ns/1ps

// 采集独立仿真。用外部引脚判定状态，避免依赖综合器给状态机分配的编码。
module tb_acquisition;
  logic clk = 0, reset = 1, trigger = 0, cancel = 0, fault = 0;
  logic available = 0, cleared = 0, accept = 0;
  logic [15:0] watchdog = 8;
  logic [9:0] valid = 0, sink = '1;
  wire [9:0] ready, out_valid, gain;
  wire [11:0] adc [0:9];
  wire [3:0] slot [0:9];
  wire [3:0] channel;
  wire busy, flush, timeout_flag, abort_frame, can_trigger, start, request;
  wire afe_reset, integrate, hold_sample;
  always #5 clk = ~clk;
  initial #100000 $fatal(1, "FAIL: acquisition watchdog");

  Acquisition dut(
    .clk(clk), .reset(reset), .enable(1'b1), .trigger_valid(trigger), .trigger_ready(can_trigger),
    .cancel(cancel), .captureError(fault), .captureStart_valid(start), .captureStart_ready(available),
    .captureAbort(abort_frame), .flush(flush), .flushDone(cleared), .busy(busy), .timeout(timeout_flag),
    .integrationCycles(16'd3), .resetWidthCycles(16'd2), .settleCycles(16'd2), .watchdogCycles(watchdog),
    .afeReset(afe_reset), .integrate(integrate), .sampleHold(hold_sample), .scanChannel(channel),
    .gainMasks_0(12'hAAA), .results_0_valid(valid[0]), .results_0_ready(ready[0]),
    .results_0_payload(12'd0 + {8'b0, channel}), .groups_0_valid(out_valid[0]),
    .groups_0_ready(sink[0]), .groups_0_payload_adc(adc[0]),
    .groups_0_payload_channel(slot[0]), .groups_0_payload_gain(gain[0]),
    .gainMasks_1(12'hAAA), .results_1_valid(valid[1]), .results_1_ready(ready[1]),
    .results_1_payload(12'd100 + {8'b0, channel}), .groups_1_valid(out_valid[1]),
    .groups_1_ready(sink[1]), .groups_1_payload_adc(adc[1]),
    .groups_1_payload_channel(slot[1]), .groups_1_payload_gain(gain[1]),
    .gainMasks_2(12'hAAA), .results_2_valid(valid[2]), .results_2_ready(ready[2]),
    .results_2_payload(12'd200 + {8'b0, channel}), .groups_2_valid(out_valid[2]),
    .groups_2_ready(sink[2]), .groups_2_payload_adc(adc[2]),
    .groups_2_payload_channel(slot[2]), .groups_2_payload_gain(gain[2]),
    .gainMasks_3(12'hAAA), .results_3_valid(valid[3]), .results_3_ready(ready[3]),
    .results_3_payload(12'd300 + {8'b0, channel}), .groups_3_valid(out_valid[3]),
    .groups_3_ready(sink[3]), .groups_3_payload_adc(adc[3]),
    .groups_3_payload_channel(slot[3]), .groups_3_payload_gain(gain[3]),
    .gainMasks_4(12'hAAA), .results_4_valid(valid[4]), .results_4_ready(ready[4]),
    .results_4_payload(12'd400 + {8'b0, channel}), .groups_4_valid(out_valid[4]),
    .groups_4_ready(sink[4]), .groups_4_payload_adc(adc[4]),
    .groups_4_payload_channel(slot[4]), .groups_4_payload_gain(gain[4]),
    .gainMasks_5(12'hAAA), .results_5_valid(valid[5]), .results_5_ready(ready[5]),
    .results_5_payload(12'd500 + {8'b0, channel}), .groups_5_valid(out_valid[5]),
    .groups_5_ready(sink[5]), .groups_5_payload_adc(adc[5]),
    .groups_5_payload_channel(slot[5]), .groups_5_payload_gain(gain[5]),
    .gainMasks_6(12'hAAA), .results_6_valid(valid[6]), .results_6_ready(ready[6]),
    .results_6_payload(12'd600 + {8'b0, channel}), .groups_6_valid(out_valid[6]),
    .groups_6_ready(sink[6]), .groups_6_payload_adc(adc[6]),
    .groups_6_payload_channel(slot[6]), .groups_6_payload_gain(gain[6]),
    .gainMasks_7(12'hAAA), .results_7_valid(valid[7]), .results_7_ready(ready[7]),
    .results_7_payload(12'd700 + {8'b0, channel}), .groups_7_valid(out_valid[7]),
    .groups_7_ready(sink[7]), .groups_7_payload_adc(adc[7]),
    .groups_7_payload_channel(slot[7]), .groups_7_payload_gain(gain[7]),
    .gainMasks_8(12'hAAA), .results_8_valid(valid[8]), .results_8_ready(ready[8]),
    .results_8_payload(12'd800 + {8'b0, channel}), .groups_8_valid(out_valid[8]),
    .groups_8_ready(sink[8]), .groups_8_payload_adc(adc[8]),
    .groups_8_payload_channel(slot[8]), .groups_8_payload_gain(gain[8]),
    .gainMasks_9(12'hAAA), .results_9_valid(valid[9]), .results_9_ready(ready[9]),
    .results_9_payload(12'd900 + {8'b0, channel}), .groups_9_valid(out_valid[9]),
    .groups_9_ready(sink[9]), .groups_9_payload_adc(adc[9]),
    .groups_9_payload_channel(slot[9]), .groups_9_payload_gain(gain[9]),
    .convert_valid(request), .convert_ready(accept)
  );

  task automatic begin_frame;
    trigger = 1;
    available = 0;
    repeat (3) begin
      @(posedge clk);
      if (!start || can_trigger || busy) $fatal(1, "FAIL: no bank");
    end
    @(negedge clk);
    available = 1;
    @(posedge clk);
    if (!start || !can_trigger) $fatal(1, "FAIL: reservation");
    @(negedge clk);
    trigger = 0;
    repeat (2) begin
      if (!afe_reset || !busy || integrate) $fatal(1, "FAIL: reset width");
      @(negedge clk);
    end
    repeat (3) begin
      if (!integrate || afe_reset || hold_sample) $fatal(1, "FAIL: integration");
      @(negedge clk);
    end
  endtask

  task automatic wait_mux;
    repeat (2) begin
      if (!hold_sample || integrate || request) $fatal(1, "FAIL: settle");
      @(negedge clk);
    end
    if (!request || !hold_sample) $fatal(1, "FAIL: conversion");
  endtask

  // 暂不确认清理，确保旧转换在清理期间不能被采纳。
  task automatic recover(input bit timed_out);
    cleared = 0;
    #1;
    if (!abort_frame || request || hold_sample) $fatal(1, "FAIL: abort");
    @(negedge clk);
    cancel = 0;
    fault = 0;
    valid = '1;
    if (!flush || !busy || timeout_flag !== timed_out) $fatal(1, "FAIL: fault cause");
    repeat (3) begin
      @(negedge clk);
      if (!flush || can_trigger || timeout_flag || |ready || |out_valid) $fatal(1, "FAIL: stale ADC");
    end
    cleared = 1;
    valid = 0;
    @(negedge clk);
    if (busy || flush) $fatal(1, "FAIL: recovery");
  endtask

  initial begin
    repeat (5) @(negedge clk);
    reset = 0;
    @(negedge clk);
    if (!flush || !busy) $fatal(1, "FAIL: initial flush");
    cleared = 1;
    @(negedge clk);
    // 请求未获接受、少一路结果、主动取消、缓存错误依次注入。
    begin_frame();
    wait_mux();
    repeat (8) @(negedge clk);
    recover(1);
    begin_frame();
    wait_mux();
    accept = 1;
    @(negedge clk);
    valid = 10'h1FF;
    repeat (7) @(negedge clk);
    if (channel != 0) $fatal(1, "FAIL: advanced before group 9");
    recover(1);
    begin_frame();
    cancel = 1;
    recover(0);
    begin_frame();
    wait_mux();
    fault = 1;
    recover(0);

    // 完整一帧逐组错峰返回。最后一组再暂停两个时钟，核验载荷和握手。
    watchdog = 16'd32;
    begin_frame();
    for (int ch = 0; ch < 12; ch++) begin
      wait_mux();
      @(negedge clk);
      sink = 10'h1FF;
      for (int g = 0; g < 10; g++) begin
        valid = 10'b1 << g;
        if (!ready[g] || channel !== ch[3:0]) $fatal(1, "FAIL: ADC ready");
        @(negedge clk);
        if (ready[g] || out_valid !== valid || adc[g] !== 12'(100*g+ch) ||
            gain[g] !== ch[0] || slot[g] !== ch[3:0]) $fatal(1, "FAIL: sample %d %d", ch, g);
      end
      valid = 0;
      repeat (2) begin
        @(negedge clk);
        if (!out_valid[9] || adc[9] !== 12'(900+ch) || channel !== ch[3:0]) $fatal(1, "FAIL: stalled");
      end
      sink = '1;
      @(negedge clk);
    end
    if (busy || flush || timeout_flag) $fatal(1, "FAIL: frame completion");
    $display("PASS: acquisition 7 phases, 2 timeouts, cancel/error, flush recovery, 120 staggered ADC results");
    $finish;
  end
endmodule
