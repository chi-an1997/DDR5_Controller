class ddr5_test extends uvm_test; 

  virtual ddr5_if vif; 
  ddr5_seq ctrl_seq; 
  ddr5_env ctrl_env; reg [4:0] flag;
  `uvm_component_utils (ddr5_test)

  //constructor
  function new(string name="ddr5_test", uvm_component parent); 
    super.new(name, parent);
  endfunction:new

  //build
  virtual function void build_phase (uvm_phase phase); 
    super.build_phase (phase);
    ctrl_env = ddr5_env::type_id::create("ctrl_env", this); 
    ctrl_seq= ddr5_seq::type_id::create("ctrl_seq", this);

    if(!uvm_config_db# (virtual ddr5_if) ::get(this, "", "ddr5_if", vif)) begin 
      `uvm_fatal ("TB", $sformatf(" cannot get ddr5 interface from %m"))
    end
  endfunction : build_phase

  virtual task test_case(); 
    int read2_num, read6_num;
    $display ("start test case___________________________________________________");
    //ctrl_seq.start(ctrl_env.ddr5_ctr_agent.ddr5_sqr); 
    //assert(ctrl_seq.req. randomize());
    endtask : test_case

  virtual task reset_phase (uvm_phase phase);
  begin
  phase.raise_objection(this); 
  repeat (1)@(posedge vif.clk);
  phase.drop_objection (this);
  end
  endtask : reset_phase

  virtual task extern_phase();
    // can over write.
  endtask

  virtual task main_phase (uvm_phase phase);
    phase.raise_objection(this);
    test_case();
    extern_phase();
    repeat (1)@(posedge vif.clk);
      vif.rst_n<=1'b1;
    repeat (1)@(posedge vif.clk);
      vif.rst_n<=1'b0;
    repeat (1)@(posedge vif.clk);
      vif.rst_n<=1'b1;
    repeat (10) @(posedge vif.clk);
      ctrl_seq.start(ctrl_env.ddr5_ctr_agent.ddr5_sqr); 
      $display ("Finish test case");

    phase.drop_objection (this);
  endtask : main_phase
endclass : ddr5_test
