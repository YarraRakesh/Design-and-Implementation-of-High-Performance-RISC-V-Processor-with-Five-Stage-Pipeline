module control_unit (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,

    output reg        regwrite,
    output reg        memread,
    output reg        memwrite,
    output reg        branch,
    output reg        jump,
    output reg        alusrc,      // ✅ NEW: ALU source select
    output reg [3:0]  alu_ctrl
);

    always @(*) begin
        // ---------------- SAFE DEFAULTS ----------------
        regwrite = 1'b0;
        memread  = 1'b0;
        memwrite = 1'b0;
        branch   = 1'b0;
        jump     = 1'b0;
        alusrc   = 1'b0;
        alu_ctrl = 4'b0000; // ADD

        case (opcode)

            // ================= R-TYPE =================
            7'b0110011: begin
                regwrite = 1'b1;
                alusrc   = 1'b0;
                case (funct3)
                    3'b000: alu_ctrl = 4'b0000; // ADD
                    3'b111: alu_ctrl = 4'b0001; // AND
                    3'b110: alu_ctrl = 4'b0010; // OR
                    3'b100: alu_ctrl = 4'b0011; // XOR
                endcase
            end

            // ================= ADDI =================
            7'b0010011: begin
                regwrite = 1'b1;
                alusrc   = 1'b1;      // ✅ immediate
                alu_ctrl = 4'b0000;
            end

            // ================= LW =================
            7'b0000011: begin
                regwrite = 1'b1;
                memread  = 1'b1;
                alusrc   = 1'b1;      // ✅ immediate
                alu_ctrl = 4'b0000;
            end

            // ================= SW =================
            7'b0100011: begin
                memwrite = 1'b1;
                alusrc   = 1'b1;      // ✅ immediate
                alu_ctrl = 4'b0000;
            end

            // ================= BEQ =================
            7'b1100011: begin
                branch   = 1'b1;
                alusrc   = 1'b0;
                alu_ctrl = 4'b0000;
            end

            // ================= JAL =================
            7'b1101111: begin
                regwrite = 1'b1;
                jump     = 1'b1;
            end
        endcase
    end

endmodule
