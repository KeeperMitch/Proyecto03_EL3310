# Proyecto Corto #3 — Procesador RV32I Segmentado (Pipeline de 5 Etapas)

**Curso:** Diseño de Sistemas Digitales  
**Institución:** Instituto Tecnológico de Costa Rica (TEC)  
**Lenguaje:** SystemVerilog (RTL sintetizable, estándar IEEE 1800-2012)  

---

## 1. Descripción General y Objetivo

Este documento captura la especificación funcional (Etapa 1 del Marco de Trabajo asistido por IA para diseño RTL) de un procesador de 32 bits basado en la arquitectura de conjunto de instrucciones **RISC-V RV32I** con **microarquitectura multiciclo segmentada (pipeline de 5 etapas)**.

El diseño sigue los principios del Capítulo 4 de *Computer Organization and Design: RISC-V Edition* (Patterson & Hennessy, 2.ª ed., Fig. 4.66), extendiéndolo al conjunto completo de instrucciones base RV32I (excluyendo instrucciones de sistema/sincronización) e incorporando de forma íntegra:

1. **Segmentación clásica de 5 etapas:** `IF` (Búsqueda), `ID` (Decodificación), `EXE` (Ejecución), `MEM` (Acceso a Memoria) y `WB` (Escritura de Vuelta), separadas por registros síncronos de segmentación (`IF/ID`, `ID/EX`, `EX/MEM`, `MEM/WB`).
2. **Unidad de Adelantamiento (*Forwarding Unit*):** Resuelve riesgos de datos RAW desde `EX/MEM` y `MEM/WB` hacia la etapa `EXE`, incluyendo adelantamiento para datos de almacenamiento (`STORE`) y direcciones de enlace (`JAL`/`JALR`).
3. **Unidad de Detección de Riesgos (*Hazard Detection Unit*):** Detecta riesgos *load-use* deteniendo `PC` e `IF/ID` por un ciclo e inyectando una burbuja (`NOP`) en `ID/EX`, además de gestionar el vaciado (*flush*) del pipeline ante fallos de predicción de saltos.
4. **Predictor Estático de Saltos BTFN (*Backward Taken / Forward Not Taken*):** Predice en la etapa `IF` los saltos condicionales hacia atrás (bucles) y los saltos incondicionales `JAL` como tomados con penalización de **0 ciclos**, y los saltos condicionales hacia adelante y `JALR` como no tomados; verifica y corrige en `EXE`.

---

## 2. Características Funcionales

