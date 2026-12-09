// ============================================================================
// Módulo: branch_unit (Nivel 3 - Etapa EXE)
// Descripción: Evalúa las 6 condiciones de salto condicional RV32I más saltos
//              incondicionales (JAL/JALR) y compara el resultado real contra
//              la predicción estática realizada en IF para generar mispredict.
// ============================================================================
module branch_unit (
    input  logic       i_branch,
    input  logic       i_jump,
    input  logic [2:0] i_funct3,
    input  logic       i_zero,
    input  logic       i_lt,
    input  logic       i_ltu,
    input  logic       i_pred_taken,
    output logic       o_actual_taken,
    output logic       o_mispredict
);
    logic cond;

    always_comb begin
        case (i_funct3)
            3'b000:  cond = i_zero;   // BEQ
            3'b001:  cond = ~i_zero;  // BNE
            3'b100:  cond = i_lt;     // BLT
            3'b101:  cond = ~i_lt;    // BGE
            3'b110:  cond = i_ltu;    // BLTU
            3'b111:  cond = ~i_ltu;   // BGEU
            default: cond = 1'b0;
        endcase
    end

    assign o_actual_taken = i_jump | (i_branch & cond);
    assign o_mispredict   = (o_actual_taken != i_pred_taken);
endmodule
