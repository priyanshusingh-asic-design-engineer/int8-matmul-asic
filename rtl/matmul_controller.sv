
module matmul_controller #(
    parameter int MATRIX_SIZE = 8,
    parameter int INDEX_WIDTH = $clog2(MATRIX_SIZE)
)(
    input logic clk,
    input logic rst_n,
    input logic start,

    // Control outputs
    output logic load_enable,
    output logic busy,
    output logic done,

    // Datapath control
    output logic mac_input_valid,
    output logic mac_acc_clear,
    output logic store_row_en,

    // Address counters
    output logic [INDEX_WIDTH-1:0] row_idx,
    output logic [INDEX_WIDTH-1:0] k_idx
);

    // Last valid matrix index
    localparam logic [INDEX_WIDTH-1:0] LAST_INDEX =
    INDEX_WIDTH'(MATRIX_SIZE - 1);

    // FSM states
    typedef enum logic [2:0] {
        IDLE,
        COMPUTE,
        DRAIN,
        STORE_ROW,
        DONE
    } state_t;

    state_t state, next_state;


    // ------------------------------------------------
    // Combinational FSM and control outputs
    // ------------------------------------------------

    always_comb begin

        next_state = state;

        load_enable   = 1'b0;
        busy          = 1'b0;
        done          = 1'b0;

        mac_input_valid = 1'b0;
        mac_acc_clear   = 1'b0;
        store_row_en    = 1'b0;

        case (state)

            // Wait for start and permit matrix loading
            IDLE: begin

                load_enable = 1'b1;

                if (start)
                    next_state = COMPUTE;

            end


            // Issue eight multiplication operations
            COMPUTE: begin

                busy = 1'b1;

                mac_input_valid = 1'b1;

                // Clear accumulators at K = 0
                mac_acc_clear = (k_idx == '0);

                if (k_idx == LAST_INDEX)
                    next_state = DRAIN;

            end


            // Consume the final pipelined product
            DRAIN: begin

                busy = 1'b1;

                next_state = STORE_ROW;

            end


            // Store completed output row
            STORE_ROW: begin

                busy = 1'b1;

                store_row_en = 1'b1;

                if (row_idx == LAST_INDEX)
                    next_state = DONE;
                else
                    next_state = COMPUTE;

            end


            // Completion indication
            DONE: begin

                done = 1'b1;

                next_state = IDLE;

            end


            default: begin

                next_state = IDLE;

            end

        endcase

    end


    // ------------------------------------------------
    // Sequential FSM and counters
    // Synchronous active-low reset
    // ------------------------------------------------

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            state   <= IDLE;
            row_idx <= '0;
            k_idx   <= '0;

        end

        else begin

            state <= next_state;


            // Initialize counters when start is accepted
            if ((state == IDLE) && start) begin

                row_idx <= '0;
                k_idx   <= '0;

            end


            // K counter
            else if (state == COMPUTE) begin

                if (k_idx == LAST_INDEX)
                    k_idx <= '0;

                else
                    k_idx <= k_idx + 1'b1;

            end


            // Row counter
            else if (state == STORE_ROW) begin

                if (row_idx == LAST_INDEX)
                    row_idx <= '0;

                else
                    row_idx <= row_idx + 1'b1;

            end

        end

    end

endmodule
