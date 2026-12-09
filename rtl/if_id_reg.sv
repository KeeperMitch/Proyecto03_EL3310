// ============================================================================
// Módulo: if_id_reg (Registro de segmentación IF/ID)
// Descripción: Almacena PC, PC+4, instrucción y bit de predicción BTFN.
//              Soporta detención (i_en = 0) y vaciado síncrono (i_flush = 1)
//              inyectando NOP (0x0000_0013 = addi x0, x0, 0).
// ============================================================================
module if_id_reg (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,
    input  logic        i_flush,
    input  logic [31:0] i_pc,
    input  logic [31:0] i_pc_plus4,
    input  logic [31:0] i_instr,
    input  logic        i_pred_taken,
    output logic [31:0] o_pc,
    output logic [31:0] o_pc_plus4,
    output logic [31:0] o_instr,
    output logic        o_pred_taken
);
    localparam logic [31:0] NOP_INSTR = 32'h0000_0013;

    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_pc         <= 32'h0000_0000;
            o_pc_plus4   <= 32'h0000_0000;
            o_instr      <= NOP_INSTR;
            o_pred_taken <= 1'b0;
        end else if (i_flush) begin
            o_pc         <= 32'h0000_0000;
            o_pc_plus4   <= 32'h0000_0000;
            o_instr      <= NOP_INSTR;
            o_pred_taken <= 1'b0;
        end else if (i_en) begin
            o_pc         <= i_pc;
            o_pc_plus4   <= i_pc_plus4;
            o_instr      <= i_instr;
            o_pred_taken <= i_pred_taken;
        end
    end
endmodule
