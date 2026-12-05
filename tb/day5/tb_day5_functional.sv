
module tb_day5_functional;

    localparam int N = 8;
    localparam int ELEMENTS = N * N;

    logic clk;
    logic rst_n;

    logic start;
    logic input_ready;
    logic matrices_loaded;
    logic busy;
    logic done;

    logic wr_en;
    logic wr_sel;
    logic [5:0] wr_addr;
    logic signed [7:0] wr_data;

    logic rd_en;
    logic [5:0] rd_addr;
    logic signed [18:0] rd_data;
    logic rd_valid;
    logic result_valid;

    // Independent reference-model matrices
    logic signed [7:0] a_ref [0:ELEMENTS-1];
    logic signed [7:0] b_ref [0:ELEMENTS-1];

    // Expected results use 32-bit signed integers
    integer expected [0:ELEMENTS-1];

    int unsigned seed;


    // -----------------------------------------------
    // DUT
    // -----------------------------------------------

    int8_matmul_accelerator dut (

        .clk(clk),
        .rst_n(rst_n),

        .start(start),
        .input_ready(input_ready),
        .matrices_loaded(matrices_loaded),
        .busy(busy),
        .done(done),

        .wr_en(wr_en),
        .wr_sel(wr_sel),
        .wr_addr(wr_addr),
        .wr_data(wr_data),

        .rd_en(rd_en),
        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .rd_valid(rd_valid),
        .result_valid(result_valid)

    );


    // -----------------------------------------------
    // Clock generation
    // -----------------------------------------------

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end


    // -----------------------------------------------
    // Waveform generation
    // -----------------------------------------------

    initial begin
        $dumpfile("results/day5/accelerator_day5.vcd");
        $dumpvars(0, tb_day5_functional);
    end


    // -----------------------------------------------
    // Reset task
    // -----------------------------------------------

    task automatic apply_reset;

        @(negedge clk);

        rst_n = 1'b0;
        start = 1'b0;
        wr_en = 1'b0;
        rd_en = 1'b0;

        repeat (2) @(negedge clk);

        rst_n = 1'b1;

        @(posedge clk);
        #1;

    endtask


    // -----------------------------------------------
    // Matrix write task
    // -----------------------------------------------

    task automatic write_element(
        input logic select_matrix,
        input logic [5:0] address,
        input logic signed [7:0] data
    );

        @(negedge clk);

        if (input_ready !== 1'b1)
            $fatal(1, "Accelerator not ready for matrix loading");

        wr_en = 1'b1;
        wr_sel = select_matrix;
        wr_addr = address;
        wr_data = data;

        @(posedge clk);
        #1;

        wr_en = 1'b0;

    endtask


    // -----------------------------------------------
    // Load both matrices into accelerator
    // -----------------------------------------------

    task automatic load_matrices;

        for (int i = 0; i < ELEMENTS; i++) begin

            write_element(
                1'b0,
                6'(i),
                a_ref[i]
            );

        end

        for (int i = 0; i < ELEMENTS; i++) begin

            write_element(
                1'b1,
                6'(i),
                b_ref[i]
            );

        end

        if (matrices_loaded !== 1'b1)
            $fatal(1, "Matrix loading verification failed");

    endtask


    // -----------------------------------------------
    // Independent software reference model
    // -----------------------------------------------

    task automatic calculate_reference;

        integer sum;

        for (int row = 0; row < N; row++) begin

            for (int col = 0; col < N; col++) begin

                sum = 0;

                for (int k = 0; k < N; k++) begin

                    sum = sum +
                        (int'(a_ref[row*N+k]) *
                         int'(b_ref[k*N+col]));

                end

                expected[row*N+col] = sum;

            end

        end

    endtask


    // -----------------------------------------------
    // Run accelerator and verify all 64 outputs
    // -----------------------------------------------

    task automatic run_case(
        input string case_name
    );

        int cycles;

        $display("");
        $display("====================================");
        $display("TEST: %s", case_name);
        $display("====================================");

        // Calculate expected results
        calculate_reference();

        // Load operands
        load_matrices();

        // Start computation
        @(negedge clk);
        start = 1'b1;

        @(posedge clk);
        #1;

        start = 1'b0;

        if (busy !== 1'b1)
            $fatal(1, "Accelerator failed to start");

        // Wait for completion with timeout
        cycles = 0;

        while ((done !== 1'b1) && (cycles < 100)) begin

            @(posedge clk);
            #1;

            cycles++;

        end

        if (done !== 1'b1)
            $fatal(1, "Accelerator timeout in test: %s", case_name);

        // Allow result_valid to update on the next clock
        @(posedge clk);
        #1;

        if (result_valid !== 1'b1)
            $fatal(1, "Result valid not asserted");

        if (busy !== 1'b0)
            $fatal(1, "Busy not deasserted");

        $display("Computation completed.");
        $display("Completion wait cycles: %0d", cycles);

        // Read and compare all 64 outputs
        for (int i = 0; i < ELEMENTS; i++) begin

            @(negedge clk);

            rd_en = 1'b1;
            rd_addr = 6'(i);

            @(posedge clk);
            #1;

            if (rd_valid !== 1'b1)
                $fatal(1, "Invalid read response at address %0d", i);

            if (int'($signed(rd_data)) !== expected[i]) begin

                $fatal(
                    1,
                    "MISMATCH: %s | Address=%0d | Expected=%0d | Actual=%0d",
                    case_name,
                    i,
                    expected[i],
                    $signed(rd_data)
                );

            end

        end

        @(negedge clk);
        rd_en = 1'b0;

        $display("PASS: %s", case_name);
        $display("All 64 output elements matched.");

    endtask


    // -----------------------------------------------
    // Test incomplete matrix loading
    // -----------------------------------------------

    task automatic test_incomplete_loading;

        $display("");
        $display("Testing incomplete matrix loading...");

        apply_reset();

        // Load A, but do not load B
        for (int i = 0; i < ELEMENTS; i++) begin

            write_element(
                1'b0,
                6'(i),
                8'(i)
            );

        end

        if (matrices_loaded !== 1'b0)
            $fatal(1, "Incomplete matrices incorrectly marked loaded");

        // Attempt to start
        @(negedge clk);
        start = 1'b1;

        @(posedge clk);
        #1;

        start = 1'b0;

        if (busy !== 1'b0)
            $fatal(1, "Accelerator started with incomplete matrices");

        if (done !== 1'b0)
            $fatal(1, "Unexpected completion");

        if (input_ready !== 1'b1)
            $fatal(1, "Accelerator should remain in IDLE");

        $display("PASS: Incomplete matrix loading rejected.");

    endtask


    // -----------------------------------------------
    // Test reset during computation
    // -----------------------------------------------

    task automatic test_reset_during_compute;

        $display("");
        $display("Testing reset during computation...");

        // Matrices are already loaded from the previous test.
        @(negedge clk);
        start = 1'b1;

        @(posedge clk);
        #1;

        start = 1'b0;

        if (busy !== 1'b1)
            $fatal(1, "Accelerator did not start before reset test");

        // Allow computation to proceed for several clocks
        repeat (4) begin
            @(posedge clk);
            #1;
        end

        // Assert synchronous active-low reset
        @(negedge clk);
        rst_n = 1'b0;

        repeat (2) @(negedge clk);

        rst_n = 1'b1;

        @(posedge clk);
        #1;

        if (busy !== 1'b0)
            $fatal(1, "Busy not cleared by reset");

        if (done !== 1'b0)
            $fatal(1, "Done not cleared by reset");

        if (result_valid !== 1'b0)
            $fatal(1, "Result valid not cleared by reset");

        if (matrices_loaded !== 1'b0)
            $fatal(1, "Matrix-written tracking not cleared by reset");

        if (input_ready !== 1'b1)
            $fatal(1, "Accelerator did not return to IDLE after reset");

        $display("PASS: Reset successfully aborted computation.");

    endtask


    // -----------------------------------------------
    // Main verification sequence
    // -----------------------------------------------

    initial begin : MAIN_TEST

        rst_n = 1'b0;
        start = 1'b0;

        wr_en = 1'b0;
        wr_sel = 1'b0;
        wr_addr = '0;
        wr_data = '0;

        rd_en = 1'b0;
        rd_addr = '0;


        // Initial reset
        apply_reset();


        // Test 1: Incomplete matrix loading
        test_incomplete_loading();


        // -------------------------------------------
        // Test 2: Identity matrix
        // -------------------------------------------

        for (int i = 0; i < ELEMENTS; i++) begin

            a_ref[i] =
                ((i / N) == (i % N)) ? 8'sd1 : 8'sd0;

            b_ref[i] = $signed(8'(i - 32));

        end

        run_case("Identity matrix");


        // -------------------------------------------
        // Test 3: All-zero matrices
        // -------------------------------------------

        for (int i = 0; i < ELEMENTS; i++) begin

            a_ref[i] = 8'sd0;
            b_ref[i] = 8'sd0;

        end

        run_case("Zero matrices");


        // -------------------------------------------
        // Test 4: Mixed positive and negative values
        // -------------------------------------------

        for (int i = 0; i < ELEMENTS; i++) begin

            a_ref[i] = $signed(8'((i % 11) - 5));
            b_ref[i] = $signed(8'((i % 9) - 4));

        end

        run_case("Mixed signed matrices");


        // -------------------------------------------
        // Test 5: Maximum positive INT8 values
        // -------------------------------------------

        for (int i = 0; i < ELEMENTS; i++) begin

            a_ref[i] = 8'sh7F;
            b_ref[i] = 8'sh7F;

        end

        run_case("Maximum positive INT8 boundary");


        // -------------------------------------------
        // Test 6: Minimum INT8 values
        // (-128) * (-128)
        // -------------------------------------------

        for (int i = 0; i < ELEMENTS; i++) begin

            a_ref[i] = 8'sh80;
            b_ref[i] = 8'sh80;

        end

        run_case("Minimum INT8 multiplied by minimum INT8");


        // -------------------------------------------
        // Test 7: Mixed boundary values
        // (-128) * (+127)
        // -------------------------------------------

        for (int i = 0; i < ELEMENTS; i++) begin

            a_ref[i] = 8'sh80;
            b_ref[i] = 8'sh7F;

        end

        run_case("Minimum by maximum INT8 boundary");


        // -------------------------------------------
        // Test 8: Reproducible random matrices
        // -------------------------------------------

        seed = 32'h1ACE_B00C;

        for (int i = 0; i < ELEMENTS; i++) begin

            a_ref[i] = $signed(8'($urandom(seed)));
            b_ref[i] = $signed(8'($urandom(seed)));

        end

        run_case("Random signed INT8 matrices");


        // -------------------------------------------
        // Test 9: Reset during computation
        // -------------------------------------------

        test_reset_during_compute();


        // -------------------------------------------
        // Test 10: Reload after reset
        // -------------------------------------------

        run_case("Random matrices after reset and reload");


        // -------------------------------------------
        // Final verification
        // -------------------------------------------

        $display("");
        $display("==========================================");
        $display("DAY 5 FUNCTIONAL VERIFICATION PASSED");
        $display("All test scenarios completed successfully.");
        $display("==========================================");

        $finish;

    end

endmodule
