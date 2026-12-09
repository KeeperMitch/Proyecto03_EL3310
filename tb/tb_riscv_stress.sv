`timescale 1ns/1ps
module tb_riscv_stress;
    logic i_clk   = 1'b0;
    logic i_rst_n = 1'b0;

    int cycle_count   = 0;
    int stall_count   = 0;
    int flush_count   = 0;
    int errors        = 0;
    integer idx;

    // Reloj de 100 MHz (periodo 10 ns)
    always #5 i_clk = ~i_clk;

    riscv_top dut (
        .i_clk   (i_clk),
        .i_rst_n (i_rst_n)
    );

    // Contadores de eventos de microarquitectura (observación jerárquica)
    always @(posedge i_clk) begin
        if (i_rst_n) begin
            cycle_count <= cycle_count + 1;
            if (!dut.pc_en)         stall_count <= stall_count + 1;
            if (dut.exe_mispredict) flush_count <= flush_count + 1;
        end
    end

    task automatic check_reg(input int r, input logic [31:0] expected);
        logic [31:0] actual;
        actual = dut.u_id_stage.u_regfile.regs[r];
        if (actual !== expected) begin
            $display("[FAIL] x%02d: obtenido = 0x%08h | esperado = 0x%08h", r, actual, expected);
            errors++;
        end
    endtask

    task automatic check_dmem(input logic [11:0] addr, input logic [31:0] expected);
        logic [31:0] actual;
        actual = {
            dut.u_mem_stage.u_dmem.mem[addr + 12'd3],
            dut.u_mem_stage.u_dmem.mem[addr + 12'd2],
            dut.u_mem_stage.u_dmem.mem[addr + 12'd1],
            dut.u_mem_stage.u_dmem.mem[addr]
        };
        if (actual !== expected) begin
            $display("[FAIL] DMEM[0x%03h]: obtenido = 0x%08h | esperado = 0x%08h", addr, actual, expected);
            errors++;
        end
    endtask

    initial begin
        $dumpfile("tb_riscv_stress.vcd");
        $dumpvars(0, tb_riscv_stress);
        for (idx = 0; idx < 4096; idx++) begin
            dut.u_if_stage.u_imem.mem[idx] = 0;
            dut.u_mem_stage.u_dmem.mem[idx] = 0;
        end
        $readmemh("tb/program_stress.hex", dut.u_if_stage.u_imem.mem, 0, 247);
        #22; i_rst_n = 1;
        repeat (160) @(posedge i_clk);
        #1;
        check_reg(0, 0);
        check_reg(1, 256);
        check_reg(2, 7);
        check_reg(3, 7);
        check_reg(4, 56);
        check_reg(5, 0);
        check_reg(6, 10);
        check_reg(31, 32'h123);
        for (idx = 7; idx < 31; idx++) check_reg(idx, 0);
        check_dmem(12'h100, 7);
        for (idx = 4; idx <= 40; idx += 4) check_dmem(256+idx, 0);
        check_dmem(12'h12c, 56);
        $display("Cycles=%0d Stalls=%0d (expected 8) Flushes=%0d (expected 10)", cycle_count, stall_count, flush_count);
        if (stall_count != 8) errors++;
        if (flush_count != 10) errors++;
        if (errors != 0) $fatal(1, "[FAIL] Stress test: %0d errors", errors);
        $display("[PASS] Stress test: 0 errors");
        $finish;
    end
endmodule
