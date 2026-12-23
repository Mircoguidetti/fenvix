# Sintesi di prova del core v4: risorse e tempi pezzo per pezzo (docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md §4).
# Uso: vivado -mode batch -source rapporti.tcl -tclargs <cartella checkpoints> <cl> <tag> <cartella uscita>
# La parte che apre i DCP e quella delle risorse sono le stesse di fase3/aws/rapporti.tcl. In più, sull'ultimo DCP che si apre:
# - ogni registro e memoria della CL va in un pezzo (dal nome); ogni percorso in una classe: prova, host, solo_v4, comune;
# - per ogni pezzo di arrivo, il percorso peggiore comune e quello solo v4;
# - S e C (i peggiori delle due classi) e i due conti della regola del 95 %, con il core di oggi a 250 MHz: il conto
#   finale, con il numero vero del core di oggi, lo fa regola.py;
# - controllo con un'altra strada: i 20.000 arrivi peggiori di tutti, messi in classe uno per uno.
# Righe FNX|... sull'uscita; sulla_macchina.sh le copia sulla console. Ogni parte è in un catch: un errore in una non ferma le altre.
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

# 3. i pezzi: nome e modo di riconoscerlo, in ordine (vale il primo che va bene). Il nome che si guarda è senza la strada fino
# alla macchina ("u_m4/g_core[3].u_core/cas_q_reg[0]"). `reg` riconosce un registro o una memoria come li chiama Vivado:
# "x_reg", "x_reg[3]", "x_reg_0_63_0_7", "FSM_onehot_x_reg[1]", "g_st[4].x_reg[4][0]", "x_reg[3]_rep__0", "x_reg[2]_srl3".
proc reg {nomi} { return "(g_\\w+(\\\[\\d+\\\])?\\.)*(FSM_\\w+?_)?($nomi)_reg(\\W.*|_.*)?" }
set CORE {u_m4/g_core\[\d+\]\.u_core/}
set PEZZI [list \
  anello    {u_anello/.*} \
  anello    [reg {freno|q_zona|q_reg}] \
  stato     "u_m4/u_passo/[reg stato]" \
  passo     {u_m4/u_passo/.*} \
  raccolta  {u_m4/u_raccolta/.*} \
  consegna  {u_m4/u_consegna/.*} \
  rete      {u_m4/g_core\[\d+\]\.u_nodo/.*} \
  rete      "$CORE[reg inj_\\w+]" \
  banco     "${CORE}u_rf/.*" \
  alu       "${CORE}u_alu/.*" \
  alu       "${CORE}(g_\\w+(\\\[\\d+\\\])?\\.)*st_\\w+_reg\\\[2\\\].*" \
  stadi     "$CORE[reg {s1_\w+|st_\w+}]" \
  memoria   "$CORE[reg {mem|mem_q}]" \
  cassetta  "$CORE[reg {cas|cas_q}]" \
  coda      "$CORE[reg {xf|x_w|x_r|x_testa}]" \
  emissione "$CORE[reg {im|im_q|im_primo|im_ultimo|im_vq|pc|c_n|c_testa|c_coda|coda|testa|testa_v|resto|par|finito}]" \
  porta     "$CORE[reg {q_sp|q_cas|q_ctl|plen|rd_doppi}]" \
  errori    "u_m4/[reg err]" \
  porta     "u_m4/[reg {vcpl|maschera|corsa|n_vcycle|fermi|ha_fermata|n_agenda|n_passi|n_stato|rnd|q_max|h_ack|q_macch|q_core|q_reg}]" \
]
# il pezzo di un nome intero (cella o piedino)
proc pezzo {nome} {
  global PEZZI
  if {![regexp {^.*?/?u_fnx/u_m/(.*)$} $nome -> n]} { return ponte }
  foreach {p re} $PEZZI { if {[regexp "^(?:$re)$" $n]} { return $p } }
  return altro
}
set DA_V4 {passo cassetta coda altro}
set A_V4 {stato passo emissione cassetta coda altro}
proc classe {da a} {
  global DA_V4 A_V4
  if {$da eq "anello" || $a eq "anello"} { return prova }
  if {$da eq "ponte" || $a in {ponte porta}} { return host }
  if {$da in $DA_V4 || $a in $A_V4} { return solo_v4 }
  return comune
}
proc mhz {req sl} { if {$req eq "" || $sl eq "" || $req - $sl <= 0} { return ? }; return [format %.1f [expr {1000.0 / ($req - $sl)}]] }
proc corto {nome} { regsub {^.*?u_fnx/} $nome {} nome; return $nome }
proc riga_percorso {etichetta p} {
  set req [get_property REQUIREMENT $p]; set sl [get_property SLACK $p]
  puts "FNX|percorso|$etichetta|slack_ns=$sl|richiesto_ns=$req|mhz=[mhz $req $sl]|livelli=[get_property LOGIC_LEVELS $p]|dati_ns=[get_property DATAPATH_DELAY $p]"
  puts "FNX|da_a|$etichetta|[corto [get_property STARTPOINT_PIN $p]] -> [corto [get_property ENDPOINT_PIN $p]]"
}
proc errore {dove e} { incr ::sbagli; puts "FNX|rapporti_errore|$dove|[string range [string map {"\n" " "} $e] 0 150]" }

