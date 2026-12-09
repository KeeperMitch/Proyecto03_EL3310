# ============================================================================
# Makefile de simulación — Procesador RV32I con Pipeline
# Compatible con Icarus Verilog (OSS CAD Suite), Verilator y Synopsys VCS
# Ejecutar desde la carpeta raíz del proyecto: make -f sim/Makefile <target>
# ============================================================================

RTL_FILES = $(shell cat sim/filelist.f)

.PHONY: all top unit waves vcs verilator clean

all: unit top

# --- Icarus Verilog (OSS CAD Suite / Linux / Windows) ---
top:
	iverilog -g2012 -o sim_top.vvp $(RTL_FILES) tb/tb_riscv_top.sv
	vvp sim_top.vvp

unit:
	iverilog -g2012 -o sim_alu.vvp rtl/alu.sv tb/tb_alu.sv && vvp sim_alu.vvp
	iverilog -g2012 -o sim_rf.vvp rtl/regfile.sv tb/tb_regfile.sv && vvp sim_rf.vvp
	iverilog -g2012 -o sim_imm.vvp rtl/imm_gen.sv tb/tb_imm_gen.sv && vvp sim_imm.vvp
	iverilog -g2012 -o sim_mem.vvp rtl/mem_byte.sv tb/tb_mem_byte.sv && vvp sim_mem.vvp
	iverilog -g2012 -o sim_bp.vvp rtl/branch_predictor.sv tb/tb_branch_predictor.sv && vvp sim_bp.vvp
	iverilog -g2012 -o sim_hf.vvp rtl/hazard_unit.sv rtl/forwarding_unit.sv tb/tb_hazard_forwarding.sv && vvp sim_hf.vvp

waves: top
	gtkwave tb_riscv_top.vcd &

# --- Verilator (Lint + Simulación) ---
verilator:
	verilator --lint-only -Wall $(RTL_FILES)
	verilator --binary --timing --trace -j 0 $(RTL_FILES) tb/tb_riscv_top.sv --top-module tb_riscv_top
	./obj_dir/Vtb_riscv_top

# --- Synopsys VCS (Laboratorio TEC) ---
vcs:
	vcs -sverilog -full64 -debug_access+all -f sim/filelist.f tb/tb_riscv_top.sv -o simv
	./simv

clean:
	rm -rf *.vvp *.vcd simv simv.daidir csrc obj_dir ucli.key
