# K1: the cocotb Makefile flow in front of the generated shell. Used by k1.py; by hand, from an empty folder:
#   make -f .../cocotb-k1/Makefile SHELL_DIR=(folder of guscio_picorv32.sv) G12=(folder g1-g2) WORK=(folder of
#        libmotore.so) COCOTB_TEST_FILTER='\.ports$$'
# with K0_FIRMWARE and K1_OUTCOME set and PYTHONPATH=cocotb-k1:cocotb-k0. Without the filter all the tests run, and
# write_output (which needs on_top.sv) and internal fail by design.
# The options go in COMPILE_ARGS because cocotb also passes EXTRA_ARGS to the simulator.
HERE := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
SIM = verilator
TOPLEVEL_LANG = verilog
COCOTB_TOPLEVEL = picorv32
COCOTB_TEST_MODULES = test_k1
VERILOG_SOURCES = $(SHELL_DIR)/guscio_picorv32.sv
COMPILE_ARGS += $(shell python $(HERE)/k1.py shell-args $(SHELL_DIR) $(G12) $(WORK))
include $(shell cocotb-config --makefiles)/Makefile.sim
