
# Proyecto Corto #3 — Procesador RISC-V RV32I Multiciclo con Pipeline

**Instituto Tecnológico de Costa Rica (TEC)**  
Escuela de Ingeniería Electrónica  
Diseño de Sistemas Digitales — EL-3310


## Video explicativo del proyecto
<p align="center">
  <a href="https://youtu.be/kpt4JtgL04M">
    <img src="https://img.youtube.com/vi/kpt4JtgL04M/0.jpg"
         alt="Video explicativo del procesador RV32I"
         width="650">
  </a>
</p>

<p align="center">
  <strong>Haz clic en la imagen para reproducir el video.</strong>
  <br>
</p>

---


## 1. Descripción del proyecto

El proyecto consiste en el diseño, implementación y verificación de un procesador RISC-V de 32 bits, basado en el conjunto de instrucciones RV32I y desarrollado en SystemVerilog.

El procesador utiliza una arquitectura multiciclo segmentada (pipeline), en la cual la ejecución de una instrucción se divide en cinco etapas. Esto permite procesar varias instrucciones simultáneamente, aprovechando mejor los recursos del procesador.

Sin embargo, al ejecutar varias instrucciones al mismo tiempo pueden aparecer conflictos entre ellas. Para resolverlos, el diseño incorpora tres mecanismos principales:

- **Forwarding:** permite utilizar resultados que todavía no han sido escritos en el banco de registros.
- **Hazard Detection:** identifica dependencias que requieren detener temporalmente el pipeline.
- **Branch Prediction:** predice el comportamiento de los saltos y corrige el flujo de ejecución cuando la predicción es incorrecta.

El objetivo del proyecto es implementar estos mecanismos y comprobar su funcionamiento mediante simulaciones unitarias y pruebas del procesador completo.

### Características principales

| Característica | Implementación |
|---|---|
| Arquitectura | RISC-V RV32I |
| Ancho de datos | 32 bits |
| Lenguaje | SystemVerilog |
| Microarquitectura | Multiciclo segmentada |
| Etapas del pipeline | 5 |
| Banco de registros | 32 registros de 32 bits |
| Memoria de instrucciones | 4 KiB |
| Memoria de datos | 4 KiB |
| Predicción de saltos | BTFN estática |
| Resolución de riesgos | Forwarding, stall y flush |
| Simulador utilizado | Icarus Verilog |
| Visualización de señales | GTKWave |

---

## 2. Arquitectura del procesador

### 2.1 Diagrama general

El procesador está dividido en cinco etapas conectadas mediante cuatro registros de segmentación. Cada etapa realiza una parte específica del procesamiento de una instrucción.

<p align="center">
  <img src="docs/diagrams/01_arquitectura_general.svg" alt="Arquitectura general y conexiones RTL del procesador RV32I" width="1100">
</p>

<p align="center">
  <em>Figura 1. Arquitectura general del procesador, incluyendo las cinco etapas, registros de segmentación, unidades de control y rutas de adelantamiento.</em>
</p>

El módulo principal `riscv_top` conecta todas las etapas del procesador, los registros de segmentación y las unidades encargadas de resolver los riesgos.

| Etapa | Nombre | Función |
|---|---|---|
| IF | Instruction Fetch | Obtiene la instrucción de memoria. |
| ID | Instruction Decode | Interpreta la instrucción y obtiene sus operandos. |
| EX | Execute | Realiza operaciones y evalúa los saltos. |
| MEM | Memory Access | Lee o escribe información en memoria. |
| WB | Write Back | Escribe el resultado en el banco de registros. |

El procesador utiliza una arquitectura Harvard, por lo que cuenta con memorias independientes para instrucciones y datos. Esto permite acceder a ambas memorias durante un mismo ciclo.

### 2.2 Ejecución segmentada

En un procesador monociclo, una instrucción completa todas sus operaciones dentro de un único ciclo de reloj.

