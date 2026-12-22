`timescale 1ns/1ps

// 物理层单独注入 RX 溢出和 TX 欠载，检查同一片选内下一字节的恢复。
module tb_spi_transport;
  logic clk = 0, reset = 1, sclk = 0, mosi = 0, cs_n = 1;
  logic rx_accept = 0, tx_valid = 0;
  wire oe, miso, overflow, underflow, rx_valid, tx_ready, partial_byte, start, finish;
  wire [7:0] received;
  int over = 0, under = 0, reads = 0, writes = 0, partials = 0, starts = 0, ends = 0;
  always #5 clk = ~clk;
  SpiTransport dut(
    .clk(clk), .reset(reset), .sclk(sclk), .csN(cs_n), .mosi(mosi),
    .miso(miso), .misoEnable(oe), .rxAccept(rx_accept), .rxOverflow(overflow),
    .rx_valid(rx_valid), .rx_payload(received), .tx_valid(tx_valid), .tx_ready(tx_ready),
    .tx_payload(8'hA5), .txUnderflow(underflow), .transactionStart(start),
    .transactionEnd(finish), .partialByte(partial_byte)
  );

  always @(posedge clk) begin
    if (start) starts++;
    if (finish) ends++;
    if (partial_byte) partials++;
    if (overflow) over++;
    if (underflow) under++;
    if (tx_ready) writes++;
    if (rx_valid) begin
      reads++;
      if (received !== 8'hC3) $fatal(1, "FAIL: RX=%h", received);
    end
  end

  initial begin
    logic [7:0] outgoing, incoming;
    repeat (5) @(negedge clk);
    reset = 0;
    cs_n = 0;
    outgoing = 8'hC3;
    for (int b = 0; b < 3; b++) begin
      incoming = 0;
      for (int i = 7; i >= (b == 2 ? 5 : 0); i--) begin
        mosi = outgoing[i];
        repeat (6) @(negedge clk);
        if (!oe) $fatal(1, "FAIL: MISO enable");
        sclk = 1;
        incoming[i] = miso;
        repeat (6) @(negedge clk);
        // 当前字节末位采样完成，下降沿之前准备好下一字节。
        if (i == 0) begin
          tx_valid = 1;
          rx_accept = 1;
        end
        sclk = 0;
      end
      if ((b == 0 && incoming !== 0) || (b == 1 && incoming !== 8'hA5))
        $fatal(1, "FAIL: TX byte=%0d MISO=%h", b, incoming);
    end
    repeat (6) @(negedge clk);
    cs_n = 1;
    repeat (6) @(negedge clk);
    if (oe || over != 1 || under != 1 || reads != 1 || writes != 2 ||
        partials != 1 || starts != 1 || ends != 1) $fatal(1, "FAIL: byte events");
    $display("PASS: SPI transport overflow/underflow, zero fill, same-CS recovery and 3-bit partial");
    $finish;
  end
endmodule
