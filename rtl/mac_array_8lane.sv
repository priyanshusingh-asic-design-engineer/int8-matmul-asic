
module mac_array_8lane #(
    parameter int LANES      = 8,
    parameter int DATA_WIDTH = 8,
    parameter int ACC_WIDTH  = 19
)(
    input logic clk,
    input logic rst_n,

    // A operand is broadcast to all MAC lanes
    input logic signed [DATA_WIDTH-1:0] a,

    // Each lane receives an independent B operand.
    // Lane 0 occupies the least-significant DATA_WIDTH bits.
    input logic [LANES*DATA_WIDTH-1:0] b_vec,

    input logic input_valid,
    input logic acc_clear,

    // Packed accumulator outputs
    output logic [LANES*ACC_WIDTH-1:0] acc_vec
);

    genvar i;

    generate
        for (i = 0; i < LANES; i++) begin : gen_mac_lanes

            mac_lane #(
                .DATA_WIDTH(DATA_WIDTH),
                .ACC_WIDTH(ACC_WIDTH)
            ) u_mac_lane (

                .clk(clk),
                .rst_n(rst_n),

                .a(a),

                .b($signed(
                    b_vec[i*DATA_WIDTH +: DATA_WIDTH]
                )),

                .input_valid(input_valid),
                .acc_clear(acc_clear),

                .acc(
                    acc_vec[i*ACC_WIDTH +: ACC_WIDTH]
                )

            );

        end
    endgenerate

endmodule
