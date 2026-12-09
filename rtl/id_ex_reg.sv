// ============================================================================
// Módulo: id_ex_reg (Registro de segmentación ID/EX)
// Descripción: Transporta datos, direcciones de registros (rs1, rs2, rd),
//              inmediato, metadatos de predicción y todas las señales de control
//              desde ID hacia EXE. Soporta vaciado síncrono (i_flush = 1)
//              llevando todas las señales de control a cero (burbuja NOP).
// ============================================================================
module id_ex_reg (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_flush,
    // Datos
    input  logic [31:0] i_pc,
    input  logic [31:0] i_pc_plus4,
    input  logic [31:0] i_rs1_data,
    input  logic [31:0] i_rs2_data,
    input  logic [31:0] i_imm,
    input  logic [4:0]  i_rs1_addr,
    input  logic [4:0]  i_rs2_addr,
    input  logic [4:0]  i_rd_addr,
    input  logic [2:0]  i_funct3,
    input  logic        i_pred_taken,
    // Control
    input  logic        i_reg_write,
    input  logic        i_alu_src_a,
    input  logic        i_alu_src_b,
    input  logic [3:0]  i_alu_ctrl,
    input  logic        i_mem_read,
    input  logic        i_mem_write,
    input  logic [1:0]  i_wb_sel,
    input  logic        i_branch,
    input  logic        i_jump,
    input  logic        i_jump_reg,
    // Salidas de datos
    output logic [31:0] o_pc,
    output logic [31:0] o_pc_plus4,
    output logic [31:0] o_rs1_data,
    output logic [31:0] o_rs2_data,
    output logic [31:0] o_imm,
    output logic [4:0]  o_rs1_addr,
    output logic [4:0]  o_rs2_addr,
    output logic [4:0]  o_rd_addr,
    output logic [2:0]  o_funct3,
    output logic        o_pred_taken,
    // Salidas de control
    output logic        o_reg_write,
    output logic        o_alu_src_a,
    output logic        o_alu_src_b,
    output logic [3:0]  o_alu_ctrl,
    output logic        o_mem_read,
    output logic        o_mem_write,
    output logic [1:0]  o_wb_sel,
    output logic        o_branch,
    output logic        o_jump,
    output logic        o_jump_reg
);
    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n || i_flush) begin
            o_pc         <= 32'h0000_0000;
            o_pc_plus4   <= 32'h0000_0000;
            o_rs1_data   <= 32'h0000_0000;
            o_rs2_data   <= 32'h0000_0000;
            o_imm        <= 32'h0000_0000;
            o_rs1_addr   <= 5'd0;
            o_rs2_addr   <= 5'd0;
            o_rd_addr    <= 5'd0;
            o_funct3     <= 3'd0;
            o_pred_taken <= 1'b0;
            o_reg_write  <= 1'b0;
            o_alu_src_a  <= 1'b0;
            o_alu_src_b  <= 1'b0;
            o_alu_ctrl   <= 4'd0;
            o_mem_read   <= 1'b0;
            o_mem_write  <= 1'b0;
            o_wb_sel     <= 2'd0;
            o_branch     <= 1'b0;
            o_jump       <= 1'b0;
            o_jump_reg   <= 1'b0;
        end else begin
            o_pc         <= i_pc;
            o_pc_plus4   <= i_pc_plus4;
            o_rs1_data   <= i_rs1_data;
            o_rs2_data   <= i_rs2_data;
            o_imm        <= i_imm;
            o_rs1_addr   <= i_rs1_addr;
            o_rs2_addr   <= i_rs2_addr;
            o_rd_addr    <= i_rd_addr;
            o_funct3     <= i_funct3;
            o_pred_taken <= i_pred_taken;
            o_reg_write  <= i_reg_write;
            o_alu_src_a  <= i_alu_src_a;
            o_alu_src_b  <= i_alu_src_b;
            o_alu_ctrl   <= i_alu_ctrl;
            o_mem_read   <= i_mem_read;
            o_mem_write  <= i_mem_write;
            o_wb_sel     <= i_wb_sel;
            o_branch     <= i_branch;
            o_jump       <= i_jump;
            o_jump_reg   <= i_jump_reg;
        end
    end
endmodule
