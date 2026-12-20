
module mac_array #(
    parameter int MATRIX_SIZE = 8,
    parameter int DATA_WIDTH  = 8,
    parameter int ACC_WIDTH   = 19
)(
    input  logic clk,
    input  logic rst_n,

    input  logic acc_clear,
    input  logic mac_en,

    // One operand for each row of the PE array
    input  logic [MATRIX_SIZE*DATA_WIDTH-1:0] row_operands,

    // One operand for each column of the PE array
    input  logic [MATRIX_SIZE*DATA_WIDTH-1:0] col_operands,

    // Accumulator output from every PE
    output logic [MATRIX_SIZE*MATRIX_SIZE*ACC_WIDTH-1:0]
                 accumulators
);

    genvar i, j;

    generate

        for (i = 0; i < MATRIX_SIZE; i = i + 1) begin : gen_row

            for (j = 0; j < MATRIX_SIZE; j = j + 1) begin : gen_col

                localparam int PE_INDEX = i*MATRIX_SIZE + j;

                mac_pe #(
                    .DATA_WIDTH(DATA_WIDTH),
                    .ACC_WIDTH(ACC_WIDTH)
                ) u_mac_pe (

                    .clk       (clk),
                    .rst_n     (rst_n),

                    .acc_clear (acc_clear),
                    .mac_en    (mac_en),

                    .operand_a (
                        row_operands[i*DATA_WIDTH +: DATA_WIDTH]
                    ),

                    .operand_b (
                        col_operands[j*DATA_WIDTH +: DATA_WIDTH]
                    ),

                    .acc_out (
                        accumulators[PE_INDEX*ACC_WIDTH +: ACC_WIDTH]
                    )

                );

            end

        end

    endgenerate

endmodule
