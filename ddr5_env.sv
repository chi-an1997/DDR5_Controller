class ddr5_env extends uvm_env; 
  ddr5_agent ddr5_ctr_agent;
  ddr5_sb sb;
  `uvm_component_utils (ddr5_env)

  function new(string name="ddr5_env", uvm_component parent); 
    super.new(name, parent);
  endfunction

  virtual function void build_phase (uvm_phase phase);
    super.build_phase (phase);
    ddr5_ctr_agent = ddr5_agent::type_id::create("ddr5_ctr_agent", this);

    $display("env start test case___________________________________________________");
    sb = ddr5_sb::type_id::create("sb", this);
  endfunction

  virtual function void connect_phase (uvm_phase phase); 
    super.connect_phase (phase);
    ddr5_ctr_agent.drv.drv_port.connect(sb.exp_port);
    ddr5_ctr_agent.mnt.ap.connect(sb.act_port);
  endfunction
endclass
