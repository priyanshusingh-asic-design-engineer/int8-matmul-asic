
module tb_int8_matmul_accel;

    localparam int MATRIX_SIZE = 8;
    localparam int NUM_ELEMENTS = 64;
    localparam int DATA_WIDTH = 8;
    localparam int ADDR_WIDTH = 6;
    localparam int OUTPUT_WIDTH = 32;

    // ------------------------------------------------
    // DUT interface signals
    // ------------------------------------------------

    logic clk;
    logic rst_n;

    logic wr_en;
    logic wr_target;
    logic [ADDR_WIDTH-1:0] wr_addr;
    logic [DATA_WIDTH-1:0] wr_data;

    logic start;

    logic ready;
    logic busy;
    logic done;

    logic rd_en;
    logic [ADDR_WIDTH-1:0] rd_addr;
    logic [OUTPUT_WIDTH-1:0] rd_data;
    logic rd_valid;

    // ------------------------------------------------
    // Reference matrices and expected outputs
    // ------------------------------------------------

    logic signed [7:0] test_a [0:63];
    logic signed [7:0] test_b [0:63];

    integer signed expected [0:63];

    integer error_count;

    // ------------------------------------------------
    // DUT instantiation
    // ------------------------------------------------

    int8_matmul_accel dut (

        .clk       (clk),
        .rst_n     (rst_n),

        .wr_en     (wr_en),
        .wr_target (wr_target),
        .wr_addr   (wr_addr),
        .wr_data   (wr_data),

        .start     (start),

        .ready     (ready),
        .busy      (busy),
        .done      (done),

        .rd_en     (rd_en),
        .rd_addr   (rd_addr),
        .rd_data   (rd_data),
        .rd_valid  (rd_valid)

    );
initial begin
    $dumpfile("results/day5_functional.vcd");
    $dumpvars(0, tb_int8_matmul_accel);
