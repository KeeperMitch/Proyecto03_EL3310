// ============================================================================
// Módulo: branch_predictor (Nivel 3 - Etapa IF)
// Descripción: Predictor estático BTFN (Backward Taken / Forward Not Taken).
//              Inspecciona la instrucción en IF para predecir:
//              - JAL (1101111): siempre tomado -> PC + imm_J (0 ciclos pen.)
//              - BRANCH (1100011) con imm[12]=i_instr[31]=1 (hacia atrás):
//                tomado -> PC + imm_B (0 ciclos pen. en bucles)
//              - BRANCH hacia adelante y JALR: no tomado -> PC + 4
// ============================================================================
module branch_predictor (
    input  logic [31:0] i_pc,
    input  logic [31:0] i_instr,
    output logic        o_pred_taken,
    output logic [31:0] o_pred_target
);
    localparam logic [6:0] OP_JAL    = 7'b1101111;
    localparam logic [6:0] OP_BRANCH = 7'b1100011;

    logic [6:0]  opcode;
    logic [31:0] imm_b;
    logic [31:0] imm_j;
    logic [31:0] offset;

    assign opcode = i_instr[6:0];

    // Inmediatos tipo B y tipo J con extensión de signo
    assign imm_b = {{19{i_instr[31]}}, i_instr[31], i_instr[7], i_instr[30:25], i_instr[11:8], 1'b0};
    assign imm_j = {{11{i_instr[31]}}, i_instr[31], i_instr[19:12], i_instr[20], i_instr[30:21], 1'b0};

    always_comb begin
        o_pred_taken = 1'b0;
        offset       = 32'd4;

        if (opcode == OP_JAL) begin
            o_pred_taken = 1'b1;
            offset       = imm_j;
        end else if ((opcode == OP_BRANCH) && (i_instr[31] == 1'b1)) begin
            // Desplazamiento negativo (salto hacia atrás / bucle) -> Tomado
            o_pred_taken = 1'b1;
            offset       = imm_b;
        end
    end

    assign o_pred_target = i_pc + offset;
endmodule
