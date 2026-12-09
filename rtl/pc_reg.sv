// ============================================================================
// Módulo: pc_reg (Nivel 3 - Etapa IF)
// Descripción: Registro del Contador de Programa (PC) con habilitación (stall)
//              y reinicio asíncrono activo en bajo a 0x0000_0000
// ============================================================================
module pc_reg (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,
    input  logic [31:0] i_next_pc,
    output logic [31:0] o_pc
);
    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_pc <= 32'h0000_0000;
        end else if (i_en) begin
            o_pc <= i_next_pc;
        end
    end
endmodule
