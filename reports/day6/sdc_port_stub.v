module int8_matmul_accelerator (
    input clk,
    input rst_n,
    input start,

    output input_ready,
    output matrices_loaded,
    output busy,
    output done,

    input wr_en,
    input wr_sel,
    input [5:0] wr_addr,
    input [7:0] wr_data,

    input rd_en,
    input [5:0] rd_addr,

    output [18:0] rd_data,
    output rd_valid,
    output result_valid
);

endmodule
