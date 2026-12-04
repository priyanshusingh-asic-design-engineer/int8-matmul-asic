
module tb_matmul_controller;

    logic clk;
    logic rst_n;
    logic start;

    logic load_enable;
    logic busy;
    logic done;

    logic mac_input_valid;
    logic mac_acc_clear;
    logic store_row_en;

    logic [2:0] row_idx;
    logic [2:0] k_idx;


    matmul_controller dut (

        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .load_enable(load_enable),
        .busy(busy),
        .done(done),

        .mac_input_valid(mac_input_valid),
        .mac_acc_clear(mac_acc_clear),
        .store_row_en(store_row_en),

        .row_idx(row_idx),
        .k_idx(k_idx)

    );


    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end


    initial begin

        rst_n = 0;
        start = 0;

        // Apply reset
        repeat (2) @(posedge clk);
        #1;
        rst_n = 1;

        // Check IDLE state
        if (load_enable !== 1'b1)
            $fatal(1, "IDLE load_enable failed");

        if (busy !== 1'b0 || done !== 1'b0)
            $fatal(1, "IDLE status failed");


        // Issue start pulse
        @(negedge clk);
        start = 1;

        @(posedge clk);
        #1;
        start = 0;


        // Check all eight output rows
        for (int r = 0; r < 8; r++) begin

            // Check eight K operations
            for (int k = 0; k < 8; k++) begin

                if (mac_input_valid !== 1'b1)
                    $fatal(1, "MAC input valid failed");

                if (int'(row_idx) != r)
                    $fatal(1, "Row counter failed");

                if (int'(k_idx) != k)
                    $fatal(1, "K counter failed");

                if (mac_acc_clear !== (k == 0))
                    $fatal(1, "Accumulator clear failed");

                if (busy !== 1'b1)
                    $fatal(1, "Busy signal failed");

                @(posedge clk);
                #1;

            end


            // Check DRAIN state
            if (mac_input_valid !== 1'b0)
                $fatal(1, "DRAIN input valid failed");

            if (store_row_en !== 1'b0)
                $fatal(1, "DRAIN store enable failed");

            @(posedge clk);
            #1;


            // Check STORE_ROW state
            if (store_row_en !== 1'b1)
                $fatal(1, "STORE_ROW enable failed");

            if (int'(row_idx) != r)
                $fatal(1, "STORE_ROW address failed");

            if (mac_acc_clear !== 1'b0)
                $fatal(1, "Unexpected accumulator clear");

            @(posedge clk);
            #1;

        end


        // Check DONE state
        if (done !== 1'b1)
            $fatal(1, "DONE signal failed");

        if (busy !== 1'b0)
            $fatal(1, "Busy should be low in DONE");

        if (load_enable !== 1'b0)
            $fatal(1, "Loading should be disabled in DONE");


        // Return to IDLE
        @(posedge clk);
        #1;

        if (load_enable !== 1'b1)
            $fatal(1, "Controller did not return to IDLE");

        if (done !== 1'b0)
            $fatal(1, "DONE should be deasserted");

        $display("Controller FSM test passed!");
        $display("All 8 rows and 64 K-steps verified.");
        $display("All 8 output-row store operations verified.");

        $finish;

    end

endmodule
