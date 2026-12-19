# Prova licenza Vivado (19/12/2026). Uso: vivado -mode batch -source prova.tcl -tclargs <top> <cartella_uscita> <file.v>...
# Non-project, fuori contesto (out-of-context) sulla parte della F2. Scrive report e una riga FNX con i numeri.
set PART xcvu47p-fsvh2892-2-e
set PERIODO 1.600
set top [lindex $argv 0]; set out [lindex $argv 1]; set files [lrange $argv 2 end]
file mkdir $out
puts "FNX|parte|$PART|[version -short]"
foreach f $files { read_verilog $f }
synth_design -top $top -part $PART -mode out_of_context
create_clock -name clk -period $PERIODO [get_ports clk]
report_utilization -file $out/util_sintesi.rpt
opt_design
place_design
route_design
report_utilization -file $out/util_finale.rpt
report_utilization -hierarchical -file $out/util_gerarchia.rpt
report_timing_summary -max_paths 5 -file $out/tempi.rpt
report_pulse_width -file $out/impulso.rpt
set p [get_timing_paths -max_paths 1 -nworst 1 -setup]
set wns [get_property SLACK $p]
puts "FNX|setup|$top|periodo_ns=$PERIODO|wns_ns=$wns|da=[get_property STARTPOINT_PIN $p]|a=[get_property ENDPOINT_PIN $p]"
foreach t {RAMB36E2 RAMB18E2 RAM64M8 FDRE LUT1 LUT2 LUT3 LUT4 LUT5 LUT6} {
  puts "FNX|celle|$top|$t=[llength [get_cells -hierarchical -quiet -filter "REF_NAME == $t"]]"
}
puts "FNX|fine_corsa|$top"
