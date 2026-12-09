# Proyecto Corto 03 - Procesador RV32I con Pipeline

Procesador RISC-V RV32I en SystemVerilog con pipeline de 5 etapas (IF, ID, EX, MEM y WB), incorporando hazard detection, forwarding y predicción de saltos para optimizar la ejecución de instrucciones.

Proyecto Corto #3 del curso "Diseño de Sistemas Digitales" EL-3310 de la Escuela de Ingeniería Electrónica del Instituto Tecnológico de Costa Rica.

---

## Qué hace el proyecto

* **Ejecución segmentada en 5 etapas:** divide el procesamiento de cada instrucción en búsqueda (*IF*), decodificación y lectura de registros (*ID*), ejecución/ALU (*EX*), acceso a memoria (*MEM*) y escritura de resultados (*WB*), separadas por registros de *pipeline* para aumentar el rendimiento frente a un diseño monociclo.
* **Resolución de riesgos de datos:** identifica dependencias entre instrucciones cercanas y aplica adelantamiento (*forwarding*) desde etapas posteriores hacia *EX* cuando el dato ya está disponible, o detiene (*stall*) el avance cuando es necesario esperar (por ejemplo, en dependencias tras una lectura de memoria).
* **Control de saltos y predicción:** predice el comportamiento de saltos y limpia (*flush*) las instrucciones cargadas especulativamente en el *pipeline* cuando ocurre un cambio de flujo o una predicción no acertada, evitando que se ejecuten instrucciones incorrectas.
* **Organización del código y documentación:** separa los módulos sintetizables en `rtl/`, los bancos de prueba y programas de prueba (`.hex`) en `tb/`, los archivos de simulación en `sim/`, y los documentos de especificación y arquitectura del procesador en la raíz del repositorio.

---

## Pruebas realizadas

Para validar que tanto cada bloque por separado como el procesador completo funcionan según lo esperado, se ejecutaron pruebas unitarias y pruebas de integración revisando ciclos, detenciones (*stalls*), limpiezas (*flushes*) y ausencia de errores.

<p align="center">
  <img src="https://github.com/user-attachments/assets/ad9829f3-be44-4256-a965-0934ed6c2e3f" alt="Comparación de stalls, flushes y resultados entre la prueba original y la prueba de estrés" width="600">
</p>

<p align="center">
  <em>Comparación general entre la prueba original (130 ciclos) y la prueba de estrés (160 ciclos), mostrando la coincidencia entre los stalls y flushes esperados y obtenidos (1 stall y 3 flushes en la prueba original; 8 stalls y 10 flushes en la prueba de estrés), con 0 errores y resultado PASS en ambos casos.</em>
</p>

---

### Pruebas de integración

#### Prueba original (`tb_riscv_top`)

Verifica el funcionamiento integral del procesador con su programa base a lo largo de **130 ciclos**. En esta corrida se registraron **1 stall** y **3 flushes** (coincidiendo exactamente con lo esperado) y **0 errores**, obteniendo **PASS**. En la forma de onda se aprecia el inicio con reset y reloj, el avance continuo de `cycle_count`, el incremento de `flush_count` hasta `3` y `errors` en `0` durante toda la simulación.

<p align="center">
  <img src="https://github.com/user-attachments/assets/27cd3dfa-f663-4ded-ad24-2c32ccbf6bde" alt="Forma de onda de tb_riscv_top" width="1000">
</p>

#### Prueba de estrés (`tb_riscv_stress`)

Somete al procesador a una secuencia más exigente con mayor carga de riesgos y saltos durante **160 ciclos**. Se obtuvieron **8 stalls** y **10 flushes** (igual a los valores esperados) y **0 errores**, con resultado **PASS**. En la forma de onda se observa cómo `stall_count` asciende hasta `8` y `flush_count` llega hasta `10` mientras `errors` permanece en `0`, confirmando que el *pipeline* resuelve los conflictos sin perder consistencia.

<p align="center">
  <img src="https://github.com/user-attachments/assets/828f7c40-586b-4560-a67d-d37bfdeb6cbb" alt="Forma de onda de tb_riscv_stress" width="1000">
</p>

---

### Pruebas unitarias de módulos

| Testbench | Qué verifica | Resultado |
|---|---|:---:|
| `tb_alu` | Que las operaciones aritméticas y lógicas de la ALU entreguen los resultados correctos en distintos casos. | PASS |
| `tb_regfile` | Las lecturas simultáneas y escrituras sincronizadas en el banco de registros, incluyendo el comportamiento del registro cero. | PASS |
| `tb_imm_gen` | La correcta extracción y extensión de signo de los distintos formatos de inmediatos de RV32I. | PASS |
| `tb_mem_byte` | El manejo de lecturas y escrituras en memoria con alineación y tratamiento de bytes. | PASS |
| `tb_branch_predictor` | La lógica de predicción y actualización de estado de la unidad de saltos. | PASS |
| `tb_hazard_forwarding` | Las condiciones de detección de riesgos (*stall* y *flush*) y la selección de rutas de adelantamiento (*forwarding*) entre etapas. | PASS |
