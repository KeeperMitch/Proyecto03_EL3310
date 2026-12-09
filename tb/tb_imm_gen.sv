`timescale 1ns/1ps
module tb_imm_gen;
    logic [31:0] instr, imm;
    logic [2:0]  sel;
    int          errors = 0;

    imm_gen dut (.i_instr(instr), .i_imm_sel(sel), .o_imm(imm));

    task automatic check(input string name, input logic [31:0] ins, input logic [2:0] s, input logic [31:0] exp);
        instr = ins; sel = s; #1;
        if (imm !== exp) begin
            $display("[FAIL] %s: got 0x%08h exp 0x%08h", name, imm, exp);
            errors++;
        end
    endtask

    initial begin
        check("I_NEG", 32'hFFB0_0213, 3'b000, 32'hFFFF_FFFB); // addi x4, x0, -5
        check("S_POS", 32'h002B_A4A3, 3'b001, 32'h0000_0009); // sw x2, 9(x23)
        check("B_NEG", 32'hFE06_9CE3, 3'b010, 32'hFFFF_FFF8); // bne x13, x0, -8
        check("U_POS", 32'h1234_5137, 3'b011, 32'h1234_5000); // lui x2, 0x12345
        check("J_POS", 32'h00C0_00EF, 3'b100, 32'h0000_000C); // jal x1, +12

        if (errors == 0) $display("[PASS] tb_imm_gen: todas las pruebas aprobadas.");
        else             $fatal(1, "[FAIL] tb_imm_gen: %0d errores.", errors);
        $finish;
    end
endmodule
