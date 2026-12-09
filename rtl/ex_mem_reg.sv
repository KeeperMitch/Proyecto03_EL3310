// ============================================================================
// Módulo: ex_mem_reg (Registro de segmentación EX/MEM)
// Descripción: Transporta el resultado de ALU, dato de escritura en memoria,
//              PC+4, rd, funct3 y señales de control MEM/WB hacia MEM.
// ============================================================================
module ex_mem_reg (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic [31:0] i_pc_plus4,
    input  logic [31:0] i_alu_result,
    input  logic [31:0] i_store_data,
    input  logic [4:0]  i_rd_addr,
    input  logic [2:0]  i_funct3,
    input  logic        i_reg_write,
    input  logic        i_mem_write,
    input  logic [1:0]  i_wb_sel,
    output logic [31:0] o_pc_plus4,
    output logic [31:0] o_alu_result,
    output logic [31:0] o_store_data,
    output logic [4:0]  o_rd_addr,
    output logic [2:0]  o_funct3,
    output logic        o_reg_write,
    output logic        o_mem_write,
    output logic [1:0]  o_wb_sel
);
    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_pc_plus4   <= 32'h0000_0000;
            o_alu_result <= 32'h0000_0000;
            o_store_data <= 32'h0000_0000;
            o_rd_addr    <= 5'd0;
            o_funct3     <= 3'd0;
            o_reg_write  <= 1'b0;
            o_mem_write  <= 1'b0;
            o_wb_sel     <= 2'd0;
        end else begin
            o_pc_plus4   <= i_pc_plus4;
            o_alu_result <= i_alu_result;
            o_store_data <= i_store_data;
            o_rd_addr    <= i_rd_addr;
            o_funct3     <= i_funct3;
            o_reg_write  <= i_reg_write;
            o_mem_write  <= i_mem_write;
            o_wb_sel     <= i_wb_sel;
        end
    end
endmodule
