# preparazione, una volta sola: parte fissa + pezzo originale; poi salva il guscio per rifare solo il pezzo
set P xcvu47p-fsvh2892-2-e
set_param general.maxThreads 8
proc dico {s} { puts "FNX|$s"; flush stdout }
dico "vivado|[version -short]"
read_verilog sopra.v; synth_design -top sopra -part $P -flatten_hierarchy none; write_checkpoint -force sopra.dcp; close_design; close_project
dico "base|sintesi parte fissa"
read_verilog pezzo_a.v; synth_design -top pezzo -part $P -mode out_of_context; write_checkpoint -force pezzo_a.dcp; close_design; close_project
dico "base|sintesi pezzo originale"
open_checkpoint sopra.dcp
set_property HD.RECONFIGURABLE true [get_cells p]
create_clock -period 100 [get_ports clk]
read_checkpoint -cell p pezzo_a.dcp
# area: cresce finche' offre almeno 37.000 LUT (pezzo da 26.000 al 70%). Se Vivado rifiuta una zona si prova la seguente
set fatto 0
foreach zona {{1 2} {5 6} {3 4}} {
  lassign $zona a b
  if {[catch {
    create_pblock pb; add_cells_to_pblock pb [get_cells p]
    foreach y {4 5 6 7} {
      resize_pblock pb -add CLOCKREGION_X${a}Y${y}:CLOCKREGION_X${b}Y${y}
      set n [expr {8*[llength [get_sites -of_objects [get_pblocks pb] -filter {SITE_TYPE =~ SLICE*}]]}]
      if {$n >= 37000} break
    }
    set_property SNAPPING_MODE ON [get_pblocks pb]
    dico "area|colonne $a-$b, righe 4-$y|LUT $n"
    if {$n < 37000} { error "area troppo piccola: $n LUT" }
    opt_design; place_design
  } e]} {
    dico "area_rifiutata|colonne $a-$b|[string map [list \n { }] [string range $e 0 200]]"
    catch {place_design -unplace}; catch {delete_pblocks [get_pblocks pb]}
  } else { set fatto 1; break }
}
if {!$fatto} { error "nessuna zona accettata da Vivado" }
dico "base|piazzato"
route_design
dico "base|collegato, tutto collegato=[report_route_status -boolean_check ROUTED_FULLY]"
report_utilization -pblocks [get_pblocks pb] -file uso.txt; report_timing_summary -file base.tempi.txt
write_checkpoint -force tutto_a.dcp; write_abstract_shell -force -cell p guscio.dcp
dico "base|guscio salvato"
