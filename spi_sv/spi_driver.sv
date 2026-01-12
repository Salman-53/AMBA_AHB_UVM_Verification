class spi_driver extends uvm_driver #(spi_transaction);

  // Virtual interface handle
  virtual spi_if vif;

  // Parameter for SS width (must match interface)
  localparam int SS_WIDTH_LOCAL = 1;  // adjust if interface has more SS lines

  `uvm_component_utils(spi_driver)
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // Build phase: get virtual interface from UVM config DB
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual spi_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "SPI virtual interface not set for driver");
  endfunction

  // Run phase: get items from sequencer and send to DUT
  virtual task run_phase(uvm_phase phase);
    spi_transaction req;

    forever begin
      // Get next sequence item from sequencer
      seq_item_port.get_next_item(req);

      // Send transaction to DUT
      send_to_dut(req);

      // Notify sequencer that item is done
      seq_item_port.item_done();
    end
  endtask

  // Task: send SPI transaction to DUT
  virtual task send_to_dut(spi_transaction req);
    `uvm_info(get_type_name(), $sformatf("Sending SPI transaction: %s", req.sprint()), UVM_LOW)

    // Activate slave (SS low)
    vif.cb_driver.ss <= req.ss;
    #1ns; // small delay to ensure SS setup

    // Send 8-bit MOSI data serially (MSB first)
    for (int i = 7; i >= 0; i--) begin
      vif.cb_driver.mosi <= req.mosi[i];

      // Generate SCK pulse
      vif.cb_driver.sck <= 0; #5ns;
      vif.cb_driver.sck <= 1; #5ns;
    end

    // Deactivate slave (SS high)
    vif.cb_driver.ss <= {SS_WIDTH_LOCAL{1'b1}}; // works for static vector
    #1ns; // small delay after transaction

    `uvm_info(get_type_name(), $sformatf("Transaction complete: MOSI=%0h, SS=%0b", req.mosi, req.ss), UVM_LOW)
  endtask

  // Optional debug at start of simulation
  virtual function void start_of_simulation_phase(uvm_phase phase);
    super.start_of_simulation_phase(phase);
    `uvm_info(get_type_name(), "SPI driver ready", UVM_HIGH)
  endfunction

endclass : spi_driver
