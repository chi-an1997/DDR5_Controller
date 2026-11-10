class ddr5_mnt extends uvm_monitor#(ddr5_seq_item);
  virtual ddr5_if vif;
  uvm_analysis_port#(ddr5_seq_item) ap;

  `uvm_component_utils(ddr5_mnt)

  
  function new(string name = "ddr5_mnt", uvm_component parent);
     super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db#(virtual ddr5_if)::get(this, "","ddr5_if", vif)) begin
      `uvm_fatal("TB", $sformatf("cannot get adder interface from %m"))
    end
    ap = new("ap", this);
  endfunction
  
  extern task main_phase(uvm_phase phase);
endclass

 task ddr5_mnt::main_phase(uvm_phase phase);
    ddr5_seq_item tr;
    forever begin
    @(vif.mon_cb);
    
    //`uvm_info("MON_DEBUG", $sformatf("vif.mon_cb.cmd=%0d  vif.mon_cb.cmd_valid=%0d  vif.mon_cb.cmd_ready=%0d  vif.mon_cb.rsp_valid=%0d  vif.mon_cb.rsp_error=%0d  vif.mon_cb.rd_data=%0d", vif.mon_cb.cmd, vif.mon_cb.cmd_valid, vif.mon_cb.cmd_ready, vif.mon_cb.rsp_valid, vif.mon_cb.rsp_error, vif.mon_cb.rd_data), UVM_LOW)

    if(vif.mon_cb.cmd == 4 && vif.mon_cb.rsp_valid) begin
    //if(vif.mon_cb.cmd == 2) begin
    	tr = new("tr");
    
    	tr.rd_data = vif.mon_cb.rd_data;
    
     	//`uvm_info("MONITOR","Monitor received transaction", UVM_LOW)
     	//`uvm_info("MON_DEBUG", $sformatf("vif.mon_cb.rd_data=%0d", vif.mon_cb.rd_data), UVM_LOW)
	//`uvm_info("MON_DEBUG", $sformatf("tr.rd_data=%0d  tr.cmd=%0d", tr.rd_data, tr.cmd), UVM_LOW)
    	tr.sample();
    	ap.write(tr);
	end
    end
  endtask
