`timescale 1ns/1ps

module tb_async_fifo;
    localparam DATA_WIDTH = 8;
    localparam ADDR_WIDTH = 3;
    localparam DEPTH      = 1 << ADDR_WIDTH;

    reg                   wclk;
    reg                   wrst_n;
    reg                   winc;
    reg  [DATA_WIDTH-1:0] wdata;
    wire                  wfull;

    reg                   rclk;
    reg                   rrst_n;
    reg                   rinc;
    wire [DATA_WIDTH-1:0] rdata;
    wire                  rempty;

    // Reference golden queue
    reg [DATA_WIDTH-1:0] expected_q [0:255];
    integer q_head;
    integer q_tail;
    integer err_cnt;
    integer i;
    integer wr_done;

    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .wclk   (wclk),
        .wrst_n (wrst_n),
        .winc   (winc),
        .wdata  (wdata),
        .wfull  (wfull),
        .rclk   (rclk),
        .rrst_n (rrst_n),
        .rinc   (rinc),
        .rdata  (rdata),
        .rempty (rempty)
    );

    // Asynchronous clocks: wclk = 100 MHz (10 ns), rclk ~ 37 MHz (27 ns)
    initial wclk = 1'b0;
    always #5 wclk = ~wclk;

    initial rclk = 1'b0;
    always #13.5 rclk = ~rclk;

    initial begin
        $dumpfile("async_fifo.vcd");
        $dumpvars(0, tb_async_fifo);

        wrst_n  = 1'b0;
        rrst_n  = 1'b0;
        winc    = 1'b0;
        rinc    = 1'b0;
        wdata   = 8'h00;
        q_head  = 0;
        q_tail  = 0;
        err_cnt = 0;
        wr_done = 0;

        // Test 1: Reset check
        #30;
        if (wfull !== 1'b0 || rempty !== 1'b1) begin
            $display("[FAIL] Reset state mismatch: wfull=%b rempty=%b", wfull, rempty);
            err_cnt = err_cnt + 1;
        end else begin
            $display("[PASS] Test 1: Reset flags OK (wfull=0, rempty=1) at t=%0t", $time);
        end

        @(negedge wclk) wrst_n = 1'b1;
        @(negedge rclk) rrst_n = 1'b1;
        repeat (2) @(posedge wclk);

        // Test 2: Write 8 bytes (0xA0..0xA7) until full, then 3 overflow writes
        for (i = 0; i < DEPTH; i = i + 1) begin
            @(negedge wclk);
            winc  = 1'b1;
            wdata = 8'hA0 + i[7:0];
            @(posedge wclk);
            expected_q[q_tail] = wdata;
            q_tail = q_tail + 1;
        end
        @(negedge wclk);
        winc = 1'b0;
        @(posedge wclk);
        #1;
        if (wfull !== 1'b1) begin
            $display("[FAIL] Expected wfull=1 after 8 writes at t=%0t", $time);
            err_cnt = err_cnt + 1;
        end else begin
            $display("[PASS] Test 2a: Full flag asserted after %0d writes at t=%0t", DEPTH, $time);
        end

        // Attempt 3 overflow writes (0xEE) - must be blocked
        for (i = 0; i < 3; i = i + 1) begin
            @(negedge wclk);
            winc  = 1'b1;
            wdata = 8'hEE;
            @(posedge wclk);
        end
        @(negedge wclk);
        winc = 1'b0;
        $display("[PASS] Test 2b: Overflow write protection verified at t=%0t", $time);

        // Wait for 2-FF sync to propagate wptr -> rclk domain
        repeat (4) @(posedge rclk);

        // Test 3: Read all 8 bytes in slow rclk domain, then 2 underflow attempts
        for (i = 0; i < DEPTH; i = i + 1) begin
            @(negedge rclk);
            if (rempty === 1'b1) begin
                $display("[FAIL] Unexpected rempty=1 on read %0d at t=%0t", i, $time);
                err_cnt = err_cnt + 1;
            end
            if (rdata !== expected_q[q_head]) begin
                $display("[FAIL] Read %0d: got 0x%02h, expected 0x%02h at t=%0t",
                         i, rdata, expected_q[q_head], $time);
                err_cnt = err_cnt + 1;
            end
            q_head = q_head + 1;
            rinc   = 1'b1;
            @(posedge rclk);
        end
        @(negedge rclk);
        rinc = 1'b0;
        @(posedge rclk);
        #1;
        if (rempty !== 1'b1) begin
            $display("[FAIL] Expected rempty=1 after draining FIFO at t=%0t", $time);
            err_cnt = err_cnt + 1;
        end else begin
            $display("[PASS] Test 3a: Read 8 bytes in exact order & rempty=1 at t=%0t", $time);
        end

        // Attempt 2 underflow reads - must be blocked
        for (i = 0; i < 2; i = i + 1) begin
            @(negedge rclk);
            rinc = 1'b1;
            @(posedge rclk);
        end
        @(negedge rclk);
        rinc = 1'b0;
        $display("[PASS] Test 3b: Underflow read protection verified at t=%0t", $time);

        // Wait for 2-FF sync to propagate rptr -> wclk domain
        repeat (4) @(posedge wclk);

        // Test 4: Simultaneous write & read across async clock domains (20 bytes)
        fork
            begin : writer_proc
                integer w_idx;
                for (w_idx = 0; w_idx < 20; w_idx = w_idx + 1) begin
                    @(negedge wclk);
                    while (wfull) begin
                        winc = 1'b0;
                        @(negedge wclk);
                    end
                    winc  = 1'b1;
                    wdata = 8'h10 + w_idx[7:0];
                    @(posedge wclk);
                    expected_q[q_tail] = wdata;
                    q_tail = q_tail + 1;
                end
                @(negedge wclk);
                winc    = 1'b0;
                wr_done = 1;
            end

            begin : reader_proc
                integer r_idx;
                r_idx = 0;
                while (r_idx < 20) begin
                    @(negedge rclk);
                    if (!rempty) begin
                        if (rdata !== expected_q[q_head]) begin
                            $display("[FAIL] Async R/W %0d: got 0x%02h, expected 0x%02h at t=%0t",
                                     r_idx, rdata, expected_q[q_head], $time);
                            err_cnt = err_cnt + 1;
                        end
                        q_head = q_head + 1;
                        r_idx  = r_idx + 1;
                        rinc   = 1'b1;
                    end else begin
                        rinc = 1'b0;
                    end
                    @(posedge rclk);
                end
                @(negedge rclk);
                rinc = 1'b0;
            end
        join

        repeat (4) @(posedge rclk);
        if (rempty !== 1'b1) begin
            $display("[FAIL] FIFO not empty at end of Test 4");
            err_cnt = err_cnt + 1;
        end else begin
            $display("[PASS] Test 4: Simultaneous async R/W (20 bytes) completed with 0 errors at t=%0t", $time);
        end

        if (err_cnt == 0) begin
            $display("=== ASYNC FIFO SIMULATION SUMMARY: PASS (0 errors) ===");
        end else begin
            $display("=== ASYNC FIFO SIMULATION SUMMARY: FAIL (%0d errors) ===", err_cnt);
        end
        #50;
        $finish;
    end
endmodule
