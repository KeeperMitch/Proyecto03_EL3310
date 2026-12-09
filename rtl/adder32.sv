// ============================================================================
// Módulo: adder32 (Nivel 4 - Primitiva combinacional)
// Descripción: Sumador combinacional de 32 bits
// ============================================================================
module adder32 (
    input  logic [31:0] i_a,
    input  logic [31:0] i_b,
    output logic [31:0] o_sum
);
    assign o_sum = i_a + i_b;
endmodule
