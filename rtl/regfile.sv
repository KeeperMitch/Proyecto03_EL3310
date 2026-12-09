// ============================================================================
// Módulo: regfile (Nivel 3 - Etapa ID)
// Descripción: Banco de 32 registros x 32 bits.
//              - x0 cableado a cero.
//              - Reinicio asíncrono activo en bajo a 0x0000_0000.
//              - Escritura síncrona en flanco positivo.
//              - Lectura combinacional con bypass interno WB -> ID para
//                resolver lectura y escritura simultánea sobre el mismo reg.
// ============================================================================
module regfile (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic [4:0]  i_rs1_addr,
    input  logic [4:0]  i_rs2_addr,
    input  logic [4:0]  i_rd_addr,
    input  logic [31:0] i_rd_data,
    input  logic        i_we,
    output logic [31:0] o_rs1_data,
    output logic [31:0] o_rs2_data
);
    logic [31:0] regs [0:31];
    integer i;

    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            for (i = 0; i < 32; i = i + 1) begin
                regs[i] <= 32'h0000_0000;
            end
        end else if (i_we && (i_rd_addr != 5'd0)) begin
            regs[i_rd_addr] <= i_rd_data;
        end
    end

    // Lectura combinacional con bypass interno WB -> ID
    always_comb begin
        if (i_rs1_addr == 5'd0) begin
            o_rs1_data = 32'h0000_0000;
        end else if (i_we && (i_rd_addr == i_rs1_addr)) begin
            o_rs1_data = i_rd_data;
        end else begin
            o_rs1_data = regs[i_rs1_addr];
        end

        if (i_rs2_addr == 5'd0) begin
            o_rs2_data = 32'h0000_0000;
        end else if (i_we && (i_rd_addr == i_rs2_addr)) begin
            o_rs2_data = i_rd_data;
        end else begin
            o_rs2_data = regs[i_rs2_addr];
        end
    end
endmodule
