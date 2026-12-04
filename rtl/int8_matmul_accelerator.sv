
module int8_matmul_accelerator #(
    parameter int MATRIX_SIZE = 8,
    parameter int DATA_WIDTH  = 8,
    parameter int ACC_WIDTH   = 19,
    parameter int INDEX_WIDTH = $clog2(MATRIX_SIZE),
    parameter int ADDR_WIDTH  = 2 * INDEX_WIDTH
)(
    input logic clk,
    input logic rst_n,

    // Computation control
    input logic start,
    output logic input_ready,
    output logic matrices_loaded,
    output logic busy,
    output logic done,

    // Matrix loading interface
    input logic wr_en,
    input logic wr_sel,
    input logic [ADDR_WIDTH-1:0] wr_addr,
    input logic signed [DATA_WIDTH-1:0] wr_data,

    // Result read interface
    input logic rd_en,
    input logic [ADDR_WIDTH-1:0] rd_addr,
    output logic signed [ACC_WIDTH-1:0] rd_data,
    output logic rd_valid,
    output logic result_valid
);

    localparam int NUM_ELEMENTS = MATRIX_SIZE * MATRIX_SIZE;

    // Matrix storage
    logic signed [DATA_WIDTH-1:0] a_mem [0:NUM_ELEMENTS-1];
    logic signed [DATA_WIDTH-1:0] b_mem [0:NUM_ELEMENTS-1];

    logic signed [ACC_WIDTH-1:0] c_mem [0:NUM_ELEMENTS-1];

    // Matrix loading tracking
    logic [NUM_ELEMENTS-1:0] a_written;
    logic [NUM_ELEMENTS-1:0] b_written;

    // Controller signals
    logic load_enable;
    logic mac_input_valid;
    logic mac_acc_clear;
    logic store_row_en;

    logic [INDEX_WIDTH-1:0] row_idx;
    logic [INDEX_WIDTH-1:0] k_idx;

    logic start_accepted;

    // Datapath signals
    logic signed [DATA_WIDTH-1:0] a_operand;

    logic [MATRIX_SIZE*DATA_WIDTH-1:0] b_vec;

    logic [MATRIX_SIZE*ACC_WIDTH-1:0] acc_vec;


    // -----------------------------------------------
    // Matrix loading and readiness
    // -----------------------------------------------

    assign matrices_loaded = (&a_written) && (&b_written);

    assign input_ready = load_enable;

    assign start_accepted = start && matrices_loaded;


    always_ff @(posedge clk) begin

        if (!rst_n) begin

            a_written <= '0;
            b_written <= '0;

        end

        else if (load_enable && wr_en) begin

            if (wr_sel == 1'b0) begin

                a_mem[wr_addr] <= wr_data;
                a_written[wr_addr] <= 1'b1;

            end

            else begin

                b_mem[wr_addr] <= wr_data;
                b_written[wr_addr] <= 1'b1;

            end

        end

    end


    // -----------------------------------------------
    // Operand selection
    // -----------------------------------------------

    // Broadcast A operand to all eight MAC lanes
    assign a_operand = a_mem[{row_idx, k_idx}];


    // Select eight elements from the current B row
    always_comb begin

        for (int lane = 0; lane < MATRIX_SIZE; lane++) begin

            b_vec[lane*DATA_WIDTH +: DATA_WIDTH] =
                b_mem[{k_idx, INDEX_WIDTH'(lane)}];

        end

    end


    // -----------------------------------------------
    // Controller
    // -----------------------------------------------

    matmul_controller #(
        .MATRIX_SIZE(MATRIX_SIZE),
        .INDEX_WIDTH(INDEX_WIDTH)
    ) u_controller (

        .clk(clk),
        .rst_n(rst_n),
        .start(start_accepted),

        .load_enable(load_enable),
        .busy(busy),
        .done(done),

        .mac_input_valid(mac_input_valid),
        .mac_acc_clear(mac_acc_clear),
        .store_row_en(store_row_en),

        .row_idx(row_idx),
        .k_idx(k_idx)

    );


    // -----------------------------------------------
    // Eight-lane MAC array
    // -----------------------------------------------

    mac_array_8lane #(
        .LANES(MATRIX_SIZE),
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) u_mac_array (

        .clk(clk),
        .rst_n(rst_n),

        .a(a_operand),
        .b_vec(b_vec),

        .input_valid(mac_input_valid),
        .acc_clear(mac_acc_clear),

        .acc_vec(acc_vec)

    );


    // -----------------------------------------------
    // Output matrix storage
    // -----------------------------------------------

    always_ff @(posedge clk) begin

        if (!rst_n) begin
            // Output memory is not reset.
            // result_valid prevents reading incomplete results.
        end

        else if (store_row_en) begin

            for (int lane = 0; lane < MATRIX_SIZE; lane++) begin

                c_mem[row_idx * MATRIX_SIZE + lane] <=
                    $signed(acc_vec[lane*ACC_WIDTH +: ACC_WIDTH]);

            end

        end

    end


    // -----------------------------------------------
    // Result-valid tracking
    // -----------------------------------------------

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            result_valid <= 1'b0;

        end

        else begin

            if (load_enable && start_accepted)
                result_valid <= 1'b0;

            else if (done)
                result_valid <= 1'b1;

        end

    end


    // -----------------------------------------------
    // Synchronous result read
    // -----------------------------------------------

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            rd_data  <= '0;
            rd_valid <= 1'b0;

        end

        else begin

            rd_valid <= rd_en && result_valid && !busy;

            if (rd_en && result_valid && !busy)
                rd_data <= c_mem[rd_addr];

        end

    end

endmodule
