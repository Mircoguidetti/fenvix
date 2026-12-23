"""Prova di rapporti.tcl senza Vivado (PIANO-sintesi-v4.md §3.4): Tcl vero, comandi di Vivado finti, nomi dei registri veri.

1. Yosys legge la CL (2 x 2 core, L 14) e dà l'elenco di tutti i registri e di tutte le memorie. Ognuno deve finire in un pezzo:
   quello atteso è in una tabella scritta qui a mano, segnale per segnale, che non usa le espressioni di rapporti.tcl. Un
   segnale nuovo nel codice che non è nella tabella è un errore. Si provano anche i nomi che Vivado può dare (FSM_, _rep, _srl,
   memorie fatte di LUT, blocchi generate).
2. Un Vivado finto con migliaia di percorsi a caso fra quei registri: S, C, i peggiori di ogni pezzo e i conti devono essere
   quelli ricalcolati qui. Poi i casi storti: DCP mancanti, una ricerca che fallisce, un registro sconosciuto, un gruppo sbagliato.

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
MACCHINA = {**dict.fromkeys('vcpl maschera corsa n_vcycle fermi ha_fermata n_agenda n_passi n_stato rnd q_max h_ack q_macch q_core q_reg'.split(), 'porta'),
            'err': 'errori'}
TABELLA = {'fnx_cl': 'ponte', 'fnx_macchina': 'anello', 'fnx4_anello': 'anello', 'fnx4_macchina': MACCHINA, 'fnx4_core': CORE, 'fnx4_alu': 'alu',
           'fnx4_passo': collections.defaultdict(lambda: 'passo', stato='stato'), 'fnx4_raccolta': 'raccolta', 'fnx4_consegna': 'consegna',
           'fnx_nodo': 'rete', 'rf_diviso_rete256_lutram': 'banco', 'copia_bram_256': 'banco', 'copia_lr_256': 'banco'}
DA_V4, A_V4 = {'passo', 'cassetta', 'coda', 'altro'}, {'stato', 'passo', 'emissione', 'cassetta', 'coda', 'altro'}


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
    return 'solo_v4' if da in DA_V4 or a in A_V4 else 'comune'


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
proc get_pblocks {args} { return pblock_CL }
proc get_clocks {args} { return clk_main_a0 }
proc report_utilization {args} { set fd [open [lindex $args end] w]; puts $fd "| finto |"; close $fd }
proc report_timing_summary {args} { set fd [open [lindex $args end] w]; puts $fd finto; close $fd }
proc get_cells {args} { global REF
  set r {}; foreach {n ref} $REF { if {[regexp {^(FD|RAM|SRL|URAM)} $ref]} { lappend r $n } }; return $r }
proc get_property {p o} { global ORD
  if {$p eq "NAME"} { return $o }
  set k [lsearch {STARTPOINT_PIN ENDPOINT_PIN SLACK REQUIREMENT} $p]
  set r {}
  foreach x $o { if {$k >= 0} { lappend r [lindex $ORD [string range $x 1 end] $k] } else { lappend r 7 } }
  if {[llength $o] == 1} { return [lindex $r 0] }; return $r }
# ORD: percorsi {piedino_da piedino_a slack richiesto} dal peggiore al migliore
proc get_timing_paths {args} { global ORD GUASTO
  set max [lindex $args [expr {[lsearch $args -max_paths] + 1}]]
  set da {}; set a {}
  if {[set i [lsearch $args -from]] >= 0} { foreach c [lindex $args $i+1] { dict set da $c 1 }; foreach c [lindex $args $i+3] { dict set a $c 1 } }
  if {$GUASTO ne "" && [dict size $a] && [string match $GUASTO [lindex [dict keys $a] 0]]} { error "ricerca finta fallita" }
  set r {}; set n 0
  foreach p $ORD { lassign $p x y
    set y2 [file dirname $y]
    if {[dict size $da] && !([dict exists $da [file dirname $x]] && [dict exists $a $y2])} { incr n; continue }
    if {![info exists visto($y2)]} { set visto($y2) 1; lappend r p$n; if {[llength $r] >= $max} break }
    incr n }
  return $r }
'''


def corri(cell, percorsi, dcp=('post_synth', 'post_opt', 'post_route'), guasto='', rotti=()):
    """rapporti.tcl con quei percorsi: le righe FNX."""
    with tempfile.TemporaryDirectory() as t:
        for d in dcp:
            with open(os.path.join(t, f'fnx_cl_f2.fnx.{d}.dcp'), 'w') as f:
                f.write('ROTTO' if d in rotti else 'x')
        with open(os.path.join(t, 'avvio.tcl'), 'w') as f:
            graffe = lambda x: '{' + x + '}'
            f.write(STUB + f'set GUASTO {graffe(guasto)}\nset REF {{\n' + '\n'.join(f'{graffe(n)} {r}' for n, r in cell.items()) + '\n}\nset ORD {\n'
                    + '\n'.join('{' + f'{graffe(a)} {graffe(b)} {s:.3f} 4.000' + '}' for a, b, s in sorted(percorsi, key=lambda x: x[2])) + '\n}\n'
                    + f'set argv [list {t} fnx_cl_f2 fnx {t}/uscita]\nsource {QUI}/rapporti.tcl\n')
        r = subprocess.run([TCLSH, os.path.join(t, 'avvio.tcl')], capture_output=True, text=True)
        assert r.returncode == 0, r.stdout[-1500:] + r.stderr[-1500:]
        righe = r.stdout.splitlines()
        assert righe[-1] == 'FNX|rapporti_fine' and all(x.startswith('FNX|') and len(x) <= 300 for x in righe), r.stdout[-1500:]
        return righe


def mhz(slack):
    return 1000 / (4 - slack)


def controlla(righe, pezzo, percorsi, falliti=()):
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
        if arr and c in ('solo_v4', 'comune') and arr[0] not in falliti:
            riga = [x for x in righe if x.startswith(f'FNX|percorso|{c} -> {arr[0]}|')]
            assert len(riga) == 1 and f'slack_ns={s:.3f}|' in riga[0] and f'|mhz={r1(mhz(s))}|' in riga[0], (c, arr, s, riga)
        if not arr and c in primi:
            s = primi[c]
            riga = [x for x in righe if x.startswith(f'FNX|controllo|{c}|')]
            assert len(riga) == 1 and f'slack_ns={s:.3f}|' in riga[0], (c, s, riga)
    s, c = (min(250, float(r1(mhz(peggio[k,])))) for k in ('solo_v4', 'comune'))
    vuole = f'S={s:.1f}|C={c:.1f}|conto_D4={100 * min(s, c) / c:.1f}%|conto_severo={100 * s / 250:.1f}%'
    regola = [x for x in righe if x.startswith('FNX|regola|')]
    assert len(regola) == 1 and vuole in regola[0], (vuole, regola)
    return regola[0]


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
        base = {c: r.uniform(-4, 1) for c in ('prova', 'host', 'solo_v4', 'comune')}
        percorsi = []
        for a in per:
            for b in per:
                for _ in range(3):
                    x, y = r.choice(per[a]), r.choice(per[b])
                    percorsi.append((x + '/C', y + '/D', round(base[classe(a, b)] + r.uniform(0, 3), 3)))
        cell = {n: r.choice(['FDRE', 'FDSE', 'RAMB36E2', 'RAMD64E', 'RAM64M8', 'SRL16E']) for n in tutte}
        righe = corri(cell, percorsi)
        esiti.add(controlla(righe, pezzo, percorsi))
        assert not [x for x in righe if 'errore' in x.split('|')[1] or 'PEGGIORE' in x or 'non_riconosciuto' in x], righe
        assert sum(x.startswith('FNX|pezzi|') for x in righe) == 1
    assert len(esiti) == 6
    print(f'percorsi: 6 disegni a caso, {len(percorsi)} percorsi ciascuno: S, C, i peggiori di ogni pezzo e i conti sono quelli ricalcolati')

    # 3. i casi storti (con l'ultimo disegno)
    righe = corri(cell, percorsi, dcp=('post_synth', 'post_opt', 'post_route.VIOLATED', 'post_place'), rotti=('post_route.VIOLATED',))
    assert 'FNX|tempi|post_place' in righe and any('non_aperto|post_route.VIOLATED' in x for x in righe)
    controlla(righe, pezzo, percorsi)
    righe = corri(cell, percorsi, dcp=())
    assert any('nessun DCP' in x for x in righe) and not any('regola' in x for x in righe)
    # una ricerca che fallisce: si vede, e il controllo per l'altra strada rimette a posto S o C
    primo = next(n for n in cell if pezzo[n] == 'consegna')
    righe = corri(cell, percorsi, guasto=primo.replace('[', '\\[').replace(']', '\\]'))
    assert sum('rapporti_errore' in x for x in righe) == 2, [x for x in righe if 'errore' in x]
    assert controlla(righe, pezzo, percorsi, falliti=('consegna',)).endswith('errori=2')
    # registro sconosciuto: conta come solo v4 e si dice il nome
    n = PREF + 'u_m/u_m4/u_nuovo/x_reg[0]'
    p2, per2 = {**pezzo, n: 'altro'}, percorsi + [(per['banco'][0] + '/C', n + '/D', -9.0)]
    righe = corri({**cell, n: 'FDRE'}, per2)
    assert 'FNX|non_riconosciuto|u_m/u_m4/u_nuovo/x_reg[0]' in righe
    controlla(righe, p2, per2)
    # una partenza che non è fra i registri cercati (un DSP con il registro dentro): la trova l'altra strada
    n = per['alu'][0].rpartition('/')[0] + '/prod_reg'
    p2, per2 = {**pezzo, n: 'alu'}, percorsi + [(n + '/CLK', per['stadi'][0] + '/D', -9.0)]
    righe = corri({**cell, n: 'DSP48E2'}, per2)
    assert any('PEGGIORE DI QUELLO TROVATO SOPRA' in x for x in righe)
    controlla(righe, p2, per2, falliti=('stadi',))
    # manca una classe
    righe = corri(cell, [x for x in percorsi if classe(pezzo[x[0][:-2]], pezzo[x[1][:-2]]) != 'comune'])
    assert any('manca la classe comune' in x for x in righe)
    print('casi storti: DCP rotto e mancante, ricerca fallita, registro sconosciuto, partenza da un DSP, classe vuota: tutti detti nelle righe')


if __name__ == '__main__':
    sys.exit(main())
