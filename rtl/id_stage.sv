// ============================================================================
// Módulo: id_stage (Nivel 2 - Etapa Instruction Decode)
// Descripción: Contiene decodificador principal, decodificador de ALU,
//              banco de registros (con escritura desde WB y bypass interno)
//              y generador de inmediatos.
// ============================================================================
module id_stage (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic [31:0] i_instr,
    // Retorno desde la etapa WB
    input  logic [4:0]  i_wb_rd_addr,
    input  logic [31:0] i_wb_data,
    input  logic        i_wb_reg_write,
    // Salidas de datos y direcciones
    output logic [31:0] o_rs1_data,
    output logic [31:0] o_rs2_data,
    output logic [31:0] o_imm,
    output logic [4:0]  o_rs1_addr,
    output logic [4:0]  o_rs2_addr,
    output logic [4:0]  o_rd_addr,
    output logic [2:0]  o_funct3,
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
    output logic        o_jump_reg,
    output logic        o_use_rs1,
    output logic        o_use_rs2
);
    logic [2:0] imm_sel;
    logic [2:0] alu_op;

    assign o_rd_addr  = i_instr[11:7];
    assign o_funct3   = i_instr[14:12];
    assign o_rs1_addr = i_instr[19:15];
    assign o_rs2_addr = i_instr[24:20];

    main_decoder u_main_decoder (
        .i_opcode    (i_instr[6:0]),
        .o_reg_write (o_reg_write),
        .o_imm_sel   (imm_sel),
        .o_alu_src_a (o_alu_src_a),
        .o_alu_src_b (o_alu_src_b),
        .o_alu_op    (alu_op),
        .o_mem_read  (o_mem_read),
        .o_mem_write (o_mem_write),
        .o_wb_sel    (o_wb_sel),
        .o_branch    (o_branch),
        .o_jump      (o_jump),
        .o_jump_reg  (o_jump_reg),
        .o_use_rs1   (o_use_rs1),
        .o_use_rs2   (o_use_rs2)
    );

    alu_decoder u_alu_decoder (
        .i_alu_op   (alu_op),
        .i_funct3   (o_funct3),
        .i_funct7_5 (i_instr[30]),
        .o_alu_ctrl (o_alu_ctrl)
    );

    regfile u_regfile (
        .i_clk      (i_clk),
        .i_rst_n    (i_rst_n),
        .i_rs1_addr (o_rs1_addr),
        .i_rs2_addr (o_rs2_addr),
        .i_rd_addr  (i_wb_rd_addr),
        .i_rd_data  (i_wb_data),
        .i_we       (i_wb_reg_write),
        .o_rs1_data (o_rs1_data),
        .o_rs2_data (o_rs2_data)
    );

    imm_gen u_imm_gen (
        .i_instr   (i_instr),
        .i_imm_sel (imm_sel),
        .o_imm     (o_imm)
    );
endmodule
