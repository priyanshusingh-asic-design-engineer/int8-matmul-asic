
module mac_lane #(
    parameter int DATA_WIDTH = 8,
    parameter int ACC_WIDTH  = 19
)(
    input  logic clk,
    input  logic rst_n,

    input  logic signed [DATA_WIDTH-1:0] a,
    input  logic signed [DATA_WIDTH-1:0] b,

    input  logic input_valid,
    input  logic acc_clear,

    output logic signed [ACC_WIDTH-1:0] acc
);

    localparam int PRODUCT_WIDTH = 2 * DATA_WIDTH;

    // Combinational multiplier output
    logic signed [PRODUCT_WIDTH-1:0] product_comb;

    // Product pipeline register
    logic signed [PRODUCT_WIDTH-1:0] product_pipe;

    // Pipeline valid register
    logic product_valid_pipe;

    // Sign-extended product
    logic signed [ACC_WIDTH-1:0] product_extended;

    // Multiplier
    int8_multiplier #(
        .DATA_WIDTH(DATA_WIDTH)
    ) u_multiplier (
        .a(a),
        .b(b),
        .product(product_comb)
    );

    // Sign extension
    assign product_extended = {
        {(ACC_WIDTH-PRODUCT_WIDTH){product_pipe[PRODUCT_WIDTH-1]}},
        product_pipe
    };

    // Product pipeline and accumulator
    // Synchronous active-low reset
    always_ff @(posedge clk) begin

        if (!rst_n) begin

            product_pipe       <= '0;
            product_valid_pipe <= 1'b0;
            acc                <= '0;

        end
        else begin

            // Capture multiplication result
            product_valid_pipe <= input_valid;

            if (input_valid) begin
                product_pipe <= product_comb;
            end

            // Clear accumulator at beginning of a new row
            if (acc_clear) begin

                acc <= '0;

            end

            // Accumulate previously registered product
            else if (product_valid_pipe) begin

                acc <= acc + product_extended;

            end

        end

    end

endmodule
