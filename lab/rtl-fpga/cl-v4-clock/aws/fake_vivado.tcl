# The few commands of Vivado that cl_timing_user.xdc and check_crossings.tcl use, on the registers and crossings that bench/crossings.py takes from the
# Yosys netlist. Only for aws/try_constraints.py: it says that the lines find what they must, not that the real Vivado accepts them.
#   tclsh fake_vivado.tcl CELLS MULT DIV XDC CHECK MHZ [extra.tcl]
lassign $argv cells_file mult div xdc check mhz extra
set core_period [expr {10.0 * $div / $mult}]
set core_name clk_out_auto                                      ;# the object is always called clk_core here, whatever name the constraints give it
set shell_file [file join [file dirname [file normalize [info script]]] .. .. core-v4-shell aws shell_clocks.txt]
set shell_clocks {}                                             ;# once the CL is inside the shell: the names of its clocks, other than clk_main_a0
set shell_period 4.0
set exceptions {}
set skews {}
set crossing {}
set skew_slack "Slack (MET) :  1.0ns"
set path_slack 0.5
set late_from {clk_main_a0 clk_core}                            ;# the clock from which the paths have that slack
set groups 0
# the CL goes under WRAPPER/CL/ of the shell, whose clocks are already there with their names (core-v4-shell/aws/shell_clocks.txt, read from the real one)
proc link_shell {} {
  set new {}
  foreach x $::crossing { lappend new [lmap n $x { expr {[string match mmcm:* $n] ? $n : "WRAPPER/CL/$n"} }] }
  set ::crossing $new
  foreach a {clock_of async_of ref_of} {
    upvar #0 $a A
    set all [array get A]; array unset A
    foreach {k v} $all { set A(WRAPPER/CL/$k) $v }
  }
  set f [open $::shell_file]
  foreach x [split [read $f] \n] { if {$x ne {} && ![string match #* $x] && $x ne {clk_main_a0}} { lappend ::shell_clocks $x } }
  close $f
  if {{clk_hbm_ref} ni $::shell_clocks} { fail "shell_clocks.txt is not the list of the clocks of the shell" }
}
set f [open $cells_file]
while {[gets $f line] >= 0} {
  lassign $line what a b c ref
  if {$what eq "cell"} { set clock_of($a) $b; set async_of($a) $c; set ref_of($a) [expr {$ref ne {} ? $ref : [string match */mem_reg* $a] ? {RAMD32} : {FDRE}}] } else { lappend crossing [list $a $b] }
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
  if {![regexp {^NAME =~ (\S+?)( && REF_NAME =~ (\S+))?$} $filter -> pattern _ ref]} { fail "filter $filter not known" }
  set pattern [string map {\[ \\[ \] \\]} $pattern]
  set out [lsearch -all -inline -glob $names $pattern]
  if {$ref ne {}} { set out [lmap c $out { if {![string match $ref $::ref_of($c)]} continue; set c }] }
  return $out
}
proc get_cells {args} { global clock_of; array set o [options $args {-filter} {-quiet -hierarchical}]; return [matching $o(-filter) [array names clock_of]] }
proc get_pins {args} { array set o [options $args {-filter} {-quiet -hierarchical}]; set in [expr {[llength $::shell_clocks] ? {WRAPPER/CL/} : {}}]; return [matching $o(-filter) [list ${in}u_clock/g_mmcm.u_mmcm/CLKOUT0 ${in}u_clock/g_mmcm.u_mmcm/CLKOUT1]] }
proc create_generated_clock {args} {
  array set o [options $args {-name} {}]
  if {$o(rest) ne [get_pins -filter {NAME =~ *u_clock/g_mmcm.u_mmcm/CLKOUT0}]} { fail "create_generated_clock on <$o(rest)>" }
  # seen on 28/12/2026 on the real one: the clock keeps the name it had, and Vivado goes on
  if {$o(-name) in [concat clk_main_a0 $::shell_clocks]} { puts "CRITICAL WARNING: \[Constraints 18-870\] Cannot rename a clock to '$o(-name)' because a clock by that name already exists."; return }
  set ::core_name $o(-name)
}
proc get_clocks {args} {
  array set o [options $args {-of_objects} {-quiet}]
  if {[info exists o(-of_objects)]} { return [lsort -unique [lmap c $o(-of_objects) { set k $::clock_of($c); if {$k eq "clk_core" && $::core_period <= 0} continue; set k }]] }
  if {$o(rest) eq {clk_main_a0}} { return clk_main_a0 }
  if {$o(rest) in $::shell_clocks} { return "shell:$o(rest)" }
  if {$o(rest) eq {} || $o(rest) ne $::core_name} { return {} }
  return clk_core
}
proc get_property {name object} {
  switch $name {
    NAME { return [expr {$object eq "clk_core" ? $::core_name : [regsub {^shell:} $object {}]}] }
    PERIOD { return [expr {$object eq "clk_core" ? $::core_period : $::shell_period}] }
    ASYNC_REG { return $::async_of($object) }
    STARTPOINT_PIN { return [lindex $object 0] }
    ENDPOINT_PIN { return [lindex $object 1] }
    EXCEPTION { return [lindex $object 2] }
    SLACK { return [expr {$::clock_of([lindex $object 0]) in $::late_from ? $::path_slack : 0.5}] }
    REQUIREMENT { return [expr {[regexp {Path ([0-9.]+)ns} [lindex $object 2] -> ns] ? $ns : 4.0}] }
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
proc set_bus_skew {args} { array set o [options $args {-from -to} {}]; if {[need "set_bus_skew -from" $o(-from)] && [need "set_bus_skew -to" $o(-to)]} { lappend ::skews "set_bus_skew -from [list $o(-from)] -to [list $o(-to)] $o(rest)" } }
proc write_xdc {args} {                                      ;# the real one gives back what it has understood
  array set o [options $args {} {-quiet -force -exclude_physical}]
  if {[info exists ::write_xdc_fails]} { return }
  set f [open $o(rest) w]; foreach x $::skews { puts $f $x }; close $f
}
proc set_false_path {args} { array set o [options $args {-from -to} {}]; if {[need "set_false_path -to" $o(-to)]} { foreach c $o(-to) { set ::false_to($c) 1 } } }
proc set_clock_groups {args} { set ::groups 1 }
proc report_bus_skew {args} { return [expr {[llength $::skews] ? $::skew_slack : "no bus skew constraints"}] }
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
if {$xdc eq "-"} return                                      ;# fake_build.tcl: only the commands
if {$extra ne ""} { source $extra }
if {[info exists linked]} { link_shell }
source $xdc
source $check
if {[catch {fnxk_check_or_stop $mhz "fake"} e]} { puts $e; exit 1 }
if {[info exists finished] && [llength [set late [fnxk_late]]]} { foreach x $late { puts "FNXK CROSSING LATE: $x" }; exit 1 }
