`timescale 1ns/1ps
module tb_alu;
    logic [31:0] a, b, result;
    logic [3:0]  ctrl;
    logic        zero, lt, ltu;
    int          errors = 0;

    alu dut (
        .i_a(a), .i_b(b), .i_alu_ctrl(ctrl),
        .o_result(result), .o_zero(zero), .o_lt(lt), .o_ltu(ltu)
    );

    task automatic check(input string name, input logic [31:0] exp_res,
                         input logic exp_z, input logic exp_lt, input logic exp_ltu);
        #1;
        if (result !== exp_res || zero !== exp_z || lt !== exp_lt || ltu !== exp_ltu) begin
            $display("[FAIL] %s: got res=0x%08h z=%b lt=%b ltu=%b | exp res=0x%08h z=%b lt=%b ltu=%b",
                     name, result, zero, lt, ltu, exp_res, exp_z, exp_lt, exp_ltu);
            errors++;
        end
    endtask

    initial begin
        a = 32'd10; b = 32'd20; ctrl = 4'b0000; check("ADD", 32'd30, 0, 1, 1);
        a = 32'd20; b = 32'd20; ctrl = 4'b0001; check("SUB_EQ", 32'd0, 1, 0, 0);
        a = 32'hFFFF_FFFB; b = 32'd10; ctrl = 4'b0011; check("SLT_NEG", 32'd1, 0, 1, 0);
        a = 32'hFFFF_FFFB; b = 32'd10; ctrl = 4'b0100; check("SLTU_NEG", 32'd0, 0, 1, 0);
        a = 32'hFFFF_FFF8; b = 32'd2;  ctrl = 4'b0111; check("SRA_NEG", 32'hFFFF_FFFE, 0, 1, 0);
        a = 32'hFFFF_FFF8; b = 32'd2;  ctrl = 4'b0110; check("SRL_NEG", 32'h3FFF_FFFE, 0, 1, 0);
        a = 32'h0000_0003; b = 32'd4;  ctrl = 4'b0010; check("SLL", 32'h0000_0030, 0, 1, 1);
        a = 32'hAAAA_5555; b = 32'h1234_5000; ctrl = 4'b1010; check("PASS_B", 32'h1234_5000, 0, 1, 0);

        if (errors == 0) $display("[PASS] tb_alu: todas las pruebas aprobadas.");
        else             $fatal(1, "[FAIL] tb_alu: %0d errores.", errors);
        $finish;
    end
endmodule
