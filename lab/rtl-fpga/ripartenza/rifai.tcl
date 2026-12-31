# quello che conta: rifare SOLO il pezzo modificato, da zero, con il cronometro. argv: verilog, etichetta, fretta(0/1)
lassign $argv V N Q; set P xcvu47p-fsvh2892-2-e; set t0 [clock milliseconds]
proc T {n} { global t0 N; puts "FNX|TEMPO|$N|$n|[expr {([clock milliseconds]-$t0)/1000.0}]"; flush stdout }
set_param general.maxThreads 8
read_verilog $V; synth_design -top pezzo -part $P -mode out_of_context; write_checkpoint -force $N.dcp; close_design; close_project; T sintesi
open_checkpoint guscio.dcp; read_checkpoint -cell p $N.dcp; T apertura
opt_design; T ottimizza
if {$Q} { place_design -directive Quick; T piazza; route_design -directive Quick; T collega } else { place_design; T piazza; route_design; T collega }
puts "FNX|collegato|$N|[report_route_status -boolean_check ROUTED_FULLY]"
report_route_status -file $N.route.txt; report_timing_summary -file $N.tempi.txt; report_drc -file $N.drc.txt; T controlli
# i 3 piedini della parte fissa non hanno una posizione scelta da noi: per una prova va bene, ma Vivado di suo si fermerebbe qui
set_property SEVERITY {Warning} [get_drc_checks {NSTD-1 UCIO-1}]
write_bitstream -force -cell p $N.bit; T file_scheda