end
    // ------------------------------------------------
    // Clock generation: 10 ns period
    // ------------------------------------------------

    initial begin
        clk = 1'b0;

        forever begin
            #5 clk = 1'b1;
            #5 clk = 1'b0;
        end
    end

    // ------------------------------------------------
    // Generate test vectors
    // ------------------------------------------------

    task automatic generate_vectors(input integer mode);

        integer i;

        begin

            for (i = 0; i < NUM_ELEMENTS; i++) begin

                case (mode)

                    // Test 1: Maximum positive result
                    0: begin
                        test_a[i] = 8'sh80;
                        test_b[i] = 8'sh80;
                    end

                    // Test 2: Maximum negative result
                    1: begin
                        test_a[i] = 8'sh80;
                        test_b[i] = 8'sd127;
                    end

                    // Test 3: Mixed positive and negative
                    2: begin
                        test_a[i] = 8'((i % 17) - 8);
                        test_b[i] = 8'((i % 13) - 6);
                    end

                    // Test 4: Random signed INT8 data
                    3: begin
                        test_a[i] = 8'($urandom);
                        test_b[i] = 8'($urandom);
                    end

                    default: begin
                        test_a[i] = '0;
                        test_b[i] = '0;
                    end

                endcase

            end

        end

    endtask

    // ------------------------------------------------
    // Calculate expected matrix multiplication
    // ------------------------------------------------

    task automatic calculate_reference;

        integer i, j, k;

        longint signed sum;

        begin

            for (i = 0; i < MATRIX_SIZE; i++) begin

                for (j = 0; j < MATRIX_SIZE; j++) begin

                    sum = 0;

                    for (k = 0; k < MATRIX_SIZE; k++) begin

                        sum = sum +
                            (longint'(test_a[i*MATRIX_SIZE+k]) *
                             longint'(test_b[k*MATRIX_SIZE+j]));

                    end

                    expected[i*MATRIX_SIZE+j] = int'(sum);

                end

            end

        end

    endtask

    // ------------------------------------------------
    // Load matrices into accelerator
    // ------------------------------------------------

    task automatic load_matrices;

        integer i;

        begin

            // Load matrix A

            for (i = 0; i < NUM_ELEMENTS; i++) begin

                @(negedge clk);

                wr_en     = 1'b1;
                wr_target = 1'b0;
                wr_addr   = ADDR_WIDTH'(i);
                wr_data   = test_a[i];

                @(posedge clk);

            end

            // Load matrix B

            for (i = 0; i < NUM_ELEMENTS; i++) begin

                @(negedge clk);

                wr_en     = 1'b1;
                wr_target = 1'b1;
                wr_addr   = ADDR_WIDTH'(i);
                wr_data   = test_b[i];

                @(posedge clk);

            end

            @(negedge clk);

            wr_en = 1'b0;

            #1;

            if (ready !== 1'b1) begin
                $fatal(1, "ERROR: Accelerator did not become ready");
            end

            $display("INFO: Both matrices loaded successfully");

        end

    endtask

    // ------------------------------------------------
    // Start computation and wait for completion
    // ------------------------------------------------

    task automatic start_computation;

        integer timeout_count;

        begin

            @(negedge clk);

            start = 1'b1;

            @(posedge clk);

            #1;

            start = 1'b0;

            if (busy !== 1'b1) begin
                $fatal(1, "ERROR: Accelerator did not enter COMPUTE");
            end

            timeout_count = 0;

            while ((done !== 1'b1) && (timeout_count < 12)) begin

                @(posedge clk);

                #1;

                timeout_count = timeout_count + 1;

            end

            if (done !== 1'b1) begin
                $fatal(1, "ERROR: Computation timeout");
            end

            if (busy !== 1'b0) begin
                $fatal(1, "ERROR: Busy signal still asserted after done");
            end

            $display("INFO: Computation completed successfully");

        end

    endtask

    // ------------------------------------------------
    // Read and compare all 64 output elements
    // ------------------------------------------------

    task automatic check_outputs(input integer test_number);

        integer i;

        begin

            @(negedge clk);

            rd_en = 1'b1;

            for (i = 0; i < NUM_ELEMENTS; i++) begin

                rd_addr = ADDR_WIDTH'(i);

                // Allow combinational output mux to settle
                #1;

                if (rd_valid !== 1'b1) begin

                    $display(
                        "ERROR: rd_valid invalid at address %0d",
                        i
                    );

                    error_count = error_count + 1;

                end

                if ($signed(rd_data) !== expected[i]) begin

                    $display(
                        "MISMATCH: Test=%0d Address=%0d Expected=%0d Actual=%0d",
                        test_number,
                        i,
                        expected[i],
                        $signed(rd_data)
                    );

                    error_count = error_count + 1;

                end

                #1;

            end

            rd_en = 1'b0;

            $display(
                "INFO: Completed output comparison for Test %0d",
                test_number
            );

        end

    endtask

    // ------------------------------------------------
    // Execute one complete test
    // ------------------------------------------------

    task automatic run_test(input integer mode);

        begin

            generate_vectors(mode);

            calculate_reference();

            load_matrices();

            start_computation();

            check_outputs(mode + 1);

            if (error_count == 0) begin
                $display("PASS: Test %0d", mode + 1);
            end

        end

    endtask

    // ------------------------------------------------
    // Main test sequence
    // ------------------------------------------------

    initial begin

        error_count = 0;

        rst_n     = 1'b0;

        wr_en     = 1'b0;
        wr_target = 1'b0;
        wr_addr   = '0;
        wr_data   = '0;

        start     = 1'b0;

        rd_en     = 1'b0;
        rd_addr   = '0;

        // Reset for three rising clock edges
        repeat (3) @(posedge clk);

        @(negedge clk);

        rst_n = 1'b1;

        #1;

        $display("------------------------------------");
        $display("INT8 MATMUL ACCELERATOR TESTBENCH");
        $display("------------------------------------");

        // Test that start is ignored before matrices are loaded

        @(negedge clk);

        start = 1'b1;

        @(posedge clk);

        #1;

        start = 1'b0;

        if (busy !== 1'b0 || done !== 1'b0) begin
            $fatal(1, "ERROR: Accelerator started before matrices were loaded");
        end

        $display("PASS: Start gating test");

        // Test 1: Maximum positive accumulation
        run_test(0);

        // Test 2: Maximum negative accumulation
        run_test(1);

        // Test 3: Mixed positive and negative
        run_test(2);

        // Test 4: Random signed INT8 matrices
        run_test(3);

        // Final result
        $display("------------------------------------");

        if (error_count == 0) begin

            $display("ALL FUNCTIONAL TESTS PASSED");

        end

        else begin

            $display("FUNCTIONAL TESTS FAILED");
            $display("Total errors: %0d", error_count);

            $fatal(1, "Functional verification failed");

        end

        $display("------------------------------------");

        $finish;

    end

endmodule
