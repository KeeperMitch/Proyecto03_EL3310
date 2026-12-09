// ============================================================================
// Módulo: store_unit (Nivel 3 - Etapa MEM)
// Descripción: Genera la máscara de escritura por byte (BE[3:0]) para SB/SH/SW.
// ============================================================================
module store_unit (
    input  logic [2:0]  i_funct3,
    input  logic [31:0] i_wdata,
    output logic [3:0]  o_be,
    output logic [31:0] o_wdata
);
    assign o_wdata = i_wdata;

    always_comb begin
        case (i_funct3)
            3'b000:  o_be = 4'b0001; // SB
            3'b001:  o_be = 4'b0011; // SH
            3'b010:  o_be = 4'b1111; // SW
            default: o_be = 4'b0000;
        endcase
    end
endmodule
