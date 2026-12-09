// ============================================================================
// Módulo: load_unit (Nivel 3 - Etapa MEM)
// Descripción: Enmascara y extiende con signo o cero los datos leídos de
//              memoria para LB, LH, LW, LBU y LHU.
// ============================================================================
module load_unit (
    input  logic [2:0]  i_funct3,
    input  logic [31:0] i_rdata,
    output logic [31:0] o_load_data
);
    always_comb begin
        case (i_funct3)
            3'b000:  o_load_data = {{24{i_rdata[7]}},  i_rdata[7:0]};   // LB
            3'b001:  o_load_data = {{16{i_rdata[15]}}, i_rdata[15:0]};  // LH
            3'b010:  o_load_data = i_rdata;                             // LW
            3'b100:  o_load_data = {24'd0, i_rdata[7:0]};               // LBU
            3'b101:  o_load_data = {16'd0, i_rdata[15:0]};              // LHU
            default: o_load_data = i_rdata;
        endcase
    end
endmodule
