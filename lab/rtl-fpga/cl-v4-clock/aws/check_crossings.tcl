# Is the passage between the two clocks of the CL constrained as it must be? To be asked in Vivado on the design as it is now, at every stage: after
# the synthesis, after link_design and before the placement, and on the finished circuit. It looks at the timing engine and at the cells, not at the
# text of a constraints file. aws/try_constraints.py runs it on the Yosys netlist with a fake Vivado, and sees it fail.
#   fnxk_check MHZ   returns the list of what is wrong, empty if nothing is. MHZ: what the cores must run at
#   fnxk_check_or_stop MHZ STAGE   prints it, and stops with an error if it is not empty
# Names have a prefix when the CL is inside the shell (WRAPPER/CL/...): everything is looked for with * in front.

proc fnxk_cells {pattern} {
  return [get_cells -quiet -hierarchical -filter "NAME =~ $pattern"]
}

proc fnxk_check {mhz} {
  set wrong {}
  set q {*u_crossing/g_queues.}
  # one register on each side, to know the two clocks without trusting their names
  set shell_reg [fnxk_cells "${q}u_flush/u_done/from_reg*"]
  set core_reg [fnxk_cells "${q}u_flush/u_ask/from_reg*"]
  if {[llength $shell_reg] != 1 || [llength $core_reg] != 1} { return [list "the crossing is not in the circuit: no u_flush registers"] }
  set shell [get_clocks -quiet -of_objects $shell_reg]
  set core [get_clocks -quiet -of_objects $core_reg]
  if {[llength $core] != 1} { return [list "the cores have [llength $core] clocks, not one: nothing in them is timed"] }
  if {[llength $shell] != 1} { return [list "the shell side has [llength $shell] clocks, not one"] }
  if {[get_property NAME $core] ne "clk_core"} { lappend wrong "the clock of the cores is called [get_property NAME $core], not clk_core: the constraints of the crossing have not been read" }
  if {abs([get_property PERIOD $core] - 1000.0 / $mhz) > 0.001} { lappend wrong "the clock of the cores has a period of [get_property PERIOD $core] ns: asked for $mhz MHz" }
  if {abs([get_property PERIOD $shell] - 4.0) > 0.001} { lappend wrong "the shell side has a period of [get_property PERIOD $shell] ns, not 4" }
  # receiving registers
  set meta [fnxk_cells "${q}*/u_in/meta_reg*"]
  set out [fnxk_cells "${q}*/out_reg*"]
  if {[llength $meta] < 40 || [llength $out] < 1000} { lappend wrong "only [llength $meta] receiving registers and [llength $out] bits of rows: names have changed" }
  foreach c [concat $meta [fnxk_cells "${q}*/settled_reg*"] [fnxk_cells "${q}u_control/u_locked/meta_reg*"]] {
    if {![string is true -strict [get_property ASYNC_REG $c]]} { lappend wrong "without ASYNC_REG: $c"; break }
  }
  # every path from one clock to the other must have its own limit, and none may be left out of the timing
  set ends 0
  foreach {a b} [list $shell $core $core $shell] {
    set paths [get_timing_paths -quiet -from $a -to $b -nworst 1 -max_paths 100000]
    incr ends [llength $paths]
    set free 0
    foreach p $paths {
      if {![string match "MaxDelay*datapath_only*" [get_property EXCEPTION $p]]} {
        if {[incr free] <= 3} { lappend wrong "a crossing without a limit: [get_property STARTPOINT_PIN $p] -> [get_property ENDPOINT_PIN $p] ([get_property EXCEPTION $p])" }
      }
    }
    if {$free > 3} { lappend wrong "and [expr {$free - 3}] more from [get_property NAME $a] to [get_property NAME $b]" }
  }
  set expected [expr {[llength $meta] + [llength $out]}]
  if {$ends < $expected} { lappend wrong "[expr {$expected - $ends}] of the $expected crossings are not timed at all: something excludes them (set_clock_groups, set_false_path)" }
  if {![regexp {[Ss]lack} [report_bus_skew -return_string]]} { lappend wrong "no limit on the skew of the pointers" }
  return $wrong
}

proc fnxk_check_or_stop {mhz stage} {
  set wrong [fnxk_check $mhz]
  if {[llength $wrong]} {
    foreach w $wrong { puts "FNXK CROSSING WRONG ($stage): $w" }
    error "the crossing between the two clocks is not constrained ($stage): stop"
  }
  puts "FNXK CROSSING OK ($stage): cores at $mhz MHz, every crossing has its limit"
}