- **ISA:** RV32I completo (37 instrucciones):
  - *Upper immediate:* `LUI`, `AUIPC`
  - *Saltos incondicionales:* `JAL`, `JALR`
  - *Saltos condicionales:* `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`
  - *Cargas de memoria:* `LB`, `LH`, `LW`, `LBU`, `LHU`
  - *Almacenamientos en memoria:* `SB`, `SH`, `SW`
  - *Aritmético-lógicas con inmediato:* `ADDI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `SLLI`, `SRLI`, `SRAI`
  - *Aritmético-lógicas registro-registro:* `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`
- **Instrucciones excluidas:** `FENCE`, `PAUSE`, `ECALL`, `EBREAK` (y cualquier opcode no válido) se ejecutan como `NOP` sin alterar el estado arquitectónico.
- **Banco de registros:** 32 registros de 32 bits (`x0` cableado a cero), con lectura combinacional y *bypass* interno `WB -> ID` para evitar riesgos estructurales/de datos cuando una instrucción escribe en `WB` y otra lee el mismo registro en `ID` durante el mismo ciclo.
- **Memorias separadas (Harvard):** Memoria de instrucciones y memoria de datos independientes de **4 KiB** cada una, direccionables por byte, orden *little-endian*, con soporte para accesos de 8, 16 y 32 bits (incluyendo accesos no alineados sin trampa).
- **Reloj y reinicio:** Dominio único de reloj (`i_clk`, flanco positivo) y reinicio asíncrono activo en bajo (`i_rst_n`).
- **Periféricos e interrupciones:** Fuera de alcance en esta revisión; la carga de programas y observación se realizan desde los *testbenches* (`$readmemh` únicamente en simulación).

---

## 3. Comportamiento Esperado del Pipeline

### 3.1 Flujo normal por ciclo
Cada flanco positivo de reloj avanza simultáneamente hasta cinco instrucciones en distintas etapas:
- **`IF`:** Lee la instrucción desde memoria usando `PC[11:0]`, calcula `PC + 4` y consulta al predictor estático **BTFN** para decidir especulativamente el próximo `PC`.
- **`ID`:** Decodifica señales de control (`main_decoder`, `alu_decoder`), lee `rs1` y `rs2` del banco de registros (con *bypass* interno desde `WB`) y genera el inmediato extendido con signo (`imm_gen`).
- **`EXE`:** Aplica los multiplexores de adelantamiento (*forwarding*) antes de seleccionar operandos de la ALU y datos de `STORE`; ejecuta la ALU principal, calcula la dirección destino en `target_alu` y evalúa el resultado real del salto comparándolo contra la predicción (`mispredict`).
- **`MEM`:** Realiza escrituras síncronas con máscara de bytes (`store_unit`) y lecturas combinacionales con extensión de signo o cero (`load_unit`). Expone el dato de adelantamiento `EX/MEM` seleccionando `PC + 4` para `JAL`/`JALR` o el resultado de la ALU para las demás instrucciones.
- **`WB`:** Multiplexa (3:1) entre resultado de ALU, dato cargado de memoria o `PC + 4` para escribirlo en `rd`.

### 3.2 Manejo de riesgos
- **Adelantamiento (`EX/MEM -> EXE` y `MEM/WB -> EXE`):** Prioriza siempre la instrucción más reciente (`EX/MEM` sobre `MEM/WB`) y omite adelantamiento si `rd == x0`.
- **Detención (*Stall* *Load-Use*):** Si la instrucción en `ID/EX` es una carga (`MemRead = 1`) y su `rd != 0` coincide con un registro fuente efectivamente utilizado por la instrucción en `ID` (`UseRS1` o `UseRS2`), se detienen `PC` e `IF/ID` durante 1 ciclo y se inyecta un `NOP` en `ID/EX`.
- **Vaciado (*Flush*) por fallo de predicción:** Cuando `actual_taken != pred_taken` en `EXE`, se descartan las dos instrucciones especulativas en `IF/ID` e `ID/EX` (penalización de 2 ciclos) y se redirige `PC` a la dirección correcta (`pc_target` si el salto se tomó, o `id_ex_pc_plus4` si se predijo tomado y no se tomó). El *flush* tiene prioridad sobre el *stall*.

---

## 4. Estructura de Carpetas del Proyecto

```text
Proyecto_Corto_3_RV32I_Pipeline/
├── Proyecto_Corto_3_Especificaciones.md   # Especificación funcional (Etapa 1)
├── rtl/                                   # Módulos SystemVerilog sintetizables (4 niveles)
│   ├── riscv_top.sv                       # Nivel 1: Módulo superior
│   ├── if_stage.sv, id_stage.sv,          # Nivel 2: Las 5 etapas del pipeline
│   │   exe_stage.sv, mem_stage.sv, wb_stage.sv
│   ├── if_id_reg.sv, id_ex_reg.sv,        # Registros de segmentación
│   │   ex_mem_reg.sv, mem_wb_reg.sv
│   ├── hazard_unit.sv, forwarding_unit.sv # Control de riesgos y adelantamiento
│   ├── branch_predictor.sv, branch_unit.sv
│   ├── pc_reg.sv, adder32.sv, mux2.sv, mux3.sv
│   ├── regfile.sv, imm_gen.sv, main_decoder.sv, alu_decoder.sv
│   ├── alu.sv, target_alu.sv, mem_byte.sv, store_unit.sv, load_unit.sv
├── tb/                                    # Testbenches independientes (Etapa 6)
│   ├── tb_riscv_top.sv                    # Verificación integral RV32I + riesgos + BTFN
│   ├── tb_alu.sv, tb_regfile.sv, tb_imm_gen.sv,
│   │   tb_mem_byte.sv, tb_hazard_forwarding.sv, tb_branch_predictor.sv
│   ├── program.hex                        # Programa máquina RV32I (formato byte little-endian)
│   └── program_disasm.txt                 # Desensamblado comentado de program.hex
└── sim/
    ├── filelist.f                         # Lista ordenada de archivos RTL
    └── Makefile                           # Comandos para Icarus Verilog, Verilator y VCS
```

---

## 5. Estrategia de Verificación

Todos los *testbenches* se derivan de la especificación de arquitectura (`RV32I_Pipeline_Especificacion_Arquitectura.docx`) de forma independiente al RTL:
- **Pruebas unitarias:** Validación individual de `alu`, `regfile` (incluyendo *bypass* `WB->ID` y `x0`), `imm_gen` (los 5 formatos con signos positivos/negativos), `mem_byte` (accesos de byte, media palabra, palabra y no alineados), `branch_predictor` (BTFN y `JAL`), y `hazard_unit` + `forwarding_unit`.
- **Prueba de integración (`tb_riscv_top.sv`):** Ejecuta un programa de 68 instrucciones RV32I que cubre las 37 instrucciones del ISA, adelantamiento `EX/MEM->EX`, `MEM/WB->EX`, adelantamiento de `JAL` (`PC+4`) hacia `STORE`, *stall load-use*, *bypass* `WB->ID`, accesos no alineados, saltos hacia adelante tomados/no tomados y un bucle con salto hacia atrás predicho con 0 ciclos de penalización. Al finalizar, comprueba automáticamente los 32 registros y las direcciones clave de memoria de datos contra el modelo de referencia.
