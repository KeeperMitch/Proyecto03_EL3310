`timescale 1ns/1ps
module tb_regfile;
    logic        clk = 0, rst_n = 0, we = 0;
    logic [4:0]  rs1, rs2, rd;
    logic [31:0] rd_data, rs1_data, rs2_data;
    int          errors = 0;

    always #5 clk = ~clk;

    regfile dut (
        .i_clk(clk), .i_rst_n(rst_n),
        .i_rs1_addr(rs1), .i_rs2_addr(rs2),
        .i_rd_addr(rd), .i_rd_data(rd_data), .i_we(we),
        .o_rs1_data(rs1_data), .o_rs2_data(rs2_data)
    );

    initial begin
        rs1 = 0; rs2 = 0; rd = 0; rd_data = 0;
        #12 rst_n = 1;

        // Intentar escribir x0 (debe ignorarse)
        @(negedge clk); we = 1; rd = 5'd0; rd_data = 32'hDEAD_BEEF; rs1 = 5'd0;
        #1;
        if (rs1_data !== 32'd0) begin $display("[FAIL] x0 bypass no es 0"); errors++; end
        @(posedge clk); #1;
        if (rs1_data !== 32'd0) begin $display("[FAIL] x0 modificado"); errors++; end

        // Prueba de bypass interno WB -> ID en el mismo ciclo
        @(negedge clk); we = 1; rd = 5'd5; rd_data = 32'h1234_ABCD; rs1 = 5'd5; rs2 = 5'd5;
        #1;
        if (rs1_data !== 32'h1234_ABCD || rs2_data !== 32'h1234_ABCD) begin
            $display("[FAIL] Bypass WB->ID falló: rs1=%h rs2=%h", rs1_data, rs2_data);
            errors++;
        end
        @(posedge clk); #1; we = 0;
        if (rs1_data !== 32'h1234_ABCD) begin $display("[FAIL] Escritura en x5 falló"); errors++; end

        if (errors == 0) $display("[PASS] tb_regfile: todas las pruebas aprobadas.");
        else             $fatal(1, "[FAIL] tb_regfile: %0d errores.", errors);
        $finish;
    end
endmodule
