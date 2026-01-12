package wb_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  typedef uvm_config_db#(virtual wb_if) wb_vif_config;

  `include "wb_spi_transaction.sv"
  `include "wb_monitor.sv"
  `include "wb_sequencer.sv"
  `include "wb_seqs.sv"
  `include "wb_driver.sv"
  `include "wb_agent.sv"
  `include "wb_environment.sv"

endpackage : wb_pkg
