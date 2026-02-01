`timescale 1ns/1ps

module tb_riscv_pipeline;

    reg clk;
    reg reset;

    // Instantiate DUT
    riscv_pipeline_top DUT (
        .clk(clk),
        .reset(reset)
    );

    // Clock generation (100 MHz)
    always #5 clk = ~clk;

    // Reset sequence
    initial begin
        clk   = 0;
        reset = 1;

        #20 reset = 0;   // release reset
        #500;            // run simulation

        $display("\n==============================");
        $display(" SIMULATION FINISHED ");
        $display("==============================\n");
        $finish;
    end

    // -------------------------------------------------
    // PIPELINE + HAZARD MONITOR
    // -------------------------------------------------
    always @(posedge clk) begin
        if (!reset) begin
            $display(
"TIME=%0t | PC=%h | IF=%h | ID=%h | EX_ALU=%h | MEM_ALU=%h | WB=%h | STALL=%b | FA=%b FB=%b",
                $time,
                DUT.PC,
                DUT.instr,
                DUT.IFID_instr,
                DUT.EXMEM_alu_out,
                DUT.MEMWB_alu,
                DUT.WB_wd,
                DUT.stall,
                DUT.forwardA,
                DUT.forwardB
            );
        end
    end

    // -------------------------------------------------
    // OPTIONAL: REGISTER FILE MONITOR (KEY REGISTERS)
    // -------------------------------------------------
    always @(posedge clk) begin
        if (!reset) begin
            $display(
"REGS: x1=%0d x2=%0d x3=%0d x4=%0d x5=%0d x6=%0d x7=%0d x8=%0d",
                DUT.RF.regs[1],
                DUT.RF.regs[2],
                DUT.RF.regs[3],
                DUT.RF.regs[4],
                DUT.RF.regs[5],
                DUT.RF.regs[6],
                DUT.RF.regs[7],
                DUT.RF.regs[8]
            );
            $display("----------------------------------------------------");
        end
    end

endmodule
