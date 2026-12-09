// ============================================================================
// Módulo: main_decoder (Nivel 3 - Etapa ID)
// Descripción: Decodificador principal combinacional a partir de opcode[6:0].
//              Incluye MemRead (para detección load-use) y UseRS1/UseRS2
//              (para evitar falsos stalls). Opcodes no soportados actúan como NOP.
// ============================================================================
module main_decoder (
    input  logic [6:0] i_opcode,
    output logic       o_reg_write,
    output logic [2:0] o_imm_sel,
    output logic       o_alu_src_a,
    output logic       o_alu_src_b,
    output logic [2:0] o_alu_op,
    output logic       o_mem_read,
    output logic       o_mem_write,
    output logic [1:0] o_wb_sel,
    output logic       o_branch,
    output logic       o_jump,
    output logic       o_jump_reg,
    output logic       o_use_rs1,
    output logic       o_use_rs2
);
    localparam logic [6:0] OP_LUI    = 7'b0110111;
    localparam logic [6:0] OP_AUIPC  = 7'b0010111;
    localparam logic [6:0] OP_JAL    = 7'b1101111;
    localparam logic [6:0] OP_JALR   = 7'b1100111;
    localparam logic [6:0] OP_BRANCH = 7'b1100011;
    localparam logic [6:0] OP_LOAD   = 7'b0000011;
    localparam logic [6:0] OP_STORE  = 7'b0100011;
    localparam logic [6:0] OP_IMM    = 7'b0010011;
    localparam logic [6:0] OP_REG    = 7'b0110011;

    always_comb begin
        // Valores por defecto (NOP seguro)
        o_reg_write = 1'b0;
        o_imm_sel   = 3'b000;
        o_alu_src_a = 1'b0;
        o_alu_src_b = 1'b0;
        o_alu_op    = 3'b000;
        o_mem_read  = 1'b0;
        o_mem_write = 1'b0;
        o_wb_sel    = 2'b00;
        o_branch    = 1'b0;
        o_jump      = 1'b0;
        o_jump_reg  = 1'b0;
        o_use_rs1   = 1'b0;
        o_use_rs2   = 1'b0;

        case (i_opcode)
            OP_LUI: begin
                o_reg_write = 1'b1;
                o_imm_sel   = 3'b011; // U
                o_alu_src_b = 1'b1;
                o_alu_op    = 3'b100; // PASS_B
                o_wb_sel    = 2'b00;  // ALU
            end
            OP_AUIPC: begin
                o_reg_write = 1'b1;
                o_imm_sel   = 3'b011; // U
                o_alu_src_a = 1'b1;   // PC
                o_alu_src_b = 1'b1;   // imm
                o_alu_op    = 3'b000; // ADD
                o_wb_sel    = 2'b00;  // ALU
            end
            OP_JAL: begin
                o_reg_write = 1'b1;
                o_imm_sel   = 3'b100; // J
                o_wb_sel    = 2'b10;  // PC + 4
                o_jump      = 1'b1;
            end
            OP_JALR: begin
                o_reg_write = 1'b1;
                o_imm_sel   = 3'b000; // I
                o_wb_sel    = 2'b10;  // PC + 4
                o_jump      = 1'b1;
                o_jump_reg  = 1'b1;
                o_use_rs1   = 1'b1;
            end
            OP_BRANCH: begin
                o_imm_sel   = 3'b010; // B
                o_alu_op    = 3'b001; // SUB (flags)
                o_branch    = 1'b1;
                o_use_rs1   = 1'b1;
                o_use_rs2   = 1'b1;
            end
            OP_LOAD: begin
                o_reg_write = 1'b1;
                o_imm_sel   = 3'b000; // I
                o_alu_src_b = 1'b1;   // imm
                o_alu_op    = 3'b000; // ADD
                o_mem_read  = 1'b1;
                o_wb_sel    = 2'b01;  // MEM
                o_use_rs1   = 1'b1;
            end
            OP_STORE: begin
                o_imm_sel   = 3'b001; // S
                o_alu_src_b = 1'b1;   // imm
                o_alu_op    = 3'b000; // ADD
                o_mem_write = 1'b1;
                o_use_rs1   = 1'b1;
                o_use_rs2   = 1'b1;
            end
            OP_IMM: begin
                o_reg_write = 1'b1;
                o_imm_sel   = 3'b000; // I
                o_alu_src_b = 1'b1;   // imm
                o_alu_op    = 3'b011; // I-type ALU
                o_wb_sel    = 2'b00;  // ALU
                o_use_rs1   = 1'b1;
            end
            OP_REG: begin
                o_reg_write = 1'b1;
                o_alu_op    = 3'b010; // R-type ALU
                o_wb_sel    = 2'b00;  // ALU
                o_use_rs1   = 1'b1;
                o_use_rs2   = 1'b1;
            end
            default: begin
                // FENCE, PAUSE, ECALL, EBREAK o inválidos -> NOP
            end
        endcase
    end
endmodule
