class ddr5_sb extends uvm_scoreboard;
  ddr5_seq_item expect_queue[$], act_queue[$];
  //[31:0] expect_queue[$], act_queue[$];
  `uvm_analysis_imp_decl(_exp)
  `uvm_analysis_imp_decl(_act)

  `uvm_component_utils(ddr5_sb)

  uvm_analysis_imp_exp #(ddr5_seq_item, ddr5_sb) exp_port;
  uvm_analysis_imp_act #(ddr5_seq_item, ddr5_sb) act_port;

  extern function new(string name, uvm_component parent);
  extern virtual function void write_exp (ddr5_seq_item ddr5); 
  extern virtual function void write_act (ddr5_seq_item ddr5); 
  extern virtual function void build_phase (uvm_phase phase); 
  extern virtual task main_phase (uvm_phase phase);
endclass

function ddr5_sb::new(string name, uvm_component parent); 
  super.new(name, parent);
endfunction

function void ddr5_sb::build_phase (uvm_phase phase); 
  super.build_phase (phase);
  exp_port = new("exp_port", this); 
  act_port = new("act_port", this);
endfunction

function void ddr5_sb::write_exp (ddr5_seq_item ddr5); 
  ddr5_seq_item exp_tran;
  exp_tran= new();
  exp_tran.copy (ddr5);
  //`uvm_info("SB_EXP_DEBUG", $sformatf("exp_tran=%p", exp_tran), UVM_LOW)
  //`uvm_info("SB_EXP_DEBUG", $sformatf("exp_tran.wr_data=%0d", exp_tran.wr_data), UVM_LOW)
  expect_queue.push_back(exp_tran);
  //`uvm_info("scoreboard", "Received expect transaction", UVM_LOW)
  //`uvm_info("SB_EXP_DEBUG", $sformatf("exp_tran.wr_data=%0d", exp_tran.wr_data), UVM_LOW)
endfunction

function void ddr5_sb::write_act (ddr5_seq_item ddr5);
  ddr5_seq_item act_tran;
  act_tran = new();
  act_tran.copy (ddr5);
  act_queue.push_back(act_tran);
  //`uvm_info("scoreboard", "Received actual transaction", UVM_LOW)
  //`uvm_info("SB_ACT_DEBUG", $sformatf("act_tran.rd_data=%0d", act_tran.rd_data), UVM_LOW)
endfunction

task ddr5_sb:: main_phase (uvm_phase phase);
  ddr5_seq_item exp_tran, act_tran;
  bit result;
  super.main_phase (phase);
  forever begin
  wait((expect_queue.size()>0) && (act_queue.size()>0));
  exp_tran = expect_queue.pop_front();
  //`uvm_info("SB_DEBUG", $sformatf("exp_tran.wr_data=%0d", exp_tran.wr_data), UVM_LOW)
  act_tran = act_queue.pop_front();
  //`uvm_info("SB_DEBUG", $sformatf("act_tran.rd_data=%0d", act_tran.rd_data), UVM_LOW)
  //result = act_tran.compare(exp_tran);

  if (act_tran.rd_data == exp_tran.wr_data) begin
    `uvm_info("scoreboard", "Compare SUCCESSFULLY", UVM_LOW);
    `uvm_info("SB", $sformatf("SAMPLE: rd_data=%0d wr_data=%0d", act_tran.rd_data, exp_tran.wr_data), UVM_LOW)
  end
  else begin  
    `uvm_error("my_scoreboard", "Compare FAILED");
    $display ("the expect pkt is");
    exp_tran.print();
    $display("the actual pkt is"); act_tran.print();
  end
end
endtask
