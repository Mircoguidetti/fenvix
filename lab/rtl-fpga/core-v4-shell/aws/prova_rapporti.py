"""Prova di rapporti.tcl senza Vivado (PIANO-sintesi-v4.md §3.4): Tcl vero, comandi di Vivado finti, nomi dei registri veri.

1. Yosys legge la CL (2 x 2 core, L 14) e dà l'elenco di tutti i registri e di tutte le memorie. Ognuno deve finire in un pezzo:
   quello atteso è in una tabella scritta qui a mano, segnale per segnale, che non usa le espressioni di rapporti.tcl. Un
   segnale nuovo nel codice che non è nella tabella è un errore. Si provano anche i nomi che Vivado può dare (FSM_, _rep, _srl,
   memorie fatte di LUT, blocchi generate).
2. Un Vivado finto con migliaia di percorsi a caso fra quei registri: S, C, i peggiori di ogni pezzo e i conti devono essere
   quelli ricalcolati qui. Il finto si comporta come UG835 e UG894: con -quiet un errore non si vede, e una raccolta di più di 500
   oggetti non si può trasformare in lista. Poi i casi storti: DCP mancanti, una ricerca che fallisce, un registro sconosciuto, un gruppo
   sbagliato, il tempo che finisce a metà.

Uso: python3 prova_rapporti.py
"""
import collections
import json
import os
import random
import re
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(QUI))
import regola  # noqa: E402

RADICE = os.path.normpath(os.path.join(QUI, '..', '..', '..', '..'))
YOSYS = os.environ.get('FNX_YOSYS', '/home/claude/strumenti/venv-yosys/bin/yowasp-yosys')
TCLSH = os.environ.get('FNX_TCLSH', '/home/claude/strumenti/inst-tcl/bin/tclsh8.6')
PREF = 'WRAPPER/CL/u_fnx/'

# modulo -> pezzo, oppure {segnale: pezzo}. st_*[2] (la fine della ALU) è a parte: vedi atteso()
CORE = {**dict.fromkeys('im im_q im_primo im_ultimo im_vq pc c_n c_testa c_coda coda testa testa_v resto par finito'.split(), 'emissione'),
        **dict.fromkeys('s1_v s1_op s1_par s1_rd s1_imm s1_k s1_k2 s1_lo s1_w s1_f s1_base s1_core st_t st_chi st_rd st_val'.split(), 'stadi'),
        **dict.fromkeys('mem mem_q'.split(), 'memoria'), **dict.fromkeys('cas cas_q'.split(), 'cassetta'),
        **dict.fromkeys('xf x_w x_r x_testa'.split(), 'coda'), **dict.fromkeys('inj_v inj_dst inj_rd inj_val'.split(), 'rete'),
        **dict.fromkeys('q_sp q_cas q_ctl plen rd_doppi'.split(), 'porta')}
MACCHINA = {**dict.fromkeys('vcpl maschera corsa n_vcycle fermi ha_fermata n_agenda n_passi n_stato rnd k_rnd q_max q_ack q_macch q_reg'.split(), 'porta'),
            **dict.fromkeys('err e_core e_riga r_rst'.split(), 'errori'), **dict.fromkeys('k_attivo k_prep_inizio k_prep_fine'.split(), 'stato'),
            **dict.fromkeys('k_av k_fine k_j0'.split(), 'passo'),
            **dict.fromkeys('d_req d_we d_avvio d_core d_addr d_wd r_req r_we r_avvio r_addr r_wd r_letto r_rd a_reg b_reg a_ack b_ack b_riga h_ack h_rd'.split(), 'ponte')}
TABELLA = {'fnx_cl': 'ponte', 'fnx_macchina': {**dict.fromkeys('n_req n_we n_addr n_wd m_rst'.split(), 'ponte'), **dict.fromkeys('freno y_leggi y_scrivi y_quale y_wd z_leggi z_scrivi z_quale z_wd q_reg'.split(), 'anello')},
            'fnx4_anello': 'anello', 'fnx4_macchina': MACCHINA, 'fnx4_core': CORE, 'fnx4_alu': 'alu',
           'fnx4_passo': collections.defaultdict(lambda: 'passo', stato='stato', pcnt='stato', attivo='stato', quasi='stato'), 'fnx4_raccolta': 'raccolta', 'fnx4_consegna': 'consegna',
           'fnx_nodo': 'rete', 'rf_diviso_rete256_lutram': 'banco', 'copia_bram_256': 'banco', 'copia_lr_256': 'banco'}
