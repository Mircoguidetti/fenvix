# Runs the real scripts of the AWS kit, build_all.tcl and what it calls, as they are on the machine after kit_clock.py, up to the placement. The commands
# of Vivado are fake: the ones that matter for the clocks are here and in fake_vivado.tcl, the others do nothing.
#   tclsh fake_build.tcl CELLS MULT DIV [arguments of build_all.tcl]        from the folder build/scripts of the CL, with the variables of hdk_setup.sh
#      CELLS `-`: stops at synth_design and prints the files of the CL that Vivado has read (READ file) and the top (TOP name)
# Prints STAGE name at synth_design, at every checkpoint, at opt_design, and at place_design, where it ends with 0
set here [file dirname [file normalize [info script]]]
set real_argv [lrange $argv 3 end]
lassign $argv cells mult div
if {$cells eq "-"} { set argv [list /dev/null 8 8 - - -] } else { set argv [list $cells $mult $div - - -] }
source $here/fake_vivado.tcl
set argv $real_argv
set xdcs {}

proc unknown {args} { if {[auto_load [lindex $args 0]]} { return [uplevel 1 $args] }; return {} }        ;# every other command of Vivado; Tcl loads its own from here too
proc needs {f} { if {![file exists $f]} { fail "file $f does not exist" } }
proc read_verilog {args} { foreach f [lindex $args end] { needs $f; if {[string match */src_post_encryption/* $f]} { lappend ::verilog $f } } }
proc read_xdc {args} {
  foreach f [lindex $args end] {
    needs $f
    if {[file extension $f] ne ".xdc"} { fail "read_xdc $f" }
    lappend ::xdcs $f
  }
}
# of the files of the kit only what touches the clocks is understood. An empty group is not there (UG835), and one group alone is asynchronous to every clock (UG903)
proc apply {} {
  set ::exceptions {}; set ::skews {}; set ::groups 0; set ::core_name clk_out_auto; array unset ::false_to
  foreach f $::xdcs {
    set fd [open $f]; set text [read $fd]; close $fd
    if {[string match cl_timing_* [file tail $f]]} { uplevel #0 [list source $f]; continue }
    regsub -all -line {^\s*#.*$} $text {} text
    if {[regexp {create_clock -period (\S+)\s+-name clk_main_a0 } $text -> p]} { set ::shell_period $p }
    if {[regexp {(^|\n)\s*set_clock_groups} $text]} { set_clock_groups }
  }
}
proc synth_design {args} {
  puts "STAGE synth_design"
  if {$::cells eq "-"} { foreach f $::verilog { puts "READ $f" }; puts "TOP [lindex $args [expr {[lsearch $args -top] + 1}]]"; exit 0 }
  apply
}
proc write_checkpoint {args} { puts "STAGE [file tail [lindex $args end]]"; close [open [lindex $args end] w] }
proc add_files {args} { foreach f [lindex $args end] { needs $f } }
# the circuit is now under WRAPPER/CL/ of the shell; the constraints are the ones inside the checkpoint
proc link_design {args} {
  puts "STAGE link_design"
  set new {}
  foreach x $::crossing { lappend new [lmap n $x { expr {[string match mmcm:* $n] ? $n : "WRAPPER/CL/$n"} }] }
  set ::crossing $new
  foreach a {clock_of async_of ref_of} {
    upvar #0 $a A
    set all [array get A]; array unset A
    foreach {k v} $all { set A(WRAPPER/CL/$k) $v }
  }
  set ::xdcs [lmap f $::xdcs { if {[file tail $f] in {cl_pins.xdc}} continue; set f }]
  apply
}
rename get_cells fake_get_cells
proc get_cells {args} { if {![regexp {g_queues} $args]} { return {} }; return [fake_get_cells {*}$args] }
proc opt_design {args} { puts "STAGE opt_design" }
proc place_design {args} { puts "STAGE place_design"; exit 0 }
source build_all.tcl
fail "build_all.tcl ended before place_design"
