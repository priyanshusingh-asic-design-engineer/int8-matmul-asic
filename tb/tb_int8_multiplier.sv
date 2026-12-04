
module tb_int8_multiplier;

    logic signed [7:0]  a;
    logic signed [7:0]  b;
    logic signed [15:0] product;

    int8_multiplier #(
        .DATA_WIDTH(8)
    ) dut (
        .a(a),
        .b(b),
        .product(product)
    );

    initial begin

        // Test 1: Positive multiplication
        a = 8'sd3;
        b = 8'sd4;
        #1;

        if (product !== 16'sd12)
            $fatal(1, "Test 1 failed");

        // Test 2: Negative result
        a = -8'sd2;
        b = 8'sd5;
        #1;

        if (product !== -16'sd10)
            $fatal(1, "Test 2 failed");

        // Test 3: Minimum INT8 multiplied by itself
        a = 8'sh80;
        b = 8'sh80;
        #1;

        if (product !== 16'sd16384)
            $fatal(1, "Test 3 failed");

        // Test 4: Minimum INT8 multiplied by maximum INT8
        a = 8'sh80;
        b = 8'sh7f;
        #1;

        if (product !== -16'sd16256)
            $fatal(1, "Test 4 failed");

        $display("All multiplier tests passed!");

        $finish;

    end

endmodule
