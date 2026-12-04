
module tb_mac_lane;

    logic clk;
    logic rst_n;

    logic signed [7:0] a;
    logic signed [7:0] b;

    logic input_valid;
    logic acc_clear;

    logic signed [18:0] acc;

    mac_lane #(
        .DATA_WIDTH(8),
        .ACC_WIDTH(19)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .a(a),
        .b(b),
        .input_valid(input_valid),
        .acc_clear(acc_clear),
        .acc(acc)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        rst_n = 0;
        a = 0;
        b = 0;
        input_valid = 0;
        acc_clear = 0;

        // Reset
        repeat (2) @(negedge clk);
        rst_n = 1;

        // Product 1: 3 * 4 = 12
        @(negedge clk);
        a = 8'sd3;
        b = 8'sd4;
        input_valid = 1;
        acc_clear = 1;

        // Product 2: -2 * 5 = -10
        @(negedge clk);
        a = -8'sd2;
        b = 8'sd5;
        acc_clear = 0;

        // Product 3: 4 * 2 = 8
        @(negedge clk);
        a = 8'sd4;
        b = 8'sd2;

        // Stop issuing products
        @(negedge clk);
        input_valid = 0;

        // Allow final product to accumulate
        @(negedge clk);

        if (acc !== 19'sd10)
            $fatal(1, "MAC test failed. Expected 10, got %0d", acc);

        $display("MAC lane test passed!");
        $display("Final accumulator = %0d", acc);

        $finish;

    end

endmodule
