`timescale 1ps/1ps
`define SIMULATION


import uvm_pkg::*;
import top_tb_pkg::*;


module top_tb;

 reg clk, rst_n;

  ddr5_if vif(clk);


  ddr5_controller dut_inst(
        .clk                                    (clk),	
        .rst_n                                  (vif.rst_n),
	.cmd_valid				(vif.cmd_valid),
	.cmd_ready				(vif.cmd_ready),
	.cmd					(vif.cmd),
	.bank_addr				(vif.bank_addr),
	.row_addr				(vif.row_addr),
	.col_addr				(vif.col_addr),
	.wr_data				(vif.wr_data),
	.rsp_valid				(vif.rsp_valid),
	.rsp_error				(vif.rsp_error),
	.rd_data				(vif.rd_data),
	.busy					(vif.busy),
	.init_done				(vif.init_done),
	.refresh_due				(vif.refresh_due)

        // add dut pin

  );


  initial begin
    if ($test$plusargs("dump")) begin
      $fsdbDumpfile("ddr_top_tb.fsdb");
      $fsdbDumpvars(0,top_tb,"+mda");
      $fsdbDumpvars("+all");
    end
    top_tb_pkg::global_pif = vif;

    uvm_config_db#(virtual ddr5_if)::set(null, "*", "ddr5_if", vif);

    run_test();
  end
  initial begin

    clk         = 1'b1;

    forever begin
      #20000;      //25M ps/ps
      //#5;      //100 Mhz ns/ns
      clk         = ~clk;

      //pi.CLK_25M_OSC_CPU_FPGA = clk;
    end
  end

/*
  initial begin
    BMC_clk = 1'b1;
    clk_20M = 1'b1;
    #35000;

    forever begin
      #25000;      //20M ps/ps P19 SGPIO = 20M
      //#5;      //100 Mhz ns/ns
      BMC_clk = ~BMC_clk;
      clk_20M = ~ clk_20M;
   
    end
  end
  initial begin
    clk_50M         = 1'b1;

    forever begin
      #10000;      //50MHz ps/ps 
      clk_50M  = ~clk_50M;

    end
  end


  initial begin
    clk_100M         = 1'b1;

    forever begin
      #5000;      //50MHz ps/ps 
      clk_100M  = ~clk_100M;

    end
  end

  initial begin
    clk_2M         = 1'b1;

    forever begin
      #250000;      //2MHz ps/ps 
      clk_2M  = ~clk_2M;

    end
  end
*/


 /* always@(posedge clk or negedge rst)begin



  end*/

 /* always@(posedge clk or negedge dut_inst.PWRGD_P1V2_MAX10_AUX_PLD_R_LVC3)begin

      assert property($rose(dut_inst.FM_HPM_STBY_EN_LVC18) |=> ##[1:$] dut_inst.FM_HPM_STBY_RDY_LVC18) $display("FM_HPM_STBY_EN_LVC18 -> FM_HPM_STBY_RDY_LVC18 = 1 pass");

      assert property(dut_inst.beechnut_city_main_inst.master_fub_inst.rstate[3:0] == 4'd1 ##1 dut_inst.beechnut_city_main_inst.master_fub_inst.rstate[3:0] == 4'd2 |-> $past(dut_inst.FM_HPM_STBY_EN_LVC18 == 1'b1) ##1 dut_inst.FM_HPM_STBY_EN_LVC18 == 1'b1) $display("master_fub state = 2 -> FM_HPM_STBY_EN_LVC18 = 1 pass");
      else $display("master_fub state = 1 -> FM_HPM_STBY_EN_LVC18 = 0 error");

  end*/

endmodule : top_tb//top_tb

