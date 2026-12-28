"""Prova di rapporti.tcl senza Vivado (PIANO-sintesi-v4.md §3.4): Tcl vero, comandi di Vivado finti, nomi dei registri veri.

1. Yosys legge il top intero (2 x 2 core, L 14), dagli stessi file che la macchina scarica più quelli finti di AWS, e dà l'elenco di tutti i registri e di
   tutte le memorie. Ognuno deve finire in un pezzo, nessuno in "altro": quello atteso è in una tabella scritta qui a mano, segnale per segnale, che non usa le espressioni di rapporti.tcl. Un
   segnale nuovo nel codice che non è nella tabella è un errore. Si provano anche i nomi che Vivado può dare (FSM_, _rep, _srl,
   memorie fatte di LUT, blocchi generate).
2. Un Vivado finto con migliaia di percorsi a caso fra quei registri: S, C, i peggiori di ogni pezzo e i conti devono essere
   quelli ricalcolati qui. Il finto si comporta come UG835 e UG894: con -quiet un errore non si vede, e una raccolta di più di 500
   oggetti non si può trasformare in lista. Poi i casi storti: DCP mancanti, una ricerca che fallisce, un registro sconosciuto, un gruppo
   sbagliato, il tempo che finisce a metà.
3. I due clock: i core a 200 MHz, lo scambio e la shell (che nella rete di Yosys non c'è: celle scritte a mano) a 250, il passaggio metà e metà. Un percorso sul
   clock di AWS cambia solo aws=, uno da un clock all'altro niente. Il controllo del passaggio qui è finto: quello vero lo provano cl-v4-clock/aws/try_constraints.py e prova_clock.py.
4. Il conto dei core e delle URAM, anche con un core o una memoria in meno, e il confronto con la taglia chiesta: diversa è un errore. Lo stesso per
   la forma: la cassetta e la coda di ogni core, anche con un core solo fatto in un altro modo; la corsia: chiesta e non costruita, costruita e non chiesta, a metà.
5. Le stesse prove con rapporti.tcl rotto apposta (GUASTI): devono fallire tutte.

Uso: python3 prova_rapporti.py
"""
import collections
import json
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile
import zlib
from concurrent.futures import ThreadPoolExecutor

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(QUI))
sys.path.insert(0, QUI)
import fai_aws  # noqa: E402
import make_clock  # noqa: E402
import regola  # noqa: E402

RADICE = os.path.normpath(os.path.join(QUI, '..', '..', '..', '..'))
YOSYS = os.environ.get('FNX_YOSYS', '/home/claude/strumenti/venv-yosys/bin/yowasp-yosys')
TCLSH = os.environ.get('FNX_TCLSH', '/home/claude/strumenti/inst-tcl/bin/tclsh8.6')
AWS = os.environ.get('AWS_FPGA_CL', '/home/claude/ext/aws-fpga-f3')
CL, PREF = 'WRAPPER/CL/', 'WRAPPER/CL/u_fnx/'
STUB_MMCM = os.path.join(RADICE, 'lab/rtl-fpga/cl-v4-clock/bench/netlist_stubs.sv')      # the generator of the clock is a primitive of the chip
CHIESTI = 200                                                   # MHz of the cores; the clock of AWS is at 250
TCL = os.path.join(QUI, 'rapporti.tcl')

# modulo -> pezzo, oppure {segnale: pezzo}. st_*[3], o [2] con 3 e 4 stadi (la fine della ALU), è a parte: vedi atteso()
CORE = {'im': 'programma', **dict.fromkeys('im_q im_primo im_ultimo im_vq pc c_n c_testa c_coda coda testa testa_v resto par finito'.split(), 'emissione'),
        **dict.fromkeys('s1_v s1_op s1_par s1_rd s1_imm s1_k s1_k2 s1_lo s1_w s1_f s1_base s1_core s2_v s2_op s2_rd s2_imm s2_k s2_k2 s2_lo s2_w s2_f s2_base s2_core v0 v1 v2 v3 mem_v st_t st_chi st_rd st_val'.split(), 'stadi'),
        **dict.fromkeys('s1_to_lane s2_to_lane lane_v lane_port'.split(), 'corsia'),
        **dict.fromkeys('mem mem_riga mem_quarto mem_oltre'.split(), 'memoria'), **dict.fromkeys('cas cas_q cas_v'.split(), 'cassetta'),
        **dict.fromkeys('xf x_w x_r x_testa'.split(), 'coda'), **dict.fromkeys('inj_v inj_dst inj_rd inj_val'.split(), 'rete'),
        **dict.fromkeys('q_sp q_cas q_ctl plen rd_doppi'.split(), 'porta')}
MACCHINA = {**dict.fromkeys('vcpl maschera corsa n_vcycle fermi ha_fermata n_agenda n_passi n_stato rnd k_rnd q_max q_ack q_macch q_reg'.split(), 'porta'),
            **dict.fromkeys('err e_core e_riga r_rst'.split(), 'errori'), **dict.fromkeys('k_attivo k_prep_inizio k_prep_fine'.split(), 'stato'),
            **dict.fromkeys('k_av k_fine k_j0'.split(), 'passo'), **dict.fromkeys('l_attivo l_prep_inizio l_prep_fine l_av l_fine e_first e_lane'.split(), 'corsia'), 'd_lane': 'ponte',
            **dict.fromkeys('d_req d_we d_avvio d_core d_addr d_wd r_req r_we r_avvio r_addr r_wd r_letto r_rd a_reg b_reg a_ack b_ack b_riga h_ack h_rd'.split(), 'ponte')}
TABELLA = {'fnx_cl_f2': 'ponte', 'fnx_cl': 'ponte', 'fnx_macchina': dict.fromkeys('n_req n_we n_addr n_wd m_rst'.split(), 'ponte'),
           **dict.fromkeys('exchange_shell exchange_skid exchange_ocl_tap fnxs_exchange fnxs_send fnxs_receive'.split(), 'exchange'),
           **dict.fromkeys('fnxk_crossing fnxk_control fnxk_flush fnxk_fifo fnxk_cross fnxk_level_in'.split(), 'passaggio'), 'fnx4_macchina': MACCHINA, 'fnx4_core': CORE, 'fnx4_alu': 'alu',
           'fnx4_passo': collections.defaultdict(lambda: 'passo', stato='stato', pcnt='stato', attivo='stato', quasi='stato'), 'fnx4_raccolta': 'raccolta', 'fnx4_consegna': 'consegna',
           'fnx5_lane': collections.defaultdict(lambda: 'corsia', im='programma'), 'fnx5_to_lane': 'corsia', 'fnx5_from_lane': 'corsia',
           'fnx_nodo': 'rete', 'rf_diviso_rete256_lutram': 'banco', 'copia_bram_256': 'banco', 'copia_lr_256': 'banco'}