En nuestro procesador, estas operaciones se distribuyen entre cinco etapas. Mientras una instrucción se encuentra en ejecución, otra puede estar siendo decodificada y una tercera puede estar siendo obtenida de memoria.

<p align="center">
  <img src="docs/diagrams/02_cronograma_pipeline.svg" alt="Cronograma de ejecución del pipeline de cinco etapas" width="900">
</p>

<p align="center">
  <em>Figura 2. Ejecución simultánea de varias instrucciones en diferentes etapas del pipeline.</em>
</p>

En condiciones ideales, una vez lleno el pipeline, puede completarse una instrucción por ciclo de reloj. Los riesgos de datos y los saltos incorrectamente predichos pueden introducir ciclos adicionales.

### 2.3 Registros de segmentación

Los registros de segmentación almacenan los datos y señales de control que deben pasar de una etapa a la siguiente.

| Registro | Etapas conectadas | Información transportada |
|---|---|---|
| IF/ID | IF → ID | PC, PC+4, instrucción y predicción. |
| ID/EX | ID → EX | Operandos, inmediato, registros fuente y destino, señales de control y predicción. |
| EX/MEM | EX → MEM | Resultado de ALU, datos de STORE, registro destino y señales de control. |
| MEM/WB | MEM → WB | Resultado de ALU, dato leído de memoria, PC+4 y registro destino. |

Estos registros permiten que cada etapa trabaje con su propia instrucción sin interferir con las demás.

---

## 3. Funcionamiento y conexiones del RTL

En esta sección se presentan los módulos internos de cada etapa, sus conexiones y la información que intercambian.

### 3.1 IF — Instruction Fetch

La primera etapa se encarga de obtener la instrucción que debe ingresar al procesador.

<p align="center">
  <img src="docs/diagrams/03_etapa_if.svg" alt="Conexiones RTL de Instruction Fetch" width="1000">
</p>

<p align="center">
  <em>Figura 3. Conexiones internas de la etapa IF.</em>
</p>

| Módulo | Función |
|---|---|
| `pc_reg` | Almacena la dirección de la instrucción actual. |
| `adder32` | Calcula la dirección PC+4. |
| `mem_byte` | Almacena las instrucciones del programa. |
| `branch_predictor` | Predice si un salto será tomado. |
| `mux2` | Selecciona la siguiente dirección del PC. |

El PC proporciona la dirección a la memoria de instrucciones. Al mismo tiempo, se calcula PC+4 para obtener la siguiente dirección secuencial.

El predictor analiza la instrucción y determina si conviene continuar con PC+4 o utilizar el destino de un salto.

Si la etapa EX detecta una predicción incorrecta, la dirección corregida tiene prioridad sobre la predicción.

La instrucción obtenida, el PC, PC+4 y la predicción se almacenan en el registro IF/ID.

### 3.2 ID — Instruction Decode

Esta etapa interpreta la instrucción y prepara la información necesaria para ejecutarla.

<p align="center">
  <img src="docs/diagrams/04_etapa_id.svg" alt="Conexiones RTL de Instruction Decode" width="1000">
</p>

<p align="center">
  <em>Figura 4. Conexiones internas de la etapa ID.</em>
</p>

| Módulo | Función |
|---|---|
| `main_decoder` | Identifica el tipo de instrucción y genera señales de control. |
| `alu_decoder` | Determina la operación que debe realizar la ALU. |
| `regfile` | Almacena y proporciona los valores de los registros. |
| `imm_gen` | Extrae y genera los valores inmediatos. |

La instrucción proveniente de IF/ID se divide en sus diferentes campos, como el opcode, los registros fuente, el registro destino y los inmediatos.

El decodificador genera las señales necesarias para indicar qué operación se debe realizar, si se requiere acceder a memoria y si debe escribirse un resultado.

El banco de registros proporciona los operandos correspondientes a `rs1` y `rs2`.

