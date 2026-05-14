
# ==========================================================
# Simulator Selection
# ==========================================================

USE_SIMULATOR ?= vcs
TOP            = cortexm3_soc_tb
TESTNAME       ?= ahb_base_test
HEXFILE_NAME  ?= sram_b2b_wr_rd_test 

# ==========================================================
# Log Configuration
# ==========================================================

LOG_DIR = logs
SEED ?= 1

VCS_RUN_OPTS  = -l $(LOG_DIR)/sim_$(TESTNAME)_$(SEED).log

VCS_COMP_OPTS = -lca -sverilog \
                -l $(LOG_DIR)/compile.log \
                -debug_access+all \
                -kdb \
                -ntb_opts uvm-1.2

# Questa compile opts - NO -kdb flag (VCS only)
QUESTA_COMP_OPTS = -sv -coveropt 3 +cover +acc

# ==========================================================
# Source Files
# ==========================================================

SRC_FILES = \
    ../../../UART/UART_UVC/ENV/apb_defines.sv \
    ../../../UART/UART_UVC/ENV/uvc_pkg.sv \
    ../../../AHB/tb/ahb_pkg.sv \
    ../tb/$(TOP).sv

# ==========================================================
# Include Directories
# ==========================================================

INCDIRS = \
    +incdir+../rtl \
    +incdir+../../cm3_matrix/rtl \
    +incdir+../../cmsdk_ahb_to_sram/rtl \
    +incdir+../../cmsdk_fpga_sram/verilog \
    +incdir+../../CORTEXM3INTEGRATION/rtl \
    +incdir+../sim \
    +incdir+../tb \
    +incdir+../../../AHB/mas_agent \
    +incdir+../../../AHB/slv_agent \
    +incdir+../../../AHB/uvc \
    +incdir+../../../AHB/env \
    +incdir+../../../AHB/includes \
    +incdir+../../../AHB/src \
    +incdir+../../../AHB/test \
    +incdir+../../../AHB/seq \
    +incdir+../../../AHB/tb \
    +incdir+../../../AHB/HDL_interconnect \
    +incdir+../../../UART/UART_UVC/UART_TX_AGENT \
    +incdir+../../../UART/UART_UVC/UART_RX_AGENT \
    +incdir+../../../UART/UART_UVC/TEST \
    +incdir+../../../UART/UART_UVC/INCLUDE \
    +incdir+../../../UART/UART_UVC/SRC \
    +incdir+../../../UART/UART_UVC/TB \
    +incdir+../../../UART/UART_UVC/ENV \
    +incdir+../../../UART/TEST \
    +incdir+../../AHB_APB-RTL \
    +incdir+../../I2C \
    +incdir+../../UART \
    +incdir+../../MEMORY

# ==========================================================
# Defines
# ==========================================================

# Base defines (always applied)
DEFINES = \
    +define+THR_SIZE=8 \
    +define+PWDATA_WIDTH=8 \
    +define+UVM_OBJECTION_TRACE

# FSDB defines (only added for Verdi/FSDB targets)
DEFINES_FSDB = $(DEFINES) +define+DUMP_FSDB

# ==========================================================
# Simulator Commands
# ==========================================================

ifeq ($(USE_SIMULATOR),questa)
COMP        = vlog $(QUESTA_COMP_OPTS)
COMP_FSDB   = vlog $(QUESTA_COMP_OPTS)          # Questa uses VCD, not FSDB natively
SIM         = vsim -vopt $(TOP)
COV_SIM     = vsim -coverage -vopt $(TOP)
endif

ifeq ($(USE_SIMULATOR),vcs)
COMP        = vcs -full64 $(VCS_COMP_OPTS) \
              -cm line+cond+fsm+branch+tgl
COMP_FSDB   = vcs -full64 $(VCS_COMP_OPTS) \
              -cm line+cond+fsm+branch+tgl       # -kdb already in VCS_COMP_OPTS
SIM         = ./simv $(VCS_RUN_OPTS)
endif

# ==========================================================
# Verdi Settings  
# ==========================================================

VERDI_OPTS = -sv \
             $(INCDIRS) \
             $(DEFINES_FSDB) \
             $(SRC_FILES)

