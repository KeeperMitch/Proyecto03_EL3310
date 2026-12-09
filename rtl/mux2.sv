// ============================================================================
// Módulo: mux2 (Nivel 4 - Primitiva combinacional)
// Descripción: Multiplexor 2:1 parametrizable
// ============================================================================
module mux2 #(
    parameter int WIDTH = 32
) (
    input  logic [WIDTH-1:0] i_d0,
    input  logic [WIDTH-1:0] i_d1,
    input  logic             i_sel,
    output logic [WIDTH-1:0] o_y
);
    assign o_y = i_sel ? i_d1 : i_d0;
endmodule