También incorpora un bypass interno que permite utilizar un dato proveniente de WB cuando se intenta leer y escribir el mismo registro durante un ciclo.

Finalmente, los operandos, inmediatos y señales de control pasan al registro ID/EX.

### 3.3 EX — Execute

En esta etapa se realizan las operaciones aritméticas y lógicas, se calculan direcciones de memoria y se determina el comportamiento real de los saltos.

<p align="center">
  <img src="docs/diagrams/05_etapa_ex.svg" alt="Conexiones RTL de Execute y multiplexores de forwarding" width="1100">
</p>

<p align="center">
  <em>Figura 5. Conexiones de la ALU, multiplexores, unidad de adelantamiento y resolución de saltos.</em>
</p>

| Módulo | Función |
|---|---|
| `alu` | Ejecuta operaciones aritméticas, lógicas y comparaciones. |
| `target_alu` | Calcula la dirección destino de los saltos. |
| `branch_unit` | Determina si el salto debe realizarse. |
| `mux3` | Selecciona los operandos provenientes del forwarding. |
| `mux2` | Selecciona entre registros, inmediatos y PC. |

Antes de ingresar a la ALU, los operandos pasan por los multiplexores de forwarding.

Estos multiplexores permiten elegir entre tres fuentes:

- El valor obtenido originalmente del banco de registros.
- Un resultado reciente proveniente de EX/MEM.
- Un resultado proveniente de MEM/WB.

Posteriormente, otros multiplexores seleccionan los operandos requeridos por la instrucción, como un inmediato o el PC.

La ALU realiza la operación correspondiente. En instrucciones de memoria, calcula la dirección efectiva; en instrucciones de salto, proporciona las comparaciones necesarias para determinar si el salto debe tomarse.

La unidad `branch_unit` compara el comportamiento real del salto con la predicción realizada en IF.

Cuando existe una diferencia, se activa la señal `mispredict` y se genera la dirección correcta `redirect_pc`.

Los resultados y las señales de control correspondientes continúan hacia EX/MEM.

### 3.4 MEM — Memory Access

Esta etapa se encarga de realizar las operaciones de lectura y escritura en la memoria de datos.

<p align="center">
  <img src="docs/diagrams/06_etapa_mem.svg" alt="Conexiones RTL de Memory Access" width="1000">
</p>

<p align="center">
  <em>Figura 6. Conexiones de la memoria de datos y unidades de carga y almacenamiento.</em>
</p>

| Módulo | Función |
|---|---|
| `mem_byte` | Almacena los datos del programa. |
| `store_unit` | Determina qué bytes deben escribirse. |
| `load_unit` | Adapta el dato leído según el tipo de carga. |

La dirección calculada en EX se utiliza para acceder a la memoria.

En una instrucción STORE, la unidad `store_unit` genera una máscara que determina cuántos bytes deben modificarse.

| Instrucción | Tamaño | Byte Enable |
|---|---|---|
| SB | 8 bits | 0001 |
| SH | 16 bits | 0011 |
| SW | 32 bits | 1111 |

En una instrucción LOAD, la unidad `load_unit` adapta el dato leído a 32 bits, aplicando extensión de signo o de cero según corresponda.

La memoria utiliza el formato little-endian y admite accesos no alineados dentro del comportamiento definido para este proyecto.

Los datos resultantes continúan hacia el registro MEM/WB.

### 3.5 WB — Write Back

La última etapa selecciona el resultado que debe escribirse en el banco de registros.

<p align="center">
  <img src="docs/diagrams/07_etapa_wb.svg" alt="Conexiones RTL de Write Back" width="900">
</p>

<p align="center">
  <em>Figura 7. Selección del resultado final y realimentación hacia el banco de registros.</em>
</p>

El multiplexor de Write Back selecciona el dato mediante la señal `wb_sel`.

| wb_sel | Dato seleccionado |
|---|---|
| 00 | Resultado de la ALU. |
| 01 | Dato leído de memoria. |
| 10 | PC+4, utilizado por JAL y JALR. |

