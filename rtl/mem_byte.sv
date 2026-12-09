// ============================================================================
// Módulo: mem_byte (Nivel 3 - Memoria reutilizable para IF y MEM)
// Descripción: Memoria de 4 KiB direccionable por byte, orden little-endian,
//              escritura síncrona con máscara de bytes (BE) y lectura
//              combinacional de 32 bits con soporte para accesos no alineados.
//              Nota: No contiene $readmemh (se inicializa desde el testbench).
// ============================================================================
module mem_byte #(
    parameter int DEPTH_BYTES = 4096,
    parameter int ADDR_W      = 12
) (
    input  logic        i_clk,
    input  logic        i_we,
    input  logic [3:0]  i_be,
    input  logic [31:0] i_addr,
    input  logic [31:0] i_wdata,
    output logic [31:0] o_rdata
);
    logic [7:0] mem [0:DEPTH_BYTES-1];

    logic [ADDR_W-1:0] addr0, addr1, addr2, addr3;

    assign addr0 = i_addr[ADDR_W-1:0];
    assign addr1 = i_addr[ADDR_W-1:0] + {{(ADDR_W-2){1'b0}}, 2'd1};
    assign addr2 = i_addr[ADDR_W-1:0] + {{(ADDR_W-2){1'b0}}, 2'd2};
    assign addr3 = i_addr[ADDR_W-1:0] + {{(ADDR_W-2){1'b0}}, 2'd3};

    // Lectura combinacional de 4 bytes consecutivos (little-endian)
    assign o_rdata = {mem[addr3], mem[addr2], mem[addr1], mem[addr0]};

    // Escritura síncrona controlada por byte enables (BE)
    always_ff @(posedge i_clk) begin
        if (i_we) begin
            if (i_be[0]) mem[addr0] <= i_wdata[7:0];
            if (i_be[1]) mem[addr1] <= i_wdata[15:8];
            if (i_be[2]) mem[addr2] <= i_wdata[23:16];
            if (i_be[3]) mem[addr3] <= i_wdata[31:24];
        end
    end
endmodule