DA_V4, A_V4 = {'passo', 'cassetta', 'coda', 'altro'}, {'stato', 'passo', 'emissione', 'cassetta', 'coda', 'altro'}
CONTANO = ('solo_v4', 'oggi', 'scambio')
COME_OGGI = {'banco', 'alu', 'stadi', 'memoria', 'rete', 'errori'}


def atteso(modulo, segnale, indice=None):
    if modulo == 'fnx4_core' and segnale.startswith('st_') and indice == 2:
        return 'alu'
    t = TABELLA[modulo]
    return t if isinstance(t, str) else t[segnale]


def classe(da, a):
    if 'anello' in (da, a):
        return 'prova'
    if da == 'ponte' or a in ('ponte', 'porta'):
        return 'host'
    if a == 'errori' and da in ('stato', 'emissione', 'stadi'):
        return 'solo_v4'
    if da in DA_V4 or a in A_V4:
        return 'solo_v4'
    return 'oggi' if a in COME_OGGI and da in COME_OGGI | {'stato', 'emissione'} else 'scambio'


def registri():
    """[(nome come lo scrive Vivado, modulo, segnale)] di tutti i registri e di tutte le memorie."""
    with tempfile.TemporaryDirectory() as t:
        file = [x.strip() for x in open(os.path.join(QUI, '..', 'sorgenti.txt')) if x.strip() and x[0] != '#']
        for f in file:
            with open(os.path.join(t, os.path.basename(f)), 'w') as g:
                g.write(open(os.path.join(RADICE, f)).read())
        r = subprocess.run([YOSYS, '-Q', '-T', '-p', 'read_slang --threads 1 --keep-hierarchy --top fnx_cl -GNX=2 -GNY=2 '
                            + ' '.join(os.path.basename(f) for f in file) + '; proc; write_json a.json'], cwd=t, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(r.stdout[-2000:] + r.stderr[-2000:])
        moduli = json.load(open(os.path.join(t, 'a.json')))['modules']
    out = []
    for m, x in moduli.items():
        nome, _, dove = m.partition('$')
        # "fnx_cl.u_m.u_m4.g_core[0].u_core" -> "u_m/u_m4/g_core[0].u_core/": un blocco generate non apre un livello
        strada = re.sub(r'(^|/)(u_\w+|c[pn]\d)\.', r'\1\2/', dove.removeprefix('fnx_cl').lstrip('.') + '.') if dove else ''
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
            out.append((PREF + strada + s, nome, s.split('.')[-1]))
    return out


def celle(regs):
    """{nome della cella: pezzo}: per ogni registro qualcuno dei nomi che Vivado può dargli."""
    out = {}
    for n, modulo, s in regs:
        p = atteso(modulo, s)
        for coda in ('_reg', '_reg[3]', '_reg[0]_rep__1', '_reg[1]_srl2', '_reg_0_63_0_7', '_reg_bram_0', '_reg[5]_inv', '_reg[4][7]'):
            out[n + coda] = p
        if s in ('stato', 'p_stato', 'fase'):
            capo, _, ultimo = n.rpartition('/')
            for f in ('FSM_onehot_', 'FSM_sequential_'):
                out[f'{capo}/{f}{ultimo}_reg[1]'] = p
        if modulo == 'fnx4_core' and s.startswith('st_'):
            capo = n.removesuffix(s)
            out |= {f'{capo}{s}_reg[2][1]': 'alu', f'{capo}{s}_reg[2][0]_rep': 'alu', f'{capo}g_st[4].{s}_reg[4][1]': 'stadi', f'{capo}{s}_reg[12][2]': 'stadi'}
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
proc get_clocks {args} { if {$::GUASTO eq {clock}} { error finto }; if {$::GUASTO eq {no clock}} { return {} }; return clk_main_a0 }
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
proc get_property {p o} { global ORD
  if {$p eq "NAME"} { return $o }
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
  if {[set i [lsearch $args -from]] >= 0} { foreach c [lindex $args $i+1] { dict set da $c 1 }; foreach c [lindex $args $i+3] { dict set a $c 1 } }
  if {$GUASTO ne "" && [dict size $a] && [string match $GUASTO [lindex [dict keys $a] 0]]} {
    if {[lsearch $args -quiet] >= 0} { return {} }; error "ricerca finta fallita" }
  set r {}; set n 0
  foreach p $ORD { lassign $p x y
    set y2 [file dirname $y]
    if {[dict size $da] && !([dict exists $da [file dirname $x]] && [dict exists $a $y2])} { incr n; continue }
    if {![info exists visto($y2)]} { set visto($y2) 1; lappend r p$n; if {[llength $r] >= $max} break }
    incr n }
  return $r }
'''


def corri(cell, percorsi, dcp=('post_synth', 'post_opt', 'post_route'), guasto='', rotti=(), tempo=99999, strade='1 0'):
    """rapporti.tcl con quei percorsi: le righe FNX."""
    with tempfile.TemporaryDirectory() as t:
        for d in dcp:
            with open(os.path.join(t, f'fnx_cl_f2.fnx.{d}.dcp'), 'w') as f:
                f.write('ROTTO' if d in rotti else 'x')
        with open(os.path.join(t, 'avvio.tcl'), 'w') as f:
            graffe = lambda x: '{' + x + '}'
            f.write(STUB + f'set TEMPO {tempo}\nset GUASTO {graffe(guasto)}\nset STRADE {graffe(strade)}\nset REF {{\n' + '\n'.join(f'{graffe(n)} {r}' for n, r in cell.items()) + '\n}\nset ORD {\n'
                    + '\n'.join('{' + f'{graffe(a)} {graffe(b)} {s:.3f} 4.000' + '}' for a, b, s in sorted(percorsi, key=lambda x: x[2])) + '\n}\n'
                    + f'set argv [list {t} fnx_cl_f2 fnx {t}/uscita]\nsource {QUI}/rapporti.tcl\n')
        r = subprocess.run([TCLSH, os.path.join(t, 'avvio.tcl')], capture_output=True, text=True)
        assert r.returncode == 0, r.stdout[-1500:] + r.stderr[-1500:]
        righe = r.stdout.splitlines()
        assert tempo < 99999 or righe[-1] == 'FNX|rapporti_fine'
        righe = [x for x in righe if x != 'tempo finito']
        assert all(x.startswith('FNX|') and len(x) <= 300 for x in righe), r.stdout[-1500:]
        return righe


def mhz(slack):
    return 1000 / (4 - slack)


def controlla(righe, pezzo, percorsi, falliti=(), circuito='post_route: collegato tutto'):
    """rifà i conti dai percorsi e li confronta con le righe."""
    r1 = lambda x: f'{x:.1f}'
    peggio = {}
    for a, b, s in percorsi:
        da, arr = pezzo[a.rpartition('/')[0]], pezzo[b.rpartition('/')[0]]
        c = classe(da, arr)
        for k in ((c, arr), (c,)):
            peggio[k] = min(peggio.get(k, 99), s)
    arrivi, primi = {}, {}                                      # l'altra strada vede di ogni arrivo solo il percorso peggiore
    for a, b, s in sorted(percorsi, key=lambda x: x[2]):
        arrivi.setdefault(b, (classe(pezzo[a.rpartition('/')[0]], pezzo[b.rpartition('/')[0]]), s))
    for c, s in arrivi.values():
        primi[c] = min(primi.get(c, 99), s)
    for (c, *arr), s in peggio.items():
        if arr and c in CONTANO and arr[0] not in falliti:
            riga = [x for x in righe if x.startswith(f'FNX|percorso|{c} -> {arr[0]}|')]
            assert len(riga) == 1 and f'slack_ns={s:.3f}|' in riga[0] and f'|mhz={r1(mhz(s))}|' in riga[0], (c, arr, s, riga)
        if not arr and c in primi:
            riga = [x for x in righe if x.startswith(f'FNX|generale|{c}|')]
            assert len(riga) == 1 and f'slack_ns={primi[c]:.3f}|' in riga[0], (c, primi[c], riga)
    # le tre ricerche dell'host
    gruppi = {'ponte -> macchina': lambda d, a: d == 'ponte' and a not in ('ponte', 'anello'), 'macchina -> ponte e porta': lambda d, a: d not in ('ponte', 'anello') and a in ('ponte', 'porta'),
              'dentro il ponte': lambda d, a: d == a == 'ponte'}
    for nome, vale in gruppi.items():
        v = [s for a, b, s in percorsi if vale(pezzo[a.rpartition('/')[0]], pezzo[b.rpartition('/')[0]])]
        riga = [x for x in righe if x.startswith(f'FNX|percorso|host {nome}|')]
        assert falliti or not v or len(riga) == 1 and f'slack_ns={min(v):.3f}|' in riga[0], (nome, v and min(v), riga)
    regola = [x for x in righe if x.startswith('FNX|regola|')]
    assert [x.split('|')[2] for x in regola] == ['dai 20.000 arrivi peggiori', 'finale'], regola
    prima = {c: primi.get(c) for c in CONTANO}
    finale = {c: min([primi.get(c, 99)] + [s for (k, *arr), s in peggio.items() if arr and k == c and arr[0] not in falliti]) for c in CONTANO}
    host = (primi.get('host'), peggio.get(('host',)))
    for v, h, riga in zip((prima, finale), host, regola):
        assert riga.endswith('|' + circuito), (circuito, riga)
        if None in v.values():
            assert 'manca la classe' in riga, riga
            continue
        s, oggi, scambio = (min(250, float(r1(mhz(v[c])))) for c in CONTANO)
        c = min(oggi, scambio)
        h = '?' if h is None else f'{min(250, float(r1(mhz(h)))):.1f}'
        if falliti:                                             # con una ricerca fallita può mancare anche un percorso dell'host
            h = riga.partition('|host=')[2].partition('|')[0]
        vuole = f'|S={s:.1f}|oggi={oggi:.1f}|scambio={scambio:.1f}|host={h}|conto_pezzi={100 * min(s, c) / c:.2f}%|conto_severo={100 * s / oggi:.2f}%|'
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


def main():
    regs = registri()
    pezzo = celle(regs)
    # 1. i nomi, uno per uno
    with tempfile.NamedTemporaryFile('w', suffix='.tcl') as f:
        f.write('proc version {args} { return finto }\nset argv {/nessuna fnx_cl_f2 fnx /tmp}\n'
                f'source {QUI}/rapporti.tcl\nforeach n {{' + '\n'.join('{' + n + '}' for n in pezzo) + '} { puts "P [pezzo $n] [pezzo $n/D]" }\n')
        f.flush()
        r = subprocess.run([TCLSH, f.name], capture_output=True, text=True)
    detti = [x.split()[1:] for x in r.stdout.splitlines() if x.startswith('P ')]
    assert len(detti) == len(pezzo), r.stderr[-1000:]
    male = [(n, p, d) for (n, p), d in zip(pezzo.items(), detti) if d != [p, p]]
    assert not male, male[:5]
    conti = collections.Counter(atteso(m, s) for _n, m, s in regs)
    assert set(conti) | {'altro'} == {'ponte', 'anello', 'alu', *DA_V4, *A_V4, 'stadi', 'banco', 'memoria', 'rete', 'errori', 'raccolta', 'consegna', 'porta'}
    print(f'nomi: {len(regs)} registri e memorie da Yosys, {len(pezzo)} nomi alla Vivado, tutti nel pezzo atteso: {dict(conti)}')

    # 2. percorsi a caso
    tutte = list(pezzo)
    per = collections.defaultdict(list)
    for n, p in pezzo.items():
        per[p].append(n)
    esiti = set()
    for seme in range(6):
        r = random.Random(seme)
        base = {c: r.uniform(-4, 1) for c in ('prova', 'host', *CONTANO)}
        percorsi = []
        for a in per:
            for b in per:
                for _ in range(3):
                    x, y = r.choice(per[a]), r.choice(per[b])
                    percorsi.append((x + '/C', y + '/D', round(base[classe(a, b)] + r.uniform(0, 3), 3)))
        cell = {n: r.choice(['FDRE', 'FDSE', 'RAMB36E2', 'RAMD64E', 'RAM64M8', 'SRL16E']) for n in tutte}
        righe = corri(cell, percorsi)
        esiti.add(controlla(righe, pezzo, percorsi))
        assert not [x for x in righe if 'errore' in x.split('|')[1] or 'IL GENERALE' in x or 'nota' in x or 'non_riconosciuto' in x], righe
        assert sum(x.startswith('FNX|pezzi|') for x in righe) == 1
    assert len(esiti) == 6
    print(f'percorsi: 6 disegni a caso, {len(percorsi)} percorsi ciascuno: S, C, i peggiori di ogni pezzo e i conti sono quelli ricalcolati')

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
    primo = next(n for n in cell if pezzo[n] == 'consegna')
    righe = corri(cell, percorsi, guasto=primo.replace('[', '\\[').replace(']', '\\]'))
    assert sum('rapporti_errore' in x for x in righe) == 2, [x for x in righe if 'errore' in x]
    assert controlla(righe, pezzo, percorsi, falliti=('consegna',)).endswith('errori=2') and ended(righe) == 'unreadable'
    # an error in a report that the rule does not use is said and does not count; without the clock the first way is missing, and that counts
    for broken, reads in (('tempi', None), ('clock', 'unreadable'), ('no clock', 'unreadable')):
        righe = corri(cell, percorsi, guasto=broken)
        assert any('rapporti_errore' in x or 'clock assente' in x for x in righe) and ended(righe) == reads, broken
    ring = next(n for n in cell if pezzo[n] == 'anello')
    righe = corri(cell, percorsi, guasto=ring.replace('[', '\\[').replace(']', '\\]'))
    assert any('rapporti_errore|prova ' in x for x in righe) and righe[-2].endswith('errori=0|post_route: collegato tutto') and ended(righe) is None, righe[-4:]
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