Si la señal de escritura está habilitada, el resultado se almacena en el registro destino.

El dato seleccionado también puede regresar hacia EX mediante forwarding, permitiendo que otras instrucciones utilicen el resultado sin esperar ciclos adicionales.

El registro `x0` permanece siempre en cero.

### 3.6 Conexiones principales entre módulos

Las siguientes señales permiten coordinar el funcionamiento de las etapas y las unidades de control.

| Señal | Origen | Destino | Función |
|---|---|---|---|
| `pc_en` | Hazard Unit | IF | Habilita o detiene el PC. |
| `if_id_en` | Hazard Unit | IF/ID | Controla el avance de la instrucción. |
| `if_id_flush` | Hazard Unit | IF/ID | Descarta una instrucción especulativa. |
| `id_ex_flush` | Hazard Unit | ID/EX | Introduce una burbuja en el pipeline. |
| `fwd_a` | Forwarding Unit | EX | Selecciona el primer operando. |
| `fwd_b` | Forwarding Unit | EX | Selecciona el segundo operando. |
| `pred_taken` | IF | EX, mediante registros de segmentación | Transporta la predicción del salto. |
| `mispredict` | EX | IF y Hazard Unit | Indica una predicción incorrecta. |
| `redirect_pc` | EX | IF | Proporciona la dirección correcta. |
| `wb_data` | WB | Banco de registros y EX | Transporta el resultado final. |

El módulo superior `riscv_top` recibe las señales de reloj `i_clk` y reinicio `i_rst_n`.

Los registros de segmentación avanzan con el reloj, mientras que las unidades combinacionales generan las señales necesarias para controlar el flujo de datos.

---

## 4. Detección y resolución de riesgos

Cuando varias instrucciones se ejecutan simultáneamente, pueden aparecer dependencias de datos o cambios inesperados en el flujo del programa.

El procesador incorpora mecanismos para resolver estas situaciones sin comprometer los resultados.

### 4.1 Forwarding

Un riesgo de datos ocurre cuando una instrucción necesita el resultado de otra que todavía no ha terminado su recorrido por el pipeline.

Por ejemplo:

```asm
addi x1, x0, 5
add  x2, x1, x1
```

La segunda instrucción necesita el valor de `x1`, pero la primera todavía no lo ha escrito en el banco de registros.

Sin forwarding, sería necesario detener el procesador hasta que el resultado estuviera disponible.

<p align="center">
  <img src="docs/diagrams/08_forwarding.svg" alt="Rutas de forwarding EX/MEM y MEM/WB hacia EX" width="1000">
</p>

<p align="center">
  <em>Figura 8. Adelantamiento de resultados hacia la etapa EX.</em>
</p>

La unidad `forwarding_unit` compara los registros fuente de la instrucción actual con los registros destino de las instrucciones que se encuentran en EX/MEM y MEM/WB.

Si existe una dependencia, selecciona el resultado más reciente.

| Selección | Origen del operando |
|---|---|
| 00 | Valor almacenado en ID/EX. |
| 01 | Resultado proveniente de MEM/WB. |
| 10 | Resultado proveniente de EX/MEM. |

Cuando ambos resultados coinciden con el registro requerido, EX/MEM tiene prioridad por contener el dato más reciente.

El forwarding también permite adelantar datos destinados a instrucciones STORE y resultados PC+4 generados por instrucciones JAL y JALR.

### 4.2 Stall por dependencia Load-Use

El forwarding no puede resolver inmediatamente todas las dependencias.

Por ejemplo:

```asm
lw  x3, 0(x1)
add x4, x4, x3
```

La instrucción ADD necesita el dato de una carga que todavía no ha sido leído de memoria.

En este caso, el procesador debe esperar un ciclo adicional.

<p align="center">
  <img src="docs/diagrams/09_stall_load_use.svg" alt="Detección de riesgo load-use e inserción de una burbuja" width="1000">
