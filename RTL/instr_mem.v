module instr_mem (
    input  wire [31:0] addr,    // Program Counter
    output wire [31:0] instr     // Instruction output
);

    // 256 x 32-bit instruction memory
    reg [31:0] mem [0:255];

    // Word-aligned access (PC >> 2)
    assign instr = mem[addr[9:2]];

    initial begin
//############################################################//
        mem[0]  = 32'h00400093; 
        // addi x1, x0, 4
        // Test: Immediate generation + register write
        // Purpose: Initialize base register x1 = 4
//############################################################//
        mem[1]  = 32'h00A00113; 
        // addi x2, x0, 10
        // Test: Immediate generation + ALU add
        // Purpose: Initialize register x2 = 10
//############################################################//
        mem[2]  = 32'h002081B3; 
        // add x3, x1, x2
        // Test: R-type ADD
        // Purpose: Arithmetic operation + EX/MEM forwarding
        // Expected: x3 = 14
//############################################################//
        // -------------------------------------------------
        // LOGICAL OPERATIONS
        // -------------------------------------------------
//############################################################//
        mem[3]  = 32'h0011F233; 
        // and x4, x3, x1
        // Test: AND logical operation
        // Purpose: Validate ALU logic function
        // Expected: x4 = x3 & x1
//############################################################//
        mem[4]  = 32'h0021E2B3; 
        // or x5, x3, x2
        // Test: OR logical operation
        // Purpose: Validate OR logic
        // Expected: x5 = x3 | x2
//############################################################//
        mem[5]  = 32'h0042C333; 
        // xor x6, x5, x4
        // Test: XOR logical operation
        // Purpose: Validate XOR + forwarding
        // Expected: x6 = x5 ^ x4
//############################################################//
        // -------------------------------------------------
        // MEMORY ACCESS OPERATIONS
        // -------------------------------------------------
//############################################################//
        mem[6]  = 32'h0060A023; 
        // sw x6, 0(x1)
        // Test: Store Word (S-type immediate)
        // Purpose: Verify data memory write
        // Address = x1 + 0
//############################################################//
        mem[7]  = 32'h0000A383; 
        // lw x7, 0(x1)
        // Test: Load Word (I-type immediate)
        // Purpose: Verify data memory read
        // Expected: x7 = x6
//############################################################//
        // -------------------------------------------------
        // HAZARD TESTING (LOAD-USE STALL)
        // -------------------------------------------------
//############################################################//
        mem[8]  = 32'h00338433; 
        // add x8, x7, x3
        // Test: Load-use data hazard
        // Purpose: Forces pipeline stall for 1 cycle
        // Hazard: x7 used immediately after lw
//############################################################//
        // -------------------------------------------------
        // CONTROL FLOW (BRANCH)
        // -------------------------------------------------
//############################################################//
        mem[9]  = 32'h00340463; 
        // beq x8, x3, +8
        // Test: Branch if Equal (B-type immediate)
        // Purpose: Validate branch decision & PC update
//############################################################//
        mem[10] = 32'h00000493; 
        // addi x9, x0, 0
        // Test: Instruction that should be skipped if branch taken
        // Purpose: Confirm correct branch handling
//############################################################//
        // -------------------------------------------------
        // CONTROL FLOW (JUMP)
        // -------------------------------------------------
//############################################################//
        mem[11] = 32'h0080006F; 
        // jal x0, +8
        // Test: Jump and Link
        // Purpose: Validate jump target calculation
        // x0 used → return address ignored
//############################################################//
        mem[12] = 32'h00000513; 
        // addi x10, x0, 0
        // Test: Instruction skipped due to jump
        // Purpose: Confirm jump flushing
//############################################################//
        // -------------------------------------------------
        // PROGRAM END
        // -------------------------------------------------
//############################################################//
        mem[13] = 32'h00000013; 
        // nop (addi x0, x0, 0)
        // Test: Safe termination instruction
    end

endmodule
