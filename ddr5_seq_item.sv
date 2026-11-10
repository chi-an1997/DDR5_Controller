`ifndef C_ESPI_C_SEQ_ITEM
`define C_ESPI_C_SEQ_ITEM

class ddr5_seq_item extends uvm_sequence_item;
	rand bit[1:0] bank_addr;
	rand bit[3:0] row_addr;
	rand bit[3:0] col_addr;
	rand bit[31:0] wr_data;	
	bit cmd_valid;
	//rand bit cmd_ready;
	bit[2:0] cmd;
	//rand bit rsp_valid;
	//rand bit rsp_error;
	bit[31:0] rd_data;
	//rand bit busy;
	//rand bit init_done;
	//rand bit refresh_due;

	`uvm_object_utils_begin(ddr5_seq_item) //註冊到 UVM Factory
	`uvm_field_int(cmd_valid,UVM_DEFAULT)
	//`uvm_field_int(cmd_ready,UVM_DEFAULT)
	`uvm_field_int(cmd,UVM_DEFAULT)
	`uvm_field_int(bank_addr,UVM_DEFAULT)
	`uvm_field_int(row_addr,UVM_DEFAULT)
	`uvm_field_int(col_addr,UVM_DEFAULT)
	`uvm_field_int(wr_data,UVM_DEFAULT)
	//`uvm_field_int(rsp_valid,UVM_DEFAULT)
	//`uvm_field_int(rsp_error,UVM_DEFAULT)
	`uvm_field_int(rd_data,UVM_DEFAULT)
	//`uvm_field_int(busy,UVM_DEFAULT)
	//`uvm_field_int(init_done,UVM_DEFAULT)
	//`uvm_field_int(refresh_due,UVM_DEFAULT)
	`uvm_object_utils_end

`include "./coverage/ddr5_cov.svh"

    function new(string name="ddr5_seq_item");
        super.new(name);
        ddr5_cov = new();
    endfunction

   /* function void sample(foxc_torino_seq_item cov_tr);
        this.copy(cov_tr);
        foxc_torino_cov.sample();
    endfunction*/


    function void sample();
        ddr5_cov.sample();
    endfunction

endclass
`endif
