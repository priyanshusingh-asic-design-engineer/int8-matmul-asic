
module tb_mac_array_8lane;

    localparam int LANES = 8;

    logic clk;
    logic rst_n;

    logic signed [7:0] a;
    logic [LANES*8-1:0] b_vec;

    logic input_valid;
    logic acc_clear;

    logic [LANES*19-1:0] acc_vec;

    mac_array_8lane #(
        .LANES(8),
        .DATA_WIDTH(8),
        .ACC_WIDTH(19)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .a(a),
        .b_vec(b_vec),
        .input_valid(input_valid),
        .acc_clear(acc_clear),
        .acc_vec(acc_vec)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        rst_n = 0;
        a = 0;
        b_vec = '0;
        input_valid = 0;
        acc_clear = 0;

        // Reset
        repeat (2) @(negedge clk);
        rst_n = 1;

        // K = 0
        @(negedge clk);

        a = 8'sd3;

        b_vec[0*8 +: 8] = 8'sd4;
        b_vec[1*8 +: 8] = 8'sd1;
        b_vec[2*8 +: 8] = -8'sd1;
        b_vec[3*8 +: 8] = 8'sd0;
        b_vec[4*8 +: 8] = -8'sd8;
        b_vec[5*8 +: 8] = 8'sd127;
        b_vec[6*8 +: 8] = -8'sd128;
        b_vec[7*8 +: 8] = 8'sd5;

        input_valid = 1;
        acc_clear = 1;

        // K = 1
        @(negedge clk);

        a = -8'sd2;

        b_vec[0*8 +: 8] = 8'sd5;
        b_vec[1*8 +: 8] = 8'sd2;
        b_vec[2*8 +: 8] = 8'sd4;
        b_vec[3*8 +: 8] = -8'sd3;
        b_vec[4*8 +: 8] = 8'sd1;
        b_vec[5*8 +: 8] = -8'sd128;
        b_vec[6*8 +: 8] = 8'sd127;
        b_vec[7*8 +: 8] = -8'sd5;

        acc_clear = 0;

        // K = 2
        @(negedge clk);

        a = 8'sd4;

        b_vec[0*8 +: 8] = 8'sd2;
        b_vec[1*8 +: 8] = 8'sd3;
        b_vec[2*8 +: 8] = -8'sd2;
        b_vec[3*8 +: 8] = 8'sd7;
        b_vec[4*8 +: 8] = 8'sd1;
        b_vec[5*8 +: 8] = 8'sd0;
        b_vec[6*8 +: 8] = -8'sd128;
        b_vec[7*8 +: 8] = 8'sd10;

        // Stop issuing products
        @(negedge clk);

        input_valid = 0;
        b_vec = '0;

        // Drain final product
        @(posedge clk);
        #1;

        // Check all eight accumulators

        if ($signed(acc_vec[0*19 +: 19]) !== 19'sd10)
            $fatal(1, "Lane 0 failed");

        if ($signed(acc_vec[1*19 +: 19]) !== 19'sd11)
            $fatal(1, "Lane 1 failed");

        if ($signed(acc_vec[2*19 +: 19]) !== -19'sd19)
            $fatal(1, "Lane 2 failed");

        if ($signed(acc_vec[3*19 +: 19]) !== 19'sd34)
            $fatal(1, "Lane 3 failed");

        if ($signed(acc_vec[4*19 +: 19]) !== -19'sd22)
    $fatal(1, "Lane 4 failed");

        if ($signed(acc_vec[5*19 +: 19]) !== 19'sd637)
            $fatal(1, "Lane 5 failed");

        if ($signed(acc_vec[6*19 +: 19]) !== -19'sd1150)
            $fatal(1, "Lane 6 failed");

        if ($signed(acc_vec[7*19 +: 19]) !== 19'sd65)
            $fatal(1, "Lane 7 failed");

        $display("All eight MAC lanes passed!");

        for (int i = 0; i < LANES; i++) begin
            $display(
                "MAC Lane %0d = %0d",
                i,
                $signed(acc_vec[i*19 +: 19])
            );
        end

        $finish;

    end

endmodule
