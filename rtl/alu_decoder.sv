// ============================================================================
// Módulo: alu_decoder (Nivel 3 - Etapa ID)
// Descripción: Genera la señal de control de 4 bits para la ALU principal
//              a partir de ALUOp, funct3 y funct7[5].
// ============================================================================
module alu_decoder (
    input  logic [2:0] i_alu_op,
    input  logic [2:0] i_funct3,
    input  logic       i_funct7_5,
    output logic [3:0] o_alu_ctrl
);
    localparam logic [3:0] ALU_ADD    = 4'b0000;
    localparam logic [3:0] ALU_SUB    = 4'b0001;
    localparam logic [3:0] ALU_SLL    = 4'b0010;
    localparam logic [3:0] ALU_SLT    = 4'b0011;
    localparam logic [3:0] ALU_SLTU   = 4'b0100;
    localparam logic [3:0] ALU_XOR    = 4'b0101;
    localparam logic [3:0] ALU_SRL    = 4'b0110;
    localparam logic [3:0] ALU_SRA    = 4'b0111;
    localparam logic [3:0] ALU_OR     = 4'b1000;
    localparam logic [3:0] ALU_AND    = 4'b1001;
    localparam logic [3:0] ALU_PASS_B = 4'b1010;

    always_comb begin
        case (i_alu_op)
            3'b000:  o_alu_ctrl = ALU_ADD;
            3'b001:  o_alu_ctrl = ALU_SUB;
            3'b100:  o_alu_ctrl = ALU_PASS_B;
            3'b010: begin // R-type (OP)
                case (i_funct3)
                    3'b000:  o_alu_ctrl = i_funct7_5 ? ALU_SUB : ALU_ADD;
                    3'b001:  o_alu_ctrl = ALU_SLL;
                    3'b010:  o_alu_ctrl = ALU_SLT;
                    3'b011:  o_alu_ctrl = ALU_SLTU;
                    3'b100:  o_alu_ctrl = ALU_XOR;
                    3'b101:  o_alu_ctrl = i_funct7_5 ? ALU_SRA : ALU_SRL;
                    3'b110:  o_alu_ctrl = ALU_OR;
                    3'b111:  o_alu_ctrl = ALU_AND;
                    default: o_alu_ctrl = ALU_ADD;
                endcase
            end
            3'b011: begin // I-type (OP-IMM)
                case (i_funct3)
                    3'b000:  o_alu_ctrl = ALU_ADD; // ADDI ignora funct7[5]
                    3'b001:  o_alu_ctrl = ALU_SLL;
                    3'b010:  o_alu_ctrl = ALU_SLT;
                    3'b011:  o_alu_ctrl = ALU_SLTU;
                    3'b100:  o_alu_ctrl = ALU_XOR;
                    3'b101:  o_alu_ctrl = i_funct7_5 ? ALU_SRA : ALU_SRL;
                    3'b110:  o_alu_ctrl = ALU_OR;
                    3'b111:  o_alu_ctrl = ALU_AND;
                    default: o_alu_ctrl = ALU_ADD;
                endcase
            end
            default: o_alu_ctrl = ALU_ADD;
        endcase
    end
endmodule
