module ddr5_controller #(
    parameter DATA_W = 32,
    parameter BANK_W = 2,
    parameter ROW_W  = 4,
    parameter COL_W  = 4,

    parameter NUM_BANKS = 4,

    // 單位為 clock cycles
    parameter INIT_CYCLES      = 10,
    parameter T_RCD            = 3,  //ACT 後的簡化等待時間
    parameter T_RP             = 3,  //PRECHARGE 後的簡化等待時間
    parameter T_RAS            = 5,  //ACT 到允許 PRECHARGE 的最短時間
    parameter T_RFC            = 8,  //Refresh 的簡化 busy 時間
    parameter REFRESH_INTERVAL = 100
)(
    input wire clk,
    input wire rst_n,

    // Host command interface
    input wire       cmd_valid,
    output wire      cmd_ready,
    input wire [2:0] cmd,

    input wire [BANK_W-1:0] bank_addr,
    input wire [ROW_W-1:0]  row_addr,
    input wire [COL_W-1:0]  col_addr,
    input wire [DATA_W-1:0] wr_data,

    // Response interface
    output reg              rsp_valid,
    output reg              rsp_error,
    output reg [DATA_W-1:0] rd_data,

    output wire busy,
    output reg  init_done,
    output reg  refresh_due
);

    // --------------------------------------------------
    // 1. Simplified command encoding
    // These are custom teaching encodings, not JEDEC codes.
    // --------------------------------------------------
    localparam [2:0] CMD_NOP       = 3'b000;
    localparam [2:0] CMD_ACT       = 3'b001;
    localparam [2:0] CMD_READ      = 3'b010;
    localparam [2:0] CMD_WRITE     = 3'b011;
    localparam [2:0] CMD_PRECHARGE = 3'b100;
    localparam [2:0] CMD_REFRESH   = 3'b101;

    // --------------------------------------------------
    // 2. Memory organization
    // mem[bank][row][column] is represented as a
    // flattened memory array for Verilog-2001.
    // --------------------------------------------------
    localparam NUM_ROWS = (1 << ROW_W);
    localparam NUM_COLS = (1 << COL_W);
    localparam MEM_SIZE = NUM_BANKS * NUM_ROWS * NUM_COLS;

    reg [DATA_W-1:0] mem [0:MEM_SIZE-1];

    // --------------------------------------------------
    // 3. Per-bank state
    // --------------------------------------------------
    reg                  bank_open [0:NUM_BANKS-1];
    reg [ROW_W-1:0]      open_row  [0:NUM_BANKS-1];

    reg [7:0] trcd_cnt [0:NUM_BANKS-1]; //ACT 後，等待多久才能 READ / WRITE
    reg [7:0] trp_cnt  [0:NUM_BANKS-1]; //PRECHARGE 後的簡化等待時間
    reg [7:0] tras_cnt [0:NUM_BANKS-1]; //ACT 到允許 PRECHARGE 的最短時間

    // --------------------------------------------------
    // 4. Initialization and refresh counters
    // --------------------------------------------------
    reg [15:0] init_cnt;
    reg [15:0] refresh_interval_cnt;

    reg [7:0] refresh_busy_cnt;
    reg       refresh_busy;

    integer i;
    integer j;

    reg all_banks_closed;
    reg all_banks_precharged;

    // --------------------------------------------------
    // 5. Command handshake and status
    // --------------------------------------------------
    assign cmd_ready = init_done && !refresh_busy;
    assign busy      = !init_done || refresh_busy;

    wire cmd_accept;
    assign cmd_accept = cmd_valid && cmd_ready;

    // --------------------------------------------------
    // 6. Check whether every bank can be refreshed
    // --------------------------------------------------
    always @(*) begin
        all_banks_closed     = 1'b1;
        all_banks_precharged = 1'b1;

        for (j = 0; j < NUM_BANKS; j = j + 1) begin
            if (bank_open[j])
                all_banks_closed = 1'b0;

            if (trp_cnt[j] != 0)
                all_banks_precharged = 1'b0;
        end
    end

    // --------------------------------------------------
    // 7. Main controller
    // --------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            init_cnt            <= 0;
            init_done           <= 1'b0;

            refresh_interval_cnt <= 0;
            refresh_busy_cnt     <= 0;
            refresh_busy         <= 1'b0;
            refresh_due          <= 1'b0;

            rsp_valid <= 1'b0;
            rsp_error <= 1'b0;
            rd_data   <= 0;

            for (i = 0; i < NUM_BANKS; i = i + 1) begin
                bank_open[i] <= 1'b0;
                open_row[i]  <= 0;

                trcd_cnt[i] <= 0;
                trp_cnt[i]  <= 0;
                tras_cnt[i] <= 0;
            end

            // Behavioral model: clear memory for simulation.
            for (i = 0; i < MEM_SIZE; i = i + 1)
                mem[i] <= 0;

        end else begin

            // ------------------------------------------
            // A. Default response signals
            // ------------------------------------------
            rsp_valid <= 1'b0;
            rsp_error <= 1'b0;

            // ------------------------------------------
            // B. Initialization
            // ------------------------------------------
            if (!init_done) begin
                if (init_cnt >= INIT_CYCLES - 1) begin
                    init_done <= 1'b1;
                end else begin
                    init_cnt <= init_cnt + 1'b1;
                end
            end

            // ------------------------------------------
            // C. Per-bank timing countdown
            // ------------------------------------------
            for (i = 0; i < NUM_BANKS; i = i + 1) begin
                if (trcd_cnt[i] != 0)
                    trcd_cnt[i] <= trcd_cnt[i] - 1'b1;

                if (trp_cnt[i] != 0)
                    trp_cnt[i] <= trp_cnt[i] - 1'b1;

                if (tras_cnt[i] != 0)
                    tras_cnt[i] <= tras_cnt[i] - 1'b1;
            end

            // ------------------------------------------
            // D. Refresh interval scheduling
            // ------------------------------------------
            if (init_done && !refresh_due && !refresh_busy) begin
                if (refresh_interval_cnt >= REFRESH_INTERVAL - 1) begin
                    refresh_due <= 1'b1;
                end else begin
                    refresh_interval_cnt <=
                        refresh_interval_cnt + 1'b1;
                end
            end

            // ------------------------------------------
            // E. Refresh busy countdown
            // ------------------------------------------
            if (refresh_busy) begin
                if (refresh_busy_cnt <= 1) begin
                    refresh_busy_cnt      <= 0;
                    refresh_busy          <= 1'b0;
                    refresh_due           <= 1'b0;
                    refresh_interval_cnt  <= 0;
                end else begin
                    refresh_busy_cnt <= refresh_busy_cnt - 1'b1;
                end
            end

            // ------------------------------------------
            // F. Execute accepted commands
            // ------------------------------------------
            if (cmd_accept && cmd != CMD_NOP) begin
                rsp_valid <= 1'b1;

                case (cmd)

                    // ----------------------------------
                    // ACT: open a row in a closed bank
                    // ----------------------------------
                    CMD_ACT: begin
                        if (bank_addr < NUM_BANKS &&
                            !bank_open[bank_addr] &&
			    tras_cnt[bank_addr] == 0 &&
                            trp_cnt[bank_addr] == 0) begin

                            bank_open[bank_addr] <= 1'b1;
                            open_row[bank_addr]  <= row_addr;

                            trcd_cnt[bank_addr] <= T_RCD;
                            tras_cnt[bank_addr] <= T_RAS;

                        end else begin
                            rsp_error <= 1'b1;
                        end
                    end

                    // ----------------------------------
                    // READ: read from the currently open row
                    // ----------------------------------
                    CMD_READ: begin
                        if (bank_addr < NUM_BANKS &&
                            bank_open[bank_addr] &&
                            trcd_cnt[bank_addr] == 0) begin

                            rd_data <= mem[
                                bank_addr * NUM_ROWS * NUM_COLS +
                                open_row[bank_addr] * NUM_COLS +
                                col_addr
                            ];

                        end else begin
                            rsp_error <= 1'b1;
                        end
                    end

                    // ----------------------------------
                    // WRITE: write to the currently open row
                    // ----------------------------------
                    CMD_WRITE: begin
                        if (bank_addr < NUM_BANKS &&
                            bank_open[bank_addr] &&
                            trcd_cnt[bank_addr] == 0) begin

                            mem[
                                bank_addr * NUM_ROWS * NUM_COLS +
                                open_row[bank_addr] * NUM_COLS +
                                col_addr
                            ] <= wr_data;

                        end else begin
                            rsp_error <= 1'b1;
                        end
                    end

                    // ----------------------------------
                    // PRECHARGE: close an open bank
                    // ----------------------------------
                    CMD_PRECHARGE: begin
                        if (bank_addr < NUM_BANKS &&
                            bank_open[bank_addr] &&
                            tras_cnt[bank_addr] == 0) begin

                            bank_open[bank_addr] <= 1'b0;
                            trp_cnt[bank_addr]   <= T_RP;

                        end else begin
                            rsp_error <= 1'b1;
                        end
                    end

                    // ----------------------------------
                    // REFRESH: all banks must be closed,
                    // and tRP must have elapsed for all banks
                    // ----------------------------------
                    CMD_REFRESH: begin
                        if (all_banks_closed &&
                            all_banks_precharged) begin

                            refresh_busy     <= 1'b1;
                            refresh_busy_cnt <= T_RFC;

                        end else begin
                            rsp_error <= 1'b1;
                        end
                    end

                    default: begin
                        rsp_error <= 1'b1;
                    end

                endcase
            end
        end
    end

endmodule
