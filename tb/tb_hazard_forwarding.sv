`timescale 1ns/1ps
module tb_hazard_forwarding;
    // Forwarding signals
    logic [4:0] id_ex_rs1, id_ex_rs2, ex_mem_rd, mem_wb_rd;
    logic       ex_mem_rw, mem_wb_rw;
    logic [1:0] fwd_a, fwd_b;
    // Hazard signals
    logic       id_ex_mr, use_rs1, use_rs2, mispredict;
    logic [4:0] id_ex_rd, if_id_rs1, if_id_rs2;
    logic       pc_en, if_id_en, if_id_flush, id_ex_flush;
    int         errors = 0;

    forwarding_unit u_fwd (
        .i_id_ex_rs1(id_ex_rs1), .i_id_ex_rs2(id_ex_rs2),
        .i_ex_mem_rd(ex_mem_rd), .i_ex_mem_reg_write(ex_mem_rw),
        .i_mem_wb_rd(mem_wb_rd), .i_mem_wb_reg_write(mem_wb_rw),
        .o_fwd_a(fwd_a), .o_fwd_b(fwd_b)
    );

    hazard_unit u_haz (
        .i_id_ex_mem_read(id_ex_mr), .i_id_ex_rd(id_ex_rd),
        .i_if_id_rs1(if_id_rs1), .i_if_id_rs2(if_id_rs2),
        .i_if_id_use_rs1(use_rs1), .i_if_id_use_rs2(use_rs2),
        .i_mispredict(mispredict),
        .o_pc_en(pc_en), .o_if_id_en(if_id_en),
        .o_if_id_flush(if_id_flush), .o_id_ex_flush(id_ex_flush)
    );

    initial begin
        // Prioridad EX/MEM sobre MEM/WB y exclusión de x0
        id_ex_rs1 = 5'd3; id_ex_rs2 = 5'd0;
        ex_mem_rd = 5'd3; ex_mem_rw = 1'b1;
        mem_wb_rd = 5'd3; mem_wb_rw = 1'b1;
        #1;
        if (fwd_a !== 2'b10 || fwd_b !== 2'b00) begin
            $display("[FAIL] Forwarding priority/x0: fwd_a=%b fwd_b=%b", fwd_a, fwd_b); errors++;
        end

        // Load-use stall
        id_ex_mr = 1'b1; id_ex_rd = 5'd7;
        if_id_rs1 = 5'd7; if_id_rs2 = 5'd2;
        use_rs1 = 1'b1; use_rs2 = 1'b1; mispredict = 1'b0;
        #1;
        if (pc_en !== 1'b0 || if_id_en !== 1'b0 || if_id_flush !== 1'b0 || id_ex_flush !== 1'b1) begin
            $display("[FAIL] Load-use stall"); errors++;
        end

        // Sin falso stall si use_rs1=0 (ej. LUI)
        use_rs1 = 1'b0; use_rs2 = 1'b0;
        #1;
        if (pc_en !== 1'b1 || id_ex_flush !== 1'b0) begin
            $display("[FAIL] Falso stall cuando no se usa rs1/rs2"); errors++;
        end

        // Flush por mispredict (prioridad sobre stall)
        use_rs1 = 1'b1; mispredict = 1'b1;
        #1;
        if (pc_en !== 1'b1 || if_id_flush !== 1'b1 || id_ex_flush !== 1'b1) begin
            $display("[FAIL] Flush por mispredict"); errors++;
        end

        if (errors == 0) $display("[PASS] tb_hazard_forwarding: todas las pruebas aprobadas.");
        else             $fatal(1, "[FAIL] tb_hazard_forwarding: %0d errores.", errors);
        $finish;
    end
endmodule