DA_V4, A_V4 = {'passo', 'cassetta', 'coda', 'corsia', 'altro'}, {'stato', 'passo', 'emissione', 'cassetta', 'coda', 'corsia', 'altro'}
CONTANO = ('solo_v4', 'oggi', 'scambio')
COME_OGGI = {'banco', 'alu', 'stadi', 'rete', 'errori'}
MEMORIE = ('memoria', 'programma')
# la shell di AWS, che nella rete di Yosys non c'è: tutto quello che non sta in CL, e il blocco SH_DDR che il top contiene
SHELL = ('WRAPPER/IO_SHIM/sh_ocl/awaddr_q_reg[3]', 'WRAPPER/IO_SHIM/u_exchange_like/x_reg', 'static_sh/SH/pcie/x_reg[1]', 'WRAPPER/CL/SH_DDR/ddr/x_reg[2]_rep', 'static_sh/u_clock/x_reg', 'boot_reg')
# rapporti.tcl rotto apposta: (che cosa, testo, testo rotto)
GUASTI = (('lo scambio non è un pezzo', '  if {[regexp {^(?:.*/)?u_exchange/} $nome]} { return exchange }\n', ''),
          ('il programma non è un pezzo', '  programma "$CORE[reg im]" \\\n', ''),
          ('la shell fra i nomi sconosciuti', '  return shell\n', '  return altro\n'),
          ('SH_DDR come se fosse nostro', ' && ![string match SH_DDR/* $n]', ''),
          ('la memoria pesa sulla v4', '{ return memoria }', '{ return solo_v4 }'),
          ('il numero della memoria non esce', 'set mem [mhz ', 'set mem ? ;# [mhz '),
          ('il passaggio non è un pezzo', '  if {[regexp {^(?:.*/)?CL/(?:u_crossing|u_clock)/} $nome]} { return passaggio }\n', ''),
          ('il passaggio tutto al clock dei core', ' && [get_clocks -quiet -of_objects $c] ne $::fnxk_clock', ' && 0'),
          ('il passaggio tutto al clock di AWS', ' && [get_clocks -quiet -of_objects $c] ne $::fnxk_clock', ''),
          ('i percorsi fra i due clock nel conto', '-max_paths 20000 -nworst 1 -setup -from $clk -to $clk', '-max_paths 20000 -nworst 1 -setup -to $clk'),
          ('il clock di AWS non si guarda', 'clk_main_a0 lato_aws ', ''),
          ('il clock di AWS è quello dei core', 'clk_main_a0 lato_aws ', '$fnxk_clock lato_aws '),
          ('il clock dei core è quello della shell con il nome di prima', '$fnxk_clock generale', 'clk_core generale'),
          ('il limite del clock di AWS è sempre un periodo', 'min(249.9, 250.0 * $req / ($req - $sl))', 'min(250.0, 1000.0 / ($req - $sl))'),
          ('un limite di due periodi rispettato conta come lento', 'if {$sl >= 0} { set aws 250.0 } elseif', 'if'),
          ('un millesimo di ns che manca si perde', 'min(249.9, 250.0', 'min(250.0, 250.0'),
          ('i core si contano fino a 250', 'min($CHIESTI, $m)', 'min(250.0, $m)'),
          ("l'host si conta fino a 250", 'min($CHIESTI, $host)', 'min(250.0, $host)'),
          ('i vincoli sbagliati non sono un errore', '  if {[llength $male]} { error "il passaggio', '  if {0} { error "il passaggio'),
          ('un ritardo del passaggio non si dice', '[llength $tardi] ? "lento"', '0 ? "lento"'),
          ('il passaggio di un circuito solo piazzato', '  if {![string match post_route* $circuito]} { return }\n', ''),
          ('i percorsi delle URAM non si cercano', 'REF_NAME =~ SRL* || REF_NAME =~ URAM*}', 'REF_NAME =~ SRL*}'),
          ('una URAM per pezzo, comunque', 'incr uram($k,$p)', 'set uram($k,$p) 1'),
          ('i core sono sempre quelli chiesti', '|core contati=[array size core]', '|core contati=4'),
          ('la taglia costruita copiata dal comando', '|contati [array size core] core, $trovati con', '|contati $chiesti core, $con con'),
          ('una taglia diversa non è un errore', '  if {[llength $male]} { error "il circuito non ha la taglia', '  if {0} { error "il circuito non ha la taglia'),
          ('un core in più o in meno va bene', '$c != ($k < $chiesti)', '0'),
          ('ogni core con le stesse memorie', '($m >> $k) & 1 ? $dati : 0', '$d'),
          ('una URAM di dati, comunque', 'max(1, $parole / 16384)', '1'),
          ('la forma costruita copiata dal comando', '|contati: [join [lrange $r 0 3] {; }]"', '|contati: [array size core] core con coda $coda in lut, cassetta in $cassetta"'),
          ('una forma diversa non è un errore', '  if {[llength $male]} { error "il circuito non ha la forma', '  if {0} { error "il circuito non ha la forma'),
          ('la forma del primo core vale per tutti', 'info exists dove($k,$m,$x)', 'info exists dove(0,$m,$x)'),
          ('la coda del primo core vale per tutti', '[info exists punta($k)] ? 1 << $punta($k)', '[info exists punta(0)] ? 1 << $punta(0)'),
          ('gli stadi copiati dal comando', '[info exists ultimo($k)] ? $ultimo($k) + 1', '1 ? $stadi'),
          ('gli stadi del primo core valgono per tutti', '[info exists ultimo($k)] ? $ultimo($k) + 1', '[info exists ultimo(0)] ? $ultimo(0) + 1'),
          ('uno stadio in meno', '$ultimo($k) + 1', '$ultimo($k)'),
          ('gli stadi dal primo registro che si trova', ' || $b > $ultimo($k))', ')'),
          ('un bit in meno nella coda', '1 << $punta($k)', '2 << $punta($k)'),
          ('di una memoria mista si vede un pezzo solo', '{ lappend $m $x } }', '{ set $m $x } }'),
          ('una Block RAM contata come LUT', 'RAMB* { return bram }', 'RAMB* { return lut }'),
          ('la corsia non è un pezzo', '  corsia    {u_m4/g_lane\\..*} \\\n', ''),
          ('la corsia non pesa sulla v4', 'set DA_V4 {passo cassetta coda corsia altro}', 'set DA_V4 {passo cassetta coda altro}'),
          ('nella corsia non arriva niente', 'set A_V4 {stato passo emissione cassetta coda corsia altro}', 'set A_V4 {stato passo emissione cassetta coda altro}'),
          ('la corsia non si cerca', 'cassetta coda corsia raccolta consegna', 'cassetta coda raccolta consegna'),
          ('una corsia diversa non è un errore', '  if {$c ? $corsia(uram) != 8 : $corsia(tutte)} { error', '  if {0} { error'),
          ('una corsia non chiesta va bene', '!= 8 : $corsia(tutte)}', '!= 8 : 0}'),
          ('una URAM della corsia in meno va bene', '$corsia(uram) != 8 :', '!$corsia(uram) :'),
          ('la corsia copiata dal comando', '|contati: $corsia(uram) URAM', '|contati: [expr {8 * $c}] URAM'),
          ('la fine della ALU sempre allo stadio 2', 'in {3 4} ? 2 : 3', 'in {3 4} ? 2 : 2'),
          ('la fine della ALU sempre allo stadio 3', 'in {3 4} ? 2 : 3', 'in {3 4} ? 3 : 3'),
          ('la maschera letta al contrario', '($m >> $k) & 1 ?', '($m >> ($chiesti - 1 - $k)) & 1 ?'))


def atteso(modulo, segnale, indice=None):
    if modulo == 'fnx4_core' and segnale.startswith('st_') and indice == 3:      # la fine della ALU, da 5 stadi in su: tempi_yosys.py lo chiede per la CL di oggi, che ne ha 14
        return 'alu'
    t = TABELLA[modulo]
    return t if isinstance(t, str) else t[segnale]


def clock(cella):
    """il clock di una cella: del passaggio metà e metà, a caso ma sempre uguale; rapporti.tcl lo chiede a Vivado"""
    core = zlib.crc32(cella.encode()) & 1 if '/u_crossing/' in cella else '/u_fnx/' in cella
    return make_clock.CLOCK if core else 'clk_main_a0'


def fra(percorsi, quale):
    """i percorsi che partono e arrivano su quel clock"""
    return [x for x in percorsi if {clock(x[0].rpartition('/')[0]), clock(x[1].rpartition('/')[0])} == {quale}]


def classe(da, a):
    if 'shell' in (da, a) or da == 'ponte' or a in ('ponte', 'porta'):
        return 'host'
    if da in MEMORIE or a in MEMORIE:
        return 'memoria'
    if a == 'errori' and da in ('stato', 'emissione', 'stadi'):
        return 'solo_v4'
    if da in DA_V4 or a in A_V4:
        return 'solo_v4'
    return 'oggi' if a in COME_OGGI and da in COME_OGGI | {'stato', 'emissione'} else 'scambio'


