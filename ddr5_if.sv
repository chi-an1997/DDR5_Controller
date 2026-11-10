interface ddr5_if #(
    parameter DATA_W = 32,
    parameter BANK_W = 2,
    parameter ROW_W  = 4,
    parameter COL_W  = 4
)(
    input logic clk
);

    logic rst_n;
    // ----------------------------------------
    // Host -> Controller command signals
    // ----------------------------------------
    logic       cmd_valid;
    logic       cmd_ready;
    logic [2:0] cmd;

    logic [BANK_W-1:0] bank_addr;
    logic [ROW_W-1:0]  row_addr;
    logic [COL_W-1:0]  col_addr;
    logic [DATA_W-1:0] wr_data;

    // ----------------------------------------
    // Controller -> Host response signals
    // ----------------------------------------
    logic              rsp_valid;
    logic              rsp_error;
    logic [DATA_W-1:0] rd_data;

    logic busy;
    logic init_done;
    logic refresh_due;

    // ----------------------------------------
    // Driver clocking block
    // Drive inputs away from the sampling edge
    // and sample DUT outputs at the clock edge.
    // ----------------------------------------
    clocking drv_cb @(posedge clk);
        //default input #1step output #1step;

        output cmd_valid;
        output cmd;
        output bank_addr;
        output row_addr;
        output col_addr;
        output wr_data;

        input cmd_ready;
        input rsp_valid;
        input rsp_error;
        input rd_data;
        input busy;
        input init_done;
        input refresh_due;
    endclocking

    // ----------------------------------------
    // Monitor clocking block
    // Observe all signals at the clocking event.
    // ----------------------------------------
    clocking mon_cb @(posedge clk);
        //default input #1step;

        input rst_n;

        input cmd_valid;
        input cmd_ready;
        input cmd;
        input bank_addr;
        input row_addr;
        input col_addr;
        input wr_data;

        input rsp_valid;
        input rsp_error;
        input rd_data;

        input busy;
        input init_done;
        input refresh_due;
    endclocking

    // ----------------------------------------
    // Modports
    // ----------------------------------------
    modport DUT (
        input  clk,
        input  rst_n,

        input  cmd_valid,
        output cmd_ready,
        input  cmd,
        input  bank_addr,
        input  row_addr,
        input  col_addr,
        input  wr_data,

        output rsp_valid,
        output rsp_error,
        output rd_data,

        output busy,
        output init_done,
        output refresh_due
    );

    modport DRIVER (
        clocking drv_cb,
        input clk,
        input rst_n
    );

    modport MONITOR (
        clocking mon_cb,
        input clk,
        input rst_n
    );

endinterface
