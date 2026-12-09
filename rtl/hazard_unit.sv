// ============================================================================
// Módulo: hazard_unit (Unidad de Detección de Riesgos)
// Descripción:
//   1. Detecta riesgo load-use (LOAD en ID/EX cuyo rd coincide con un registro
//      fuente usado en ID) -> congela PC e IF/ID e inyecta NOP en ID/EX.
//   2. Ante fallo de predicción de salto (i_mispredict = 1 en EXE) -> vacía
//      IF/ID e ID/EX (penalización de 2 ciclos) y permite actualizar PC con la
//      dirección corregida. El flush tiene prioridad sobre el stall.
// ============================================================================
module hazard_unit (
    input  logic       i_id_ex_mem_read,
    input  logic [4:0] i_id_ex_rd,
    input  logic [4:0] i_if_id_rs1,
    input  logic [4:0] i_if_id_rs2,
    input  logic       i_if_id_use_rs1,
    input  logic       i_if_id_use_rs2,
    input  logic       i_mispredict,
    output logic       o_pc_en,
    output logic       o_if_id_en,
    output logic       o_if_id_flush,
    output logic       o_id_ex_flush
);
    logic load_use_hazard;

    assign load_use_hazard = i_id_ex_mem_read && (i_id_ex_rd != 5'd0) &&
                             ((i_if_id_use_rs1 && (i_id_ex_rd == i_if_id_rs1)) ||
                              (i_if_id_use_rs2 && (i_id_ex_rd == i_if_id_rs2)));

    always_comb begin
        if (i_mispredict) begin
            o_pc_en       = 1'b1;
            o_if_id_en    = 1'b1;
            o_if_id_flush = 1'b1;
            o_id_ex_flush = 1'b1;
        end else if (load_use_hazard) begin
            o_pc_en       = 1'b0;
            o_if_id_en    = 1'b0;
            o_if_id_flush = 1'b0;
            o_id_ex_flush = 1'b1;
        end else begin
            o_pc_en       = 1'b1;
            o_if_id_en    = 1'b1;
            o_if_id_flush = 1'b0;
            o_id_ex_flush = 1'b0;
        end
    end
endmodule
