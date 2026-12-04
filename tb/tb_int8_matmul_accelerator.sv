
module tb_int8_matmul_accelerator;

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

    int expected;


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
    // Matrix write task
    // -----------------------------------------------

    task automatic write_element(
        input logic select_matrix,
        input logic [5:0] address,
        input logic signed [7:0] data
    );

        @(negedge clk);

        // Verify that the accelerator accepts writes
        if (input_ready !== 1'b1)
            $fatal(1, "Accelerator is not ready for matrix loading");

        wr_en   = 1'b1;
        wr_sel  = select_matrix;
        wr_addr = address;
        wr_data = data;

        @(posedge clk);
        #1;

        wr_en = 1'b0;

    endtask


    // -----------------------------------------------
    // Result read and verification task
    // -----------------------------------------------

    task automatic check_result(
        input logic [5:0] address,
        input int expected_value
    );

        @(negedge clk);

        rd_en   = 1'b1;
        rd_addr = address;

        @(posedge clk);
        #1;

        if (rd_valid !== 1'b1)
            $fatal(1, "rd_valid failed at address %0d", address);

        // Convert signed 19-bit result into 32-bit integer
        if (int'($signed(rd_data)) !== expected_value)
            $fatal(
                1,
                "Mismatch at address %0d: expected %0d, received %0d",
                address,
                expected_value,
                $signed(rd_data)
            );

        @(negedge clk);
        rd_en = 1'b0;

    endtask


    // -----------------------------------------------
    // Main test sequence
    // -----------------------------------------------

    initial begin : MAIN_TEST

        int cycles;

        rst_n   = 1'b0;
        start   = 1'b0;

        wr_en   = 1'b0;
        wr_sel  = 1'b0;
        wr_addr = '0;
        wr_data = '0;

        rd_en   = 1'b0;
        rd_addr = '0;


        // -------------------------------------------
        // Reset
        // -------------------------------------------

        $display("Applying reset...");

        repeat (2) @(negedge clk);

        rst_n = 1'b1;


        // -------------------------------------------
        // Load identity matrix A
        // -------------------------------------------

        $display("Loading matrix A...");

        for (int r = 0; r < 8; r++) begin

            for (int c = 0; c < 8; c++) begin

                write_element(
                    1'b0,
                    6'(r*8+c),
                    (r == c) ? 8'sd1 : 8'sd0
                );

            end

        end


        // -------------------------------------------
        // Load matrix B
        // B[r][c] = r*8 + c - 32
        // -------------------------------------------

        $display("Loading matrix B...");

        for (int r = 0; r < 8; r++) begin

            for (int c = 0; c < 8; c++) begin

                write_element(
                    1'b1,
                    6'(r*8+c),
                    8'(r*8+c-32)
                );

            end

        end


        // -------------------------------------------
        // Verify matrix loading
        // -------------------------------------------

        if (matrices_loaded !== 1'b1)
            $fatal(1, "Matrix loading failed");

        $display("Both matrices loaded successfully");


        // -------------------------------------------
        // Start matrix multiplication
        // -------------------------------------------

        $display("Starting matrix multiplication...");

        @(negedge clk);
        start = 1'b1;

        @(posedge clk);
        #1;
        start = 1'b0;

        if (busy !== 1'b1)
            $fatal(1, "Accelerator did not start");


        // -------------------------------------------
        // Wait for completion with timeout
        // -------------------------------------------

        $display("Waiting for computation...");

        cycles = 0;

        while ((done !== 1'b1) && (cycles < 100)) begin

            @(posedge clk);
            #1;

            cycles++;

        end

        if (done !== 1'b1)
            $fatal(1, "Accelerator completion timeout");

        $display("Matrix multiplication completed!");
        $display("Computation cycles observed: %0d", cycles);


        // -------------------------------------------
        // Verify result-valid signal
        // -------------------------------------------

        @(posedge clk);
        #1;

        if (result_valid !== 1'b1)
            $fatal(1, "Result valid was not asserted");

        if (busy !== 1'b0)
            $fatal(1, "Busy should be low after completion");


        // -------------------------------------------
        // Read and verify all 64 output elements
        // -------------------------------------------

        $display("Checking output matrix...");

        for (int addr = 0; addr < 64; addr++) begin

            expected = addr - 32;

            check_result(
                6'(addr),
                expected
            );

        end


        // -------------------------------------------
        // Final verification
        // -------------------------------------------

        $display("--------------------------------");
        $display("COMPLETE ACCELERATOR TEST PASSED");
        $display("All 64 output elements verified.");
        $display("--------------------------------");

        $finish;

    end

endmodule
