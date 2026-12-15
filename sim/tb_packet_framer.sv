`timescale 1ns/1ps

module tb_packet_framer;
  logic        clk = 0;
  logic        reset = 1;
  logic        sample_valid;
  wire         sample_ready;
  logic [15:0] sample_payload_data;
  logic        sample_payload_last;
  wire         bytes_valid;
  logic        bytes_ready;
  wire  [7:0]  bytes_payload_data;
  wire         bytes_payload_last;

  logic [7:0] captured [0:245];
  logic       captured_last [0:245];
  integer     out_count = 0;

  always #5 clk = ~clk;

  PacketFramer dut (
    .sample_valid         (sample_valid),
    .sample_ready         (sample_ready),
    .sample_payload_data  (sample_payload_data),
    .sample_payload_last  (sample_payload_last),
    .bytes_valid          (bytes_valid),
    .bytes_ready          (bytes_ready),
    .bytes_payload_data   (bytes_payload_data),
    .bytes_payload_last   (bytes_payload_last),
    .clk                  (clk),
    .reset                (reset)
  );

  function automatic logic [15:0] crc_update(
    input logic [15:0] crc_in,
    input logic [7:0]  data
  );
    logic [15:0] c;
    logic        feedback;
    integer      bit_index;
    begin
      c = crc_in;
      for (bit_index = 7; bit_index >= 0; bit_index = bit_index - 1) begin
        feedback = c[15] ^ data[bit_index];
        c = {c[14:0], 1'b0} ^ (feedback ? 16'h1021 : 16'h0000);
      end
      crc_update = c;
    end
  endfunction

  initial begin
    sample_valid        = 1'b0;
    sample_payload_data = 16'h0000;
    sample_payload_last = 1'b0;
    bytes_ready         = 1'b1;

    repeat (4) @(posedge clk);
    @(negedge clk);
    reset = 1'b0;

    fork
      begin : drive_samples
        integer i;
        for (i = 0; i < 120; i = i + 1) begin
          @(negedge clk);
          sample_valid        = 1'b1;
          sample_payload_data = 16'hA000 + i[15:0];
          sample_payload_last = (i == 119);
          do @(posedge clk); while (!sample_ready);
        end
        @(negedge clk);
        sample_valid        = 1'b0;
        sample_payload_last = 1'b0;
      end
      begin : capture_bytes
        while (out_count < 246) begin
          @(posedge clk);
          if (!reset && bytes_valid && bytes_ready) begin
            captured[out_count]      = bytes_payload_data;
            captured_last[out_count] = bytes_payload_last;
            out_count                = out_count + 1;
          end
        end
      end
    join

    if (captured[0] !== 8'hBC || captured[1] !== 8'hBC) begin
      $fatal(1, "FAIL: bad frame header %02h %02h", captured[0], captured[1]);
    end
    for (int i = 0; i < 120; i++) begin
      logic [15:0] expected_sample;
      expected_sample = 16'hA000 + i[15:0];
      if (captured[2 + 2*i] !== expected_sample[15:8] ||
          captured[3 + 2*i] !== expected_sample[7:0]) begin
        $fatal(1, "FAIL: sample %0d mismatch", i);
      end
    end
    if (captured[242] !== 8'h3C || captured[243] !== 8'h3C) begin
      $fatal(1, "FAIL: bad frame tail %02h %02h", captured[242], captured[243]);
    end
    for (int i = 0; i < 246; i++) begin
      if (captured_last[i] !== (i == 245)) begin
        $fatal(1, "FAIL: last flag wrong at byte %0d", i);
      end
    end

    begin
      logic [15:0] expected_crc;
      expected_crc = 16'hFFFF;
      for (int i = 0; i < 244; i++) begin
        expected_crc = crc_update(expected_crc, captured[i]);
      end
      if ({captured[244], captured[245]} !== expected_crc) begin
        $fatal(1, "FAIL: CRC expected %04h got %04h",
               expected_crc, {captured[244], captured[245]});
      end
      $display("PASS: PacketFramer produced 246 bytes with CRC-16/CCITT-FALSE %04h",
               expected_crc);
    end
    $finish;
  end
endmodule
