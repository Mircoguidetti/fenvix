# Sintesi di prova del core v4: risorse e tempi pezzo per pezzo (docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md §4).
# Uso: vivado -mode batch -source rapporti.tcl -tclargs <cartella checkpoints> <cl> <tag> <cartella uscita> <core in x> <core in y> <parole per core> <maschera, in cifre esadecimali> <MHz dei core> <posti nella coda degli invii> <cassetta: lut o bram> <stadi di un core> <corsia: 1 o 0>
# La parte che apre i DCP e quella delle risorse sono le stesse di fase3/aws/rapporti.tcl. In più, sull'ultimo DCP che si apre:
# - ci sono due clock: quello dei core, alla frequenza chiesta a lancia.sh, e quello di AWS, a 250 MHz. I pezzi e le classi valgono per il primo; del
#   secondo (lo scambio fra le FPGA, il lato AWS del passaggio, la shell) si tiene solo il peggiore. I percorsi da un clock all'altro non entrano nei
#   conti: hanno un limite loro, e check_crossings.tcl guarda che ci sia e che sia rispettato;
# - ogni registro e memoria della CL va in un pezzo (dal nome); ogni percorso in una classe: host, memoria, solo_v4, oggi, scambio;
# - prima, in un colpo, i 20.000 arrivi peggiori messi in classe: danno già S, scambio, oggi e memoria, se poi il tempo finisse;
# - poi, per ogni pezzo di arrivo, il percorso peggiore di ogni classe; le due strade si controllano a vicenda;
# - se il circuito è collegato tutto: se no i numeri sono solo indicativi, e la riga della regola lo dice;
# - quanti core ci sono, quante URAM ha ognuno e da che porta si leggono e si scrivono, contati nel circuito. Se la taglia non è quella
#   chiesta è un errore, perché tutti gli altri numeri sarebbero di un'altra macchina;
# - la forma di ogni core, contata nello stesso modo: quanti stadi ha, dove sta la cassetta e quanti posti ha la coda degli invii. Anche qui diversa è un errore;
# - la corsia: c'è, con le sue 8 URAM, se è stata chiesta, e non c'è se non è stata chiesta. Se no è un errore;
# - i conti della regola del 95 %; cosa fare lo dice regola.py, dagli stessi numeri.
# Righe FNX|... sull'uscita; sulla_macchina.sh le copia sulla console. Ogni parte è in un catch: un errore in una non ferma le altre.
set cdir [lindex $argv 0]; set cl [lindex $argv 1]; set tag [lindex $argv 2]; set out [lindex $argv 3]
set CHIESTI [lindex $argv 8]
# da 5 stadi in su un core fa il calcolo in t+2 e non in t+1 (SPLIT in fnx4_core.sv): i registri dove arriva sono quelli dello stadio 3 e non 2
set PRIMO [expr {[lindex $argv 11] in {3 4} ? 2 : 3}]
source [file join [file dirname [info script]] check_crossings.tcl]
file mkdir $out
puts "FNX|rapporti|[version -short]"
# riga per riga: se il tempo massimo ferma Vivado, quello che è già scritto resta
catch {fconfigure stdout -buffering line}
# senza questo Vivado taglia (o rifiuta) le raccolte di più di 500 oggetti quando diventano liste (UG894)
if {[catch {set_param tcl.collectionResultDisplayLimit 0} e]} { puts "FNX|rapporti_nota|limite delle raccolte: $e" }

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
  ponte     [reg {n_req|n_we|n_addr|n_wd|m_rst}] \
  ponte     {u_m4/(g_core\[\d+\]\.)?(g_porta|g_risposta)\..*} \
  ponte     "u_m4/[reg {d_req|d_we|d_avvio|d_core|d_addr|d_wd|h_ack|h_rd}]" \
  stato     "u_m4/u_passo/[reg stato|pcnt|attivo|quasi]" \
  stato     "u_m4/[reg {k_attivo|k_prep_inizio|k_prep_fine}]" \
  passo     "u_m4/[reg {k_av|k_fine|k_j0}]" \
  passo     {u_m4/u_passo/.*} \
  ponte     "u_m4/g_lane\\.[reg {d_lane|r_req|r_we|r_addr|r_wd}]" \
  programma {u_m4/g_lane\.u_lane/g_slot\[\d+\]\.im_reg.*} \
  corsia    {u_m4/g_lane\..*} \
  corsia    "u_m4/[reg e_lane]" \
  raccolta  {u_m4/u_raccolta/.*} \
  consegna  {u_m4/u_consegna/.*} \
  rete      {u_m4/g_core\[\d+\]\.u_nodo/.*} \
  rete      "$CORE[reg inj_\\w+]" \
  banco     "${CORE}u_rf/.*" \
  alu       "${CORE}u_alu/.*" \
  alu       "${CORE}(g_\\w+(\\\[\\d+\\\])?\\.)*st_\\w+_reg\\\[$PRIMO\\\].*" \
  corsia    "$CORE[reg {lane_v|lane_port|s1_to_lane|s2_to_lane}]" \
  stadi     "$CORE[reg {s1_\w+|s2_\w+|v[0-3]|mem_v|st_\w+}]" \
  memoria   "$CORE[reg {mem|mem_riga|mem_quarto|mem_oltre}]" \
  programma "$CORE[reg im]" \
  cassetta  "$CORE[reg {cas|cas_q|cas_v}]" \
  coda      "$CORE[reg {xf|x_w|x_r|x_testa}]" \
  emissione "$CORE[reg {im_q|im_primo|im_ultimo|im_vq|pc|c_n|c_testa|c_coda|coda|testa|testa_v|resto|par|finito}]" \
  porta     "$CORE[reg {q_sp|q_cas|q_ctl|q_high|high|plen|rd_doppi}]" \
  errori    "u_m4/[reg {err|e_core|e_riga|r_rst}]" \
  porta     "u_m4/[reg {vcpl|maschera|corsa|n_vcycle|fermi|ha_fermata|n_agenda|n_passi|n_stato|rnd|k_rnd|q_max|q_ack|q_macch|q_reg}]" \
]
# il pezzo di un nome intero (cella o piedino). Nella rete finale c'è anche la shell di AWS: è suo tutto quello che non sta in WRAPPER/CL/, e il
# suo blocco SH_DDR, che il top contiene per forza. Un nome nostro che non si riconosce va in "altro", che conta come "solo v4" e si stampa
proc pezzo {nome} {
  global PEZZI
  if {[regexp {^(?:.*/)?u_fnx/u_m/(.*)$} $nome -> n]} {
    foreach {p re} $PEZZI { if {[regexp "^(?:$re)$" $n]} { return $p } }
    return altro
  }
  if {[regexp {^(?:.*/)?u_fnx/} $nome]} { return ponte }
  if {[regexp {^(?:.*/)?u_exchange/} $nome]} { return exchange }
  if {[regexp {^(?:.*/)?CL/(?:u_crossing|u_clock)/} $nome]} { return passaggio }
  if {[regexp {^(?:.*/)?CL/(.*)$} $nome -> n] && ![string match SH_DDR/* $n]} {
    if {[regexp "^(?:[reg {rst_n_q|rst_n_qq}])$" $n]} { return ponte }
    return altro
  }
  return shell
}
# le classi (piano §4). `memoria`: parte o arriva in una delle due memorie grandi di un core, che sono nelle URAM: un numero a parte, fuori dalla
# regola. `oggi`: parte e arriva in pezzi che ci sono uguali nel core di oggi; `scambio`: gli altri che avrebbe anche la strada B, cioè raccolta,
# consegna e il lato dei core del passaggio. Questi due insieme sono i "comuni". Lo scambio fra le FPGA va al clock di AWS e non è in nessuna classe.
set DA_MEM {memoria programma}
set DA_V4 {passo cassetta coda corsia altro}
set A_V4 {stato passo emissione cassetta coda corsia altro}   ;# emissione anche dallo stato: nella v4 il credito della fila guarda se comincia il periodo
set ERR_V4 {stato emissione stadi}                     ;# verso gli errori: nella v4 ci sono più condizioni ("finito", coda piena)
set DA_OGGI {stato emissione banco alu stadi rete errori}
set A_OGGI {banco alu stadi rete errori}
proc classe {da a} {
  global DA_MEM DA_V4 A_V4 ERR_V4 DA_OGGI A_OGGI
  if {$da in {ponte shell} || $a in {ponte porta shell}} { return host }
  if {$da in $DA_MEM || $a in $DA_MEM} { return memoria }
  if {$da in $DA_V4 || $a in $A_V4} { return solo_v4 }
  if {$a eq "errori" && $da in $ERR_V4} { return solo_v4 }
  if {$da in $DA_OGGI && $a in $A_OGGI} { return oggi }
  return scambio
}
proc mhz {req sl} { if {$req eq "" || $sl eq "" || $req - $sl <= 0} { return ? }; return [format %.1f [expr {1000.0 / ($req - $sl)}]] }
proc corto {nome} { regsub {^(?:.*/)?CL/(?:u_fnx/)?} $nome {} nome; return $nome }
proc riga_percorso {etichetta p} {
  set req [get_property REQUIREMENT $p]; set sl [get_property SLACK $p]
  puts "FNX|percorso|$etichetta|slack_ns=$sl|richiesto_ns=$req|mhz=[mhz $req $sl]|livelli=[get_property LOGIC_LEVELS $p]|dati_ns=[get_property DATAPATH_DELAY $p]"
  puts "FNX|da_a|$etichetta|[corto [get_property STARTPOINT_PIN $p]] -> [corto [get_property ENDPOINT_PIN $p]]"
}
# an error in what the rule does not use: said, but not counted in errori=
proc avviso {dove e} { incr ::sbagli -1; errore $dove $e }
proc errore {dove e} { incr ::sbagli; puts "FNX|rapporti_errore|$dove|[string range [string map {"\n" " "} $e] 0 150]" }

