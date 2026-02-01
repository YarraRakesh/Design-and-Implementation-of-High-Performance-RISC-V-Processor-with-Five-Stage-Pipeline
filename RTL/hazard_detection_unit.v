module hazard_detection_unit (
    input  wire       IDEX_memread,
    input  wire [4:0] IDEX_rd,
    input  wire [4:0] IFID_rs1,
    input  wire [4:0] IFID_rs2,

    output reg        stall
);

    always @(*) begin
        if (IDEX_memread &&
           ((IDEX_rd == IFID_rs1) || (IDEX_rd == IFID_rs2)) &&
            (IDEX_rd != 0))
            stall = 1'b1;
        else
            stall = 1'b0;
    end
endmodule