# ==========================================================
# Targets
# ==========================================================

.PHONY: comp comp_fsdb sim sim_fsdb verdi verdi_sim cov regress clean

# ---------------- COMPILE (standard) ----------------

comp:
#	rm image.hex
#	rm disasm.txt
#	rm first.c
#	rm startup.s
	@echo "running hex file $(HEXFILE_NAME)"
	cp -r ../sim/$(HEXFILE_NAME)/image.hex image.hex 
	#cp -r ../sim/$(HEXFILE_NAME)/disasm.txt disasm.txt 
	#cp -r ../sim/$(HEXFILE_NAME)/first.c first.c 
	#cp -r ../sim/$(HEXFILE_NAME)/startup.s startup.s 

	@mkdir -p $(LOG_DIR)
	$(COMP) $(INCDIRS) $(DEFINES) $(SRC_FILES)

# ---------------- COMPILE (with FSDB/Verdi support) ----------------
# DUMP_FSDB must be a COMPILE-TIME define, not runtime

comp_fsdb:
	@mkdir -p $(LOG_DIR)
	$(COMP_FSDB) $(INCDIRS) $(DEFINES_FSDB) $(SRC_FILES)

# ---------------- SIMULATION (standard) ----------------

sim: comp
ifeq ($(USE_SIMULATOR),questa)
	$(SIM) -c -do "run -all; exit" +UVM_TESTNAME=$(TESTNAME)
else
	$(SIM) +UVM_TESTNAME=$(TESTNAME)
endif

# ---------------- SIM WITH FSDB DUMP (VCS + Verdi) ----------------
# Uses comp_fsdb to ensure DUMP_FSDB is defined at compile time

sim_fsdb: comp_fsdb
ifeq ($(USE_SIMULATOR),vcs)
	$(SIM) \
	+UVM_TESTNAME=$(TESTNAME) \
	+fsdb+delta \
	+fsdb+force \
	-l $(LOG_DIR)/sim_fsdb_$(TESTNAME)_$(SEED).log
else
	# Questa: use WLF/VCD instead of FSDB
	$(SIM) -c \
	+UVM_TESTNAME=$(TESTNAME) \
	-do "run -all; exit"
endif

# ---------------- OPEN VERDI (standalone, after sim_fsdb) ----------------

verdi:
	verdi $(VERDI_OPTS) \
	-ssf dump.fsdb &

# ---------------- SIM + AUTO OPEN VERDI ----------------

verdi_sim: sim_fsdb
	verdi $(VERDI_OPTS) \
	-ssf dump.fsdb &

# ---------------- COVERAGE ----------------

cov: comp
ifeq ($(USE_SIMULATOR),questa)
	$(COV_SIM) -c \
	-do "coverage save -onexit test.ucdb; run -all; exit" \
	+UVM_TESTNAME=$(TESTNAME)
else
	$(SIM) \
	-cm line+cond+fsm+branch+tgl \
	+UVM_TESTNAME=$(TESTNAME)
	urg -dir simv.vdb -report COVERAGE
endif

# ---------------- REGRESSION ----------------

regress: comp
ifeq ($(USE_SIMULATOR),questa)
	$(SIM) -c -do "coverage save -onexit test1.ucdb; run -all; exit" +UVM_TESTNAME=test1
	$(SIM) -c -do "coverage save -onexit test2.ucdb; run -all; exit" +UVM_TESTNAME=test2
	vcover merge merge.ucdb test1.ucdb test2.ucdb
	vcover report -html -htmldir COVERAGE merge.ucdb
else
	$(SIM) -cm line+cond+fsm+branch+tgl +UVM_TESTNAME=test1
	mv simv.vdb test1.vdb
	$(SIM) -cm line+cond+fsm+branch+tgl +UVM_TESTNAME=test2
	mv simv.vdb test2.vdb
	urg -dir test1.vdb test2.vdb -report COVERAGE
endif

# ---------------- CLEAN ----------------

clean:
	rm -rf work transcript vsim.wlf *.ucdb \
	       simv simv.daidir simv.vdb csrc \
	       DVEfiles COVERAGE logs \
	       *.fsdb *.vcd verdiLog \
	       novas.conf novas.rc urgReport



