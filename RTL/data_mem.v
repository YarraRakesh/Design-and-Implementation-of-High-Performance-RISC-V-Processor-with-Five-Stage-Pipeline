module data_mem (
    input  wire        clk,
    input  wire [31:0] addr,   // Address from ALU
    input  wire [31:0] wd,     // Write data
    input  wire        we,     // Write enable
    output wire [31:0] rd      // Read data
);

    // 256 x 32-bit data memory
    reg [31:0] mem [0:255];

    // Word-aligned addressing
    wire [7:0] word_addr = addr[9:2];

    // Read (combinational)
    assign rd = mem[word_addr];

    // Write (synchronous)
    always @(posedge clk) begin
        if (we)
            mem[word_addr] <= wd;
    end

    // Optional initialization (for clean simulation)
    integer i;
    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'b0;
    end

endmodule