proc tieni {tab cl sl req} { upvar #0 $tab T; if {![info exists T($cl)] || $sl < [lindex $T($cl) 0]} { set T($cl) [list $sl $req] } }

# prima strada: i 20.000 arrivi peggiori dei core, ognuno con il suo percorso peggiore, in classe uno per uno
proc generale {clk} {
  global PEGGIO GENERALE
  foreach p [get_timing_paths -max_paths 20000 -nworst 1 -setup -from $clk -to $clk] {
    set sl [get_property SLACK $p]
    if {$sl eq ""} continue
    set da [get_property STARTPOINT_PIN $p]; set a [get_property ENDPOINT_PIN $p]; set req [get_property REQUIREMENT $p]
    set c [classe [pezzo $da] [pezzo $a]]
    incr n($c)
    if {![info exists GENERALE($c)] || $sl < [lindex $GENERALE($c) 0]} { set q($c) "[corto $da] -> [corto $a]" }
    tieni GENERALE $c $sl $req; tieni PEGGIO $c $sl $req
  }
  foreach c {solo_v4 oggi scambio memoria host} {
    if {![info exists n($c)]} { puts "FNX|generale|$c|nessuno fra gli arrivi peggiori"; continue }
    lassign $GENERALE($c) sl req
    puts "FNX|generale|$c|$n($c) arrivi|slack_ns=$sl|mhz=[mhz $req $sl]"
    puts "FNX|generale_da_a|$c|$q($c)"
  }
}

# il clock di AWS: deve tenere 250 MHz, e basta sapere il percorso peggiore
proc lato_aws {clk} {
  set p [get_timing_paths -max_paths 1 -nworst 1 -setup -from $clk -to $clk]
  if {![llength $p]} { error "nessun percorso" }
  set p [lindex $p 0]
  riga_percorso aws $p
  tieni PEGGIO aws [get_property SLACK $p] [get_property REQUIREMENT $p]
}

# il passaggio fra i due clock: i limiti ci sono tutti, e il clock dei core è quello chiesto? Se no è un errore, perché gli altri numeri non dicono
# niente. Se i limiti ci sono e non sono rispettati i numeri valgono, ma il circuito così non si può usare
proc passaggio {} {
  global CHIESTI circuito PASSAGGIO
  set PASSAGGIO ?
  set male [fnxk_check $CHIESTI]
  foreach x [lrange $male 0 7] { puts "FNX|passaggio|sbagliato|[string range $x 0 230]" }
  if {[llength $male]} { error "il passaggio fra i due clock non ha i limiti giusti: [llength $male] cose" }
  puts "FNX|passaggio|i limiti ci sono tutti, i core vanno a $CHIESTI MHz"
  if {![string match post_route* $circuito]} { return }
  set tardi [fnxk_late]
  foreach x [lrange $tardi 0 7] { puts "FNX|passaggio|in ritardo|[string range $x 0 230]" }
  set PASSAGGIO [expr {[llength $tardi] ? "lento" : "ok"}]
}

# seconda strada: il peggiore da un gruppo di celle a un altro. Senza -quiet: con quello un errore di Vivado sembrerebbe "nessuno"
proc cerca {cl etichetta da a} {
  if {![llength $da] || ![llength $a]} { return }
  if {[catch {
    set p [get_timing_paths -max_paths 1 -nworst 1 -setup -from $da -to $a]
    if {![llength $p]} { puts "FNX|percorso|$cl $etichetta|nessuno" } else {
      set p [lindex $p 0]
      riga_percorso "$cl $etichetta" $p
      set sl [get_property SLACK $p]; set req [get_property REQUIREMENT $p]
      if {$sl ne ""} { tieni PEZZI_P $cl $sl $req; tieni PEGGIO $cl $sl $req }
    }
  } e]} { errore "$cl $etichetta" $e }
}
# una lista sola con le celle di quei pezzi (niente concat: vedi il limite delle raccolte)
proc unisci {args} { global CELLE; set r {}; foreach p $args { if {[info exists CELLE($p)]} { foreach c $CELLE($p) { lappend r $c } } }; return $r }

proc per_pezzi {} {
  global CELLE GENERALE PEZZI_P DA_MEM DA_V4 A_V4 ERR_V4 DA_OGGI A_OGGI
  # celle di partenza e di arrivo: registri e memorie (anche quelle fatte di LUT), mai i DSP, che qui sono solo logica
  foreach c [get_cells -hierarchical -filter {REF_NAME =~ FD* || REF_NAME =~ RAM* || REF_NAME =~ SRL* || REF_NAME =~ URAM*}] {
    set n [get_property NAME $c]
    set p [pezzo $n]
    if {$p in {shell exchange}} { continue }                               ;# vanno al clock di AWS
    if {![regexp {(?:^|/)u_fnx/} $n] && [get_clocks -quiet -of_objects $c] ne "clk_core"} { continue }   ;# il passaggio ha un lato per clock
    lappend CELLE($p) $c
    if {$p eq "altro" && [llength $CELLE(altro)] <= 5} { puts "FNX|non_riconosciuto|[corto $n]" }
  }
  set r {}; foreach p [lsort [array names CELLE]] { lappend r "$p=[llength $CELLE($p)]" }
  puts "FNX|pezzi|[join $r { }]"
  set miei {stato passo emissione banco alu stadi rete errori cassetta coda corsia raccolta consegna passaggio porta altro}      ;# senza le memorie
  set v4 [unisci {*}$DA_V4]
  set non_v4 {}; set resto {}; set err_oggi {}
  foreach p $miei {
    if {$p ni $DA_V4} { lappend non_v4 $p; if {$p ni $DA_OGGI} { lappend resto $p } }
    if {$p in $DA_OGGI && $p ni $ERR_V4} { lappend err_oggi $p }
  }
  set tutti [unisci {*}$miei]; set com [unisci {*}$non_v4]; set oggi [unisci {*}$DA_OGGI]; set altri [unisci {*}$resto]; set mem [unisci {*}$DA_MEM]
  foreach a $miei {
    if {$a eq "porta" || ![info exists CELLE($a)]} continue
    cerca memoria "-> $a" $mem $CELLE($a)
    if {$a in $A_V4} { cerca solo_v4 "-> $a" $tutti $CELLE($a); continue }
    if {$a eq "errori"} {
      cerca solo_v4 "-> $a" [unisci {*}$DA_V4 {*}$ERR_V4] $CELLE($a)
      cerca oggi "-> $a" [unisci {*}$err_oggi] $CELLE($a)
      cerca scambio "-> $a" $altri $CELLE($a)
      continue
    }
    cerca solo_v4 "-> $a" $v4 $CELLE($a)
    if {$a in $A_OGGI} { cerca oggi "-> $a" $oggi $CELLE($a); cerca scambio "-> $a" $altri $CELLE($a) } else { cerca scambio "-> $a" $com $CELLE($a) }
  }
  set macchina [unisci {*}$miei {*}$DA_MEM]
  foreach a $DA_MEM { if {[info exists CELLE($a)]} { cerca memoria "-> $a" $macchina $CELLE($a) } }
  set ponte [unisci ponte]
  cerca host "ponte -> macchina" $ponte $macchina
  cerca host "macchina -> ponte e porta" $macchina [unisci ponte porta]
  cerca host "dentro il ponte" $ponte $ponte
  # le due strade: se la prima ha un percorso peggiore, i gruppi di celle non sono quelli giusti (vale comunque il peggiore)
  foreach c {solo_v4 oggi scambio memoria host} {
    if {![info exists GENERALE($c)]} continue
    set g [lindex $GENERALE($c) 0]
    set esito [expr {![info exists PEZZI_P($c)] || $g < [lindex $PEZZI_P($c) 0] - 0.0005 ? "IL GENERALE NE HA UNO PEGGIORE: vale quello" : "torna"}]
    puts "FNX|controllo|$c|$esito"
  }
}

# di che cosa è fatto un pezzo di memoria
proc posto_di {ref} { switch -glob $ref { RAMB* { return bram } URAM* { return uram } RAM* { return lut } default { return registri } } }

# le memorie grandi, contate nel circuito: quante URAM ha ogni core (sono 2, programma e dati, fino a 16.384 parole) e quali core non hanno i dati
proc memorie {} {
  global core uram celle dove punta ultimo corsia
  array set corsia {uram 0 tutte 0}
  foreach c [get_cells -hierarchical -filter {REF_NAME =~ FD* || REF_NAME =~ SRL* || REF_NAME =~ RAM* || REF_NAME =~ URAM*}] {
    if {[regexp {(?:^|/)u_m4/g_lane\.} [get_property NAME $c]]} { incr corsia(tutte); incr corsia(uram) [string match URAM* [get_property REF_NAME $c]]; continue }
    if {![regexp {(?:^|/)u_m4/g_core\[(\d+)\]\.u_core/} [set n [get_property NAME $c]] -> k]} { continue }
    set core($k) 1
    # "cas_reg_0_63_0_6/RAMA", "cas_reg_bram_0"; i bit del puntatore della coda dicono quanti posti ha: uno in più di quelli che servono
    if {[regexp {\.u_core/(cas|xf)_reg} $n -> m]} { set dove($k,$m,[posto_di [get_property REF_NAME $c]]) 1 }
    if {[regexp {\.u_core/x_w_reg\[(\d+)\]} $n -> b] && (![info exists punta($k)] || $b > $punta($k))} { set punta($k) $b }
    # l'ultimo stadio, dal numero nel nome: nella sintesi del 24/12, a 14 stadi, "g_st[12].st_val_reg[12][10]_srl10" e poi il registro 13
    if {[regexp {\.u_core/(?:g_st\[\d+\]\.)?st_(?:t|chi|rd|val)_reg\[(\d+)\]} $n -> b] && (![info exists ultimo($k)] || $b > $ultimo($k))} { set ultimo($k) $b }
    if {![string match URAM* [get_property REF_NAME $c]]} { continue }
    set p [pezzo $n]
    incr uram($k,$p); lappend celle($k) $c
    if {$p ni {memoria programma} && [incr strane] <= 5} { puts "FNX|memorie|URAM in un altro pezzo: $p, [corto $n]" }
  }
  set senza {}
  foreach k [lsort -integer [array names core]] {
    set d [expr {[info exists uram($k,memoria)] ? $uram($k,memoria) : 0}]; set i [expr {[info exists uram($k,programma)] ? $uram($k,programma) : 0}]
    incr quanti($i,$d)
    if {!$d} { lappend senza $k }
  }
  set r {}
  foreach q [lsort [array names quanti]] { lassign [split $q ,] i d; lappend r "$quanti($q) core con [expr {$i + $d}] (programma $i, dati $d)" }
  puts "FNX|memorie|core contati=[array size core]|URAM per core: [join $r {, }]"
  puts "FNX|memorie|core senza dati in URAM=[llength $senza]|[join [lrange $senza 0 40] { }]"
}

# la taglia chiesta a lancia.sh è quella che c'è nel circuito? Due cose non si vedono da qui: 4 x 2 e 2 x 4 hanno gli stessi core, e fino a 16.384
# parole la URAM dei dati è sempre una. Quelle le guarda prova_design.py, prima di pagare
proc taglia {} {
  global argv core uram
  lassign [lrange $argv 4 7] nx ny parole maschera
  if {![regexp {^[0-9a-f]+$} $maschera]} { error "taglia chiesta non passata" }
  set m 0x$maschera; set chiesti [expr {$nx * $ny}]; set dati [expr {max(1, $parole / 16384)}]
  set male {}; set con 0; set trovati 0; set tutte 0
  for {set k 0} {$k < 2048} {incr k} {
    set c [info exists core($k)]
    set i [expr {[info exists uram($k,programma)] ? $uram($k,programma) : 0}]; set d [expr {[info exists uram($k,memoria)] ? $uram($k,memoria) : 0}]
    set vuole [expr {($m >> $k) & 1 ? $dati : 0}]
    incr con [expr {$vuole > 0}]; incr trovati [expr {$d > 0}]; incr tutte [expr {$i + $d}]
    if {$c != ($k < $chiesti)} { lappend male "core $k [expr {$c ? {in più} : {assente}}]" } elseif {$c && ($i != 1 || $d != $vuole)} {
      lappend male "core $k: URAM $i+$d, attese 1+$vuole" }
  }
  puts "FNX|taglia_costruita|chiesti $chiesti core, $con con la memoria di $parole parole|contati [array size core] core, $trovati con la memoria, $tutte URAM"
  puts "FNX|taglia_limiti|da questo conto non si vedono i lati (4 x 2 e 2 x 4 sono uguali) e le parole fino a 16.384: li guarda solo prova_design.py --taglia, da lanciare prima di pagare"
  if {[llength $male]} { error "il circuito non ha la taglia chiesta: [join [lrange $male 0 3] {; }]" }
}

# la forma chiesta a lancia.sh è quella di ogni core? L'attributo che la sceglie è un consiglio per Vivado: se fa altro, spazio e clock sono di un altro core
proc forma {} {
  global argv core dove punta ultimo
  lassign [lrange $argv 9 11] coda cassetta stadi
  if {$coda ni {256 512} || $cassetta ni {lut bram} || ![regexp {^([3-9]|1[0-4])$} $stadi]} { error "forma chiesta non passata" }
  set male {}
  foreach k [lsort -integer [array names core]] {
    foreach m {cas xf} { set $m {}; foreach x {bram lut registri uram} { if {[info exists dove($k,$m,$x)]} { lappend $m $x } }; set $m [expr {[llength [set $m]] ? [join [set $m] +] : {assente}}] }
    set posti [expr {[info exists punta($k)] ? 1 << $punta($k) : {?}}]
    set f "coda $posti in $xf, cassetta in $cas, [expr {[info exists ultimo($k)] ? $ultimo($k) + 1 : {?}}] stadi"
    incr quanti($f)
    if {$f ne "coda $coda in lut, cassetta in $cassetta, $stadi stadi"} { lappend male "core $k: $f" }
  }
  set r {}; foreach f [lsort [array names quanti]] { lappend r "$quanti($f) core con $f" }
  puts "FNX|forma_costruita|chiesta: coda $coda in lut, cassetta in $cassetta, $stadi stadi|contati: [join [lrange $r 0 3] {; }]"
  if {[llength $male]} { error "il circuito non ha la forma chiesta, [llength $male] core: [join [lrange $male 0 1] {; }]" }
}

# la corsia chiesta a lancia.sh c'è, con il programma delle sue 8 file nelle URAM? E se non è stata chiesta non c'è niente di suo?
proc corsia_chiesta {} {
  global argv corsia
  set c [lindex $argv 12]
  if {$c ni {0 1}} { error "corsia chiesta non passata" }
  puts "FNX|corsia_costruita|chiesta: $c|contati: $corsia(uram) URAM, $corsia(tutte) registri e memorie"
  if {$c ? $corsia(uram) != 8 : $corsia(tutte)} { error "il circuito non ha la corsia chiesta: [expr {$c ? {deve esserci, con 8 URAM} : {non deve esserci}}], contati $corsia(uram) URAM e $corsia(tutte) registri e memorie" }
}

# del primo core quale porta di ogni URAM legge e quale scrive, e quanti bit di indirizzo non sono fissi. Le proprietà dei piedini sono quelle di
# UG912; una porta che non scrive ha RDB_WR a zero
proc porte {} {
  global celle
  if {![array size celle]} { return }
  foreach c $celle([lindex [lsort -integer [array names celle]] 0]) {
    set r {}
    foreach x {A B} {
      set legge [llength [get_pins -of_objects $c -filter "REF_PIN_NAME =~ DOUT_$x* && IS_CONNECTED"]]
      set scrive [get_property LOGIC_VALUE [get_pins -of_objects $c -filter "REF_PIN_NAME == RDB_WR_$x"]]
      set bit 0
      foreach p [get_pins -of_objects $c -filter "REF_PIN_NAME =~ ADDR_$x*"] { if {[get_property LOGIC_VALUE $p] ni {zero one}} { incr bit } }
      lappend r "porta $x: uscite collegate $legge, RDB_WR $scrive, indirizzo $bit bit"
    }
    puts "FNX|memorie|[corto [get_property NAME $c]]|[join $r {|}]"
  }
}

# il circuito è collegato tutto e senza errori? Prima dell'instradamento, o se non è riuscito, i ritardi dei fili sono stime
proc instradamento {nome} {
  global out circuito
  set circuito "$nome: INSTRADAMENTO NON LETTO, guardare le righe instradamento"
  report_route_status -file $out/instradamento.rpt
  set fd [open $out/instradamento.rpt]; set righe [split [read $fd] "\n"]; close $fd
  foreach r [lrange [lsearch -all -inline $righe {*# of *}] 0 14] { puts "FNX|instradamento|[string trim [regsub -all {(\.\.+|\s)+} $r { }]]" }
  set tutto [string trim [report_route_status -boolean_check ROUTED_FULLY]]
  set rotto [string trim [report_route_status -boolean_check ERRORS_IN_ROUTES]]
  puts "FNX|instradamento|$nome|collegato tutto=$tutto|con errori=$rotto"
  if {$tutto eq "1" && $rotto eq "0"} { set circuito "$nome: collegato tutto" } elseif {$tutto eq "0" || $rotto eq "1"} {
    set circuito "$nome: NON COLLEGATO TUTTO, numeri solo indicativi" }
}

proc regola {nome} {
  global PEGGIO sbagli circuito CHIESTI PASSAGGIO
  # ogni numero dei core si conta al più la frequenza chiesta: quando un percorso la tiene, Vivado smette di migliorarlo
  foreach c {solo_v4 oggi scambio} {
    if {![info exists PEGGIO($c)]} { puts "FNX|regola|$nome|manca la classe $c: il conto non si può fare|errori=$sbagli|$circuito"; return }
    set m [mhz [lindex $PEGGIO($c) 1] [lindex $PEGGIO($c) 0]]
    if {$m eq "?"} { puts "FNX|regola|$nome|clock di $c non letto|errori=$sbagli|$circuito"; return }
    set v($c) [expr {min($CHIESTI, $m)}]
  }
  set comune [expr {min($v(oggi), $v(scambio))}]
  # la porta dell'host non entra nei conti (è uguale in tutte le strade), ma la v4 costruita va al più così: regola.py lo dice
  set host ?
  if {[info exists PEGGIO(host)]} { set host [mhz [lindex $PEGGIO(host) 1] [lindex $PEGGIO(host) 0]] }
  if {$host ne "?"} { set host [format %.1f [expr {min($CHIESTI, $host)}]] }
  # le memorie nelle URAM: fuori dalla regola, perché la B non le ha uguali, ma un clock che le tiene ferme vale per tutto il circuito
  set mem ?
  if {[info exists PEGGIO(memoria)]} { set mem [mhz [lindex $PEGGIO(memoria) 1] [lindex $PEGGIO(memoria) 0]] }
  if {$mem ne "?"} { set mem [format %.1f [expr {min($CHIESTI, $mem)}]] }
  # il lato di AWS deve tenere 250: non entra nei conti, ma se non li tiene il circuito non si può usare
  set aws ?
  # il percorso peggiore può essere della shell, con un limite di mezzo periodo o di due: conta quanto manca, in proporzione al suo limite.
  # Se manca anche solo un millesimo di ns non sono 250
  if {[info exists PEGGIO(aws)] && [string is double -strict [lindex $PEGGIO(aws) 0]]} {
    lassign $PEGGIO(aws) sl req
    if {$sl >= 0} { set aws 250.0 } elseif {[string is double -strict $req] && $req > 0} { set aws [format %.1f [expr {min(249.9, 250.0 * $req / ($req - $sl))}]] }
  }
  puts [format "FNX|regola|%s|clock=%.1f|S=%.1f|oggi=%.1f|scambio=%.1f|memoria=%s|host=%s|aws=%s|passaggio=%s|conto_pezzi=%.2f%%|conto_severo=%.2f%%|errori=%d|%s" $nome $CHIESTI $v(solo_v4) $v(oggi) $v(scambio) $mem $host $aws $PASSAGGIO \
    [expr {100.0 * min($v(solo_v4), $comune) / $comune}] [expr {100.0 * $v(solo_v4) / $v(oggi)}] $sbagli $circuito]
}

# 4. tempi e risorse per pezzo sull'ultimo DCP che si apre (come fase3/aws/rapporti.tcl)
set sbagli 0
set fatto 0
foreach nome {post_route post_route.VIOLATED post_phys_opt post_place} {
  if {![file exists [dcp $nome]]} { continue }
  if {![apri $nome]} { continue }
  puts "FNX|tempi|$nome"
  if {[catch {instradamento $nome} e]} { errore instradamento $e }
  if {[catch { report_timing_summary -max_paths 10 -file $out/tempi.rpt } e]} { avviso tempi.rpt $e }
  if {[catch { report_utilization -hierarchical -file $out/util_pezzi.rpt } e]} { avviso util_pezzi $e }
  if {[catch {
    foreach tipo {setup hold} {
      set p [get_timing_paths -max_paths 1 -nworst 1 -$tipo]
      if {[llength $p]} { puts "FNX|tempi_tutto|$tipo|gruppo=[get_property GROUP $p]|slack_ns=[get_property SLACK $p]" }
    }
  } e]} { avviso tempi_tutto $e }
  set PASSAGGIO ?
  if {[catch passaggio e]} { errore passaggio $e }
  foreach {clk cosa} {clk_main_a0 lato_aws clk_core generale} {
    if {[catch {
      set c [get_clocks -quiet $clk]
      if {![llength $c]} { error "clock assente, clock: [join [lrange [get_clocks -quiet] 0 15] ,]" }
      $cosa $c
    } e]} { errore $clk $e }
  }
  if {[catch {regola {dai 20.000 arrivi peggiori}} e]} { errore regola $e }
  if {[catch per_pezzi e]} { errore per_pezzi $e }
  if {[catch memorie e]} { errore memorie $e }
  if {[catch taglia e]} { errore taglia $e }
  if {[catch forma e]} { errore forma $e }
  if {[catch corsia_chiesta e]} { errore corsia $e }
  if {[catch porte e]} { avviso porte $e }
  if {[catch {regola finale} e]} { errore regola $e }
  chiudi
  set fatto 1
  break
}
if {!$fatto} { puts "FNX|tempi|nessun DCP dopo il collegamento si apre" }
puts "FNX|rapporti_fine"
