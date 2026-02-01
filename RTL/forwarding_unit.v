module forwarding_unit (
    input  wire [4:0] IDEX_rs1,
    input  wire [4:0] IDEX_rs2,
    input  wire [4:0] EXMEM_rd,
    input  wire       EXMEM_regwrite,
    input  wire [4:0] MEMWB_rd,
    input  wire       MEMWB_regwrite,

    output reg  [1:0] forwardA,
    output reg  [1:0] forwardB
);

    always @(*) begin
        // default: no forwarding
        forwardA = 2'b00;
        forwardB = 2'b00;

        // EX hazard
        if (EXMEM_regwrite && (EXMEM_rd != 0) && (EXMEM_rd == IDEX_rs1))
            forwardA = 2'b10;

        if (EXMEM_regwrite && (EXMEM_rd != 0) && (EXMEM_rd == IDEX_rs2))
            forwardB = 2'b10;

        // MEM hazard
        if (MEMWB_regwrite && (MEMWB_rd != 0) &&
           !(EXMEM_regwrite && (EXMEM_rd == IDEX_rs1)) &&
            (MEMWB_rd == IDEX_rs1))
            forwardA = 2'b01;

        if (MEMWB_regwrite && (MEMWB_rd != 0) &&
           !(EXMEM_regwrite && (EXMEM_rd == IDEX_rs2)) &&
            (MEMWB_rd == IDEX_rs2))
            forwardB = 2'b01;
    end
endmodule
