// ============================================================================
// Módulo: wb_stage (Nivel 2 - Etapa Write-Back)
// Descripción: Multiplexor 3:1 que selecciona el resultado final para rd:
//              00: ALU, 01: Memoria de datos, 10: PC + 4 (JAL/JALR).
// ============================================================================
module wb_stage (
    input  logic [31:0] i_alu_result,
    input  logic [31:0] i_load_data,
    input  logic [31:0] i_pc_plus4,
    input  logic [1:0]  i_wb_sel,
    output logic [31:0] o_wb_data
);
    mux3 #(.WIDTH(32)) u_wb_mux (
        .i_d0  (i_alu_result),
        .i_d1  (i_load_data),
        .i_d2  (i_pc_plus4),
        .i_sel (i_wb_sel),
        .o_y   (o_wb_data)
    );
endmodule
