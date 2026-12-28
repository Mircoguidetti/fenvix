# Made by small-cl/aws/make_commands.py from core-v4-shell/aws/check_crossings.tcl: not to be changed by hand.
# Is the passage between the two clocks of the CL constrained as it must be? To be asked in Vivado on the design as it is now, at every stage: after
# the synthesis, after link_design and before the placement, and on the finished circuit. It looks at the timing engine and at the cells, not at the
# text of a constraints file. cl-v4-clock/aws/try_constraints.py runs it on the Yosys netlist with a fake Vivado, and sees it fail.
#   fnxk_check MHZ   returns the list of what is wrong, empty if nothing is. MHZ: what the cores must run at, or `off`: built without the crossing
#      (make_clock.py --crossing 0), there must be no trace of it
#   fnxk_check_or_stop MHZ STAGE   prints it, and stops with an error if it is not empty
#   fnxk_late   only on the routed circuit, before that the delays are estimates: the list of the limits that are there and are not met. No other report of
#      Vivado says it for the skew (UG906)
# Names have a prefix when the CL is inside the shell (WRAPPER/CL/...): everything is looked for with * in front.

set fnxk_clock fnx_core_clk                                   ;# the name of the clock of the cores: CLOCK of make_clock.py
set fnxk_limit 4.0                                            ;# ns: LIMIT of make_clock.py
set fnxk_queues {u_tx u_cr u_rx u_cred u_cmd u_wdata u_b u_rdata u_ask u_rsp}

# registers only: Vivado calls some of the logic in front of a register after it, out_reg[3]_i_1
proc fnxk_cells {pattern} {
  return [get_cells -quiet -hierarchical -filter "NAME =~ $pattern && REF_NAME =~ FD*"]
}

