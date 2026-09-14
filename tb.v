`timescale 1ns / 1ps

module fifo_param_tb;

    // Testbench Parameters
    parameter DEPTH = 8;
    parameter WIDTH = 8;

    reg             clk;
    reg             rst;
    reg             wr;
    reg             rd;
    reg [WIDTH-1:0] w_data;
    wire [WIDTH-1:0] r_data;
    wire            full;
    wire            empty;

    // Instantiate Parametrized DUT
    fifo_param #(
        .DEPTH(DEPTH),
        .WIDTH(WIDTH)
    ) uut (
        .clk(clk),
        .rst(rst),
        .wr(wr),
        .rd(rd),
        .w_data(w_data),
        .r_data(r_data),
        .full(full),
        .empty(empty)
    );

    // Waveform dump configuration for EPWave / GTKWave
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, fifo_param_tb);
    end

    // Dynamic Terminal Monitor
    initial begin
        $monitor("[%0t ns] rst=%b | wr=%b w_data=0x%h | rd=%b r_data=0x%h | empty=%b full=%b",
                 $time, rst, wr, w_data, rd, r_data, empty, full);
    end

    // 100MHz Clock Generation
    always #5 clk = ~clk;

    integer i;

    initial begin
        // 1. Initialize Signals and Assert Active-High Reset
        clk    = 0;
        rst    = 1;
        wr     = 0;
        rd     = 0;
        w_data = 0;

        @(posedge clk);
        #1;
        rst = 0; // Release Reset

        // 2. Fill FIFO to capacity (DEPTH entries)
        for (i = 1; i <= DEPTH; i = i + 1) begin
            @(posedge clk);
            wr     = 1;
            w_data = i * 8'h11; // Push 0x11, 0x22, 0x33, etc.
        end

        // Assert full check
        @(posedge clk);
        wr = 0;
        #1;
        if (full) $display("[%0t ns] SUCCESS: FIFO is FULL as expected.", $time);

        // 3. Attempt write while FULL (Overflow protection check)
        @(posedge clk);
        wr     = 1;
        w_data = 8'hFF;
        @(posedge clk);
        wr     = 0;

        // 4. Drain FIFO completely (DEPTH reads)
        for (i = 1; i <= DEPTH; i = i + 1) begin
            @(posedge clk);
            rd = 1;
        end

        // Assert empty check
        @(posedge clk);
        rd = 0;
        #1;
        if (empty) $display("[%0t ns] SUCCESS: FIFO is EMPTY as expected.", $time);

        // 5. Simultaneous Read and Write (Throughput/Wrap-around Check)
        @(posedge clk);
        wr     = 1;
        w_data = 8'hA5;
        
        @(posedge clk);
        wr     = 1;
        rd     = 1;
        w_data = 8'h5A;

        @(posedge clk);
        wr     = 0;
        rd     = 0;

        #20;
        $finish;
    end

endmodule
