SIM ?= vcs
TESTNAME ?= tc11
TC ?=
COVERAGE ?= 0
VCS_CM ?= line+cond+fsm+tgl+branch+assert

# Backward-compatible TESTNAME to TC mapping.
# If TC is provided explicitly, it takes precedence.
ifeq ($(strip $(TC)),)
  ifeq ($(TESTNAME),tc1)
    EFFECTIVE_TC := 1
  else ifeq ($(TESTNAME),tc2)
    EFFECTIVE_TC := 2
  else ifeq ($(TESTNAME),tc3)
    EFFECTIVE_TC := 3
  else ifeq ($(TESTNAME),tc4)
    EFFECTIVE_TC := 4
  else ifeq ($(TESTNAME),tc5)
    EFFECTIVE_TC := 5
  else ifeq ($(TESTNAME),tc6)
    EFFECTIVE_TC := 6
  else ifeq ($(TESTNAME),tc7)
    EFFECTIVE_TC := 7
  else ifeq ($(TESTNAME),tc8)
    EFFECTIVE_TC := 8
  else ifeq ($(TESTNAME),tc9)
    EFFECTIVE_TC := 9
  else ifeq ($(TESTNAME),tc10)
    EFFECTIVE_TC := 10
  else ifeq ($(TESTNAME),tc11)
    EFFECTIVE_TC := 11
  else
    EFFECTIVE_TC := 11
  endif
else
  EFFECTIVE_TC := $(TC)
endif

.PHONY: all comp run cov clean tc1 tc2 tc3 tc4 tc5 tc6 tc7 tc8 tc9 tc10 tc11

all: comp run

comp:
ifeq ($(SIM),vcs)
	@if [ "$(COVERAGE)" = "1" ]; then \
		echo "Compiling with VCS coverage enabled..."; \
		vcs -full64 -sverilog -debug_access+all -cm $(VCS_CM) -cm_dir simv.vdb -timescale=1ns/1ps -f flist.f -l compile.log; \
	else \
		echo "Compiling with VCS (no coverage)..."; \
		vcs -full64 -sverilog -timescale=1ns/1ps -f flist.f -l compile.log; \
	fi
else ifeq ($(SIM),ius)
	@if [ "$(COVERAGE)" = "1" ]; then \
		echo "Compiling with IUS coverage enabled..."; \
		irun -64bit -sv -f flist.f -elaborate -logfile compile.log -cm all -cm_dir ./cov_dir; \
	else \
		echo "Compiling with IUS (no coverage)..."; \
		irun -64bit -sv -f flist.f -elaborate -logfile compile.log; \
	fi
else
	@echo "Unsupported SIM=$(SIM). Set SIM=vcs or SIM=ius"
	@exit 1
endif

run:
	@if [ "$(SIM)" = "vcs" ]; then \
		if [ "$(COVERAGE)" = "1" ]; then \
			echo "Running simulation with VCS coverage for TC=$(EFFECTIVE_TC)..."; \
			./simv -cm $(VCS_CM) -cm_dir simv.vdb +TC=$(EFFECTIVE_TC) -l sim_tc$(EFFECTIVE_TC).log; \
		else \
			./simv +TC=$(EFFECTIVE_TC) -l sim_tc$(EFFECTIVE_TC).log; \
		fi; \
	elif [ "$(SIM)" = "ius" ]; then \
		irun -64bit -sv -f flist.f +TC=$(EFFECTIVE_TC) -access +rwc -logfile sim_tc$(EFFECTIVE_TC).log; \
	else \
		echo "Unsupported SIM=$(SIM). Set SIM=vcs or SIM=ius"; \
		exit 1; \
	fi

cov:
	@echo "========================================="
	@echo "  Generating Coverage Report"
	@echo "========================================="
	@if [ "$(SIM)" = "vcs" ]; then \
		if [ -d simv.vdb ]; then \
			echo "Generating VCS coverage report from simv.vdb..."; \
			rm -rf coverage_merged; \
			urg -dir simv.vdb -report coverage_merged -format both; \
			echo "Coverage reports generated in coverage_merged/"; \
		else \
			echo "ERROR: No coverage data found (simv.vdb)."; \
			echo "Run: make clean && make comp COVERAGE=1 SIM=vcs && make run COVERAGE=1 SIM=vcs"; \
			exit 1; \
		fi; \
	elif [ "$(SIM)" = "ius" ]; then \
		if [ -d cov_dir ]; then \
			echo "Generating IUS coverage report..."; \
			icover merge -o merged.cov cov_dir/*.cov; \
			icover report merged.cov -o coverage_report_ius.txt -text; \
			icover report merged.cov -o coverage_ius -html; \
			echo "Coverage reports generated: coverage_ius/ and coverage_report_ius.txt"; \
		else \
			echo "ERROR: No coverage data found (cov_dir/)."; \
			echo "Run: make clean && make comp COVERAGE=1 SIM=ius && make run COVERAGE=1 SIM=ius"; \
			exit 1; \
		fi; \
	else \
		echo "Unsupported SIM=$(SIM). Set SIM=vcs or SIM=ius"; \
		exit 1; \
	fi

# Quick TC targets (runs only that TC)
tc1:
	make run TC=1

tc2:
	make run TC=2

tc3:
	make run TC=3

tc4:
	make run TC=4

tc5:
	make run TC=5

tc6:
	make run TC=6

tc7:
	make run TC=7

tc8:
	make run TC=8

tc9:
	make run TC=9

tc10:
	make run TC=10

tc11:
	make run TC=11

clean:
	rm -rf simv* csrc ucli.key *.log DVEfiles urgReport *flex*.log *.vpd INCA_libs irun.key waves.shm sim_*.log coverage* merged.cov cov_dir