</p>

<p align="center">
  <em>Figura 9. Detención del pipeline durante un ciclo y posterior adelantamiento del dato leído.</em>
</p>

La unidad `hazard_unit` identifica esta dependencia y realiza tres acciones:

1. Detiene la actualización del PC.
2. Conserva la instrucción almacenada en IF/ID.
3. Introduce una burbuja en ID/EX.

Mientras tanto, la instrucción LOAD continúa avanzando hasta que el dato se encuentra disponible.

En el siguiente ciclo, la instrucción dependiente puede continuar utilizando forwarding.

### 4.3 Predicción de saltos BTFN

Los saltos condicionales generan riesgos de control porque el procesador no conoce inmediatamente cuál será la siguiente instrucción que debe ejecutar.

Para reducir las detenciones, se utiliza una estrategia de predicción estática denominada BTFN:

**Backward Taken, Forward Not Taken.**

<p align="center">
  <img src="docs/diagrams/10_prediccion_btfn.svg" alt="Funcionamiento del predictor estático BTFN" width="900">
</p>

<p align="center">
  <em>Figura 10. Comportamiento del predictor para saltos hacia adelante y hacia atrás.</em>
</p>

La estrategia se basa en que los saltos hacia atrás suelen corresponder a bucles, mientras que los saltos hacia adelante suelen corresponder a condiciones.

| Tipo de salto | Predicción |
|---|---|
| Salto condicional hacia atrás | Tomado. |
| Salto condicional hacia adelante | No tomado. |
| JAL | Tomado. |
| JALR | No tomado inicialmente. |

La predicción se realiza en IF y se verifica posteriormente en EX.

Al ser un predictor estático, no requiere almacenar un historial de saltos anteriores.

### 4.4 Flush por predicción incorrecta

Cuando la predicción no coincide con el comportamiento real del salto, algunas instrucciones ingresan al pipeline de manera especulativa.

Por ejemplo:

```asm
beq  x2, x2, destino
sw   x2, 4(x1)
addi x5, x5, 1

destino:
addi x6, x6, 1
```

Como el salto es hacia adelante, BTFN predice que no será tomado. Sin embargo, la condición es verdadera y el salto debe realizarse.

Las instrucciones STORE y ADDI que ingresaron por el camino incorrecto deben descartarse.

<p align="center">
  <img src="docs/diagrams/11_flush_mispredict.svg" alt="Recuperación del pipeline ante una predicción incorrecta" width="1000">
</p>

<p align="center">
  <em>Figura 11. Vaciado de IF/ID e ID/EX y redirección del PC hacia el destino correcto.</em>
</p>

Cuando EX detecta la predicción incorrecta:

1. Activa la señal `mispredict`.
2. Calcula la dirección correcta del programa.
3. La Hazard Unit vacía los registros IF/ID e ID/EX.
4. El PC continúa desde la dirección corregida.

De esta manera se evita que las instrucciones descartadas modifiquen registros o memoria.

Cada recuperación introduce dos burbujas en el pipeline.

### 4.5 Prioridad de los mecanismos de control

La unidad de detección de riesgos establece la siguiente prioridad:

| Condición | PC Enable | IF/ID Enable | IF/ID Flush | ID/EX Flush |
|---|---|---|---|---|
| Predicción incorrecta | 1 | 1 | 1 | 1 |
| Riesgo load-use | 0 | 0 | 0 | 1 |
| Ejecución normal | 1 | 1 | 0 | 0 |

El flush tiene prioridad sobre el stall, ya que una instrucción perteneciente al camino incorrecto debe descartarse antes de considerar sus dependencias.

---

## 5. Instrucciones implementadas

El procesador implementa 37 instrucciones del conjunto RV32I, distribuidas en las siguientes categorías:

