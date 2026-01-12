`timescale 1ns/1ps

module hw_top;

  // Clock and reset
  logic clk;
  logic reset;

  // SPI interface instance
  spi_if #(1) spi_vif(.clk(clk), .rst(reset));

  // Simple clock generation
  initial clk = 0;
  always #5 clk = ~clk; // 100 MHz

  // Reset generation
  initial begin
    reset = 1;
    #20 reset = 0;
  end

  // DUT instance
  simple_spi dut (
    .clk_i(clk),
    .rst_i(reset),

    // Connect to raw interface signals (NOT clocking block)
    .sck_o(spi_vif.sck),
    .ss_o(spi_vif.ss),
    .mosi_o(spi_vif.mosi),
    .miso_i(spi_vif.miso),

    // WISHBONE signals or other DUT ports can be hard-coded for now
    .cyc_i(1'b0),
    .stb_i(1'b0),
    .adr_i(3'b0),
    .we_i(1'b0),
    .dat_i(8'b0),
    .dat_o(),
    .ack_o(),
    .inta_o()
  );

endmodule
