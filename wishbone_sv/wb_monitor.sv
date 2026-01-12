class wb_monitor extends uvm_monitor;

  `uvm_component_utils(wb_monitor)

  // Virtual interface handle
  virtual wb_if vif;

  // Transaction object
  wb_spi_transaction pkt;

  // Count of collected transactions
  int num_pkt_col;

  // Constructor
  function new(string name, uvm_component parent);
    super.new(name, parent);

    num_pkt_col = 0;

  endfunction

  // Connect phase: get virtual interface from UVM config DB
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (!uvm_config_db#(virtual wb_if)::get(this, "", "vif", vif))

      `uvm_fatal("NOVIF", "WB virtual interface not set for monitor");

  endfunction

  // Run phase: monitor transactions
  virtual task run_phase(uvm_phase phase);
    forever begin
      // Wait for cycle + strobe active (transaction start)
      @(posedge vif.cb_monitor.cyc);
      @(posedge vif.cb_monitor.stb);

      // Create a new transaction object
      pkt = wb_spi_transaction::type_id::create("pkt");

      // Sample signals at start of transaction
      pkt.adr_i   = vif.cb_monitor.adr;
      pkt.we_i    = vif.cb_monitor.we;
      pkt.dat_i   = vif.cb_monitor.dat_i;
      pkt.cyc_i   = vif.cb_monitor.cyc;
      pkt.stb_i   = vif.cb_monitor.stb;

      // Wait for ack from DUT (transaction end)
      @(posedge vif.cb_monitor.ack);

      // For read transactions, sample dat_o
      if (pkt.we_i == 0)
        pkt.dat_i = vif.cb_monitor.dat_o;

      // Print transaction info
      pkt.display();

      // Increment transaction count
      num_pkt_col++;
    end
  endtask


  virtual function void start_of_simulation_phase(uvm_phase phase);
    super.start_of_simulation_phase(phase);

    `uvm_info(get_type_name(), "WB monitor ready", UVM_HIGH)
  endfunction

endclass : wb_monitor