| Categoría | Instrucciones | Cantidad |
|---|---|---:|
| Operaciones entre registros | ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND | 10 |
| Operaciones con inmediatos | ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI | 9 |
| Cargas de memoria | LB, LH, LW, LBU, LHU | 5 |
| Almacenamientos | SB, SH, SW | 3 |
| Saltos condicionales | BEQ, BNE, BLT, BGE, BLTU, BGEU | 6 |
| Saltos incondicionales | JAL, JALR | 2 |
| Inmediatos superiores | LUI, AUIPC | 2 |
| **Total** | | **37** |

La instrucción NOP se representa mediante `addi x0, x0, 0`.

El alcance del proyecto no incluye instrucciones de sistema, interrupciones, excepciones ni registros de control privilegiados.

---

## 6. Verificación y simulaciones

Para comprobar el funcionamiento del procesador se realizaron seis pruebas unitarias y dos pruebas de integración.

Las pruebas unitarias permiten verificar módulos individuales, mientras que las pruebas de integración comprueban el funcionamiento conjunto del procesador.

### 6.1 Pruebas unitarias

| Testbench | Función verificada | Resultado |
|---|---|:---:|
| `tb_alu` | Operaciones aritméticas, lógicas y comparaciones. | PASS |
| `tb_regfile` | Lectura, escritura, bypass e inmutabilidad de x0. | PASS |
| `tb_imm_gen` | Generación de inmediatos I, S, B, U y J. | PASS |
| `tb_mem_byte` | Lectura y escritura por bytes, little-endian y accesos no alineados. | PASS |
| `tb_branch_predictor` | Predicción estática BTFN, JAL y JALR. | PASS |
| `tb_hazard_forwarding` | Detección de riesgos, prioridades y selección de forwarding. | PASS |

### 6.2 Prueba integral original

**Testbench:** `tb_riscv_top.sv`  
**Programa:** `program.hex`

El programa original contiene 68 instrucciones estáticas y está diseñado para ejercitar las operaciones implementadas y los principales mecanismos del pipeline.

Entre las situaciones evaluadas se encuentran:

- Operaciones aritméticas y lógicas.
- Operaciones con valores positivos y negativos.
- Lecturas y escrituras de memoria.
- Accesos no alineados.
- Forwarding entre instrucciones dependientes.
- Dependencia load-use.
- Saltos condicionales e incondicionales.
- Ejecución de una subrutina mediante JAL y JALR.
- Descarte de instrucciones especulativas.

Los resultados obtenidos fueron:

| Parámetro | Esperado | Obtenido |
|---|---:|---:|
| Stalls | 1 | 1 |
| Flushes | 3 | 3 |
| Errores | 0 | 0 |
| Resultado | PASS | PASS |

La simulación se ejecutó durante 130 ciclos.

```text
Ciclos ejecutados : 130
Stalls (load-use) : 1 (esperado: 1)
Flushes (BTFN)    : 3 (esperado: 3)

[PASS] TODAS LAS PRUEBAS DEL PROCESADOR
RV32I PIPELINE APROBADAS (0 errores).
```

<p align="center">
  <img src="https://github.com/user-attachments/assets/27cd3dfa-f663-4ded-ad24-2c32ccbf6bde" alt="Forma de onda de la prueba integral original" width="1000">
</p>

<p align="center">
  <em>Figura 12. Forma de onda de la prueba integral original.</em>
</p>

En la forma de onda se observa el avance de la simulación, el conteo de los eventos de control y la ausencia de errores detectados por el testbench.

### 6.3 Prueba de estrés

**Testbench:** `tb_riscv_stress.sv`  
**Programa:** `program_stress.hex`

La segunda prueba se diseñó para comprobar que el procesador puede resolver riesgos de manera repetida durante la ejecución de un programa más exigente.

Para provocar dependencias load-use, se utiliza repetidamente una secuencia de carga seguida de una instrucción que necesita inmediatamente el dato cargado.

```asm
lw  x3, 0(x1)
add x4, x4, x3
```

