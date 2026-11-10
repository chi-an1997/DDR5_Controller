class ddr5_drv extends uvm_driver #(ddr5_seq_item);
  virtual ddr5_if vif;
  uvm_analysis_port#(ddr5_seq_item) drv_port;
  `uvm_component_utils(ddr5_drv)

  
  function new(string name = "ddr5_drv", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db#(virtual ddr5_if)::get(this, "","ddr5_if", vif)) begin
      `uvm_fatal("TB", $sformatf("cannot get adder interface from %m"))
    end
    drv_port = new("drv_port", this);
  endfunction  

  extern task driver_start(ddr5_seq_item req);


  virtual task run_phase(uvm_phase phase);
    ddr5_seq_item exp;
    forever begin
      seq_item_port.get_next_item(req); //Driver 向 Sequencer 要一個 transaction
      //repeat(1)@(posedge vif.drv_cb);
      driver_start(req);
      //`uvm_info("DRV", $sformatf("SAMPLE: bank_addr=%0d row_addr=%0d wr_data=%0d", req.bank_addr, req.row_addr, req.wr_data), UVM_LOW)
	//`uvm_info("DRV_DEBUG", $sformatf("SAMPLE: vif.drv_cb.wr_data=%0d", vif.wr_data), UVM_LOW)
      $cast(exp, req.clone());
      //`uvm_info("DRV_DEBUG_BF", $sformatf("exp=%p", exp), UVM_LOW)
      //`uvm_info("DRV_DEBUG_BF", $sformatf("exp.wr_data=%h", exp.wr_data), UVM_LOW)
      drv_port.write(exp);
      //`uvm_info("DRV_DEBUG", $sformatf("exp.wr_data=%h", exp.wr_data), UVM_LOW)
      seq_item_port.item_done(); //Driver 告訴 Sequencer：這筆 transaction 我處理完了
    end
  endtask

endclass

task ddr5_drv::driver_start(ddr5_seq_item req);
  
  //ACT
  repeat(1)@(vif.drv_cb);
  vif.drv_cb.cmd_valid <= 1'b1;
  vif.drv_cb.cmd <= 3'b001;
  vif.drv_cb.bank_addr <= req.bank_addr;
  vif.drv_cb.row_addr <= req.row_addr;

  repeat(1)@(vif.drv_cb);
  vif.drv_cb.cmd <= 3'b000;
  vif.drv_cb.cmd_valid <= 1'b0;

  //WRITE
  repeat(4)@(vif.drv_cb);
  vif.drv_cb.cmd_valid <= 1'b1;
  vif.drv_cb.cmd <= 3'b011;
  vif.drv_cb.wr_data <= req.wr_data;
  vif.drv_cb.col_addr <= req.col_addr;
  //drv_port.write(req);

  //READ
  repeat(1)@(vif.drv_cb);
  vif.drv_cb.cmd_valid <= 1'b1;
  vif.drv_cb.cmd <= 3'b010;
  vif.drv_cb.bank_addr <= req.bank_addr;
  vif.drv_cb.row_addr <= req.row_addr;
  vif.drv_cb.col_addr <= req.col_addr;
  `uvm_info("DRV_DEBUG", $sformatf("bank_addr=%0d row_addr=%0d col_addr=%0d", req.bank_addr, req.row_addr, req.col_addr), UVM_LOW)

  //repeat(1)@(vif.drv_cb);
  //vif.drv_cb.cmd <= 3'b000;
  //vif.drv_cb.cmd_valid <= 1'b0;


  //PRECHARGE
  repeat(1)@(vif.drv_cb);
  vif.drv_cb.cmd_valid <= 1'b1;
  vif.drv_cb.cmd <= 3'b100;

  repeat(1)@(vif.drv_cb);
  vif.drv_cb.cmd <= 3'b000;
  vif.drv_cb.cmd_valid <= 1'b0;
  repeat(3)@(vif.drv_cb);

endtask
