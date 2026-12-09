// ============================================================================
// Módulo: mem_stage (Nivel 2 - Etapa Memory Access)
// Descripción: Contiene store_unit, memoria de datos (4 KiB) y load_unit.
//              Expone además o_ex_mem_fwd_data seleccionando PC+4 cuando
//              wb_sel == 2'b10 (JAL/JALR) para garantizar adelantamiento exacto.
// ============================================================================
module mem_stage (
    input  logic        i_clk,
    input  logic [31:0] i_addr,
    input  logic [31:0] i_wdata,
    input  logic [31:0] i_pc_plus4,
    input  logic        i_mem_write,
    input  logic [2:0]  i_funct3,
    input  logic [1:0]  i_wb_sel,
    output logic [31:0] o_load_data,
    output logic [31:0] o_ex_mem_fwd_data
);
    logic [3:0]  byte_en;
    logic [31:0] mem_wdata;
    logic [31:0] mem_rdata;

    store_unit u_store_unit (
        .i_funct3 (i_funct3),
        .i_wdata  (i_wdata),
        .o_be     (byte_en),
        .o_wdata  (mem_wdata)
    );

    mem_byte #(
        .DEPTH_BYTES (4096),
        .ADDR_W      (12)
    ) u_dmem (
        .i_clk   (i_clk),
        .i_we    (i_mem_write),
        .i_be    (byte_en),
        .i_addr  (i_addr),
        .i_wdata (mem_wdata),
        .o_rdata (mem_rdata)
    );

    load_unit u_load_unit (
        .i_funct3    (i_funct3),
        .i_rdata     (mem_rdata),
        .o_load_data (o_load_data)
    );

    // Valor correcto de adelantamiento desde EX/MEM (soporta JAL/JALR)
    assign o_ex_mem_fwd_data = (i_wb_sel == 2'b10) ? i_pc_plus4 : i_addr;
endmodule
