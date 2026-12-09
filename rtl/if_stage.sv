// ============================================================================
// Módulo: if_stage (Nivel 2 - Etapa Instruction Fetch)
// Descripción: Contiene PC, sumador PC+4, memoria de instrucciones (4 KiB),
//              predictor estático BTFN y multiplexores de selección de próximo PC
//              (prioridad: redirección por mispredict > predicción BTFN > PC+4).
// ============================================================================
module if_stage (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_pc_en,
    input  logic        i_mispredict,
    input  logic [31:0] i_redirect_pc,
    output logic [31:0] o_pc,
    output logic [31:0] o_pc_plus4,
    output logic [31:0] o_instr,
    output logic        o_pred_taken
);
    logic [31:0] pred_target;
    logic [31:0] spec_next_pc;
    logic [31:0] next_pc;

    pc_reg u_pc_reg (
        .i_clk     (i_clk),
        .i_rst_n   (i_rst_n),
        .i_en      (i_pc_en),
        .i_next_pc (next_pc),
        .o_pc      (o_pc)
    );

    adder32 u_pc_adder (
        .i_a   (o_pc),
        .i_b   (32'd4),
        .o_sum (o_pc_plus4)
    );

    mem_byte #(
        .DEPTH_BYTES (4096),
        .ADDR_W      (12)
    ) u_imem (
        .i_clk   (i_clk),
        .i_we    (1'b0),
        .i_be    (4'b0000),
        .i_addr  (o_pc),
        .i_wdata (32'h0000_0000),
        .o_rdata (o_instr)
    );

    branch_predictor u_branch_predictor (
        .i_pc          (o_pc),
        .i_instr       (o_instr),
        .o_pred_taken  (o_pred_taken),
        .o_pred_target (pred_target)
    );

    mux2 #(.WIDTH(32)) u_pred_mux (
        .i_d0  (o_pc_plus4),
        .i_d1  (pred_target),
        .i_sel (o_pred_taken),
        .o_y   (spec_next_pc)
    );

    mux2 #(.WIDTH(32)) u_redirect_mux (
        .i_d0  (spec_next_pc),
        .i_d1  (i_redirect_pc),
        .i_sel (i_mispredict),
        .o_y   (next_pc)
    );
endmodule
