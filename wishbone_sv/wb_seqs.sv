class wb_base_seq extends uvm_sequence #(wb_spi_transaction);
  
  // Required macro for sequences automation
  `uvm_object_utils(wb_base_seq)

  // Constructor
  function new(string name="wb_base_seq");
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
      `uvm_info(get_type_name(), "wb raise objection", UVM_MEDIUM)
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
      `uvm_info(get_type_name(), "wb drop objection", UVM_MEDIUM)
    end
  endtask : post_body

endclass : wb_base_seq

//------------------------------------------------------------------------------
//
// SEQUENCE: wb_5_packets
//
//  Configuration setting for this sequence
//    - update <path> to be hierarchial path to sequencer 
//
//  uvm_config_wrapper::set(this, "<path>.run_phase",
//                                 "default_sequence",
//                                 wb_5_packets::get_type());
//
//------------------------------------------------------------------------------
class wb_5_packets extends wb_base_seq;
  
  // Required macro for sequences automation
  `uvm_object_utils(wb_5_packets)

  // Constructor
  function new(string name="wb_5_packets");
    super.new(name);
  endfunction

  // Sequence body definition
  virtual task body();
    `uvm_info(get_type_name(), "Executing wb_5_packets sequence", UVM_LOW)
     repeat(5)
      `uvm_do(req)
  endtask
  
endclass : wb_5_packets

class wb_write_seq extends wb_base_seq;

  `uvm_object_utils(wb_write_seq)

  function new(string name="wb_write_seq");
    super.new(name);
  endfunction

  task body();
    wb_spi_transaction tr;

    `uvm_info(get_type_name(), "Starting WB write sequence", UVM_MEDIUM)

    // Create & randomize a write transaction
    tr = wb_spi_transaction::type_id::create("tr");

    if (!tr.randomize() with {
        we_i  == 1;      // WRITE
        cyc_i == 1;
        stb_i == 1;
        // address and data vary randomly
      })
    begin
      `uvm_error(get_type_name(), "Randomization FAILED in wb_write_seq")
    end

    start_item(tr);
    finish_item(tr);

    tr.display();
  endtask

endclass : wb_write_seq

class wb_read_seq extends wb_base_seq;

  `uvm_object_utils(wb_read_seq)

  function new(string name="wb_read_seq");
    super.new(name);
  endfunction

  task body();
    wb_spi_transaction tr;

    `uvm_info(get_type_name(), "Starting WB read sequence", UVM_MEDIUM)

    tr = wb_spi_transaction::type_id::create("tr");

    if (!tr.randomize() with {
        we_i  == 0;   // READ
        cyc_i == 1;
        stb_i == 1;
        dat_i == '0;  // ignored for read, but set to 0 cleanly
      })
    begin
      `uvm_error(get_type_name(), "Randomization FAILED in wb_read_seq")
    end

    start_item(tr);
    finish_item(tr);

    tr.display();
  endtask

endclass : wb_read_seq


class wb_exhaustive_seq extends wb_base_seq;

  `uvm_object_utils(wb_exhaustive_seq)

  // Declare sequence instances with meaningful names
  wb_5_packets       pkt_5;
  wb_write_seq       wr_seq;
  wb_read_seq        rd_seq;

  // Constructor
  function new(string name = "wb_exhaustive_seq");
    super.new(name);
  endfunction

  // Sequence body - execute all sequences
  virtual task body();
    `uvm_info(get_type_name(), "Starting exhaustive sequence - executing all sequences", UVM_LOW)

    // Execute wb_5_packets 
    `uvm_info(get_type_name(), "Executing: wb_5_packets", UVM_MEDIUM)
    `uvm_do(pkt_5)

    // Execute wb_write_seq 
    `uvm_info(get_type_name(), "Executing: wb_write_seq", UVM_MEDIUM)
    `uvm_do(wr_seq)

    // Execute wb_read_seq 
    `uvm_info(get_type_name(), "Executing: wb_read_seq", UVM_MEDIUM)
    `uvm_do(rd_seq)


    `uvm_info(get_type_name(), "Completed wb exhaustive sequence - all sequences executed", UVM_LOW)
  endtask

endclass : wb_exhaustive_seq