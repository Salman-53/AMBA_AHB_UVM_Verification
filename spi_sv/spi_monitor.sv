class spi_monitor extends uvm_monitor;

  `uvm_component_utils(spi_monitor)

  // Virtual interface handle
  virtual spi_if vif;

  // Transaction object
  spi_transaction pkt;

  // Count collected packets
  int num_pkt_col;

  // Constructor
  function new(string name, uvm_component parent);
    super.new(name, parent);
    num_pkt_col = 0;
  endfunction

  // Connect phase: get virtual interface from config DB
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (!uvm_config_db#(virtual spi_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", {"SPI virtual interface not set for: ", get_full_name()});
  endfunction

  // Run phase: monitor SPI transactions
  virtual task run_phase(uvm_phase phase);
    forever begin
      // Wait for SS to go low (start of transaction)
      @(negedge vif.cb_monitor.ss[0]);

      // Create a new transaction
      pkt = spi_transaction::type_id::create("pkt");

      // Sample SPI signals while SS is active
      pkt.ss   = vif.ss;
      pkt.mosi = vif.mosi;

      // Wait for end of transaction (SS goes high)
      @(posedge vif.cb_monitor.ss[0]);

      // Print transaction info
      pkt.display();

      // Increment packet counter
      num_pkt_col++;
    end
  endtask

  // Optional debug message at start of simulation
  virtual function void start_of_simulation_phase(uvm_phase phase);
    super.start_of_simulation_phase(phase);
    `uvm_info(get_type_name(), "SPI monitor ready", UVM_HIGH);
  endfunction

endclass : spi_monitor
