# The few commands of Vivado that cl_timing_user.xdc and check_crossings.tcl use, on the registers and crossings that bench/crossings.py takes from the
# Yosys netlist. Only for aws/try_constraints.py: it says that the lines find what they must, not that the real Vivado accepts them.
#   tclsh fake_vivado.tcl CELLS MULT DIV XDC CHECK MHZ [extra.tcl]
lassign $argv cells_file mult div xdc check mhz extra
set core_period [expr {10.0 * $div / $mult}]
set core_name clk_out_auto
set exceptions {}
set skews 0
set groups 0
set f [open $cells_file]
while {[gets $f line] >= 0} {
  lassign $line what a b c
  if {$what eq "cell"} { set clock_of($a) $b; set async_of($a) $c } else { lappend crossing [list $a $b] }
}
close $f
proc fail {text} { puts "FAKE VIVADO: $text"; exit 3 }
proc options {argl with_value flags} {                       ;# {name value ... rest {others}}
  set out {}; set rest {}
  for {set i 0} {$i < [llength $argl]} {incr i} {
    set a [lindex $argl $i]
    if {$a in $with_value} { lappend out $a [lindex $argl [incr i]] } elseif {$a in $flags} { lappend out $a 1 } elseif {[regexp {^-[a-z]} $a]} { fail "option $a not known" } else { lappend rest $a }
  }
  return [concat $out [list rest $rest]]
}
proc matching {filter names} {
  if {![regexp {^NAME =~ (\S+)$} $filter -> pattern]} { fail "filter $filter not known" }
  set pattern [string map {\[ \\[ \] \\]} $pattern]
  return [lsearch -all -inline -glob $names $pattern]
}
proc get_cells {args} { global clock_of; array set o [options $args {-filter} {-quiet -hierarchical}]; return [matching $o(-filter) [array names clock_of]] }
proc get_pins {args} { array set o [options $args {-filter} {-quiet -hierarchical}]; return [matching $o(-filter) {u_clock/g_mmcm.u_mmcm/CLKOUT0 u_clock/g_mmcm.u_mmcm/CLKOUT1}] }
proc create_generated_clock {args} {
  array set o [options $args {-name} {}]
  if {$o(rest) ne [list {u_clock/g_mmcm.u_mmcm/CLKOUT0}]} { fail "create_generated_clock on <$o(rest)>" }
  set ::core_name $o(-name)
}
proc get_clocks {args} {
  array set o [options $args {-of_objects} {-quiet}]
  if {[info exists o(-of_objects)]} { return [lsort -unique [lmap c $o(-of_objects) { set k $::clock_of($c); if {$k eq "clk_core" && $::core_period <= 0} continue; set k }]] }
  fail "get_clocks by name"
}
proc get_property {name object} {
  switch $name {
    NAME { return [expr {$object eq "clk_core" ? $::core_name : $object}] }
    PERIOD { return [expr {$object eq "clk_core" ? $::core_period : 4.0}] }
    ASYNC_REG { return $::async_of($object) }
    STARTPOINT_PIN { return [lindex $object 0] }
    ENDPOINT_PIN { return [lindex $object 1] }
    EXCEPTION { return [lindex $object 2] }
    default { fail "property $name not known" }
  }
}
proc need {what list} { if {![llength $list]} { puts "CRITICAL WARNING: $what matches nothing"; return 0 }; return 1 }
proc set_max_delay {args} {
  array set o [options $args {-from -to} {-datapath_only}]
  if {![string is double -strict $o(rest)]} { fail "set_max_delay $o(rest)" }
  if {[need "set_max_delay -from" $o(-from)] && [need "set_max_delay -to" $o(-to)]} {
    foreach c $o(-from) { dict set from $c 1 }; foreach c $o(-to) { dict set to $c 1 }
    lappend ::exceptions [list $from $to "MaxDelay Path $o(rest)ns[expr {[info exists o(-datapath_only)] ? { -datapath_only} : {}}]"]
  }
}
proc set_bus_skew {args} { array set o [options $args {-from -to} {}]; if {[need "set_bus_skew -from" $o(-from)] && [need "set_bus_skew -to" $o(-to)]} { incr ::skews } }
proc set_false_path {args} { array set o [options $args {-from -to} {}]; if {[need "set_false_path -to" $o(-to)]} { foreach c $o(-to) { set ::false_to($c) 1 } } }
proc set_clock_groups {args} { set ::groups 1 }
proc report_bus_skew {args} { return [expr {$::skews ? "Slack: 1.0 ns" : "no bus skew constraints"}] }
proc get_timing_paths {args} {
  array set o [options $args {-from -to -nworst -max_paths} {-quiet}]
  if {$::groups} { return {} }
  set out {}
  foreach x $::crossing {
    lassign $x a b
    if {[string match mmcm:* $a] || $::clock_of($a) ne $o(-from) || $::clock_of($b) ne $o(-to) || [info exists ::false_to($b)] || [dict exists [expr {[info exists done] ? $done : {}}] $b]} continue
    dict set done $b 1
    set how {}
    foreach e $::exceptions { if {[dict exists [lindex $e 0] $a] && [dict exists [lindex $e 1] $b]} { set how [lindex $e 2] } }
    lappend out [list $a $b $how]
  }
  return $out
}
if {$extra ne ""} { source $extra }
source $xdc
source $check
if {[catch {fnxk_check_or_stop $mhz "fake"} e]} { puts $e; exit 1 }
