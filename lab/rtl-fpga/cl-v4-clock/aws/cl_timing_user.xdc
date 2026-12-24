# Written by make_clock.py --mhz 200 --crossing 1: do not change it by hand.
# The kit of AWS reads this file by name (synth_CL_TEMPLATE.tcl), only in the synthesis: from there on the constraints are inside the checkpoint.

# The clock of the cores: 100 MHz * 16 / 8 = 200 MHz
create_generated_clock -name clk_core [get_pins -hierarchical -filter {NAME =~ *u_clock/g_mmcm.u_mmcm/CLKOUT0}]

# Everything that goes from one clock to the other is in fnxk_cross.sv, under these register names. No set_clock_groups: it would hide a wire that
# goes round them. checks: aws/check_crossings.tcl
# registers and Gray pointers: the bits may not be further apart than one cycle of the faster clock
set_max_delay -datapath_only 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.*/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.*/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.*/u_w/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.*/u_w/u_in/meta_reg*}]
set_bus_skew 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.*/u_r/from_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.*/u_r/u_in/meta_reg*}]
# rows of the queues: written at least three reading cycles before they are read
set_max_delay -datapath_only 4.000 -from [get_cells -hierarchical -filter {NAME =~ *g_queues.*/mem_reg*}] -to [get_cells -hierarchical -filter {NAME =~ *g_queues.*/out_reg*}]
# `locked` has no clock
set_false_path -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_control/u_locked/meta_reg*}]
