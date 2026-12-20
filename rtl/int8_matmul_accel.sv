
module int8_matmul_accel #(
    parameter int MATRIX_SIZE  = 8,
    parameter int DATA_WIDTH   = 8,
    parameter int ACC_WIDTH    = 19,
    parameter int OUTPUT_WIDTH = 32,
    parameter int ADDR_WIDTH   = $clog2(MATRIX_SIZE*MATRIX_SIZE),
    parameter int K_WIDTH      = $clog2(MATRIX_SIZE)
)(
    input  logic clk,
    input  logic rst_n,

    // Matrix write interface
    input  logic wr_en,
    input  logic wr_target,
    input  logic [ADDR_WIDTH-1:0] wr_addr,
    input  logic [DATA_WIDTH-1:0] wr_data,

    // Computation control
    input  logic start,

    output logic ready,
    output logic busy,
    output logic done,

    // Output read interface
    input  logic rd_en,
    input  logic [ADDR_WIDTH-1:0] rd_addr,
    output logic [OUTPUT_WIDTH-1:0] rd_data,
    output logic rd_valid
);

    localparam int NUM_ELEMENTS = MATRIX_SIZE * MATRIX_SIZE;

    // ------------------------------------------------
    // 1. Matrix storage
    // ------------------------------------------------

    logic signed [DATA_WIDTH-1:0] matrix_a [0:NUM_ELEMENTS-1];
    logic signed [DATA_WIDTH-1:0] matrix_b [0:NUM_ELEMENTS-1];

    // Track which matrix elements have been written
    logic [NUM_ELEMENTS-1:0] a_valid;
    logic [NUM_ELEMENTS-1:0] b_valid;

    // ------------------------------------------------
    // 2. Controller signals
    // ------------------------------------------------

    typedef enum logic {
        IDLE,
        COMPUTE
    } state_t;

    state_t state;

    logic [K_WIDTH-1:0] k_idx;

    logic acc_clear;
    logic mac_en;

    // ------------------------------------------------
    // 3. MAC array interconnections
    // ------------------------------------------------

    logic [MATRIX_SIZE*DATA_WIDTH-1:0] row_operands;
    logic [MATRIX_SIZE*DATA_WIDTH-1:0] col_operands;

    logic [NUM_ELEMENTS*ACC_WIDTH-1:0] accumulators;

    // ------------------------------------------------
    // 4. Controller outputs
    // ------------------------------------------------

    assign busy = (state == COMPUTE);

    assign ready = (&a_valid) &&
                   (&b_valid) &&
                   (state == IDLE);

    assign mac_en = (state == COMPUTE);

    // Clear accumulators on the accepted start cycle
    assign acc_clear = (state == IDLE) &&
                       start && ready && !wr_en;

    // ------------------------------------------------
    // 5. Matrix loading
    // ------------------------------------------------

    // Matrix data registers are not reset.
    // Validity bits ensure that computation cannot
    // start until every matrix element is written.

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            a_valid <= '0;
            b_valid <= '0;

        end

        else if ((state == IDLE) && wr_en) begin

            if (wr_target == 1'b0) begin

                matrix_a[wr_addr] <= $signed(wr_data);
                a_valid[wr_addr]  <= 1'b1;

            end

            else begin

                matrix_b[wr_addr] <= $signed(wr_data);
                b_valid[wr_addr]  <= 1'b1;

            end

        end

    end

    // ------------------------------------------------
    // 6. Controller FSM
    // ------------------------------------------------

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            state <= IDLE;
            k_idx <= '0;
            done  <= 1'b0;

        end

        else begin

            case (state)

                // ------------------------------------
                IDLE: begin

                    if (wr_en) begin
                        done <= 1'b0;
                    end

                    if (start && ready && !wr_en) begin

                        state <= COMPUTE;
                        k_idx <= '0;
                        done  <= 1'b0;

                    end

                end

                // ------------------------------------
                COMPUTE: begin

                    if (k_idx == K_WIDTH'(MATRIX_SIZE-1)) begin

                        // Final MAC operation is performed
                        // on this same clock edge.
                        state <= IDLE;
                        done  <= 1'b1;

                    end

                    else begin

                        k_idx <= k_idx + 1'b1;

                    end

                end

                // ------------------------------------
                default: begin

                    state <= IDLE;
                    k_idx <= '0;
                    done  <= 1'b0;

                end

            endcase

        end

    end

    // ------------------------------------------------
    // 7. Operand selection and broadcast
    // ------------------------------------------------

    always_comb begin

        row_operands = '0;
        col_operands = '0;

        for (int r = 0; r < MATRIX_SIZE; r++) begin

    row_operands[r*DATA_WIDTH +: DATA_WIDTH] =
        matrix_a[r*MATRIX_SIZE + int'(k_idx)];

end

for (int c = 0; c < MATRIX_SIZE; c++) begin

    col_operands[c*DATA_WIDTH +: DATA_WIDTH] =
        matrix_b[int'(k_idx)*MATRIX_SIZE + c];

end

    end

    // ------------------------------------------------
    // 8. Instantiate 8x8 MAC array
    // ------------------------------------------------

    mac_array #(
        .MATRIX_SIZE(MATRIX_SIZE),
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) u_mac_array (

        .clk(clk),
        .rst_n(rst_n),

        .acc_clear(acc_clear),
        .mac_en(mac_en),

        .row_operands(row_operands),
        .col_operands(col_operands),

        .accumulators(accumulators)

    );

    // ------------------------------------------------
    // 9. Output read multiplexer
    // ------------------------------------------------

    
logic signed [ACC_WIDTH-1:0] selected_acc;

always_comb begin

    // Default accumulator selection
    selected_acc = '0;

    // Select one of the 64 accumulator registers
    for (int idx = 0; idx < NUM_ELEMENTS; idx++) begin

        if (rd_addr == ADDR_WIDTH'(idx)) begin

            selected_acc =
                $signed(accumulators[idx*ACC_WIDTH +: ACC_WIDTH]);

        end

    end

    // Default output values
    rd_data  = '0;
    rd_valid = 1'b0;

    if (rd_en && done) begin

        // Sign extension from 19 bits to 32 bits
        rd_data = {
            {(OUTPUT_WIDTH-ACC_WIDTH){selected_acc[ACC_WIDTH-1]}},
            selected_acc
        };

        rd_valid = 1'b1;

    end

end


endmodule