proc fnxk_check {mhz} {
  global fnxk_limit fnxk_queues fnxk_clock
  set wrong {}
  set q {*u_crossing/g_queues.}
  if {$mhz eq "off"} {
    if {[llength [fnxk_cells "*g_queues.*"]] || [llength [get_clocks -quiet $fnxk_clock]]} { lappend wrong "the cores must run on the clock of the shell, and there is a crossing" }
    return $wrong
  }
  # one register on each side, to know the two clocks without trusting their names
  set shell_reg [fnxk_cells "${q}u_flush/u_done/from_reg*"]
  set core_reg [fnxk_cells "${q}u_flush/u_ask/from_reg*"]
  if {![llength $shell_reg] && ![llength $core_reg] && ![llength [get_cells -quiet -hierarchical -filter {NAME =~ *u_crossing*}]]} {
    return [list "no name of the crossing can be read: it is not in the circuit, or the encryption of the sources hides the names (xilinx_schematic_visibility)"]
  }
  if {[llength $shell_reg] != 1 || [llength $core_reg] != 1} { return [list "the crossing is not in the circuit: no u_flush registers"] }
  set shell [get_clocks -quiet -of_objects $shell_reg]
  set core [get_clocks -quiet -of_objects $core_reg]
  if {[llength $core] != 1} { return [list "the cores have [llength $core] clocks, not one: nothing in them is timed"] }
  if {[llength $shell] != 1} { return [list "the shell side has [llength $shell] clocks, not one"] }
  if {[get_property NAME $core] ne $fnxk_clock} {
    lappend wrong "the clock of the cores is called [get_property NAME $core], not $fnxk_clock: [expr {[llength [get_clocks -quiet $fnxk_clock]] ? "another clock already has that name" : "the constraints of the crossing have not been read"}]"
  }
  if {abs([get_property PERIOD $core] - 1000.0 / $mhz) > 0.001} { lappend wrong "the clock of the cores has a period of [get_property PERIOD $core] ns: asked for $mhz MHz" }
  if {abs([get_property PERIOD $shell] - 4.0) > 0.001} { lappend wrong "the shell side has a period of [get_property PERIOD $shell] ns, not 4" }
  # receiving registers
  set meta [fnxk_cells "${q}*/u_in/meta_reg*"]
  set out [fnxk_cells "${q}*/out_reg*"]
  if {[llength $meta] < 40 || [llength $out] < 1000} { lappend wrong "only [llength $meta] receiving registers and [llength $out] bits of rows: names have changed" }
  foreach some [list "${q}*/meta_reg*" "${q}*/settled_reg*"] {
    foreach c [fnxk_cells $some] {
      if {![string is true -strict [get_property ASYNC_REG $c]]} { lappend wrong "without ASYNC_REG: $c"; break }
    }
  }
  # every path from one clock to the other must have its own limit, and none may be left out of the timing
  set ends 0
  foreach {a b} [list $shell $core $core $shell] {
    set paths [get_timing_paths -quiet -from $a -to $b -nworst 1 -max_paths 100000]
    incr ends [llength $paths]
    set free 0; set loose 0
    foreach p $paths {
      if {![string match "MaxDelay*datapath_only*" [get_property EXCEPTION $p]]} {
        if {[incr free] <= 3} { lappend wrong "a crossing without a limit: [get_property STARTPOINT_PIN $p] -> [get_property ENDPOINT_PIN $p] ([get_property EXCEPTION $p])" }
      } elseif {[get_property REQUIREMENT $p] > $fnxk_limit + 0.001} {
        if {[incr loose] <= 3} { lappend wrong "a crossing with a limit of [get_property REQUIREMENT $p] ns, not $fnxk_limit: [get_property STARTPOINT_PIN $p] -> [get_property ENDPOINT_PIN $p]" }
      }
    }
    if {$free > 3} { lappend wrong "and [expr {$free - 3}] more from [get_property NAME $a] to [get_property NAME $b]" }
  }
  set expected [expr {[llength $meta] + [llength $out]}]
  if {$ends < $expected} { lappend wrong "[expr {$expected - $ends}] of the $expected crossings are not timed at all: something excludes them (set_clock_groups, set_false_path)" }
  # the bits of a pointer: Vivado gives back the constraints it is using, one for each pointer
  set file [file join [pwd] fnxk_constraints_in_use.xdc]
  file delete -force $file                                     ;# not the one of the stage before
  write_xdc -quiet -force -exclude_physical $file
  if {![file exists $file]} { return [lappend wrong "write_xdc does not give back the constraints"] }
  set f [open $file]; set lines [split [read $f] \n]; close $f
  foreach name $fnxk_queues {
    foreach p {u_w u_r} {
      set good 0
      foreach line $lines {
        if {[string match "*set_bus_skew *g_queues.$name/$p/*" $line] && [regexp {\s([0-9.]+)(\s|$)} $line -> ns] && $ns <= $fnxk_limit} { set good 1 }
      }
      if {!$good} { lappend wrong "no limit of $fnxk_limit ns on the skew of the pointer $name/$p" }
    }
  }
  return $wrong
}

proc fnxk_late {} {
  global fnxk_clock
  set late {}
  foreach {a b} [list clk_main_a0 $fnxk_clock $fnxk_clock clk_main_a0] {
    set paths [get_timing_paths -from [get_clocks $a] -to [get_clocks $b] -nworst 1 -max_paths 1]
    if {![llength $paths]} { lappend late "no path from $a to $b" }
    foreach p $paths {
      if {[get_property SLACK $p] eq "" || [get_property SLACK $p] < 0} { lappend late "slack [get_property SLACK $p] ns from $a to $b: [get_property STARTPOINT_PIN $p] -> [get_property ENDPOINT_PIN $p]" }
    }
  }
  set report [report_bus_skew -return_string]
  if {![regexp {[Ss]lack} $report]} { lappend late "report_bus_skew says nothing" }
  if {[regexp {VIOLATED} $report]} { lappend late "the bits of a pointer are too far apart: see report_bus_skew" }
  return $late
}

proc fnxk_check_or_stop {mhz stage} {
  set wrong [fnxk_check $mhz]
  if {[llength $wrong]} {
    foreach w $wrong { puts "FNXK CROSSING WRONG ($stage): $w" }
    error "the crossing between the two clocks is not constrained ($stage): stop"
  }
  puts "FNXK CROSSING OK ($stage): [expr {$mhz eq "off" ? "no crossing, one clock" : "cores at $mhz MHz, every crossing has its limit"}]"
}
