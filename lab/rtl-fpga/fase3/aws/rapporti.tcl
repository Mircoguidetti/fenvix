# Fase 3, P10: tempi e risorse dai DCP della build di AWS (docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md §4 passo 6).
# Uso: vivado -mode batch -source rapporti.tcl -tclargs <cartella checkpoints> <cl> <tag> <cartella uscita>
# La build del kit scrive solo i 10 percorsi peggiori (build_level_1_cl.tcl); qui, sui DCP che ci sono:
# - post_synth: risorse della CL da sola (sintesi fuori contesto), util_synth.rpt;
# - post_opt: CL collegata alla shell; risorse dentro pblock_CL (la zona della CL), util_cl.rpt;
# - tempi: l'ultimo DCP che si apre fra post_route, post_route.VIOLATED, post_phys_opt, post_place
#   (se la build è stata fermata dal tempo massimo il DCP più avanti può essere scritto a metà: si passa al seguente).
# Righe FNX|... sull'uscita; sulla_macchina.sh le copia sulla console. Ogni parte è in un catch: un errore in una non
# ferma le altre.
set cdir [lindex $argv 0]; set cl [lindex $argv 1]; set tag [lindex $argv 2]; set out [lindex $argv 3]
file mkdir $out
puts "FNX|rapporti|[version -short]"

proc dcp {nome} {
  global cdir cl tag
  return [file join $cdir "$cl.$tag.$nome.dcp"]
}

# apre un DCP; 1 se aperto
proc apri {nome} {
  set f [dcp $nome]
  if {![file exists $f]} { puts "FNX|rapporti_manca|$nome"; return 0 }
  if {[catch {open_checkpoint $f} e]} {
    puts "FNX|rapporti_non_aperto|$nome|[string range [string map {"\n" " "} $e] 0 150]"
    catch {close_project}
    return 0
  }
  return 1
}

proc chiudi {} { catch {close_design}; catch {close_project} }

# 1. post_synth
if {[apri post_synth]} {
  if {[catch {report_utilization -file $out/util_synth.rpt} e]} { puts "FNX|rapporti_errore|util_synth|$e" }
  chiudi
}

# 2. post_opt, risorse dentro pblock_CL
if {[apri post_opt]} {
  if {[catch {
    set pb [get_pblocks -quiet pblock_CL]
    if {[llength $pb] == 0} {
      puts "FNX|rapporti_errore|util_cl|pblock_CL assente, pblock: [join [get_pblocks -quiet] ,]"
      report_utilization -file $out/util_cl.rpt
    } else {
      report_utilization -pblocks $pb -file $out/util_cl.rpt
    }
  } e]} { puts "FNX|rapporti_errore|util_cl|$e" }
  chiudi
}

# 3. tempi sull'ultimo DCP che si apre
proc riga_percorso {etichetta p} {
  set req [get_property REQUIREMENT $p]
  set sl [get_property SLACK $p]
  set f "?"
  if {$req ne "" && $sl ne "" && ($req - $sl) > 0} { set f [format %.1f [expr {1000.0 / ($req - $sl)}]] }
  puts "FNX|percorso|$etichetta|gruppo=[get_property GROUP $p]|slack_ns=$sl|richiesto_ns=$req|fmax_mhz=$f|livelli=[get_property LOGIC_LEVELS $p]|dati_ns=[get_property DATAPATH_DELAY $p]"
  puts "FNX|percorso_da|$etichetta|[get_property STARTPOINT_PIN $p]"
  puts "FNX|percorso_a|$etichetta|[get_property ENDPOINT_PIN $p]"
}
set fatto 0
foreach nome {post_route post_route.VIOLATED post_phys_opt post_place} {
  if {![file exists [dcp $nome]]} { continue }
  if {![apri $nome]} { continue }
  if {[catch {
    report_timing_summary -max_paths 10 -file $out/tempi.rpt
    set ps [get_timing_paths -quiet -max_paths 1 -nworst 1 -setup]
    set ph [get_timing_paths -quiet -max_paths 1 -nworst 1 -hold]
    set wns ?; set whs ?
    if {[llength $ps]} { set wns [get_property SLACK $ps] }
    if {[llength $ph]} { set whs [get_property SLACK $ph] }
    puts "FNX|tempi|$nome|wns_ns=$wns|whs_ns=$whs"
    if {[llength $ps]} { riga_percorso peggiore $ps }
    # il clock della CL (250 MHz con le ricette predefinite): il suo percorso peggiore dice la frequenza vera
    set c [get_clocks -quiet clk_main_a0]
    if {[llength $c]} {
      set pm [get_timing_paths -quiet -max_paths 1 -nworst 1 -setup -to $c]
      if {[llength $pm]} { riga_percorso clk_main_a0 $pm } else { puts "FNX|percorso|clk_main_a0|nessun percorso" }
    } else {
      puts "FNX|percorso|clk_main_a0|clock assente, clock: [join [lrange [get_clocks -quiet] 0 15] ,]"
    }
  } e]} { puts "FNX|rapporti_errore|tempi|$nome|[string range [string map {"\n" " "} $e] 0 150]" }
  chiudi
  set fatto 1
  break
}
if {!$fatto} { puts "FNX|tempi|nessun DCP dopo il collegamento si apre" }
puts "FNX|rapporti_fine"