def registri():
    """[(nome come lo scrive Vivado, modulo, segnale)] di tutti i registri e di tutte le memorie."""
    with tempfile.TemporaryDirectory() as t:
        file = [os.path.join(RADICE, f) for f in fai_aws.FILE if '/aws/' not in f]
        for f in [*file, *(os.path.join(AWS, x) for x in ('hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv', 'hdk/common/shell_stable/design/interfaces/cl_ports.vh',
                                                         'hdk/cl/examples/CL_TEMPLATE/design/cl_id_defines.vh')), STUB_MMCM]:
            shutil.copy(f, t)
        r = subprocess.run([YOSYS, '-Q', '-T', '-p', 'read_slang --threads 1 --keep-hierarchy --top fnx_cl_f2 -GNX=2 -GNY=2 -GLANE=1 sh_ddr.stub.sv netlist_stubs.sv '
                            + ' '.join(os.path.basename(f) for f in file if f.endswith(('.sv', '.v'))) + '; proc; write_json a.json'], cwd=t, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(r.stdout[-2000:] + r.stderr[-2000:])
        moduli = json.load(open(os.path.join(t, 'a.json')))['modules']
    out = []
    for m, x in moduli.items():
        nome, _, dove = m.partition('$')
        # "fnx_cl.u_m.u_m4.g_core[0].u_core" -> "u_m/u_m4/g_core[0].u_core/": un blocco generate non apre un livello
        strada = re.sub(r'(^|/)(u_\w+|c[pn]\d)\.', r'\1\2/', dove.removeprefix('fnx_cl_f2').lstrip('.') + '.') if dove else ''
        while (nuova := re.sub(r'([/.])(u_\w+|c[pn]\d)\.', r'\1\2/', strada)) != strada:
            strada = nuova
        visti = set()
        for k, c in x['cells'].items():
            if 'memwr' in c['type']:
                visti.add(c['parameters']['MEMID'].lstrip('\\'))
            elif 'dff' in c['type'] or 'latch' in c['type']:
                assert k.startswith('$driver$'), f'{m}: registro senza nome {k}'
                visti.add(k.removeprefix('$driver$'))
        for s in sorted(visti):                                 # "g_mem.mem_q": anche il nome del blocco generate
            out.append((CL + strada + s, nome, s.split('.')[-1]))
    return out


def celle(regs):
    """{nome della cella: pezzo}: per ogni registro qualcuno dei nomi che Vivado può dargli."""
    out = {}
    for n, modulo, s in regs:
        p = atteso(modulo, s)
        for coda in ('_reg', '_reg[3]', '_reg[0]_rep__1', '_reg[1]_srl2', '_reg_0_63_0_7', '_reg_bram_0', '_reg[5]_inv', '_reg[4][7]'):
            out[n + coda] = p
        if modulo in ('fnx4_core', 'fnx5_lane') and s in ('im', 'mem'):
            out[n + '_reg_uram_0'] = p
        if s in ('stato', 'p_stato', 'fase'):
            capo, _, ultimo = n.rpartition('/')
            for f in ('FSM_onehot_', 'FSM_sequential_'):
                out[f'{capo}/{f}{ultimo}_reg[1]'] = p
        if modulo == 'fnx4_core' and s.startswith('st_'):
            capo = n.removesuffix(s)
            del out[n + '_reg[5]_inv'], out[n + '_reg[3]']      # these cores have 5 stages: the last number is what the report counts, and 3 is the end of the ALU
            out |= {f'{capo}{s}_reg[3][1]': 'alu', f'{capo}{s}_reg[3][0]_rep': 'alu', f'{capo}g_st[4].{s}_reg[4][1]': 'stadi', f'{capo}{s}_reg[4][2]': 'stadi'}
    return out | dict.fromkeys(SHELL, 'shell')


def piu_stadi(regs):
    """i nomi degli stadi di un core che ne ha 14: il primo è scritto così nella sintesi del 24/12"""
    return {n.removesuffix(s) + f'g_st[{k}].{s}_reg[{k}][10]{coda}': 'stadi' for n, m, s in regs if m == 'fnx4_core' and s.startswith('st_') for k, coda in ((12, '_srl10'), (13, '__0'), (13, ''))}


def tipi(pezzo, r, urams=1):
    """{cella: tipo}: a caso, ma ogni core ha nelle URAM il programma (una) e i dati (`urams`), come li fa Vivado; la cassetta e la coda, da 256 posti, nelle LUT"""
    out = {n: r.choice(['FDRE', 'FDSE', 'RAMB36E2', 'RAMD64E', 'RAM64M8', 'SRL16E']) for n in pezzo}
    for n in list(out):
        if m := re.fullmatch(r'(.*/)((?:g_slot\[\d+\]\.)?im|g_mem\.mem|mem)_reg_bram_0', n):
            del out[n]
            out |= {f'{m[1]}{m[2]}_reg_uram_{k}': 'URAM288' for k in range(urams if 'mem' in m[2] else 1)}
        elif re.search(r'/(cas|xf)_reg', n):
            out[n] = r.choice(['RAMD64E', 'RAM64M8'])
        elif m := re.fullmatch(r'(.*/x_w)_reg', n):
            out |= {f'{m[1]}_reg[{k}]': 'FDRE' for k in range(9)}
    return out


STUB = r'''
proc version {args} { return "v2025.2 (finto)" }
proc open_checkpoint {f} { set fd [open $f]; set c [read $fd]; close $fd; if {[string match *ROTTO* $c]} { error "checkpoint finto rotto" } }
proc close_design {} {}
proc close_project {} {}
proc set_param {n v} { if {$n ne "tcl.collectionResultDisplayLimit"} { error "parametro $n" }; set ::LIMITE $v }
set LIMITE 500
rename concat concat_vero
proc concat {args} { foreach a $args { if {[llength $a] > 500 && $::LIMITE != 0} { error "\[Common 17-736\] raccolta di [llength $a] oggetti" } }; return [concat_vero {*}$args] }
proc get_pblocks {args} { return pblock_CL }
proc get_clocks {args} { if {$::GUASTO eq {clock}} { error finto }; if {$::GUASTO eq {no clock}} { return {} }
  if {[set i [lsearch $args -of_objects]] >= 0} { return [dict get $::CLK [lindex $args $i+1]] }; return [lindex $args end] }
rename source source_vero
proc source {f} { if {[file tail $f] ne {check_crossings.tcl}} { return [uplevel 1 [list source_vero $f]] }
  if {![file exists $f]} { error "manca $f" }
  set fd [open $f]; set testo [read $fd]; close $fd              ;# the name of the clock is the one written there
  if {![regexp -line {^set fnxk_clock (\S+)} $testo -> ::fnxk_clock]} { error "manca fnxk_clock" }
  proc fnxk_check {mhz} { if {$mhz != 200} { return "chiesti<$mhz>" }; return $::MALE }; proc fnxk_late {} { return $::TARDI } }
proc report_utilization {args} { set fd [open [lindex $args end] w]; puts $fd "| finto |"; close $fd }
proc report_timing_summary {args} { if {$::GUASTO eq {tempi}} { error finto }; set fd [open [lindex $args end] w]; puts $fd finto; close $fd }
proc get_cells {args} { global REF
  if {[lsearch $args -quiet] >= 0} { error "get_cells con -quiet: un errore non si vedrebbe" }
  set tipi {}; foreach x [split [string map {|| @} [lindex $args [expr {[lsearch $args -filter] + 1}]]] @] { lappend tipi [lindex $x 2] }
  set r {}; foreach {n ref} $REF { foreach t $tipi { if {[string match $t $ref]} { lappend r $n; break } } }; return $r }
proc report_route_status {args} { global STRADE
  if {$STRADE eq "errore"} { error "stato finto non letto" }
  if {[set i [lsearch $args -file]] >= 0} { set fd [open [lindex $args $i+1] w]; puts $fd "   # of routable nets..................... :      37433 :"; close $fd; return }
  return [lindex $STRADE [lsearch {ROUTED_FULLY ERRORS_IN_ROUTES} [lindex $args end]]] }
proc get_pins {args} { if {$::GUASTO eq {pins}} { error finto }; lassign $args - c - f
  # la porta A legge e la B scrive
  if {[string match {REF_PIN_NAME =~ DOUT_A\* && IS_CONNECTED} $f]} { return {p1 p2 p3} }; if {[string match {REF_PIN_NAME == RDB_WR_?} $f]} { return "$c/[lindex $f 2]" }
  if {$f eq {REF_PIN_NAME =~ ADDR_A*}} { return "$c/ADDR_A\[0\] $c/ADDR_A\[1\] $c/ADDR_A\[2\]" }; return {} }
proc get_property {p o} { global ORD REF
  if {$p eq "NAME"} { return $o }
  if {$p eq "REF_NAME"} { return [dict get $REF $o] }
  if {$p eq "LOGIC_VALUE"} { return [expr {[string match */RDB_WR_A $o] || [string match {*ADDR_A\[2\]} $o] ? "zero" : "unknown"}] }
  set k [lsearch {STARTPOINT_PIN ENDPOINT_PIN SLACK REQUIREMENT} $p]
  set r {}
  foreach x $o { if {$k >= 0} { lappend r [lindex $ORD [string range $x 1 end] $k] } else { lappend r 7 } }
  if {[llength $o] == 1} { return [lindex $r 0] }; return $r }
# ORD: percorsi {piedino_da piedino_a slack richiesto} dal peggiore al migliore
proc get_timing_paths {args} { global ORD GUASTO TEMPO
  if {[incr ::chiamate] > $TEMPO} { puts "tempo finito"; exit 0 }
  if {[lsearch $args -hold] >= 0} { if {[lsearch $args -to] >= 0} { error "hold al posto di setup" }; return {} }
  if {[lsearch $args -setup] < 0} { error "manca -setup" }
  set max [lindex $args [expr {[lsearch $args -max_paths] + 1}]]
  set da {}; set a {}
  set clk {}
  if {[set i [lsearch $args -to]] >= 0 && [lindex $args $i+1] in {fnx_core_clk clk_main_a0}} { set clk [lindex $args $i+1]; set da_clk [expr {[lsearch $args -from] >= 0 ? [lindex $args $i-1] : {}}]
  } elseif {[set i [lsearch $args -from]] >= 0} { foreach c [lindex $args $i+1] { dict set da $c 1 }; foreach c [lindex $args $i+3] { dict set a $c 1 } }
  if {$GUASTO ne "" && [dict size $a] && [string match $GUASTO [lindex [dict keys $a] 0]]} {
    if {[lsearch $args -quiet] >= 0} { return {} }; error "ricerca finta fallita" }
  set r {}; set n 0
  foreach p $ORD { lassign $p x y
    set y2 [file dirname $y]
    if {$clk ne {} && ([dict get $::CLK $y2] ne $clk || $da_clk ni [list {} [dict get $::CLK [file dirname $x]]])} { incr n; continue }
    if {[dict size $da] && !([dict exists $da [file dirname $x]] && [dict exists $a $y2])} { incr n; continue }
    if {![info exists visto($y2)]} { set visto($y2) 1; lappend r p$n; if {[llength $r] >= $max} break }
    incr n }
  return $r }
'''


def corri(cell, percorsi, dcp=('post_synth', 'post_opt', 'post_route'), guasto='', rotti=(), tempo=99999, strade='1 0', tcl=TCL, taglia='2 2 16384 f', forma='256 lut 5 1', male=(), tardi=(), richiesto=None):
    """rapporti.tcl con quei percorsi: le righe FNX. `taglia`: quella chiesta a lancia.sh, core in x, core in y, parole, maschera. `forma`: posti nella coda, dove sta la cassetta, stadi, e la corsia. `male`, `tardi`: quello che dice il controllo del passaggio. `richiesto`: il limite dei
    percorsi del clock di AWS, se non è 4 ns"""
    with tempfile.TemporaryDirectory() as t:
        for d in dcp:
            with open(os.path.join(t, f'fnx_cl_f2.fnx.{d}.dcp'), 'w') as f:
                f.write('ROTTO' if d in rotti else 'x')
        with open(os.path.join(t, 'avvio.tcl'), 'w') as f:
            core = set(fra(percorsi, make_clock.CLOCK))
            graffe = lambda x: '{' + x + '}'
            f.write(STUB + f'set TEMPO {tempo}\nset GUASTO {graffe(guasto)}\nset STRADE {graffe(strade)}\nset REF {{\n' + '\n'.join(f'{graffe(n)} {r}' for n, r in cell.items()) + '\n}\nset CLK {\n'
                    + '\n'.join(f'{graffe(n)} {clock(n)}' for n in {*cell, *(x.rpartition('/')[0] for p in percorsi for x in p[:2])}) + '\n}\nset ORD {\n'
                    + '\n'.join('{' + f'{graffe(a)} {graffe(b)} {s:.3f} {5 if (a, b, s) in core else richiesto or 4:.3f}' + '}' for a, b, s in sorted(percorsi, key=lambda x: x[2])) + '\n}\n'
                    + f'set MALE [list {" ".join(map(graffe, male))}]\nset TARDI [list {" ".join(map(graffe, tardi))}]\n'
                    + f'set argv [list {t} fnx_cl_f2 fnx {t}/uscita {taglia} {CHIESTI} {forma}]\nsource {tcl}\n')
        r = subprocess.run([TCLSH, os.path.join(t, 'avvio.tcl')], capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(r.stdout[-1500:] + r.stderr[-1500:])
        righe = r.stdout.splitlines()
        assert tempo < 99999 or righe[-1] == 'FNX|rapporti_fine'
        righe = [x for x in righe if x != 'tempo finito']
        assert all(x.startswith('FNX|') and len(x) <= 300 for x in righe), r.stdout[-1500:]
        return righe


def mhz(slack, periodo=1000 / CHIESTI):
    return 1000 / (periodo - slack)


def controlla(righe, pezzo, percorsi, falliti=(), circuito='post_route: collegato tutto'):
    """rifà i conti dai percorsi e li confronta con le righe."""
    r1 = lambda x: f'{x:.1f}'
    aws = min((s for _a, _b, s in fra(percorsi, 'clk_main_a0')), default=None)
    percorsi = fra(percorsi, make_clock.CLOCK)
    peggio = {}
    for a, b, s in percorsi:
        da, arr = pezzo[a.rpartition('/')[0]], pezzo[b.rpartition('/')[0]]
        c = classe(da, arr)
        for k in ((c, arr), (c,)):
            peggio[k] = min(peggio.get(k, 99), s)
    arrivi, primi = {}, {}                                      # l'altra strada vede di ogni arrivo solo il percorso peggiore
    for a, b, s in sorted(percorsi, key=lambda x: x[2]):
        da, arr = pezzo[a.rpartition('/')[0]], pezzo[b.rpartition('/')[0]]
        arrivi.setdefault(b, (classe(da, arr), s))
    for c, s in arrivi.values():
        primi[c] = min(primi.get(c, 99), s)
    for (c, *arr), s in peggio.items():
        if arr and c in (*CONTANO, 'memoria') and arr[0] not in falliti:
            riga = [x for x in righe if x.startswith(f'FNX|percorso|{c} -> {arr[0]}|')]
            assert len(riga) == 1 and f'slack_ns={s:.3f}|' in riga[0] and f'|mhz={r1(mhz(s))}|' in riga[0], (c, arr, s, riga)
        if not arr and c in primi:
            riga = [x for x in righe if x.startswith(f'FNX|generale|{c}|')]
            assert len(riga) == 1 and f'slack_ns={primi[c]:.3f}|' in riga[0], (c, primi[c], riga)
    # le tre ricerche dell'host
    gruppi = {'ponte -> macchina': lambda d, a: d == 'ponte' and a != 'ponte', 'macchina -> ponte e porta': lambda d, a: d != 'ponte' and a in ('ponte', 'porta'),
              'dentro il ponte': lambda d, a: d == a == 'ponte'}
    for nome, vale in gruppi.items():
        v = [s for a, b, s in percorsi if vale(pezzo[a.rpartition('/')[0]], pezzo[b.rpartition('/')[0]])]
        riga = [x for x in righe if x.startswith(f'FNX|percorso|host {nome}|')]
        assert falliti or not v or len(riga) == 1 and f'slack_ns={min(v):.3f}|' in riga[0], (nome, v and min(v), riga)
    regola = [x for x in righe if x.startswith('FNX|regola|')]
    assert [x.split('|')[2] for x in regola] == ['dai 20.000 arrivi peggiori', 'finale'], regola
    prima = {c: primi.get(c) for c in CONTANO}
    finale = {c: min([primi.get(c, 99)] + [s for (k, *arr), s in peggio.items() if arr and k == c and arr[0] not in falliti]) for c in CONTANO}
    minore = lambda *x: min((y for y in x if y is not None), default=None)
    host = (primi.get('host'), minore(primi.get('host'), peggio.get(('host',))))
    mem = (primi.get('memoria'), minore(primi.get('memoria'), *(s for (k, *arr), s in peggio.items() if arr and k == 'memoria' and arr[0] not in falliti)))
    for v, h, m, riga in zip((prima, finale), host, mem, regola):
        assert riga.endswith('|' + circuito), (circuito, riga)
        if None in v.values():
            assert 'manca la classe' in riga, riga
            continue
        s, oggi, scambio = (min(CHIESTI, float(r1(mhz(v[c])))) for c in CONTANO)
        c = min(oggi, scambio)
        h, m = ('?' if x is None else f'{min(CHIESTI, float(r1(mhz(x)))):.1f}' for x in (h, m))
        a = f'{min(250, float(r1(mhz(aws, 4)))):.1f}'
        if falliti:                                             # con una ricerca fallita può mancare anche un percorso dell'host
            h = riga.partition('|host=')[2].partition('|')[0]
        vuole = f'|clock={CHIESTI}.0|S={s:.1f}|oggi={oggi:.1f}|scambio={scambio:.1f}|memoria={m}|host={h}|aws={a}|passaggio={'ok' if 'post_route' in circuito else '?'}|conto_pezzi={100 * min(s, c) / c:.2f}%|conto_severo={100 * s / oggi:.2f}%|'
        assert vuole in riga, (vuole, riga)
    return regola[1].removesuffix('|' + circuito)


def ended(lines):
    """how regola.py reads the end of this run, after the filter of raccogli.sh (None: the numbers decide)"""
    with open(os.path.join(QUI, 'raccogli.sh')) as f:
        keep = next(x for x in f if x.startswith('righe() {'))
    with open(os.path.join(QUI, 'sulla_macchina.sh')) as f:
        script = f.read()
    says = script[script.index('dice() {'):script.index('dice "INIZIO|')]
    with tempfile.TemporaryDirectory() as d:
        with open(os.path.join(d, 'log'), 'w') as f:
            f.write('\n'.join([x[:300] for x in lines if x.startswith('FNX|')] + ['FNX|nota|caffè \\ $x "y" \'z\'  doppio', '']))
        env = {**os.environ, 'W': d, 'LOG': f'{d}/log', 'CON': f'{d}/last', 'T0': '0'}
        subprocess.run(['bash', '-c', says + 'fine build=codice_0'], env=env, check=True)
        with open(f'{d}/log') as f, open(f'{d}/last') as g:
            log = f.read()
            assert log.endswith(g.read()) and '|impronta=' in log
        # what a serial console does: other lines in the middle, a prefix, CR at the end, a broken accent
        with open(f'{d}/console-x.txt', 'wb') as f:
            f.write(b'\r\n'.join([b'[   12.3] boot', *(b'[   99.9] ' * (i % 2) + x for i, x in enumerate(log.encode().replace('è'.encode(), b'\xc3').splitlines())), b'login: ']))
        printed = subprocess.run(['bash', '-c', keep + 'righe x'], env=env, capture_output=True, check=True).stdout.decode(errors='replace')
    try:
        verdict = regola.read_run(printed)[0]
        k = len(printed) // 2                                   # one character less, anywhere: refused
        try:
            regola.read_run(printed[:k].rstrip()[:-1] + printed[k:])
        except regola.Unreadable:
            return verdict
        raise AssertionError('a damaged line was accepted')
    except regola.Unreadable:
        return 'unreadable'


def nomi(pezzo, tcl=TCL):
    """ogni nome, cella e piedino, nel pezzo atteso; con 3 e 4 stadi la fine della ALU è lo stadio 2"""
    capo = PREF + 'u_m/u_m4/g_core[1].u_core/'
    for stadi, fine in ((3, 2), (4, 2), (5, 3), (14, 3)):
        nomi_con({f'{capo}{g}st_{s}_reg[{k}][1]': 'alu' if k == fine else 'stadi' for k in (2, 3, 4) for g in ('', f'g_st[{k}].') for s in ('t', 'val')}, tcl, stadi)
    nomi_con(pezzo, tcl, 5)


def nomi_con(pezzo, tcl, stadi):
    with tempfile.NamedTemporaryFile('w', suffix='.tcl') as f:
        f.write('proc version {args} { return finto }\nset argv {/nessuna fnx_cl_f2 fnx /tmp 2 2 16384 f 200 256 lut ' + f'{stadi} 1' + '}\n'
                f'source {tcl}\nforeach n {{' + '\n'.join('{' + n + '}' for n in pezzo) + '} { puts "P [pezzo $n] [pezzo $n/D]" }\n')
        f.flush()
        r = subprocess.run([TCLSH, f.name], capture_output=True, text=True)
    detti = [x.split()[1:] for x in r.stdout.splitlines() if x.startswith('P ')]
    if len(detti) != len(pezzo):
        raise RuntimeError(r.stderr[-1000:])
    male = [(n, p, d) for (n, p), d in zip(pezzo.items(), detti) if d != [p, p]]
    assert not male, male[:5]


def disegno(pezzo, seme, tcl=TCL):
    """un disegno con tre percorsi a caso fra ogni coppia di pezzi: le righe devono tornare con i conti rifatti qui"""
    per = collections.defaultdict(list)
    for n, p in pezzo.items():
        per[p].append(n)
    r = random.Random(seme)
    base = {c: r.uniform(-4, 1) for c in ('host', 'memoria', *CONTANO)}
    percorsi = []
    for a in per:
        for b in per:
            for k in range(3):                                  # delle memorie, una volta su tre proprio una cella URAM
                x, y = (r.choice([n for n in per[p] if '_uram_' in n] if p in MEMORIE and not k else per[p]) for p in (a, b))
                percorsi.append((x + '/C', y + '/D', round(base[classe(a, b)] + r.uniform(0, 3), 3)))
    cell = tipi(pezzo, r)
    cell |= {n: 'RAMB36E2' for n in {x.rpartition('/')[0] for p in percorsi for x in p[:2]} - set(cell)}
    righe = corri(cell, percorsi, tcl=tcl)
    esito = controlla(righe, pezzo, percorsi)
    assert not [x for x in righe if 'errore' in x.split('|')[1] or 'IL GENERALE' in x or 'nota' in x or 'non_riconosciuto' in x], righe
    assert sum(x.startswith('FNX|pezzi|') for x in righe) == 1
    return per, cell, percorsi, righe, esito


def due_clock(pezzo, percorsi, tcl=TCL):
    """un percorso scritto a mano, più lento di tutti: sul clock di AWS cambia aws= e nessun altro numero, da un clock all'altro niente. E quello che dice il controllo del passaggio"""
    cella = {p: next(n for n in pezzo if pezzo[n] == p) for p in ('exchange', 'shell')}
    cella |= {k: next(n for n in pezzo if pezzo[n] == 'passaggio' and '/u_crossing/' in n and clock(n) == k) for k in (make_clock.CLOCK, 'clk_main_a0')}
    numeri = lambda righe: dict(x.split('=') for x in next(r for r in righe if r.startswith('FNX|regola|finale|')).split('|')[3:-1])
    cell = {x.rpartition('/')[0]: 'FDRE' for p in percorsi for x in p[:2] if '_uram_' not in x} | tipi(pezzo, random.Random(2))
    prima = numeri(corri(cell, percorsi, tcl=tcl))
    for da, a in (('exchange', 'shell'), ('shell', 'exchange'), ('shell', 'shell'), ('exchange', 'clk_main_a0'), ('clk_main_a0', make_clock.CLOCK), (make_clock.CLOCK, 'clk_main_a0')):
        righe = corri(cell, percorsi + [(cella[da] + '/C', cella[a] + '/D', -9.0)], tcl=tcl)
        solo_aws = make_clock.CLOCK not in (da, a)
        assert numeri(righe) == prima | ({'aws': f'{mhz(-9.0, 4):.1f}'} if solo_aws else {}), (da, a, prima, numeri(righe))
        assert any(x.startswith('FNX|percorso|aws|') and 'slack_ns=-9.000|' in x for x in righe) == solo_aws, (da, a)
    # a mano: un limite di mezzo periodo o di due, che nella shell di AWS può esserci. Se è rispettato sono 250 MHz, se no manca in proporzione
    for limite, slack, vuole in ((8, 0.05, '250.0'), (4, 0, '250.0'), (2, 0.01, '250.0'), (2, -0.3, '217.4'), (8, -0.8, '227.3'), (4, -0.1, '243.9'), (8, -0.001, '249.9')):
        soli = [p for p in percorsi if 'clk_main_a0' not in map(clock, (x.rpartition('/')[0] for x in p[:2]))]
        righe = corri(cell, soli + [(cella['shell'] + '/C', cella['shell'] + '/D', slack)], tcl=tcl, richiesto=limite)
        assert numeri(righe)['aws'] == vuole, (limite, slack, vuole, numeri(righe))
    tutti = numeri(corri(cell, [(a, b, 0.5) for a, b, _s in percorsi], tcl=tcl))      # tutto più veloce del chiesto: conta il chiesto, 250 per AWS
    assert [tutti[k] for k in ('clock', 'S', 'oggi', 'scambio', 'memoria', 'host', 'aws')] == [f'{CHIESTI}.0'] * 6 + ['250.0'], tutti
    righe = corri(cell, percorsi, tcl=tcl, male=('un filo senza limite', 'x' * 400))
    assert 'FNX|passaggio|sbagliato|un filo senza limite' in righe and numeri(righe) == {**prima, 'passaggio': '?', 'errori': '1'} and ended(righe) == 'unreadable', righe
    righe = corri(cell, percorsi, tcl=tcl, tardi=('un percorso in ritardo',))
    assert 'FNX|passaggio|in ritardo|un percorso in ritardo' in righe and numeri(righe) == {**prima, 'passaggio': 'lento'} and ended(righe) is None, righe
    righe = corri(cell, percorsi, tcl=tcl, dcp=('post_place',), tardi=('una stima',))
    assert numeri(righe)['passaggio'] == '?' and not any('una stima' in x for x in righe), righe


def memorie(pezzo, percorsi, tcl=TCL):
    """i core e le loro URAM contati nel circuito, anche quando ne manca uno"""
    def dice(cell, chiesta='2 2 16384 f'):
        """le righe delle memorie, quella della taglia, e che cosa non va: se qualcosa non va, la riga della regola conta un errore"""
        righe = corri(cell, percorsi, tcl=tcl, taglia=chiesta)
        male = [x.partition('|taglia|')[2] for x in righe if x.startswith('FNX|rapporti_errore|taglia|')]
        finale = next(x for x in righe if x.startswith('FNX|regola|finale|'))
        assert f'|errori={len(male)}|' in finale and ended(righe) == ('unreadable' if male else None), (male, finale)
        return [x.removeprefix('FNX|memorie|') for x in righe if x.startswith('FNX|memorie|')], next((x for x in righe if x.startswith('FNX|taglia_costruita|')), ''), ' '.join(male)
    r = random.Random(1)
    cell = tipi(pezzo, r)
    core = lambda k: f'/g_core[{k}].'
    dati = re.compile(r'(mem)_reg_uram_\d+$')
    porte = 'g_core[0].u_core/im_reg_uram_0|porta A: uscite collegate 3, RDB_WR zero, indirizzo 2 bit|porta B: uscite collegate 0, RDB_WR unknown, indirizzo 0 bit'
    doppi = tipi(pezzo, r, 2)
    senza2 = {n: x for n, x in cell.items() if not (core(2) in n and dati.search(n))}
    tre = {n: x for n, x in cell.items() if core(3) not in n}
    uno, due = '4 core con 2 (programma 1, dati 1)', '1 core con 1 (programma 1, dati 0), 3 core con 2 (programma 1, dati 1)'
    # tutto giusto; 32.768 parole, cioè due URAM di dati; un core in meno; i dati del core 2 non sono nelle URAM; nemmeno il programma del core 1.
    # E di ognuno: la taglia chiesta, i core con la memoria e le URAM che si contano, e che cosa si deve leggere se non è quella chiesta
    casi = ((cell, 4, uno, '0|', '2 2 16384 f', '4 con la memoria, 8', ''),
            (cell, 4, uno, '0|', '4 1 1024 f', '4 con la memoria, 8', ''),
            (doppi, 4, '4 core con 3 (programma 1, dati 2)', '0|', '2 2 32768 f', '4 con la memoria, 12', ''),
            (senza2, 4, due, '1|2', '2 2 16384 b', '3 con la memoria, 7', ''),
            (doppi, 4, '4 core con 3 (programma 1, dati 2)', '0|', '2 2 16384 f', '4 con la memoria, 12', 'core 0: URAM 1+2, attese 1+1; core 1'),
            ({n: x for n, x in doppi.items() if not (core(2) in n and n.endswith('mem_reg_uram_1'))}, 4, '1 core con 2 (programma 1, dati 1), 3 core con 3 (programma 1, dati 2)', '0|',
             '2 2 32768 f', '4 con la memoria, 11', 'chiesta: core 2: URAM 1+1, attese 1+2'),
            (tre, 3, '3 core con 2 (programma 1, dati 1)', '0|', '2 2 16384 f', '3 con la memoria, 6', 'chiesta: core 3 assente'),
            (cell, 4, uno, '0|', '3 1 16384 7', '4 con la memoria, 8', 'chiesta: core 3 in più'),
            (senza2, 4, due, '1|2', '2 2 16384 f', '3 con la memoria, 7', 'chiesta: core 2: URAM 1+0, attese 1+1'),
            (senza2, 4, due, '1|2', '2 2 16384 d', '3 con la memoria, 7', 'chiesta: core 1: URAM 1+1, attese 1+0; core 2: URAM 1+0, attese 1+1'),
            ({n: x for n, x in cell.items() if not (core(1) in n and '/im_reg_uram' in n)}, 4, '1 core con 1 (programma 0, dati 1), 3 core con 2 (programma 1, dati 1)', '0|',
             '2 2 16384 f', '4 con la memoria, 7', 'chiesta: core 1: URAM 0+1, attese 1+1'))
    for c, quanti, urams, senza, chiesta, contate, detto in casi:
        righe, taglia, male = dice(c, chiesta)
        assert righe[:2] == [f'core contati={quanti}|URAM per core: {urams}', f'core senza dati in URAM={senza}'], righe
        assert any(x.endswith(porte) for x in righe[2:]) and all('porta A: ' in x and '|porta B: ' in x for x in righe[2:]), righe
        nx, ny, parole, maschera = chiesta.split()
        assert taglia == f'FNX|taglia_costruita|chiesti {int(nx) * int(ny)} core, {int(maschera, 16).bit_count()} con la memoria di {parole} parole|contati {quanti} core, {contate} URAM', taglia
        assert detto in male and bool(detto) == bool(male), (detto, male)
    assert dice(cell, '2 2 16384 -')[2] == 'taglia chiesta non passata'
    assert ended(corri(cell, percorsi, tcl=tcl, taglia='2 2 16384')) == 'unreadable'       # una misura in meno: anche la frequenza si perde
    n = next(n for n in cell if n.endswith('/x_w_reg'))
    assert any('URAM in un altro pezzo: coda' in x for x in dice({**cell, n: 'URAM288'})[0])


def forme(pezzo, percorsi, tcl=TCL):
    """quanti stadi, dove sta la cassetta e quanti posti ha la coda, di ogni core"""
    cell = tipi(pezzo, random.Random(3))
    di = lambda core, segnale: [n for n in cell if f'/g_core[{core}].' in n and f'/{segnale}_reg' in n]
    bram = lambda *core: {n: 'RAMB18E2' for k in core for n in di(k, 'cas')}
    lunga = lambda *core: {di(k, 'x_w')[0].partition('_reg')[0] + '_reg[9]': 'FDRE' for k in core}
    tutti = range(4)
    giusta = 'coda 256 in lut, cassetta in lut'
    stadio = lambda k, *core: {di(0, 'st_val')[0].replace('g_core[0]', f'g_core[{c}]').partition('st_val_reg')[0] + f'g_st[{k}].st_val_reg[{k}][3]{"_srl10" if k == 12 else ""}': 'SRL16E' if k == 12 else 'FDRE' for c in core}
    senza = lambda *core: {n: 'LUT6' for k in core for s in ('st_t', 'st_chi', 'st_rd', 'st_val') for n in di(k, s) + di(k, f'g_st[4].{s}')}
    corti = lambda *core: senza(*core) | {di(k, 'st_val')[0].partition('st_val_reg')[0] + 'st_val_reg[2][1]': 'FDRE' for k in core}
    mista = {di(2, 'cas')[0]: 'RAMB18E2'}
    for in_piu, chiesta, contati, detto in (
            ({}, '256 lut', f'4 core con {giusta}', ''),
            (bram(*tutti), '256 bram', '4 core con coda 256 in lut, cassetta in bram', ''),
            (lunga(*tutti), '512 lut', '4 core con coda 512 in lut, cassetta in lut', ''),
            (bram(*tutti) | lunga(*tutti), '512 bram', '4 core con coda 512 in lut, cassetta in bram', ''),
            ({}, '512 lut', f'4 core con {giusta}', f'chiesta, 4 core: core 0: {giusta}; core 1: {giusta}'),
            ({}, '256 bram', f'4 core con {giusta}', f'chiesta, 4 core: core 0: {giusta}'),
            (bram(3), '256 lut', f'1 core con coda 256 in lut, cassetta in bram; 3 core con {giusta}', 'chiesta, 1 core: core 3: coda 256 in lut, cassetta in bram'),
            (lunga(1), '256 lut', f'3 core con {giusta}; 1 core con coda 512 in lut, cassetta in lut', 'chiesta, 1 core: core 1: coda 512 in lut, cassetta in lut'),
            (mista, '256 lut', f'1 core con coda 256 in lut, cassetta in bram+lut; 3 core con {giusta}', 'chiesta, 1 core: core 2: coda 256 in lut, cassetta in bram+lut'),
            (dict.fromkeys(di(1, 'xf'), 'RAMB18E2'), '256 lut', f'1 core con coda 256 in bram, cassetta in lut; 3 core con {giusta}', 'chiesta, 1 core: core 1: coda 256 in bram'),
            (dict.fromkeys(di(0, 'cas'), 'FDRE'), '256 lut', f'3 core con {giusta}; 1 core con coda 256 in lut, cassetta in registri', 'chiesta, 1 core: core 0: '),
            (dict.fromkeys(di(0, 'cas') + di(0, 'x_w'), 'LUT6'), '256 lut', f'3 core con {giusta}; 1 core con coda ? in lut, cassetta in assente', 'chiesta, 1 core: core 0: '),
            # the stages: all of them longer (the last two as Vivado writes them) or shorter, one core only, and not one register left
            (stadio(12, *tutti) | stadio(13, *tutti), '256 lut 14', f'4 core con {giusta}, 14 stadi', ''),
            (corti(*tutti), '256 lut 3', f'4 core con {giusta}, 3 stadi', ''),
            ({}, '256 lut 14', f'4 core con {giusta}, 5 stadi', f'chiesta, 4 core: core 0: {giusta}, 5 stadi'),
            (stadio(12, *tutti) | stadio(13, *tutti), '256 lut 5', f'4 core con {giusta}, 14 stadi', f'chiesta, 4 core: core 0: {giusta}, 14 stadi'),
            (stadio(5, 2), '256 lut 5', f'3 core con {giusta}, 5 stadi; 1 core con {giusta}, 6 stadi', f'chiesta, 1 core: core 2: {giusta}, 6 stadi'),
            (corti(1), '256 lut 5', f'1 core con {giusta}, 3 stadi; 3 core con {giusta}, 5 stadi', f'chiesta, 1 core: core 1: {giusta}, 3 stadi'),
            (senza(3), '256 lut 5', f'3 core con {giusta}, 5 stadi; 1 core con {giusta}, ? stadi', f'chiesta, 1 core: core 3: {giusta}, ? stadi'),
            *(({}, x, '', 'forma chiesta non passata') for x in ('128 lut 5', '256 LUT 5', '256', '256 lut', '256 lut 2', '256 lut 15', '256 lut 05', '256 lut x'))):
        # what is written above without the stages has 5 of them, asked and built
        cinque = lambda x: re.sub(r'(cassetta in [a-z+]+)(?!.* stadi)', r'\g<1>, 5 stadi', x)
        contati, detto = cinque(contati), cinque(detto)
        chiesta += ' 5' * (chiesta in ('256 lut', '512 lut', '256 bram', '512 bram') and detto != 'forma chiesta non passata') + ' 1'
        righe = corri(cell | in_piu, percorsi, tcl=tcl, forma=chiesta)
        male = [x.partition('|forma|')[2] for x in righe if x.startswith('FNX|rapporti_errore|forma|')]
        coda, cassetta, stadi = (chiesta.split() + ['', ''])[:3]
        assert [x for x in righe if x.startswith('FNX|forma_costruita|')] == [f'FNX|forma_costruita|chiesta: coda {coda} in lut, cassetta in {cassetta}, {stadi} stadi|contati: {contati}'] * bool(contati), (chiesta, righe)
        assert len(male) == bool(detto) and detto in ''.join(male) and ended(righe) == ('unreadable' if detto else None), (detto, male)


def corsie(pezzo, percorsi, tcl=TCL):
    """la corsia contata nel circuito: c'è, manca, o non ha tutte le sue URAM"""
    cell = tipi(pezzo, random.Random(4))
    sue = [n for n in cell if '/u_m4/g_lane.' in n]
    uram = [n for n in sue if cell[n] == 'URAM288']
    niente, meno = {n: x for n, x in cell.items() if n not in set(sue)}, {n: x for n, x in cell.items() if n != uram[5]}
    assert len(uram) == 8 < len(sue)
    per = lambda c: [p for p in percorsi if all(x.rpartition('/')[0] in c or '/g_lane.' not in x for x in p[:2])]
    for c, chiesta, contate, detto in ((cell, '1', (8, len(sue)), ''), (niente, '0', (0, 0), ''), (cell, '0', (8, len(sue)), 'chiesta: non deve esserci'), (niente, '1', (0, 0), 'chiesta: deve esserci, con 8 URAM'),
                                       (meno, '1', (7, len(sue) - 1), 'chiesta: deve esserci, con 8 URAM'), (cell, '', None, 'non passata'), (cell, '2', None, 'non passata')):
        righe = corri(c, per(c), tcl=tcl, forma='256 lut 5 ' + chiesta)
        male = [x.partition('|corsia|')[2] for x in righe if x.startswith('FNX|rapporti_errore|corsia|')]
        assert [x for x in righe if x.startswith('FNX|corsia_costruita|')] == ([f'FNX|corsia_costruita|chiesta: {chiesta}|contati: {contate[0]} URAM, {contate[1]} registri e memorie'] if contate else []), (chiesta, righe)
        assert len(male) == bool(detto) and detto in ''.join(male) and ended(righe) == ('unreadable' if detto else None), (detto, male)


def main():
    regs = registri()
    pezzo = celle(regs)
    # 1. i nomi, uno per uno
    nomi(pezzo | piu_stadi(regs))
    conti = collections.Counter(atteso(m, s) for _n, m, s in regs)
    assert set(conti) | {'altro'} == {'ponte', 'exchange', 'alu', *DA_V4, *A_V4, *MEMORIE, 'corsia', 'stadi', 'banco', 'rete', 'errori', 'raccolta', 'consegna', 'porta', 'passaggio'}, conti
    print(f'nomi: {len(regs)} registri e memorie da Yosys, {len(pezzo)} nomi alla Vivado, tutti nel pezzo atteso: {dict(conti)}')

    # 2. percorsi a caso
    with ThreadPoolExecutor(os.cpu_count()) as ex:
        fatti = list(ex.map(lambda k: disegno(pezzo, k), range(6)))
    assert len({x[-1] for x in fatti}) == 6
    per, cell, percorsi, righe, _ = fatti[-1]
    print(f'percorsi: 6 disegni a caso, {len(percorsi)} percorsi ciascuno: S, C, i peggiori di ogni pezzo e i conti sono quelli ricalcolati')
    due_clock(pezzo, percorsi)
    print('due clock: un percorso di AWS cambia aws e nessun altro numero, uno fra i due clock niente; vincoli sbagliati sono un errore, un ritardo si dice')
    memorie(pezzo, percorsi)
    print('memorie: core e URAM contati, anche con un core, una memoria dei dati o una del programma in meno')

    forme(pezzo, percorsi)
    print('forma: la cassetta, la coda e gli stadi di ogni core, nelle quattro forme e con un core solo diverso')

    corsie(pezzo, percorsi)
    print('corsia: contata con le sue URAM; chiesta e assente, presente e non chiesta, o con una URAM in meno, è un errore')

    # 5. rapporti.tcl rotto apposta: almeno una delle sei prove deve accorgersene, e per un conto sbagliato, non perché il programma si ferma
    def rotto(g):
        nome, vecchio, nuovo = g
        with open(TCL) as f:
            testo = f.read()
        assert testo.count(vecchio) == 1, (nome, testo.count(vecchio))
        with tempfile.TemporaryDirectory() as d:
            shutil.copy(os.path.join(QUI, 'check_crossings.tcl'), d)
            rapporti = os.path.join(d, 'rapporti.tcl')
            with open(rapporti, 'w') as f:
                f.write(testo.replace(vecchio, nuovo))
            for prova in (lambda: nomi(pezzo, rapporti), lambda: disegno(pezzo, 0, rapporti), lambda: memorie(pezzo, percorsi, rapporti), lambda: forme(pezzo, percorsi, rapporti), lambda: corsie(pezzo, percorsi, rapporti), lambda: due_clock(pezzo, percorsi, rapporti)):
                try:
                    prova()
                except AssertionError:
                    return
        raise AssertionError(f'guasto non visto: {nome}')
    with ThreadPoolExecutor(os.cpu_count()) as ex:
        list(ex.map(rotto, GUASTI))
    print(f'guasti: {len(GUASTI)} errori messi in rapporti.tcl, visti tutti')

    assert ended(righe) is None

    # 3. i casi storti (con l'ultimo disegno)
    righe = corri(cell, percorsi, dcp=('post_synth', 'post_opt', 'post_route.VIOLATED', 'post_place'), rotti=('post_route.VIOLATED',))
    assert 'FNX|tempi|post_place' in righe and any('non_aperto|post_route.VIOLATED' in x for x in righe)
    controlla(righe, pezzo, percorsi, circuito='post_place: collegato tutto')
    assert ended(righe) == 'SENZA NUMERI'                      # numbers of a circuit that is only placed
    # circuito non collegato, con errori, o stato che non si legge: la riga della regola lo dice
    for strade, detto in (('0 0', 'NON COLLEGATO TUTTO, numeri solo indicativi'), ('1 1', 'NON COLLEGATO TUTTO, numeri solo indicativi'),
                          ('? ?', 'INSTRADAMENTO NON LETTO, guardare le righe instradamento'), ('errore', 'INSTRADAMENTO NON LETTO, guardare le righe instradamento')):
        righe = corri(cell, percorsi, strade=strade)
        controlla(righe, pezzo, percorsi, circuito='post_route: ' + detto)
        assert ended(righe) == ('NON RIESCE' if detto.startswith('NON') else 'unreadable'), strade
        assert strade == 'errore' or 'FNX|instradamento|# of routable nets : 37433 :' in righe, righe[:8]
    righe = corri(cell, percorsi, dcp=())
    assert any('nessun DCP' in x for x in righe) and not any('regola' in x for x in righe) and ended(righe) == 'SENZA NUMERI'
    # una ricerca che fallisce: si vede nel conto degli errori, e resta quello che dicono i 20.000 arrivi
    primo = next(n for n in cell if pezzo.get(n) == 'consegna')
    righe = corri(cell, percorsi, guasto=primo.replace('[', '\\[').replace(']', '\\]'))
    assert sum('rapporti_errore' in x for x in righe) == 3, [x for x in righe if 'errore' in x]
    assert controlla(righe, pezzo, percorsi, falliti=('consegna',)).endswith('errori=3') and ended(righe) == 'unreadable'
    # an error in a report that the rule does not use is said and does not count; without the clock the first way is missing, and that counts
    for broken, reads in (('tempi', None), ('clock', 'unreadable'), ('no clock', 'unreadable')):
        righe = corri(cell, percorsi, guasto=broken)
        assert any('rapporti_errore' in x or 'clock assente' in x for x in righe) and ended(righe) == reads, broken
    righe = corri(cell, percorsi, guasto='pins')
    assert any('rapporti_errore|porte|' in x for x in righe) and righe[-2].endswith('errori=0|post_route: collegato tutto') and ended(righe) is None, righe[-4:]
    # registro sconosciuto: conta come solo v4 e si dice il nome
    n = PREF + 'u_m/u_m4/u_nuovo/x_reg[0]'
    p2, per2 = {**pezzo, n: 'altro'}, percorsi + [(per['banco'][0] + '/C', n + '/D', -9.0), (n + '/C', per['banco'][1] + '/D', -8.5)]
    righe = corri({**cell, n: 'FDRE'}, per2)
    assert 'FNX|non_riconosciuto|u_m/u_m4/u_nuovo/x_reg[0]' in righe
    controlla(righe, p2, per2)
    # una partenza che non è fra i registri cercati (un DSP con il registro dentro): la trova l'altra strada
    n = per['alu'][0].rpartition('/')[0] + '/prod_reg'
    p2, per2 = {**pezzo, n: 'alu'}, percorsi + [(n + '/CLK', per['stadi'][0] + '/D', -9.0)]
    righe = corri({**cell, n: 'DSP48E2'}, per2)
    assert 'FNX|controllo|oggi|IL GENERALE NE HA UNO PEGGIORE: vale quello' in righe
    controlla(righe, p2, per2, falliti=('stadi',))
    # il tempo finisce dopo poche ricerche: la prima riga della regola c'è già
    righe = corri(cell, percorsi, tempo=6)
    assert sum(x.startswith('FNX|regola|dai 20.000') for x in righe) == 1 and not any('finale' in x for x in righe) and ended(righe) == 'unreadable'
    # manca una classe
    righe = corri(cell, [x for x in percorsi if classe(pezzo[x[0][:-2]], pezzo[x[1][:-2]]) != 'scambio'])
    assert any('manca la classe scambio' in x for x in righe) and ended(righe) == 'unreadable'
    print('casi storti: circuito non collegato, DCP rotto e mancante, ricerca fallita, registro sconosciuto, partenza da un DSP, tempo finito, classe vuota: tutti detti nelle righe')


if __name__ == '__main__':
    sys.exit(main())