Cada dependencia debe generar exactamente un stall.

También se utilizan saltos condicionales hacia adelante cuya condición siempre se cumple, provocando predicciones incorrectas.

```asm
beq  x2, x2, destino
sw   x2, 4(x1)
addi x5, x5, 1

destino:
addi x6, x6, 1
```

Esto permite comprobar que el procesador descarta correctamente las instrucciones especulativas.

| Parámetro | Esperado | Obtenido |
|---|---:|---:|
| Stalls | 8 | 8 |
| Flushes | 10 | 10 |
| Errores | 0 | 0 |
| Resultado | PASS | PASS |

La simulación se ejecutó durante 160 ciclos.

```text
Cycles=160
Stalls=8 (expected 8)
Flushes=10 (expected 10)

[PASS] Stress test: 0 errors
```

<p align="center">
  <img src="https://github.com/user-attachments/assets/828f7c40-586b-4560-a67d-d37bfdeb6cbb" alt="Forma de onda de la prueba de estrés" width="1000">
</p>

<p align="center">
  <em>Figura 13. Forma de onda de la prueba de estrés.</em>
</p>

Los contadores alcanzan exactamente los valores esperados, confirmando que el procesador responde correctamente ante los riesgos incluidos en el programa.

### 6.4 Análisis de señales

Además de los resultados generales, se pueden observar las señales internas del procesador mediante GTKWave para analizar cómo se resuelve cada riesgo.

#### Forwarding

<p align="center">
  <img src="docs/waveforms/forwarding.png" alt="Forma de onda de las señales de forwarding" width="1000">
</p>

<p align="center">
  <em>Figura 14. Selección de operandos mediante forwarding.</em>
</p>

Las señales de selección permiten identificar cuándo un operando proviene de EX/MEM o MEM/WB en lugar del banco de registros.

#### Stall

<p align="center">
  <img src="docs/waveforms/stall.png" alt="Forma de onda de un stall load-use" width="1000">
</p>

<p align="center">
  <em>Figura 15. Detención del PC e IF/ID durante un riesgo load-use.</em>
</p>

Durante el stall se espera que el PC y el registro IF/ID mantengan su contenido mientras se introduce una burbuja en ID/EX.

#### Flush

<p align="center">
  <img src="docs/waveforms/flush.png" alt="Forma de onda de recuperación ante una predicción incorrecta" width="1000">
</p>

<p align="center">
  <em>Figura 16. Activación del flush y redirección del PC.</em>
</p>

Cuando se activa `mispredict`, las señales de flush deben descartar las instrucciones especulativas y permitir que el PC continúe desde la dirección correcta.

### 6.5 Comparación de resultados

<p align="center">
  <img src="https://github.com/user-attachments/assets/ad9829f3-be44-4256-a965-0934ed6c2e3f" alt="Comparación entre la prueba integral y la prueba de estrés" width="700">
</p>

<p align="center">
  <em>Figura 17. Comparación de los resultados de ambas simulaciones integrales.</em>
</p>

| Parámetro | Prueba original | Prueba de estrés |
|---|---:|---:|
| Ciclos simulados | 130 | 160 |
| Stalls esperados | 1 | 8 |
| Stalls obtenidos | 1 | 8 |
| Flushes esperados | 3 | 10 |
| Flushes obtenidos | 3 | 10 |
| Errores detectados | 0 | 0 |
| Resultado | PASS | PASS |

Las ocho simulaciones finalizaron satisfactoriamente.

Los resultados respaldan el funcionamiento de los mecanismos implementados en los escenarios evaluados. No representan una verificación exhaustiva de todos los programas posibles.

Los ciclos indicados corresponden a las ventanas de simulación establecidas por los testbenches.

---

## 7. Organización y ejecución del proyecto

### 7.1 Estructura del repositorio

