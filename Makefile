# JTAG full-TAP verification (cocotb + Icarus), DUT = dfx_jtag_soc
#   make            # 5 protocol tests
#   make metrics    # protocol metrics (BFS paths, coverage) -> results/
#   make paper      # build PDF (tectonic)

TOPLEVEL_LANG = verilog
SIM          ?= icarus
WAVES        ?= 0

VERILOG_SOURCES = \
    $(PWD)/dfx_jtag_soc.v \
    $(PWD)/jtag_tap_full.v \
    $(PWD)/scan_chain.v \
    $(PWD)/soc_top.v \
    $(PWD)/uart.v \
    $(PWD)/spi.v \
    $(PWD)/gpio.v \
    $(PWD)/timer.v \
    $(PWD)/jtag_tap.v

TOPLEVEL      = dfx_jtag_soc
COCOTB_TEST_MODULES = test_jtag_full
COCOTB_RESULTS_FILE ?= $(PWD)/results.xml
export PYTHONPATH := $(PWD):$(PYTHONPATH)
COMPILE_ARGS += -g2012

metrics:
	/usr/bin/python3 jtag_protocol_metrics.py

paper:
	tectonic main.tex

include $(shell cocotb-config --makefiles)/Makefile.sim

.PHONY: metrics paper
