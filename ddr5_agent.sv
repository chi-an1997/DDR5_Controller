class ddr5_agent extends uvm_agent;
  uvm_sequencer# (ddr5_seq_item) ddr5_sqr; 
  ddr5_drv drv; 
  ddr5_mnt mnt;
  uvm_analysis_port # (ddr5_seq_item) ap;
  `uvm_component_utils (ddr5_agent)
  function new(string name="ddr5_agent", uvm_component parent); 
    super.new(name, parent);
  endfunction

  virtual function void build_phase (uvm_phase phase); 
    super.build_phase (phase);
    drv = ddr5_drv::type_id::create("drv", this);
    mnt = ddr5_mnt::type_id::create("mnt", this);
    ddr5_sqr = new("ddr5_sqr", this);
  endfunction

  virtual function void connect_phase (uvm_phase phase); 
    super.connect_phase (phase);
    drv.seq_item_port.connect(ddr5_sqr.seq_item_export);
  endfunction
endclass