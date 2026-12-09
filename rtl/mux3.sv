// ============================================================================
// Módulo: mux3 (Nivel 4 - Primitiva combinacional)
// Descripción: Multiplexor 3:1 parametrizable (2'b11 produce cero)
// ============================================================================
module mux3 #(
    parameter int WIDTH = 32
) (
    input  logic [WIDTH-1:0] i_d0,
    input  logic [WIDTH-1:0] i_d1,
    input  logic [WIDTH-1:0] i_d2,
    input  logic [1:0]       i_sel,
    output logic [WIDTH-1:0] o_y
);
    always_comb begin
        case (i_sel)
            2'b00:   o_y = i_d0;
            2'b01:   o_y = i_d1;
            2'b10:   o_y = i_d2;
            default: o_y = {WIDTH{1'b0}};
        endcase
    end
endmodule
