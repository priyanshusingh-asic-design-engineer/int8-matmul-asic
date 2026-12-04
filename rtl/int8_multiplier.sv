
module int8_multiplier #(
    parameter int DATA_WIDTH = 8
)(
    input  logic signed [DATA_WIDTH-1:0] a,
    input  logic signed [DATA_WIDTH-1:0] b,

    output logic signed [(2*DATA_WIDTH)-1:0] product
);

    always_comb begin
        product = $signed(a) * $signed(b);
    end

endmodule
