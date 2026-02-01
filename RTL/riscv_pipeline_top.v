(* dont_touch = "true" *)
module riscv_pipeline_top (
    input wire clk,
    input wire reset
);

    // =====================================================
    // PROGRAM COUNTER
    // =====================================================
    reg  [31:0] PC;
    wire [31:0] PC_next;
    wire        stall;

    always @(posedge clk or posedge reset) begin
        if (reset)
            PC <= 32'b0;
        else if (stall == 1'b0)
            PC <= PC_next;
    end

    // =====================================================
    // INSTRUCTION FETCH
    // =====================================================
    wire [31:0] instr;
    instr_mem IMEM (.addr(PC), .instr(instr));

    // =====================================================
    // PIPELINE REGISTERS (DECLARED ONCE)
    // =====================================================

    // IF/ID
	(* dont_touch = "true" *)
    reg [31:0] IFID_PC, IFID_instr;

    // ID/EX
    reg [31:0] IDEX_PC, IDEX_A, IDEX_B, IDEX_imm;
    reg [4:0]  IDEX_rs1, IDEX_rs2, IDEX_rd;
    reg        IDEX_regwrite, IDEX_memread, IDEX_memwrite;
    reg        IDEX_branch, IDEX_jump;
    reg [3:0]  IDEX_alu_ctrl;

    // EX/MEM
	(* dont_touch = "true" *)
    reg [31:0] EXMEM_alu_out, EXMEM_B;
    reg [4:0]  EXMEM_rd;
    reg        EXMEM_regwrite, EXMEM_memread, EXMEM_memwrite;

    // MEM/WB
    reg [31:0] MEMWB_mem, MEMWB_alu;
    reg [4:0]  MEMWB_rd;
    reg        MEMWB_regwrite, MEMWB_memread;
	reg       IDEX_alusrc;

    wire [31:0] WB_wd;
    wire        alusrc;
	
    // =====================================================
    // IF / ID REGISTER (STALL + RESET SAFE)
    // =====================================================
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            IFID_PC    <= 32'b0;
            IFID_instr <= 32'b0;
        end else if (stall == 1'b0) begin
            IFID_PC    <= PC;
            IFID_instr <= instr;
        end
    end

    // =====================================================
    // DECODE STAGE
    // =====================================================
    wire [6:0] opcode = IFID_instr[6:0];
    wire [4:0] rs1    = IFID_instr[19:15];
    wire [4:0] rs2    = IFID_instr[24:20];
    wire [4:0] rd     = IFID_instr[11:7];
    wire [2:0] funct3 = IFID_instr[14:12];
    wire [6:0] funct7 = IFID_instr[31:25];

    wire [31:0] rd1, rd2, imm;

    reg_file RF (
        .clk(clk),
        .rs1(rs1),
        .rs2(rs2),
        .rd(MEMWB_rd),
        .wd(WB_wd),
        .we(MEMWB_regwrite),
        .rd1(rd1),
        .rd2(rd2)
    );

    imm_gen IMM (.instr(IFID_instr), .imm(imm));

    // =====================================================
    // CONTROL UNIT
    // =====================================================
    wire regwrite, memread, memwrite, branch, jump;
    wire [3:0] alu_ctrl;

    control_unit CU (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .regwrite(regwrite),
        .memread(memread),
        .memwrite(memwrite),
        .branch(branch),
        .jump(jump),
		.alusrc(alusrc),  
        .alu_ctrl(alu_ctrl)
    );

    // =====================================================
    // ID / EX REGISTER (RESET + BUBBLE SAFE)
    // =====================================================
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            IDEX_PC        <= 32'b0;
            IDEX_A         <= 32'b0;
            IDEX_B         <= 32'b0;
            IDEX_imm       <= 32'b0;
            IDEX_rs1       <= 5'b0;
            IDEX_rs2       <= 5'b0;
            IDEX_rd        <= 5'b0;
            IDEX_regwrite  <= 1'b0;
            IDEX_memread   <= 1'b0;
            IDEX_memwrite  <= 1'b0;
            IDEX_branch    <= 1'b0;
            IDEX_jump      <= 1'b0;
			IDEX_alusrc    <= 1'b0;
            IDEX_alu_ctrl  <= 4'b0;
        end else if (stall == 1'b1) begin
            // bubble
            IDEX_regwrite <= 1'b0;
            IDEX_memread  <= 1'b0;
            IDEX_memwrite <= 1'b0;
            IDEX_branch   <= 1'b0;
            IDEX_jump     <= 1'b0;
			IDEX_alusrc   <= 1'b0;   // bubble
            IDEX_alu_ctrl <= 4'b0;
        end else begin
            IDEX_PC        <= IFID_PC;
            IDEX_A         <= rd1;
            IDEX_B         <= rd2;
            IDEX_imm       <= imm;
            IDEX_rs1       <= rs1;
            IDEX_rs2       <= rs2;
            IDEX_rd        <= rd;
            IDEX_regwrite  <= regwrite;
            IDEX_memread   <= memread;
            IDEX_memwrite  <= memwrite;
            IDEX_branch    <= branch;
            IDEX_jump      <= jump;
			IDEX_alusrc    <= alusrc; 
            IDEX_alu_ctrl  <= alu_ctrl;
        end
    end

    // =====================================================
    // HAZARD DETECTION (STARTUP SAFE)
    // =====================================================
    hazard_detection_unit HDU (
        .IDEX_memread(IDEX_memread),
        .IDEX_rd(IDEX_rd),
        .IFID_rs1(rs1),
        .IFID_rs2(rs2),
        .stall(stall)
    );

    // =====================================================
    // FORWARDING UNIT
    // =====================================================
    wire [1:0] forwardA, forwardB;

    forwarding_unit FU (
        .IDEX_rs1(IDEX_rs1),
        .IDEX_rs2(IDEX_rs2),
        .EXMEM_rd(EXMEM_rd),
        .EXMEM_regwrite(EXMEM_regwrite),
        .MEMWB_rd(MEMWB_rd),
        .MEMWB_regwrite(MEMWB_regwrite),
        .forwardA(forwardA),
        .forwardB(forwardB)
    );

    // =====================================================
    // EXECUTE STAGE
    // =====================================================
    wire [31:0] alu_in1, alu_in2, alu_out;
    wire zero;

	// ------------------------------------
	// ALU INPUT 1 (WITH FORWARDING)
	// ------------------------------------
	assign alu_in1 =
		(forwardA == 2'b10) ? EXMEM_alu_out :
		(forwardA == 2'b01) ? WB_wd :
							IDEX_A;
	
	// ------------------------------------
	// ALU INPUT 2 (FIXED, PIPELINE-CORRECT)
	// ------------------------------------
	assign alu_in2 =
		(IDEX_alusrc == 1'b1) ? IDEX_imm :
		(forwardB == 2'b10)   ? EXMEM_alu_out :
		(forwardB == 2'b01)   ? WB_wd :
								IDEX_B;



    alu ALU (
        .a(alu_in1),
        .b(alu_in2),
        .alu_ctrl(IDEX_alu_ctrl),
        .result(alu_out),
        .zero(zero)
    );

    // STARTUP-SAFE PC SELECTION
    assign PC_next =
        (IDEX_branch == 1'b1 && zero == 1'b1) ? (IDEX_PC + IDEX_imm) :
        (IDEX_jump   == 1'b1)                 ? (IDEX_PC + IDEX_imm) :
                                                (PC + 4);

	wire [31:0] store_data_fwd;
	
	assign store_data_fwd =
		(forwardB == 2'b10) ? EXMEM_alu_out :
		(forwardB == 2'b01) ? WB_wd :
							IDEX_B;
						   
    // =====================================================
    // EX / MEM REGISTER
    // =====================================================
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            EXMEM_alu_out  <= 32'b0;
            EXMEM_B        <= 32'b0;
            EXMEM_rd       <= 5'b0;
            EXMEM_regwrite <= 1'b0;
            EXMEM_memread  <= 1'b0;
            EXMEM_memwrite <= 1'b0;
        end else begin
            EXMEM_alu_out  <= alu_out;
            EXMEM_B        <= store_data_fwd; //alu_in2;
            EXMEM_rd       <= IDEX_rd;
            EXMEM_regwrite <= IDEX_regwrite;
            EXMEM_memread  <= IDEX_memread;
            EXMEM_memwrite <= IDEX_memwrite;
        end
    end

    // =====================================================
    // DATA MEMORY
    // =====================================================
	(* dont_touch = "true" *)
    wire [31:0] mem_data;
	
	(* dont_touch = "true" *)
    data_mem DMEM (
        .clk(clk),
        .addr(EXMEM_alu_out),
        .wd(EXMEM_B),
        .we(EXMEM_memwrite),
        .rd(mem_data)
    );

    // =====================================================
    // MEM / WB REGISTER
    // =====================================================
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            MEMWB_mem      <= 32'b0;
            MEMWB_alu      <= 32'b0;
            MEMWB_rd       <= 5'b0;
            MEMWB_regwrite <= 1'b0;
            MEMWB_memread  <= 1'b0;
        end else begin
            MEMWB_mem      <= mem_data;
            MEMWB_alu      <= EXMEM_alu_out;
            MEMWB_rd       <= EXMEM_rd;
            MEMWB_regwrite <= EXMEM_regwrite;
            MEMWB_memread  <= EXMEM_memread;
        end
    end

    // =====================================================
    // WRITE BACK
    // =====================================================
    assign WB_wd = MEMWB_memread ? MEMWB_mem : MEMWB_alu;

endmodule
