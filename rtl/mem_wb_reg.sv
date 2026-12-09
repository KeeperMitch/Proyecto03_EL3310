// ============================================================================
// Módulo: mem_wb_reg (Registro de segmentación MEM/WB)
// Descripción: Transporta resultado de ALU, dato cargado de memoria, PC+4,
//              rd y señales de control WB hacia la etapa de escritura de vuelta.
// ============================================================================
module mem_wb_reg (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic [31:0] i_pc_plus4,
    input  logic [31:0] i_alu_result,
    input  logic [31:0] i_load_data,
    input  logic [4:0]  i_rd_addr,
    input  logic        i_reg_write,
    input  logic [1:0]  i_wb_sel,
    output logic [31:0] o_pc_plus4,
    output logic [31:0] o_alu_result,
    output logic [31:0] o_load_data,
    output logic [4:0]  o_rd_addr,
    output logic        o_reg_write,
    output logic [1:0]  o_wb_sel
);
    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_pc_plus4   <= 32'h0000_0000;
            o_alu_result <= 32'h0000_0000;
            o_load_data  <= 32'h0000_0000;
            o_rd_addr    <= 5'd0;
            o_reg_write  <= 1'b0;
            o_wb_sel     <= 2'd0;
        end else begin
            o_pc_plus4   <= i_pc_plus4;
            o_alu_result <= i_alu_result;
            o_load_data  <= i_load_data;
            o_rd_addr    <= i_rd_addr;
            o_reg_write  <= i_reg_write;
            o_wb_sel     <= i_wb_sel;
        end
    end
endmodule
