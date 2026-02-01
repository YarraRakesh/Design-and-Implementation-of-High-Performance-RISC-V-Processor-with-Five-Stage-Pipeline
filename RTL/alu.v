module alu (
    input  wire [31:0] a,          // Operand 1
    input  wire [31:0] b,          // Operand 2
    input  wire [3:0]  alu_ctrl,   // ALU control
    output reg  [31:0] result,     // ALU result
    output wire        zero        // Zero flag (for BEQ)
);

    // -------------------------------------------------
    // Combinational ALU
    // -------------------------------------------------
    always @(*) begin
        case (alu_ctrl)
            4'b0000: result = a + b;   // ADD, ADDI, LW, SW address
            4'b0001: result = a & b;   // AND
            4'b0010: result = a | b;   // OR
            4'b0011: result = a ^ b;   // XOR
            default: result = 32'b0;   // SAFE DEFAULT
        endcase
    end

    // -------------------------------------------------
    // Zero flag (used by BEQ)
    // -------------------------------------------------
    assign zero = (result == 32'b0);

endmodule