```text
Proyecto_Corto_3_RV32I_Pipeline/
│
├── rtl/
│   └── Módulos SystemVerilog del procesador
│
├── tb/
│   ├── tb_alu.sv
│   ├── tb_regfile.sv
│   ├── tb_imm_gen.sv
│   ├── tb_mem_byte.sv
│   ├── tb_branch_predictor.sv
│   ├── tb_hazard_forwarding.sv
│   ├── tb_riscv_top.sv
│   ├── tb_riscv_stress.sv
│   ├── program.hex
│   ├── program_disasm.txt
│   ├── program_stress.hex
│   └── program_stress_disasm.txt
│
├── sim/
│   ├── Makefile
│   └── filelist.f
│
├── docs/
│   ├── diagrams/
│   └── waveforms/
│
└── README.md
```

La carpeta `rtl` contiene los módulos que implementan el procesador.

La carpeta `tb` contiene los bancos de prueba y los programas utilizados para verificar su funcionamiento.

Los archivos `.hex` contienen el código máquina que se carga en la memoria de instrucciones. Los archivos `disasm.txt` contienen su representación en ensamblador y comentarios para facilitar su interpretación.

La carpeta `sim` contiene los archivos necesarios para compilar y ejecutar las simulaciones.

La carpeta `docs` contiene los diagramas y las capturas utilizadas en esta documentación.

### 7.2 Herramientas necesarias

- Icarus Verilog.
- VVP.
- GTKWave.
- GNU Make (opcional).
- OSS CAD Suite como entorno de herramientas.

Los siguientes comandos deben ejecutarse desde la raíz del repositorio.

### 7.3 Pruebas unitarias

```bash
make -f sim/Makefile unit
```

### 7.4 Prueba integral original

Compilación:

```bash
iverilog -g2012 -o sim_top.vvp -f sim/filelist.f tb/tb_riscv_top.sv
```

Simulación:

```bash
vvp sim_top.vvp
```

Visualización:

```bash
gtkwave tb_riscv_top.vcd
```

### 7.5 Prueba de estrés

Compilación:

```bash
iverilog -g2012 -o sim_stress.vvp -f sim/filelist.f tb/tb_riscv_stress.sv
```

Simulación:

```bash
vvp sim_stress.vvp
```

Visualización:

```bash
gtkwave tb_riscv_stress.vcd
```

En Windows se recomienda utilizar los comandos directos de Icarus Verilog para las pruebas integrales, debido a que el Makefile original utiliza comandos propios de entornos Unix.

---

## 8. Conclusiones

### 8.1 Conclusiones

Se implementó un procesador RISC-V de 32 bits con una arquitectura multiciclo segmentada de cinco etapas, incorporando mecanismos de adelantamiento, detección de riesgos y predicción estática de saltos.

El forwarding permite resolver dependencias de datos sin introducir detenciones innecesarias. La unidad de detección de riesgos introduce stalls cuando los datos todavía no se encuentran disponibles, mientras que el mecanismo de flush permite recuperar el flujo correcto de ejecución ante predicciones incorrectas.

Las seis pruebas unitarias y las dos pruebas integrales finalizaron con resultados satisfactorios. En particular, la prueba de estrés permitió verificar la resolución de ocho dependencias load-use y diez eventos de recuperación por predicciones incorrectas, sin errores detectados.

Como posibles mejoras futuras se considera incorporar un predictor dinámico de saltos, ampliar la cobertura de verificación e implementar el diseño sobre una FPGA.

### 8.2 Referencias

- Patterson, D. A. y Hennessy, J. L. Computer Organization and Design: RISC-V Edition.
- The RISC-V Instruction Set Manual, Volume I: Unprivileged ISA.
- Enunciado del Proyecto Corto #3, Diseño de Sistemas Digitales, TEC.
- Documento de especificación formal de arquitectura RTL incluido en el repositorio.

---

**Instituto Tecnológico de Costa Rica**  
Escuela de Ingeniería Electrónica  
Diseño de Sistemas Digitales — EL-3310
