`timescale 1ns/1ps
// ============================================================================
// Testbench Integral: tb_riscv_top
// Descripción: Carga tb/program.hex en la memoria de instrucciones mediante
//              $readmemh, aplica reinicio asíncrono, ejecuta el procesador
//              segmentado RV32I y verifica automáticamente los 32 registros
//              y la memoria de datos contra el modelo de referencia.
// ============================================================================
module tb_riscv_top;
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
        // Volcado de ondas VCD para GTKWave / Verdi
        $dumpfile("tb_riscv_top.vcd");
        $dumpvars(0, tb_riscv_top);

        // Inicializar memorias a 0x00 y cargar programa de prueba vía $readmemh
        for (idx = 0; idx < 4096; idx = idx + 1) begin
            dut.u_if_stage.u_imem.mem[idx]  = 8'h00;
            dut.u_mem_stage.u_dmem.mem[idx] = 8'h00;
        end
        $readmemh("tb/program.hex", dut.u_if_stage.u_imem.mem, 0, 271);

        // Reinicio asíncrono liberado fuera del flanco positivo del reloj
        i_rst_n = 1'b0;
        #22;
        i_rst_n = 1'b1;

        // Ejecutar 130 ciclos (suficientes para completar las 68 instrucciones estaticas, bucles y drenaje)
        repeat (130) @(posedge i_clk);
        #1;

        $display("============================================================");
        $display("Verificación Integral del Procesador RV32I con Pipeline");
        $display("Ciclos ejecutados : %0d", cycle_count);
        $display("Stalls (load-use) : %0d (esperado: 1)", stall_count);
        $display("Flushes (BTFN)    : %0d (esperado: 3)", flush_count);
        $display("============================================================");

        // Comprobación de los 32 registros del banco de registros
        check_reg( 0, 32'h00000000);
        check_reg( 1, 32'h000000D8);
        check_reg( 2, 32'h12345678);
        check_reg( 3, 32'h0000100C);
        check_reg( 4, 32'hFFFFFFFB);
        check_reg( 5, 32'h0000000A);
        check_reg( 6, 32'h00000001);
        check_reg( 7, 32'h00000000);
        check_reg( 8, 32'h00000035);
        check_reg( 9, 32'h00000028);
        check_reg(10, 32'h00000014);
        check_reg(11, 32'hFFFFFFFD);
        check_reg(12, 32'h0000000F);
        check_reg(13, 32'h00000000);
        check_reg(14, 32'h00000050);
        check_reg(15, 32'h0000004D);
        check_reg(16, 32'h00000001);
        check_reg(17, 32'h00000000);
        check_reg(18, 32'h0000000A);
        check_reg(19, 32'h00000003);
        check_reg(20, 32'hFFFFFFFF);
        check_reg(21, 32'h0000000B);
        check_reg(22, 32'h00000014);
        check_reg(23, 32'h00000100);
        check_reg(24, 32'hFFFFFF80);
        check_reg(25, 32'h12345678);
        check_reg(26, 32'h12345682);
        check_reg(27, 32'hFFFFFF80);
        check_reg(28, 32'h00000080);
        check_reg(29, 32'hFFFFFF80);
        check_reg(30, 32'h0000FF80);
        check_reg(31, 32'h00000123);

        // Comprobación de memoria de datos (incluyendo SB, SH, SW, no alineado y JAL fwd)
        check_dmem(12'h100, 32'h12345678);
        check_dmem(12'h104, 32'hFF800080);
        check_dmem(12'h106, 32'h7800FF80);
        check_dmem(12'h109, 32'h12345678);
        check_dmem(12'h110, 32'h0000005A);
        check_dmem(12'h114, 32'h000000D8);
        check_dmem(12'h118, 32'h00000000); // STORE especulativo descartado

        if (stall_count != 1) begin
            $display("[FAIL] Conteo de stalls distinto al esperado: %0d vs 1", stall_count);
            errors++;
        end
        if (flush_count != 3) begin
            $display("[FAIL] Conteo de flushes distinto al esperado: %0d vs 3", flush_count);
            errors++;
        end

        if (errors == 0) begin
            $display("[PASS] TODAS LAS PRUEBAS DEL PROCESADOR RV32I PIPELINE APROBADAS (0 errores).");
        end else begin
            $fatal(1, "[FAIL] Se encontraron %0d errores durante la verificación.", errors);
        end
        $finish;
    end
endmodule
