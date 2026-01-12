`timescale 1ns/1ps

interface wb_if(
    input logic clk,
    input logic rst
);

  // Wishbone signals
  logic       cyc;
  logic       stb;
  logic [2:0] adr;
  logic       we;
  logic [7:0] dat_i;
  logic [7:0] dat_o;
  logic       ack;
  logic       inta;

  // Clocking block for driver
  clocking cb_driver @(posedge clk);
    output cyc, stb, adr, we, dat_i;
    input  dat_o, ack, inta;
  endclocking

  // Clocking block for monitor
  clocking cb_monitor @(posedge clk);
    input cyc, stb, adr, we, dat_i, dat_o, ack, inta;
  endclocking

  // Modports (only signals, not clocking blocks)
  modport drv (input clk, rst, output cyc, stb, adr, we, dat_i, input dat_o, ack, inta);
  modport mon (input clk, rst, input cyc, stb, adr, we, dat_i, dat_o, ack, inta);

endinterface : wb_if
