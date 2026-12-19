# Prova della frequenza della corsia (19/12/2026), copiata da vivado-licenza/prova.tcl e adattata (periodo e parametri).
# Uso: vivado -mode batch -source prova.tcl -tclargs <top> <cartella_uscita> <periodo_ns> "<S=8 A=8 NCOP=4 LF=2>" <file.v>...
# Non-project, fuori contesto (out-of-context) sulla parte della F2. Scrive report e righe FNX con i numeri.
set PART xcvu47p-fsvh2892-2-e
set top [lindex $argv 0]; set out [lindex $argv 1]; set PERIODO [lindex $argv 2]; set gen [lindex $argv 3]
set files [lrange $argv 4 end]
file mkdir $out
puts "FNX|parte|$PART|[version -short]|$top|periodo_ns=$PERIODO|$gen"
foreach f $files { read_verilog $f }
set g {}; foreach x $gen { lappend g -generic $x }
synth_design -top $top -part $PART -mode out_of_context {*}$g
create_clock -name clk -period $PERIODO [get_ports clk]
report_utilization -file $out/util_sintesi.rpt
opt_design
place_design
route_design
report_utilization -file $out/util_finale.rpt
report_timing_summary -max_paths 10 -file $out/tempi.rpt
report_pulse_width -file $out/impulso.rpt
set p [get_timing_paths -max_paths 1 -nworst 1 -setup]
set wns [get_property SLACK $p]
puts "FNX|setup|$top|periodo_ns=$PERIODO|wns_ns=$wns|livelli=[get_property LOGIC_LEVELS $p]|da=[get_property STARTPOINT_PIN $p]|a=[get_property ENDPOINT_PIN $p]"
foreach q [get_timing_paths -max_paths 5 -nworst 1 -setup] {
  puts "FNX|percorso|$top|slack=[get_property SLACK $q]|livelli=[get_property LOGIC_LEVELS $q]|ritardo=[get_property DATAPATH_DELAY $q]|da=[get_property STARTPOINT_PIN $q]|a=[get_property ENDPOINT_PIN $q]"
}
foreach t {RAM64M8 RAM32M16 RAMB36E2 RAMB18E2 DSP48E2 CARRY8 FDRE LUT1 LUT2 LUT3 LUT4 LUT5 LUT6 MUXF7 MUXF8} {
  puts "FNX|celle|$top|$t=[llength [get_cells -hierarchical -quiet -filter "REF_NAME == $t"]]"
}
puts "FNX|fine_corsa|$top"
