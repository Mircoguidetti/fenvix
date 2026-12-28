# Written by make_clock.py --mhz 200 --crossing 1: do not change it by hand.
# The kit of AWS reads this file by name (synth_CL_TEMPLATE.tcl), only in the synthesis. From there on these lines are inside the checkpoint, and link_design
# executes them once more on the circuit inside the shell, after the constraints of the shell: they must hold there too.

# The clock of the cores: 100 MHz * 16 / 8 = 200 MHz
create_generated_clock -name fnx_core_clk [get_pins -hierarchical -filter {NAME =~ *u_clock/g_mmcm.u_mmcm/CLKOUT0}]

# Everything that goes from one clock to the other is in fnxk_cross.sv, under these register names; read before the mapping, when no logic has them yet. No set_clock_groups: it would hide a wire that
# goes round them. checks: check_crossings.tcl
# registers and Gray pointers: the bits of a pointer may not be further apart than one cycle of the faster clock. One line for each pointer: Vivado
# compares all the paths of a line with each other (UG903), and two queues have nothing to do with each other
set_max_delay -datapath_only 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.*/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.*/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_tx/u_w/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_tx/u_w/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_tx/u_r/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_tx/u_r/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cr/u_w/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cr/u_w/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cr/u_r/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cr/u_r/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rx/u_w/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rx/u_w/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rx/u_r/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rx/u_r/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cred/u_w/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cred/u_w/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cred/u_r/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cred/u_r/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cmd/u_w/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cmd/u_w/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cmd/u_r/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_cmd/u_r/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_wdata/u_w/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_wdata/u_w/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_wdata/u_r/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_wdata/u_r/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_b/u_w/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_b/u_w/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_b/u_r/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_b/u_r/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rdata/u_w/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rdata/u_w/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rdata/u_r/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rdata/u_r/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_ask/u_w/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_ask/u_w/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_ask/u_r/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_ask/u_r/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rsp/u_w/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rsp/u_w/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rsp/u_r/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_rsp/u_r/u_in/meta_reg*}]
# rows of the queues: written at least three reading cycles before they are read
set_max_delay -datapath_only 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.*/mem_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.*/out_reg*}]
# `locked` has no clock
set_false_path -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_control/u_locked/meta_reg*}]
