// ============================================================================
// Módulo: target_alu (Nivel 3 - Etapa EXE)
// Descripción: Unidad dedicada para calcular direcciones destino de saltos
//              (PC + imm para BRANCH/JAL; (rs1 + imm) & ~1 para JALR).
// ============================================================================
module target_alu (
    input  logic [31:0] i_base,
    input  logic [31:0] i_imm,
    input  logic        i_jump_reg,
    output logic [31:0] o_pc_target
);
    logic [31:0] raw_sum;
    assign raw_sum     = i_base + i_imm;
    assign o_pc_target = i_jump_reg ? {raw_sum[31:1], 1'b0} : raw_sum;
endmodule
