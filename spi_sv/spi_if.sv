`timescale 1ns/1ps


interface spi_if #(parameter SS_WIDTH = 1)(input logic clk, input logic rst);

  // Raw signals for DUT connection
  logic sck;
  logic [SS_WIDTH-1:0] ss;
  logic mosi;
  logic miso;

  // Clocking block for driver (used by UVC driver)
  clocking cb_driver @(posedge clk);
    output sck, ss, mosi;
    input  miso;
  endclocking

  // Clocking block for monitor (used by UVC monitor)
  clocking cb_monitor @(posedge clk);
    input sck, ss, mosi, miso;
  endclocking

  // Correct modports
  modport drv (clk, rst, cb_driver);   // driver uses clocking block
  modport mon (clk, rst, cb_monitor);  // monitor uses clocking block

endinterface






