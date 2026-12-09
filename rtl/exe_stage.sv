// ============================================================================
// Módulo: exe_stage (Nivel 2 - Etapa Execute)
// Descripción: Aplica multiplexores de adelantamiento (3:1) ANTES de ALUSrcA,
//              ALUSrcB, Target Base y Store Data; ejecuta ALU principal,
//              Target ALU y evaluación/verificación de saltos (branch_unit).
// ============================================================================
module exe_stage (
    input  logic [31:0] i_pc,
    input  logic [31:0] i_pc_plus4,
    input  logic [31:0] i_rs1_data,
    input  logic [31:0] i_rs2_data,
    input  logic [31:0] i_imm,
    input  logic [2:0]  i_funct3,
    input  logic        i_alu_src_a,
    input  logic        i_alu_src_b,
    input  logic [3:0]  i_alu_ctrl,
    input  logic        i_branch,
    input  logic        i_jump,
    input  logic        i_jump_reg,
    input  logic        i_pred_taken,
    // Adelantamiento desde EX/MEM y MEM/WB
    input  logic [1:0]  i_fwd_a,
    input  logic [1:0]  i_fwd_b,
    input  logic [31:0] i_ex_mem_fwd_data,
    input  logic [31:0] i_wb_fwd_data,
    // Salidas hacia EX/MEM y control de saltos hacia IF/Hazard
    output logic [31:0] o_alu_result,
    output logic [31:0] o_store_data,
    output logic        o_mispredict,
    output logic [31:0] o_redirect_pc
);
    logic [31:0] fwd_rs1_val;
    logic [31:0] fwd_rs2_val;
    logic [31:0] alu_in_a;
    logic [31:0] alu_in_b;
    logic [31:0] target_base;
    logic [31:0] pc_target;
    logic        zero, lt, ltu;
    logic        actual_taken;

    // 1. Multiplexores de adelantamiento (antes de ALUSrcA/B y Store Data)
    mux3 #(.WIDTH(32)) u_fwd_a_mux (
        .i_d0  (i_rs1_data),
        .i_d1  (i_wb_fwd_data),
        .i_d2  (i_ex_mem_fwd_data),
        .i_sel (i_fwd_a),
        .o_y   (fwd_rs1_val)
    );

    mux3 #(.WIDTH(32)) u_fwd_b_mux (
        .i_d0  (i_rs2_data),
        .i_d1  (i_wb_fwd_data),
        .i_d2  (i_ex_mem_fwd_data),
        .i_sel (i_fwd_b),
        .o_y   (fwd_rs2_val)
    );

    // Dato adelantado para instrucciones STORE
    assign o_store_data = fwd_rs2_val;

    // 2. Selección de operandos de la ALU principal
    mux2 #(.WIDTH(32)) u_alu_src_a_mux (
        .i_d0  (fwd_rs1_val),
        .i_d1  (i_pc),
        .i_sel (i_alu_src_a),
        .o_y   (alu_in_a)
    );

    mux2 #(.WIDTH(32)) u_alu_src_b_mux (
        .i_d0  (fwd_rs2_val),
        .i_d1  (i_imm),
        .i_sel (i_alu_src_b),
        .o_y   (alu_in_b)
    );

    // 3. ALU principal
    alu u_alu (
        .i_a        (alu_in_a),
        .i_b        (alu_in_b),
        .i_alu_ctrl (i_alu_ctrl),
        .o_result   (o_alu_result),
        .o_zero     (zero),
        .o_lt       (lt),
        .o_ltu      (ltu)
    );

    // 4. Target ALU para saltos y JALR (usa rs1 ya adelantado)
    mux2 #(.WIDTH(32)) u_target_base_mux (
        .i_d0  (i_pc),
        .i_d1  (fwd_rs1_val),
        .i_sel (i_jump_reg),
        .o_y   (target_base)
    );

    target_alu u_target_alu (
        .i_base      (target_base),
        .i_imm       (i_imm),
        .i_jump_reg  (i_jump_reg),
        .o_pc_target (pc_target)
    );

    // 5. Evaluación real del salto y verificación de predicción BTFN
    branch_unit u_branch_unit (
        .i_branch       (i_branch),
        .i_jump         (i_jump),
        .i_funct3       (i_funct3),
        .i_zero         (zero),
        .i_lt           (lt),
        .i_ltu          (ltu),
        .i_pred_taken   (i_pred_taken),
        .o_actual_taken (actual_taken),
        .o_mispredict   (o_mispredict)
    );

    // Dirección de corrección en caso de mispredict
    mux2 #(.WIDTH(32)) u_redirect_pc_mux (
        .i_d0  (i_pc_plus4),
        .i_d1  (pc_target),
        .i_sel (actual_taken),
        .o_y   (o_redirect_pc)
    );
endmodule
