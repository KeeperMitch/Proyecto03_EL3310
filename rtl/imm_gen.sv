// ============================================================================
// Módulo: imm_gen (Nivel 3 - Etapa ID)
// Descripción: Generador combinacional de inmediatos de 32 bits con extensión
//              de signo para los 5 formatos RV32I (I, S, B, U, J).
// ============================================================================
module imm_gen (
    input  logic [31:0] i_instr,
    input  logic [2:0]  i_imm_sel,
    output logic [31:0] o_imm
);
    localparam logic [2:0] IMM_I = 3'b000;
    localparam logic [2:0] IMM_S = 3'b001;
    localparam logic [2:0] IMM_B = 3'b010;
    localparam logic [2:0] IMM_U = 3'b011;
    localparam logic [2:0] IMM_J = 3'b100;

    always_comb begin
        case (i_imm_sel)
            IMM_I:   o_imm = {{20{i_instr[31]}}, i_instr[31:20]};
            IMM_S:   o_imm = {{20{i_instr[31]}}, i_instr[31:25], i_instr[11:7]};
            IMM_B:   o_imm = {{19{i_instr[31]}}, i_instr[31], i_instr[7], i_instr[30:25], i_instr[11:8], 1'b0};
            IMM_U:   o_imm = {i_instr[31:12], 12'b0};
            IMM_J:   o_imm = {{11{i_instr[31]}}, i_instr[31], i_instr[19:12], i_instr[20], i_instr[30:21], 1'b0};
            default: o_imm = 32'h0000_0000;
        endcase
    end
endmodule
