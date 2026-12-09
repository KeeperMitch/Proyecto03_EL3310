// ============================================================================
// Módulo: alu (Nivel 3 - Etapa EXE)
// Descripción: ALU principal RV32I de 32 bits con 11 operaciones y generación
//              continua de banderas de comparación (zero, lt, ltu) para saltos.
// ============================================================================
module alu (
    input  logic [31:0] i_a,
    input  logic [31:0] i_b,
    input  logic [3:0]  i_alu_ctrl,
    output logic [31:0] o_result,
    output logic        o_zero,
    output logic        o_lt,
    output logic        o_ltu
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

    logic signed [31:0] a_signed;
    logic signed [31:0] b_signed;
    logic [4:0]         shamt;

    assign a_signed = $signed(i_a);
    assign b_signed = $signed(i_b);
    assign shamt    = i_b[4:0];

    // Comparaciones combinacionales directas sobre operandos A y B
    assign o_zero = (i_a == i_b);
    assign o_lt   = (a_signed < b_signed);
    assign o_ltu  = (i_a < i_b);

    always_comb begin
        case (i_alu_ctrl)
            ALU_ADD:    o_result = i_a + i_b;
            ALU_SUB:    o_result = i_a - i_b;
            ALU_SLL:    o_result = i_a << shamt;
            ALU_SLT:    o_result = {31'd0, o_lt};
            ALU_SLTU:   o_result = {31'd0, o_ltu};
            ALU_XOR:    o_result = i_a ^ i_b;
            ALU_SRL:    o_result = i_a >> shamt;
            ALU_SRA:    o_result = $unsigned(a_signed >>> shamt);
            ALU_OR:     o_result = i_a | i_b;
            ALU_AND:    o_result = i_a & i_b;
            ALU_PASS_B: o_result = i_b;
            default:    o_result = 32'h0000_0000;
        endcase
    end
endmodule
