VERILATOR ?= verilator
UVM_HOME ?=
JOBS ?= 2
SIM_ARGS ?=
REGRESSION_LIST ?= regress/level0.list
COVERAGE ?= functional

REGRESSION_BUILD :=
ifeq ($(COVERAGE),functional)
REGRESSION_BUILD := build
else ifeq ($(COVERAGE),code)
REGRESSION_BUILD := build-code-coverage
endif

.PHONY: build build-code-coverage run test regression waves functional-coverage code-coverage assertions-test clean

build:
	@test -f "$(UVM_HOME)/src/uvm_pkg.sv" || \
		{ echo "Set UVM_HOME to an Accellera UVM installation containing src/uvm_pkg.sv"; exit 1; }
	mkdir -p build/obj_dir
	$(VERILATOR) --binary --timing --assert --trace --coverage-user --timescale 1ns/1ps -j $(JOBS) -Wno-fatal --top-module tb_top \
		--Mdir build/obj_dir +define+UVM_NO_DPI \
		"+incdir+$(UVM_HOME)/src" +incdir+tb "$(UVM_HOME)/src/uvm_pkg.sv" \
		rtl/and_gate.sv tb/and_gate_if.sv tb/and_gate_tb_pkg.sv tb/assertions/and_gate_assertions.sv tb/tb_top.sv

build-code-coverage:
	@test -f "$(UVM_HOME)/src/uvm_pkg.sv" || \
		{ echo "Set UVM_HOME to an Accellera UVM installation containing src/uvm_pkg.sv"; exit 1; }
	mkdir -p build/code_coverage
	printf '%s\n' '`verilator_config' > build/code_coverage/uvm_coverage.vlt
	printf 'coverage_off -file "%s/src/*"\n' "$(UVM_HOME)" >> build/code_coverage/uvm_coverage.vlt
	$(VERILATOR) --binary --timing --assert --trace --coverage-line --coverage-toggle --coverage-branch --coverage-expr --coverage-fsm \
		--timescale 1ns/1ps -j $(JOBS) -Wno-fatal --top-module tb_top \
		--Mdir build/code_coverage +define+UVM_NO_DPI +define+CODE_COVERAGE \
		"+incdir+$(UVM_HOME)/src" +incdir+tb scripts/rtl_coverage.vlt build/code_coverage/uvm_coverage.vlt "$(UVM_HOME)/src/uvm_pkg.sv" \
		rtl/and_gate.sv tb/and_gate_if.sv tb/and_gate_tb_pkg.sv tb/assertions/and_gate_assertions.sv tb/tb_top.sv

run: build
	bash scripts/run_test.sh $(SIM_ARGS)

test: run

regression: $(REGRESSION_BUILD)
	bash scripts/run_regression.sh "$(REGRESSION_LIST)" "$(COVERAGE)"

waves: build
	bash scripts/run_test.sh +WAVES $(SIM_ARGS)

functional-coverage: build
	bash scripts/run_test.sh --functional-coverage $(SIM_ARGS)

code-coverage: build-code-coverage
	bash scripts/run_test.sh --code-coverage $(SIM_ARGS)

assertions-test:
	bash scripts/tests/and_gate_assertions_test.sh

clean:
	rm -rf build
