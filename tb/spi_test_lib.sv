// Base Test Class
class base_test extends uvm_test;

  // UVM component utility macro
  `uvm_component_utils(base_test)
  
  // tb handle
  spi_tb tb;
  
  // component constructor
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new
  
  // Build phase
  function void build_phase(uvm_phase phase);
  
    super.build_phase(phase);
    `uvm_info("BUILD", "Test build_phase is being executed", UVM_HIGH)

    uvm_config_wrapper::set(this, 
                            "tb.spi_env.agent.sequencer.run_phase",
                            "default_sequence",
                            spi_5_packets::get_type());

    uvm_config_wrapper::set(this, 
                            "tb.wb_env.agent.sequencer.run_phase",
                            "default_sequence",
                            wb_5_packets::get_type());
    
    // constructing tb instance
    tb = spi_tb::type_id::create("tb", this);

    uvm_config_int::set( this, "*", "recording_detail", 1);

  endfunction : build_phase

  virtual task run_phase(uvm_phase phase);

    uvm_objection obj = phase.get_objection();
    obj.set_drain_time(this, 200ns);

  endtask : run_phase 

  function void check_phase(uvm_phase phase);
    
    check_config_usage();

  endfunction : check_phase
  
  // End of elaboration phase
  function void end_of_elaboration_phase(uvm_phase phase);
  
    super.end_of_elaboration_phase(phase);
    
    // printing UVM hierarchy
    uvm_top.print_topology();
    
  endfunction : end_of_elaboration_phase

  virtual function void start_of_simulation_phase(uvm_phase phase);
    
        super.start_of_simulation_phase(phase);
        `uvm_info(get_type_name(), "\n\nRunning Simulation in base_test", UVM_HIGH)
        
  endfunction : start_of_simulation_phase

endclass : base_test


// Test2 
class test2 extends base_test;

  // UVM component macro
  `uvm_component_utils(test2)
  
  // component constructor
  function new(string name, uvm_component parent);
  
    super.new(name, parent);
    
  endfunction : new

  virtual function void start_of_simulation_phase(uvm_phase phase);
    
        super.start_of_simulation_phase(phase);
        `uvm_info(get_type_name(), "\n\nRunning Simulation in test2", UVM_HIGH)
        
  endfunction : start_of_simulation_phase

endclass : test2


class set_config_test extends base_test;
   
  `uvm_component_utils(set_config_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new


  virtual function void build_phase(uvm_phase phase);
    
    uvm_config_int::set(this, "tb.spi_env.agent", "is_active", UVM_PASSIVE);

    super.build_phase(phase);


  endfunction: build_phase


endclass : set_config_test

class exhaustive_seq_test extends base_test;
   
  `uvm_component_utils(exhaustive_seq_test)

  function new(string name, uvm_component parent);
    
    super.new(name, parent);
  endfunction : new
  

  virtual function void build_phase(uvm_phase phase);
    
    super.build_phase(phase);

    uvm_config_wrapper::set(this,
                            "tb.spi_env.agent.sequencer.run_phase",
                            "default_sequence",
                            spi_exhaustive_seq::type_id::get());

    uvm_config_wrapper::set(this,
                            "tb.wb_env.agent.sequencer.run_phase",
                            "default_sequence",
                            wb_exhaustive_seq::type_id::get());


  endfunction : build_phase

endclass : exhaustive_seq_test


class write_seq_test extends base_test;
   
  `uvm_component_utils(write_seq_test)

  function new(string name, uvm_component parent);
    
    super.new(name, parent);
  endfunction : new
  

  virtual function void build_phase(uvm_phase phase);
    
    super.build_phase(phase);

    uvm_config_wrapper::set(this,
                            "tb.spi_env.agent.sequencer.run_phase",
                            "default_sequence",
                            spi_write_seq::type_id::get());

    uvm_config_wrapper::set(this,
                            "tb.wb_env.agent.sequencer.run_phase",
                            "default_sequence",
                            wb_write_seq::type_id::get());


  endfunction : build_phase

endclass : write_seq_test

class read_seq_test extends base_test;
   
  `uvm_component_utils(read_seq_test)

  function new(string name, uvm_component parent);
    
    super.new(name, parent);
  endfunction : new
  

  virtual function void build_phase(uvm_phase phase);
    
    super.build_phase(phase);

    uvm_config_wrapper::set(this,
                            "tb.spi_env.agent.sequencer.run_phase",
                            "default_sequence",
                            spi_read_seq::type_id::get());

    uvm_config_wrapper::set(this,
                            "tb.wb_env.agent.sequencer.run_phase",
                            "default_sequence",
                            wb_read_seq::type_id::get());


  endfunction : build_phase

endclass : read_seq_test