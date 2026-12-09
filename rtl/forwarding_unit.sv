// ============================================================================
// Módulo: forwarding_unit (Unidad de Adelantamiento - Etapa EXE)
// Descripción: Resuelve riesgos de datos RAW adelantando resultados desde
//              EX/MEM (prioridad alta, 2'b10) o MEM/WB (2'b01) hacia los
//              operandos rs1 y rs2 en EXE. Nunca adelanta desde x0.
// ============================================================================
module forwarding_unit (
    input  logic [4:0] i_id_ex_rs1,
    input  logic [4:0] i_id_ex_rs2,
    input  logic [4:0] i_ex_mem_rd,
    input  logic       i_ex_mem_reg_write,
    input  logic [4:0] i_mem_wb_rd,
    input  logic       i_mem_wb_reg_write,
    output logic [1:0] o_fwd_a,
    output logic [1:0] o_fwd_b
);
    always_comb begin
        // Operando A (rs1)
        if (i_ex_mem_reg_write && (i_ex_mem_rd != 5'd0) && (i_ex_mem_rd == i_id_ex_rs1)) begin
            o_fwd_a = 2'b10; // Adelantar desde EX/MEM
        end else if (i_mem_wb_reg_write && (i_mem_wb_rd != 5'd0) && (i_mem_wb_rd == i_id_ex_rs1)) begin
            o_fwd_a = 2'b01; // Adelantar desde MEM/WB
        end else begin
            o_fwd_a = 2'b00; // Usar valor de ID/EX
        end

        // Operando B (rs2)
        if (i_ex_mem_reg_write && (i_ex_mem_rd != 5'd0) && (i_ex_mem_rd == i_id_ex_rs2)) begin
            o_fwd_b = 2'b10; // Adelantar desde EX/MEM
        end else if (i_mem_wb_reg_write && (i_mem_wb_rd != 5'd0) && (i_mem_wb_rd == i_id_ex_rs2)) begin
            o_fwd_b = 2'b01; // Adelantar desde MEM/WB
        end else begin
            o_fwd_b = 2'b00; // Usar valor de ID/EX
        end
    end
endmodule
