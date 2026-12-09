`timescale 1ns/1ps
module tb_branch_predictor;
    logic [31:0] pc, instr, pred_target;
    logic        pred_taken;
    int          errors = 0;

    branch_predictor dut (
        .i_pc(pc), .i_instr(instr),
        .o_pred_taken(pred_taken), .o_pred_target(pred_target)
    );

    initial begin
        // 1. Backward branch: bne x13, x0, -8 en PC=0x100 -> pred_taken=1, target=0x0F8
        pc = 32'h0000_0100; instr = 32'hFE06_9CE3; #1;
        if (!pred_taken || pred_target !== 32'h0000_00F8) begin
            $display("[FAIL] BTFN backward: taken=%b target=%h", pred_taken, pred_target); errors++;
        end
        // 2. Forward branch: beq x4, x5, +16 en PC=0x100 -> pred_taken=0
        pc = 32'h0000_0100; instr = 32'h0052_0863; #1;
        if (pred_taken !== 1'b0) begin
            $display("[FAIL] BTFN forward: taken=%b", pred_taken); errors++;
        end
        // 3. JAL: jal x1, +12 en PC=0x100 -> pred_taken=1, target=0x10C
        pc = 32'h0000_0100; instr = 32'h00C0_00EF; #1;
        if (!pred_taken || pred_target !== 32'h0000_010C) begin
            $display("[FAIL] JAL predict: taken=%b target=%h", pred_taken, pred_target); errors++;
        end
        // 4. JALR: jalr x0, 0(x1) -> pred_taken=0 (se resuelve en EXE)
        pc = 32'h0000_0100; instr = 32'h0000_8067; #1;
        if (pred_taken !== 1'b0) begin
            $display("[FAIL] JALR predict: taken=%b", pred_taken); errors++;
        end

        if (errors == 0) $display("[PASS] tb_branch_predictor: todas las pruebas aprobadas.");
        else             $fatal(1, "[FAIL] tb_branch_predictor: %0d errores.", errors);
        $finish;
    end
endmodule
