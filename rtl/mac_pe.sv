
module mac_pe #(
    parameter int DATA_WIDTH = 8,
    parameter int ACC_WIDTH  = 19
)(
    input  logic clk,
    input  logic rst_n,

    input  logic acc_clear,
    input  logic mac_en,

    input  logic signed [DATA_WIDTH-1:0] operand_a,
    input  logic signed [DATA_WIDTH-1:0] operand_b,

    output logic signed [ACC_WIDTH-1:0] acc_out
);

    // Product width for signed multiplication
    localparam int PRODUCT_WIDTH = 2 * DATA_WIDTH;

    // Internal product
    logic signed [PRODUCT_WIDTH-1:0] product;

    // Sign-extended product
    logic signed [ACC_WIDTH-1:0] product_extended;

    // Signed multiplication
    assign product = $signed(operand_a) * $signed(operand_b);

    // Extend product from 16 bits to 19 bits
    assign product_extended = {
        {(ACC_WIDTH-PRODUCT_WIDTH){product[PRODUCT_WIDTH-1]}},
        product
    };

    // Accumulator register
    always_ff @(posedge clk) begin

        if (!rst_n) begin
            acc_out <= '0;
        end

        else if (acc_clear) begin
            acc_out <= '0;
        end

        else if (mac_en) begin
            acc_out <= acc_out + product_extended;
        end

    end

endmodule
