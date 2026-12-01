module fifo_param #(
    parameter DEPTH = 8,           // Total storage locations (Must be power of 2)
    parameter WIDTH = 8            // Data bit-width per location
)(
    input  wire             clk,
    input  wire             rst,
    // Control Signals      
    input  wire             wr,
    input  wire             rd,        
    // Data Interfaces
    input  wire [WIDTH-1:0] w_data,
    output reg  [WIDTH-1:0] r_data,
    
    // Status Flags
    output wire             full,
    output wire             empty
);
  
    // Calculate pointer width automatically using $clog2
    // Localparam ADDR_WIDTH = $clog2(DEPTH)
    // For DEPTH = 8, ADDR_WIDTH = 3. Pointer width = ADDR_WIDTH + 1 = 4 bits.
    localparam ADDR_WIDTH = $clog2(DEPTH);

    // Dynamic Memory Array
    reg [WIDTH-1:0] mem [0:DEPTH-1];
    
    // N+1 Bit Pointers (ADDR_WIDTH bit address + 1 MSB wrap bit)
    reg [ADDR_WIDTH:0] wr_ptr;
    reg [ADDR_WIDTH:0] rd_ptr;

    // 1. Parameterized Status Flags
    assign empty = (rd_ptr == wr_ptr);
    assign full  = (rd_ptr[ADDR_WIDTH] != wr_ptr[ADDR_WIDTH]) && 
                   (rd_ptr[ADDR_WIDTH-1:0] == wr_ptr[ADDR_WIDTH-1:0]);

    // 2. Synchronous Write and Read Operations
    always @(posedge clk) begin
        if (rst) begin
            wr_ptr <= {(ADDR_WIDTH+1){1'b0}};
            rd_ptr <= {(ADDR_WIDTH+1){1'b0}};
            r_data <= {WIDTH{1'b0}};
        end else begin
            // Write Logic
            if (wr && !full) begin
                mem[wr_ptr[ADDR_WIDTH-1:0]] <= w_data;
                wr_ptr                      <= wr_ptr + 1'b1;
            end

            // Read Logic
            if (rd && !empty) begin
                r_data <= mem[rd_ptr[ADDR_WIDTH-1:0]];
                rd_ptr <= rd_ptr + 1'b1;
            end
        end
    end

endmodule
