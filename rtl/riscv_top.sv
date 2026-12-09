// ============================================================================
// Módulo: riscv_top (Nivel 1 - Módulo Superior)
// Descripción: Procesador RV32I segmentado de 5 etapas (IF, ID, EXE, MEM, WB)
//              con registros de segmentación, unidad de detección de riesgos,
//              unidad de adelantamiento y predictor estático BTFN.
//              Interfaz externa mínima: únicamente i_clk e i_rst_n.
// ============================================================================
module riscv_top (
    input logic i_clk,
    input logic i_rst_n
);
    // --- Señales de control de riesgos y adelantamiento ---
    logic       pc_en;
    logic       if_id_en;
    logic       if_id_flush;
    logic       id_ex_flush;
    logic [1:0] fwd_a;
    logic [1:0] fwd_b;

    // --- Etapa IF -> IF/ID ---
    logic [31:0] if_pc, if_pc_plus4, if_instr;
    logic        if_pred_taken;

    // --- IF/ID -> Etapa ID ---
    logic [31:0] if_id_pc, if_id_pc_plus4, if_id_instr;
    logic        if_id_pred_taken;

    // --- Etapa ID -> ID/EX ---
    logic [31:0] id_rs1_data, id_rs2_data, id_imm;
    logic [4:0]  id_rs1_addr, id_rs2_addr, id_rd_addr;
    logic [2:0]  id_funct3;
    logic        id_reg_write, id_alu_src_a, id_alu_src_b;
    logic [3:0]  id_alu_ctrl;
    logic        id_mem_read, id_mem_write;
    logic [1:0]  id_wb_sel;
    logic        id_branch, id_jump, id_jump_reg;
    logic        id_use_rs1, id_use_rs2;

    // --- ID/EX -> Etapa EXE ---
    logic [31:0] id_ex_pc, id_ex_pc_plus4;
    logic [31:0] id_ex_rs1_data, id_ex_rs2_data, id_ex_imm;
    logic [4:0]  id_ex_rs1_addr, id_ex_rs2_addr, id_ex_rd_addr;
    logic [2:0]  id_ex_funct3;
    logic        id_ex_pred_taken;
    logic        id_ex_reg_write, id_ex_alu_src_a, id_ex_alu_src_b;
    logic [3:0]  id_ex_alu_ctrl;
    logic        id_ex_mem_read, id_ex_mem_write;
    logic [1:0]  id_ex_wb_sel;
    logic        id_ex_branch, id_ex_jump, id_ex_jump_reg;

    // --- Etapa EXE -> EX/MEM y retroalimentación de saltos ---
    logic [31:0] exe_alu_result, exe_store_data;
    logic        exe_mispredict;
    logic [31:0] exe_redirect_pc;

    // --- EX/MEM -> Etapa MEM ---
    logic [31:0] ex_mem_pc_plus4, ex_mem_alu_result, ex_mem_store_data;
    logic [4:0]  ex_mem_rd_addr;
    logic [2:0]  ex_mem_funct3;
    logic        ex_mem_reg_write, ex_mem_mem_write;
    logic [1:0]  ex_mem_wb_sel;

    // --- Etapa MEM -> MEM/WB y dato de adelantamiento ---
    logic [31:0] mem_load_data;
    logic [31:0] ex_mem_fwd_data;

    // --- MEM/WB -> Etapa WB ---
    logic [31:0] mem_wb_pc_plus4, mem_wb_alu_result, mem_wb_load_data;
    logic [4:0]  mem_wb_rd_addr;
    logic        mem_wb_reg_write;
    logic [1:0]  mem_wb_wb_sel;

    // --- Etapa WB -> ID y Forwarding ---
    logic [31:0] wb_data;

    // ========================================================================
    // Etapa 1: IF (Instruction Fetch) + Predictor Estático BTFN
    // ========================================================================
    if_stage u_if_stage (
        .i_clk         (i_clk),
        .i_rst_n       (i_rst_n),
        .i_pc_en       (pc_en),
        .i_mispredict  (exe_mispredict),
        .i_redirect_pc (exe_redirect_pc),
        .o_pc          (if_pc),
        .o_pc_plus4    (if_pc_plus4),
        .o_instr       (if_instr),
        .o_pred_taken  (if_pred_taken)
    );

    if_id_reg u_if_id_reg (
        .i_clk        (i_clk),
        .i_rst_n      (i_rst_n),
        .i_en         (if_id_en),
        .i_flush      (if_id_flush),
        .i_pc         (if_pc),
        .i_pc_plus4   (if_pc_plus4),
        .i_instr      (if_instr),
        .i_pred_taken (if_pred_taken),
        .o_pc         (if_id_pc),
        .o_pc_plus4   (if_id_pc_plus4),
        .o_instr      (if_id_instr),
        .o_pred_taken (if_id_pred_taken)
    );

    // ========================================================================
    // Etapa 2: ID (Instruction Decode)
    // ========================================================================
    id_stage u_id_stage (
        .i_clk          (i_clk),
        .i_rst_n        (i_rst_n),
        .i_instr        (if_id_instr),
        .i_wb_rd_addr   (mem_wb_rd_addr),
        .i_wb_data      (wb_data),
        .i_wb_reg_write (mem_wb_reg_write),
        .o_rs1_data     (id_rs1_data),
        .o_rs2_data     (id_rs2_data),
        .o_imm          (id_imm),
        .o_rs1_addr     (id_rs1_addr),
        .o_rs2_addr     (id_rs2_addr),
        .o_rd_addr      (id_rd_addr),
        .o_funct3       (id_funct3),
        .o_reg_write    (id_reg_write),
        .o_alu_src_a    (id_alu_src_a),
        .o_alu_src_b    (id_alu_src_b),
        .o_alu_ctrl     (id_alu_ctrl),
        .o_mem_read     (id_mem_read),
        .o_mem_write    (id_mem_write),
        .o_wb_sel       (id_wb_sel),
        .o_branch       (id_branch),
        .o_jump         (id_jump),
        .o_jump_reg     (id_jump_reg),
        .o_use_rs1      (id_use_rs1),
        .o_use_rs2      (id_use_rs2)
    );

    // Unidad de detección de riesgos (Stall Load-Use y Flush por saltos)
    hazard_unit u_hazard_unit (
        .i_id_ex_mem_read (id_ex_mem_read),
        .i_id_ex_rd       (id_ex_rd_addr),
        .i_if_id_rs1      (id_rs1_addr),
        .i_if_id_rs2      (id_rs2_addr),
        .i_if_id_use_rs1  (id_use_rs1),
        .i_if_id_use_rs2  (id_use_rs2),
        .i_mispredict     (exe_mispredict),
        .o_pc_en          (pc_en),
        .o_if_id_en       (if_id_en),
        .o_if_id_flush    (if_id_flush),
        .o_id_ex_flush    (id_ex_flush)
    );

    id_ex_reg u_id_ex_reg (
        .i_clk        (i_clk),
        .i_rst_n      (i_rst_n),
        .i_flush      (id_ex_flush),
        .i_pc         (if_id_pc),
        .i_pc_plus4   (if_id_pc_plus4),
        .i_rs1_data   (id_rs1_data),
        .i_rs2_data   (id_rs2_data),
        .i_imm        (id_imm),
        .i_rs1_addr   (id_rs1_addr),
        .i_rs2_addr   (id_rs2_addr),
        .i_rd_addr    (id_rd_addr),
        .i_funct3     (id_funct3),
        .i_pred_taken (if_id_pred_taken),
        .i_reg_write  (id_reg_write),
        .i_alu_src_a  (id_alu_src_a),
        .i_alu_src_b  (id_alu_src_b),
        .i_alu_ctrl   (id_alu_ctrl),
        .i_mem_read   (id_mem_read),
        .i_mem_write  (id_mem_write),
        .i_wb_sel     (id_wb_sel),
        .i_branch     (id_branch),
        .i_jump       (id_jump),
        .i_jump_reg   (id_jump_reg),
        .o_pc         (id_ex_pc),
        .o_pc_plus4   (id_ex_pc_plus4),
        .o_rs1_data   (id_ex_rs1_data),
        .o_rs2_data   (id_ex_rs2_data),
        .o_imm        (id_ex_imm),
        .o_rs1_addr   (id_ex_rs1_addr),
        .o_rs2_addr   (id_ex_rs2_addr),
        .o_rd_addr    (id_ex_rd_addr),
        .o_funct3     (id_ex_funct3),
        .o_pred_taken (id_ex_pred_taken),
        .o_reg_write  (id_ex_reg_write),
        .o_alu_src_a  (id_ex_alu_src_a),
        .o_alu_src_b  (id_ex_alu_src_b),
        .o_alu_ctrl   (id_ex_alu_ctrl),
        .o_mem_read   (id_ex_mem_read),
        .o_mem_write  (id_ex_mem_write),
        .o_wb_sel     (id_ex_wb_sel),
        .o_branch     (id_ex_branch),
        .o_jump       (id_ex_jump),
        .o_jump_reg   (id_ex_jump_reg)
    );

    // ========================================================================
    // Etapa 3: EXE (Execute) + Unidad de Adelantamiento
    // ========================================================================
    forwarding_unit u_forwarding_unit (
        .i_id_ex_rs1        (id_ex_rs1_addr),
        .i_id_ex_rs2        (id_ex_rs2_addr),
        .i_ex_mem_rd        (ex_mem_rd_addr),
        .i_ex_mem_reg_write (ex_mem_reg_write),
        .i_mem_wb_rd        (mem_wb_rd_addr),
        .i_mem_wb_reg_write (mem_wb_reg_write),
        .o_fwd_a            (fwd_a),
        .o_fwd_b            (fwd_b)
    );

    exe_stage u_exe_stage (
        .i_pc              (id_ex_pc),
        .i_pc_plus4        (id_ex_pc_plus4),
        .i_rs1_data        (id_ex_rs1_data),
        .i_rs2_data        (id_ex_rs2_data),
        .i_imm             (id_ex_imm),
        .i_funct3          (id_ex_funct3),
        .i_alu_src_a       (id_ex_alu_src_a),
        .i_alu_src_b       (id_ex_alu_src_b),
        .i_alu_ctrl        (id_ex_alu_ctrl),
        .i_branch          (id_ex_branch),
        .i_jump            (id_ex_jump),
        .i_jump_reg        (id_ex_jump_reg),
        .i_pred_taken      (id_ex_pred_taken),
        .i_fwd_a           (fwd_a),
        .i_fwd_b           (fwd_b),
        .i_ex_mem_fwd_data (ex_mem_fwd_data),
        .i_wb_fwd_data     (wb_data),
        .o_alu_result      (exe_alu_result),
        .o_store_data      (exe_store_data),
        .o_mispredict      (exe_mispredict),
        .o_redirect_pc     (exe_redirect_pc)
    );

    ex_mem_reg u_ex_mem_reg (
        .i_clk        (i_clk),
        .i_rst_n      (i_rst_n),
        .i_pc_plus4   (id_ex_pc_plus4),
        .i_alu_result (exe_alu_result),
        .i_store_data (exe_store_data),
        .i_rd_addr    (id_ex_rd_addr),
        .i_funct3     (id_ex_funct3),
        .i_reg_write  (id_ex_reg_write),
        .i_mem_write  (id_ex_mem_write),
        .i_wb_sel     (id_ex_wb_sel),
        .o_pc_plus4   (ex_mem_pc_plus4),
        .o_alu_result (ex_mem_alu_result),
        .o_store_data (ex_mem_store_data),
        .o_rd_addr    (ex_mem_rd_addr),
        .o_funct3     (ex_mem_funct3),
        .o_reg_write  (ex_mem_reg_write),
        .o_mem_write  (ex_mem_mem_write),
        .o_wb_sel     (ex_mem_wb_sel)
    );

    // ========================================================================
    // Etapa 4: MEM (Memory Access)
    // ========================================================================
    mem_stage u_mem_stage (
        .i_clk             (i_clk),
        .i_addr            (ex_mem_alu_result),
        .i_wdata           (ex_mem_store_data),
        .i_pc_plus4        (ex_mem_pc_plus4),
        .i_mem_write       (ex_mem_mem_write),
        .i_funct3          (ex_mem_funct3),
        .i_wb_sel          (ex_mem_wb_sel),
        .o_load_data       (mem_load_data),
        .o_ex_mem_fwd_data (ex_mem_fwd_data)
    );

    mem_wb_reg u_mem_wb_reg (
        .i_clk        (i_clk),
        .i_rst_n      (i_rst_n),
        .i_pc_plus4   (ex_mem_pc_plus4),
        .i_alu_result (ex_mem_alu_result),
        .i_load_data  (mem_load_data),
        .i_rd_addr    (ex_mem_rd_addr),
        .i_reg_write  (ex_mem_reg_write),
        .i_wb_sel     (ex_mem_wb_sel),
        .o_pc_plus4   (mem_wb_pc_plus4),
        .o_alu_result (mem_wb_alu_result),
        .o_load_data  (mem_wb_load_data),
        .o_rd_addr    (mem_wb_rd_addr),
        .o_reg_write  (mem_wb_reg_write),
        .o_wb_sel     (mem_wb_wb_sel)
    );

    // ========================================================================
    // Etapa 5: WB (Write-Back)
    // ========================================================================
    wb_stage u_wb_stage (
        .i_alu_result (mem_wb_alu_result),
        .i_load_data  (mem_wb_load_data),
        .i_pc_plus4   (mem_wb_pc_plus4),
        .i_wb_sel     (mem_wb_wb_sel),
        .o_wb_data    (wb_data)
    );
endmodule
