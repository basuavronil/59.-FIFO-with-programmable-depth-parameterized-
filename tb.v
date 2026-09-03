`timescale 1ns / 1ps

module fifo_param_tb;

    // Instantiate with custom depth (16) and width (16)
    localparam DEPTH = 16;
    localparam WIDTH = 16;

    reg             clk;
    reg             rst;
    reg             wr;
    reg             rd;
    reg  [WIDTH-1:0] w_data;
    wire [WIDTH-1:0] r_data;
    wire            full;
    wire            empty;

    // Parameterized Instantiation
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

    always #5 clk = ~clk;

    initial begin
        clk = 0; rst = 1; wr = 0; rd = 0; w_data = 0;
        #15 rst = 0;

        // Write 16-bit word
        @(posedge clk); wr = 1; w_data = 16'hABCD;
        @(posedge clk); wr = 0;

        // Read 16-bit word
        @(posedge clk); rd = 1;
        @(posedge clk); rd = 0;
        #2; $display("Read Output: 0x%h (Expected: ABCD)", r_data);

        $finish;
    end

endmodule
