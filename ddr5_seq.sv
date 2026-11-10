class ddr5_seq extends uvm_sequence #(ddr5_seq_item);
  `uvm_object_utils(ddr5_seq)
  
   ddr5_seq_item trans;
  
  function new(string name = "ddr5_seq");
    super.new(name);
  endfunction : new

  task body(); //Sequence 真正產生 stimulus 的地方
	repeat(100) begin
    		trans = new(); //建立一個transaction
    		start_item(trans); //把這個 transaction 交給 Sequencer
    		assert(trans.randomize());
    		finish_item(trans); //transaction 準備好了，可以交給 Sequencer / Driver 了
	end
  endtask : body

endclass : ddr5_seq
