class spi_base_seq extends uvm_sequence #(spi_transaction);
  
  // Required macro for sequences automation
  `uvm_object_utils(spi_base_seq)

  // Constructor
  function new(string name="spi_base_seq");
    super.new(name);
  endfunction

  task pre_body();
    uvm_phase phase;
    `ifdef UVM_VERSION_1_2
      // in UVM1.2, get starting phase from method
      phase = get_starting_phase();
    `else
      phase = starting_phase;
    `endif
    if (phase != null) begin
      phase.raise_objection(this, get_type_name());
      `uvm_info(get_type_name(), "spi raise objection", UVM_MEDIUM)
    end
  endtask : pre_body

  task post_body();
    uvm_phase phase;
    `ifdef UVM_VERSION_1_2
      // in UVM1.2, get starting phase from method
      phase = get_starting_phase();
    `else
      phase = starting_phase;
    `endif
    if (phase != null) begin
      phase.drop_objection(this, get_type_name());
      `uvm_info(get_type_name(), "spi drop objection", UVM_MEDIUM)
    end
  endtask : post_body

endclass : spi_base_seq

//------------------------------------------------------------------------------
//
// SEQUENCE: spi_5_packets
//
//  Configuration setting for this sequence
//    - update <path> to be hierarchial path to sequencer 
//
//  uvm_config_wrapper::set(this, "<path>.run_phase",
//                                 "default_sequence",
//                                 spi_5_packets::get_type());
//
//------------------------------------------------------------------------------
class spi_5_packets extends spi_base_seq;
  
  // Required macro for sequences automation
  `uvm_object_utils(spi_5_packets)

  // Constructor
  function new(string name="spi_5_packets");
    super.new(name);
  endfunction

  // Sequence body definition
  virtual task body();
    `uvm_info(get_type_name(), "Executing spi_5_packets sequence", UVM_LOW)
     repeat(5)
      `uvm_do(req)
  endtask
  
endclass : spi_5_packets


class spi_write_seq extends spi_base_seq;

  `uvm_object_utils(spi_write_seq)

  function new(string name="spi_write_seq");
    super.new(name);
  endfunction

  task body();
    spi_transaction tr;

    `uvm_info(get_type_name(), "Starting SPI WRITE sequence", UVM_MEDIUM)

    tr = spi_transaction::type_id::create("tr");

    // Randomize a proper write transaction
    if (!tr.randomize() with {
        ss  == 0;          // Active low slave select for write
        // MOSI can be any randomized 8-bit value
      })
    begin
      `uvm_error(get_type_name(), "Randomization FAILED in spi_write_seq")
    end

    start_item(tr);
    finish_item(tr);

    tr.display();
  endtask

endclass : spi_write_seq

class spi_read_seq extends spi_base_seq;

  `uvm_object_utils(spi_read_seq)

  function new(string name="spi_read_seq");
    super.new(name);
  endfunction

  task body();
    spi_transaction tr;

    `uvm_info(get_type_name(), "Starting SPI READ sequence", UVM_MEDIUM)

    tr = spi_transaction::type_id::create("tr");

    // Randomize "read" behavior
    if (!tr.randomize() with {
        ss == 0;            // Slave must be selected
        mosi == 8'h00;      // Dummy MOSI for read
      })
    begin
      `uvm_error(get_type_name(), "Randomization FAILED in spi_read_seq")
    end

    start_item(tr);
    finish_item(tr);

    tr.display();
  endtask

endclass : spi_read_seq

class spi_exhaustive_seq extends spi_base_seq;

  `uvm_object_utils(spi_exhaustive_seq)

  // Declare sequence instances with meaningful names
  spi_5_packets       pkt_5;
  spi_write_seq       wr_seq;
  spi_read_seq        rd_seq;

  // Constructor
  function new(string name = "spi_exhaustive_seq");
    super.new(name);
  endfunction

  // Sequence body - execute all sequences
  virtual task body();
    `uvm_info(get_type_name(), "Starting exhaustive sequence - executing all sequences", UVM_LOW)

    // Execute spi_5_packets
    `uvm_info(get_type_name(), "Executing: spi_5_packets", UVM_MEDIUM)
    `uvm_do(pkt_5)

    // Execute spi_write_seq 
    `uvm_info(get_type_name(), "Executing: spi_write_seq", UVM_MEDIUM)
    `uvm_do(wr_seq)

    // Execute spi_read_seq
    `uvm_info(get_type_name(), "Executing: spi_read_seq", UVM_MEDIUM)
    `uvm_do(rd_seq)


    `uvm_info(get_type_name(), "Completed spi exhaustive sequence - all sequences executed", UVM_LOW)
  endtask

endclass : spi_exhaustive_seq