class wb_driver extends uvm_driver #(wb_spi_transaction);

  `uvm_component_utils(wb_driver)

  // Virtual interface handle
  virtual wb_if vif;

  // Constructor
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // Build phase: get virtual interface from UVM config DB
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual wb_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "WB virtual interface not set for driver");
  endfunction

  // Run phase: blocking driver
  virtual task run_phase(uvm_phase phase);
    wb_spi_transaction req;

    forever begin
      // Get next item from sequencer
      seq_item_port.get_next_item(req);

      // Send transaction to DUT
      send_to_dut(req);

      // Inform sequencer that transaction is done
      seq_item_port.item_done();
    end
  endtask

  // Task to drive a WB transaction (blocking)
  virtual task send_to_dut(wb_spi_transaction req);
    `uvm_info(get_type_name(), $sformatf("Starting WB transaction: %s", req.sprint()), UVM_LOW)

    // Drive master-controlled signals
    vif.cb_driver.adr   <= req.adr_i;
    vif.cb_driver.we    <= req.we_i;
    vif.cb_driver.dat_i <= req.dat_i;
    vif.cb_driver.cyc   <= req.cyc_i;
    vif.cb_driver.stb   <= req.stb_i;

    // Wait until DUT asserts ack
    wait (vif.cb_driver.ack == 1);

    // Optional: sample dat_o for read transactions
    if (req.we_i == 0) begin
      req.dat_i = vif.cb_driver.dat_o;  // store read data back in transaction
    end

    // Complete transaction by deasserting cyc/stb
    vif.cb_driver.cyc <= 0;
    vif.cb_driver.stb <= 0;

    // Debug print
    `uvm_info(get_type_name(), $sformatf("WB transaction complete: adr=%0h, we=%0b, dat=%0h", 
                                         req.adr_i, req.we_i, req.dat_i), UVM_LOW)
  endtask

  // Optional: debug message at start of simulation
  virtual function void start_of_simulation_phase(uvm_phase phase);
    super.start_of_simulation_phase(phase);
    `uvm_info(get_type_name(), "WB driver ready", UVM_HIGH)
  endfunction

endclass : wb_driver