# il peggiore da un gruppo di celle a un altro: lo stampa e tiene il peggiore della classe
proc cerca {cl etichetta da a} {
  global PEGGIO
  if {![llength $da] || ![llength $a]} { return }
  if {[catch {
    set p [get_timing_paths -quiet -max_paths 1 -nworst 1 -setup -from $da -to $a]
    if {![llength $p]} { puts "FNX|percorso|$cl $etichetta|nessuno" } else {
      set p [lindex $p 0]
      riga_percorso "$cl $etichetta" $p
      set sl [get_property SLACK $p]
      if {$sl ne "" && (![info exists PEGGIO($cl)] || $sl < [lindex $PEGGIO($cl) 0])} { set PEGGIO($cl) [list $sl [get_property REQUIREMENT $p]] }
    }
  } e]} { errore "$cl $etichetta" $e }
}
proc unisci {args} { global CELLE; set r {}; foreach p $args { if {[info exists CELLE($p)]} { set r [concat $r $CELLE($p)] } }; return $r }

proc per_pezzi {} {
  global CELLE PEGGIO DA_V4 A_V4
  # celle di partenza e di arrivo: registri e memorie (anche quelle fatte di LUT), mai i DSP, che qui sono solo logica
  set tutte [get_cells -quiet -hierarchical -filter {REF_NAME =~ FD* || REF_NAME =~ RAM* || REF_NAME =~ SRL* || REF_NAME =~ URAM*}]
  foreach c $tutte n [get_property NAME $tutte] {
    set p [pezzo $n]
    if {$p eq "ponte" && ![string match *u_fnx/* $n]} { continue }          ;# la shell e il top: li guarda l'altra strada
    lappend CELLE($p) $c
    if {$p eq "altro" && [llength $CELLE(altro)] <= 5} { puts "FNX|non_riconosciuto|[corto $n]" }
  }
  set r {}; foreach p [lsort [array names CELLE]] { lappend r "$p=[llength $CELLE($p)]" }
  puts "FNX|pezzi|[join $r { }]"
  set miei {stato passo emissione banco alu stadi memoria rete errori cassetta coda raccolta consegna porta altro}
  set comuni {}; foreach p $miei { if {$p ni $DA_V4} { lappend comuni $p } }
  set v4 [unisci {*}$DA_V4]; set com [unisci {*}$comuni]
  foreach a $miei {
    if {$a eq "porta" || ![info exists CELLE($a)]} continue
    if {$a in $A_V4} { cerca solo_v4 "-> $a" [concat $v4 $com] $CELLE($a) } else {
      cerca solo_v4 "-> $a" $v4 $CELLE($a)
      cerca comune "-> $a" $com $CELLE($a)
    }
  }
  set senza [unisci {*}$miei]
  cerca host "ponte -> macchina" [unisci ponte] $senza
  cerca host "macchina -> ponte e porta" $senza [unisci ponte porta]
  cerca host "dentro il ponte" [unisci ponte] [unisci ponte]
  cerca prova "anello ->" [unisci anello] [concat $senza [unisci ponte anello]]
  cerca prova "-> anello" [concat $senza [unisci ponte]] [unisci anello]
}

# l'altra strada: i 20.000 arrivi peggiori, ognuno con il suo percorso peggiore. Per ogni classe non può esserci un percorso
# peggiore di quello trovato sopra: se c'è, i gruppi di celle non sono quelli giusti
proc controllo {clk} {
  global PEGGIO sbagli
  set ps [get_timing_paths -quiet -max_paths 20000 -nworst 1 -setup -to $clk]
  foreach da [get_property STARTPOINT_PIN $ps] a [get_property ENDPOINT_PIN $ps] sl [get_property SLACK $ps] req [get_property REQUIREMENT $ps] {
    if {$sl eq ""} continue
    set c [classe [pezzo $da] [pezzo $a]]
    incr n($c)
    if {![info exists q($c)] || $sl < [lindex $q($c) 0]} { set q($c) [list $sl $req $da $a] }
  }
  foreach c {solo_v4 comune host prova} {
    if {![info exists q($c)]} { puts "FNX|controllo|$c|nessuno fra gli arrivi peggiori"; continue }
    lassign $q($c) sl req da a
    set esito uguale
    if {![info exists PEGGIO($c)] || [lindex $PEGGIO($c) 0] > $sl + 0.0005} {
      if {$c in {solo_v4 comune}} { set esito "PEGGIORE DI QUELLO TROVATO SOPRA: vale questo"; set PEGGIO($c) [list $sl $req] } else { set esito "da o verso la shell" }
    } elseif {[lindex $PEGGIO($c) 0] < $sl - 0.0005} { set esito "sopra c'è un percorso peggiore, con lo stesso arrivo di un'altra classe" }
    puts "FNX|controllo|$c|$n($c) arrivi|slack_ns=$sl|mhz=[mhz $req $sl]|$esito"
    if {$esito ne "uguale"} { puts "FNX|controllo_da_a|$c|[corto $da] -> [corto $a]" }
  }
}

proc regola {} {
  global PEGGIO sbagli
  foreach c {solo_v4 comune} {
    if {![info exists PEGGIO($c)]} { puts "FNX|regola|manca la classe $c: il conto non si può fare|errori=$sbagli"; return }
    set m [mhz [lindex $PEGGIO($c) 1] [lindex $PEGGIO($c) 0]]
    set v($c) [expr {$m eq "?" ? 0.0 : min(250.0, $m)}]
  }
  if {$v(comune) <= 0 || $v(solo_v4) <= 0} { puts "FNX|regola|clock non letto|errori=$sbagli"; return }
  set d4 [expr {100.0 * min($v(solo_v4), $v(comune)) / $v(comune)}]
  set severo [expr {100.0 * $v(solo_v4) / 250.0}]
  puts [format "FNX|regola|S=%.1f|C=%.1f|conto_D4=%.1f%%|conto_severo=%.1f%% con il core di oggi a 250|errori=%d" $v(solo_v4) $v(comune) $d4 $severo $sbagli]
}

# 4. tempi e risorse per pezzo sull'ultimo DCP che si apre (come fase3/aws/rapporti.tcl)
set sbagli 0
set fatto 0
foreach nome {post_route post_route.VIOLATED post_phys_opt post_place} {
  if {![file exists [dcp $nome]]} { continue }
  if {![apri $nome]} { continue }
  puts "FNX|tempi|$nome"
  if {[catch { report_timing_summary -max_paths 10 -file $out/tempi.rpt } e]} { errore tempi.rpt $e }
  if {[catch { report_utilization -hierarchical -hierarchical_depth 7 -file $out/util_pezzi.rpt } e]} { errore util_pezzi $e }
  if {[catch {
    foreach tipo {setup hold} {
      set p [get_timing_paths -quiet -max_paths 1 -nworst 1 -$tipo]
      if {[llength $p]} { puts "FNX|tempi_tutto|$tipo|gruppo=[get_property GROUP $p]|slack_ns=[get_property SLACK $p]" }
    }
  } e]} { errore tempi_tutto $e }
  set c {}
  if {[catch {
    set c [get_clocks -quiet clk_main_a0]
    if {![llength $c]} { puts "FNX|percorso|clk_main_a0|clock assente, clock: [join [lrange [get_clocks -quiet] 0 15] ,]" } else {
      set pm [get_timing_paths -quiet -max_paths 1 -nworst 1 -setup -to $c]
      if {[llength $pm]} { riga_percorso clk_main_a0 $pm }
    }
  } e]} { errore clk_main_a0 $e }
  if {[catch per_pezzi e]} { errore per_pezzi $e }
  if {[llength $c] && [catch {controllo $c} e]} { errore controllo $e }
  if {[catch regola e]} { errore regola $e }
  chiudi
  set fatto 1
  break
}
if {!$fatto} { puts "FNX|tempi|nessun DCP dopo il collegamento si apre" }
puts "FNX|rapporti_fine"
