`timescale 1ns/1ps
module tb_mem_byte;
    logic        clk = 0, we = 0;
    logic [3:0]  be = 0;
    logic [31:0] addr = 0, wdata = 0, rdata;
    int          errors = 0;

    always #5 clk = ~clk;

    mem_byte dut (.i_clk(clk), .i_we(we), .i_be(be), .i_addr(addr), .i_wdata(wdata), .o_rdata(rdata));

    initial begin
        // Escritura palabra no alineada en 0x005
        @(negedge clk); we = 1; be = 4'b1111; addr = 32'h0000_0005; wdata = 32'h1234_5678;
        @(posedge clk); #1; we = 0;
        if (rdata !== 32'h1234_5678) begin
            $display("[FAIL] Unaligned SW/LW: got %h", rdata); errors++;
        end
        // Verificar orden little-endian en byte 0x006 (debe ser 0x56)
        addr = 32'h0000_0006; #1;
        if (rdata[7:0] !== 8'h56) begin
            $display("[FAIL] Little-endian byte check: got %h", rdata[7:0]); errors++;
        end
        // Escritura parcial SB en 0x006
        @(negedge clk); we = 1; be = 4'b0001; addr = 32'h0000_0006; wdata = 32'h0000_00AA;
        @(posedge clk); #1; we = 0; addr = 32'h0000_0005; #1;
        if (rdata !== 32'h1234_AA78) begin
            $display("[FAIL] Partial SB: got %h exp 1234AA78", rdata); errors++;
        end

        if (errors == 0) $display("[PASS] tb_mem_byte: todas las pruebas aprobadas.");
        else             $fatal(1, "[FAIL] tb_mem_byte: %0d errores.", errors);
        $finish;
    end
endmodule
