"""T9 (docs/rtl-fpga/fase2/ISTRUZIONI-VERILATOR.md): istruzioni x86 eseguite da Verilator per ciclo RTL.

Per un chip (pico, piccolo, grande, 64):
  1. Verilog come in fase 1 (picorv32.v; firtool con le opzioni di converti.comando_firtool e -DSYNTHESIS per i Rocket);
  2. modello Verilator **solo per la misura**: `-O3` di Verilator, C++ `-O3`, `--x-assign 0 --x-initial 0`, un thread,
     senza VPI né --public, col main nostro `vl_misura.cpp` (Verilator e il codice generato non si toccano);
  3. grep negli header generati per i registri dei core (`wb_reg_pc`, banco `rf_ext...Memory`), la memoria MMIO del
     Rocket o `reg_pc`/`cpuregs` del PicoRV32: scrive `vl_top.h` e `sonda.inc`; si ferma se i core trovati sono meno di
     quelli del chip;
  4. callgrind a N1, a metà e a N2 cicli (la metà solo per lo scarto dalla retta, come informazione): istruzioni per ciclo = (Ir(N2) - Ir(N1)) / (N2 - N1), processo intero (riga `summary:`)
     e sola eval (`callgrind_annotate --inclusive=yes`, funzione `V<top>::eval_step()`);
  5. controlli (S2): (a) impronta della corsa con callgrind = impronta della corsa senza callgrind dello stesso
     binario, a 1.200 cicli e a N2; (b) valori a 1.200 cicli = gli stessi registri letti via VPI da un solo modello
     della fase 1 (fase1/banco/verilator.py, stesso Verilog, --x-assign 0 --x-initial 0, stesso banco); lavoro giusto
     in una corsa lunga (Rocket a 1 core: 0xC0FFEE01 e controllo_atteso(); PicoRV32: 'ok\\n' e trap al ciclo 621.533);
     guasto: lo stesso binario senza fronte di clock deve dare valori diversi da VPI a 1.200 cicli;
  6. tempo vero senza callgrind (3 corse, mediana): cicli al secondo e istruzioni al secondo che ne vengono (S3).
Scrive le righe del risultato su stdout (e in --uscita se dato). Uso:
  istruzioni_verilator.py CHIP --lavoro DIR [--n1 N] [--n2 N] [--tempo N] [--ripiego B|C]
"""
import argparse
import os
import re
import shutil
import statistics
import subprocess
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
FASE1 = os.path.join(QUI, '..', '..', 'fase1')
sys.path.insert(0, os.path.join(FASE1, 'banco'))
sys.path.insert(0, os.path.join(FASE1, 'fnxir'))
sys.path.insert(0, FASE1)
import converti  # noqa: E402
import verilator as V  # noqa: E402

STRUMENTI = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
VERILATOR = os.path.join(STRUMENTI, 'inst', 'bin', 'verilator')
FIR = {'piccolo': os.path.join(STRUMENTI, 'src-rocket', 'gen-tiny-prova2'),
       'grande': os.path.join(STRUMENTI, 'src-rocket', 'gen-default-prova2'),
       '64': os.environ.get('FNX_FIR_64', '/tmp/misura_core/64/el')}
CORE = {'pico': 1, 'piccolo': 1, 'grande': 1, '64': 64}
# finestre del piano (§1): il programma di prova del Rocket finisce dopo il ciclo 10.500
FINESTRA = {'pico': (2000, 12000), 'piccolo': (2000, 10000), 'grande': (2000, 10000), '64': (200, 1200)}
TEMPO = {'pico': 622000, 'piccolo': 200000, 'grande': 50000, '64': 3000}   # cicli delle corse a tempo
CONTROLLO = 1200                                                              # ciclo dei valori confrontati con VPI
PICO_TRAP = 621533                                                            # fase1/risultati/picorv32-fine-firmware.txt
PICO_FINE = 3331305460

# tipi di Verilator che il main sa leggere come uint64_t (larghezza fino a 64 bit)
_SCALARE = r'(?:CData|SData|IData|QData)'
_DICH = re.compile(r'^\s*(?:::)?(?:(' + _SCALARE + r')|VlUnpacked<(?:::)?(' + _SCALARE + r')/\*[^*]*\*/,\s*(\d+)>)'
                   r'(?:/\*[^*]*\*/)?\s+(\w+);', re.M)


class ErroreMisura(Exception):
    pass


def esegui(cmd, **kw):
    r = subprocess.run(cmd, capture_output=True, text=True, **kw)
    if r.returncode != 0:
        raise ErroreMisura(f'{cmd[0]} uscito con {r.returncode}: {r.stderr[-3000:]}')
    return r


def verilog(chip, lavoro):
    """(file Verilog, top, definizioni, firmware o None) come in fase 1."""
    if chip == 'pico':
        fw = os.path.join(lavoro, 'fw')
        esegui(['bash', os.path.join(FASE1, 'banco', 'firmware', 'compila.sh'), fw])
        return os.path.join(STRUMENTI, 'src-picorv32', 'picorv32.v'), 'picorv32', (), os.path.join(fw, 'firmware.bin')
    sv = os.path.join(lavoro, 'rocket.sv')
    if not os.path.exists(sv):
        fir = os.path.join(FIR[chip], 'FnxRocketTop.fir')
        anno = os.path.join(FIR[chip], 'FnxRocketTop.anno.json')
        converti._esegui(converti.comando_firtool(fir, anno, True, '-o', sv + '.tmp'))
        os.replace(sv + '.tmp', sv)
    return sv, 'FnxRocketTop', ('SYNTHESIS',), None


def dichiarazioni(obj, top):
    """{nome: (tipo, profondità o None, header)} dei campi leggibili in tutti gli header V<top>*.h."""
    trovati = {}
    for h in sorted(os.listdir(obj)):
        if h.startswith(f'V{top}') and h.endswith('.h'):
            with open(os.path.join(obj, h)) as f:
                for m in _DICH.finditer(f.read()):
                    trovati[m.group(4)] = (m.group(1) or m.group(2), int(m.group(3)) if m.group(3) else None, h)
    return trovati


def scegli(chip, d):
    """Campi da mettere nell'impronta, in ordine fisso: [(nome, profondità o None)], e il nome della memoria MMIO."""
    radice = {n: v for n, v in d.items() if v[2].endswith('___024root.h')}
    if chip == 'pico':
        voci = ['picorv32__DOT__reg_pc', 'picorv32__DOT__cpuregs']
        manca = [n for n in voci if n not in radice]
        if manca:
            raise ErroreMisura(f'PicoRV32: non trovati in ___024root.h: {manca}')
        return [(n, radice[n][1]) for n in voci], None, 1
    pc = sorted(n for n in radice if re.search(r'core__DOT__wb_reg_pc$', n))
    rf = sorted(n for n in radice if re.search(r'core__DOT__rf_ext__DOT__Memory$', n))
    mmio = 'FnxRocketTop__DOT__mmio_mem__DOT__srams__DOT__mem_ext__DOT__Memory'
    altrove = sorted(n for n, v in d.items() if v not in radice.values() and re.search(r'wb_reg_pc$', n))
    if len(pc) < CORE[chip] or len(rf) != len(pc):
        raise ErroreMisura(f'core trovati in ___024root.h: wb_reg_pc {len(pc)}, rf {len(rf)}, attesi {CORE[chip]} '
                           f'(fuori dalla radice: {altrove[:4]}; il ripiego B ha i nomi nelle classi dei moduli)')
    if mmio not in radice:
        raise ErroreMisura(f'memoria MMIO {mmio} non trovata')
    voci = []
    for p, r in zip(pc, rf):
        if p[:-len('wb_reg_pc')] != r[:-len('rf_ext__DOT__Memory')]:
            raise ErroreMisura(f'pc e banco dei registri di core diversi: {p} {r}')
        voci += [(p, None), (r, radice[r][1])]
    voci.append((mmio, radice[mmio][1]))
    return voci, mmio, len(pc)


def scrivi_sonda(obj, top, voci, mmio, core):
    with open(os.path.join(obj, 'vl_top.h'), 'w') as f:
        f.write(f'#include "V{top}.h"\n#include "V{top}___024root.h"\n#define VTOP V{top}\n')
    r = [f'#define {"PICO" if mmio is None else "ROCKET"}', f'#define CORE_TROVATI {core}',
         f'#define CONTROLLO {CONTROLLO}',
         'static void valori(VTOP* t, std::vector<uint64_t>& v) {', '    auto* r = t->rootp;']
    for n, prof in voci:
        if prof is None:
            r.append(f'    v.push_back((uint64_t)r->{n});')
        else:
            r.append(f'    for (int i = 0; i < {prof}; ++i) v.push_back((uint64_t)r->{n}[i]);')
    r.append('}')
    if mmio:
        r.append(f'static uint64_t mmio(VTOP* t, int i) {{ return t->rootp->{mmio}[i]; }}')
    with open(os.path.join(obj, 'sonda.inc'), 'w') as f:
        f.write('\n'.join(r) + '\n')


def costruisci(file_v, top, definizioni, lavoro, ripiego, chip, lavori=4):
    """Modello per la misura: dà (binario, voci, mmio, core, righe di informazione)."""
    obj = os.path.join(lavoro, 'misura')
    shutil.rmtree(obj, ignore_errors=True)
    os.makedirs(obj)
    opt_v = [] if ripiego == 'B' else ['-O3']                  # B: inlining di serie di Verilator
    opt_c = '-O1' if ripiego == 'C' else '-O3'                 # C: C++ -O1 come in fase 1
    open(os.path.join(obj, 'sonda.inc'), 'w').close()          # serve solo a verilator --exe per le dipendenze
    t0 = time.time()
    esegui([VERILATOR, '--cc', '--exe', *opt_v, '--x-assign', '0', '--x-initial', '0', '--no-timing', '-Wno-fatal',
            '-Wno-lint', '-Wno-style', '--top-module', top, '-CFLAGS', opt_c, *[f'-D{x}' for x in definizioni],
            '--Mdir', obj, os.path.join(QUI, 'vl_misura.cpp'), file_v, '-o', 'vl_misura'])
    t_v = time.time() - t0
    d = dichiarazioni(obj, top)
    voci, mmio, core = scegli(chip, d)
    scrivi_sonda(obj, top, voci, mmio, core)
    t0 = time.time()
    # OPT_FAST/OPT_SLOW/OPT_GLOBAL: verilated.mk di serie usa -Os per il codice del modello (S1, piano §1)
    r = esegui(['make', '-j', str(lavori), '-C', obj, '-f', f'V{top}.mk', f'OPT_FAST={opt_c}', f'OPT_SLOW={opt_c}',
                f'OPT_GLOBAL={opt_c}'])
    t_c = time.time() - t0
    righe_gpp = [x for x in r.stdout.split('\n') if x.startswith('g++') and ' -c ' in x]
    senza = [x for x in righe_gpp if opt_c not in x.split()]
    if senza:
        raise ErroreMisura(f'righe di g++ senza {opt_c}: {senza[:2]}')
    info = [f'Verilator {" ".join(opt_v) or "(senza -O3)"}, C++ {opt_c} su {len(righe_gpp)} file; verilator '
            f'{t_v:.0f} s, g++ {t_c:.0f} s (MISURATO); voci nell\'impronta {len(voci)}, core trovati {core}']
    return os.path.join(obj, 'vl_misura'), voci, mmio, core, info


def corri(binario, n, fw, callgrind=None, senza_clock=False):
    """Una corsa: dà (righe di uscita, secondi)."""
    cmd = [binario, str(n)] + ([fw] if fw else [])
    if callgrind:
        cmd = ['valgrind', '--tool=callgrind', f'--callgrind-out-file={callgrind}'] + cmd
    env = dict(os.environ)
    if senza_clock:
        env['VL_SENZA_CLOCK'] = '1'
    t0 = time.time()
    r = esegui(cmd, env=env)
    return r.stdout.split('\n'), time.time() - t0


def leggi(righe):
    """{'impronta': {ciclo: hex}, 'valori': {ciclo: [int]}, 'fine': riga o None}"""
    out = {'impronta': {}, 'valori': {}, 'fine': None}
    for x in righe:
        p = x.split()
        if not p:
            continue
        if p[0] == 'impronta':
            out['impronta'][int(p[1])] = p[2]
            out['core'] = int(p[4])
        elif p[0] == 'valori':
            out['valori'][int(p[1])] = [int(v, 16) for v in p[2:]]
        elif p[0] == 'fine':
            out['fine'] = x
    return out


def ir_totale(file_cg):
    with open(file_cg) as f:
        for x in f:
            if x.startswith('summary:'):
                return int(x.split()[1])
    raise ErroreMisura(f'riga summary: non trovata in {file_cg}')


def ir_eval(file_cg, top):
    """Ir inclusivo di V<top>::eval_step() (la eval del modello, senza il banco del main)."""
    r = esegui(['callgrind_annotate', '--inclusive=yes', '--threshold=100', file_cg])
    for x in r.stdout.split('\n'):
        if re.search(rf'\bV{top}::eval_step\(\)', x):
            return int(x.split()[0].replace(',', ''))
    raise ErroreMisura(f'V{top}::eval_step() non trovata in callgrind_annotate')


def riferimento_vpi(file_v, top, definizioni, lavoro, fw, voci, riusa=None):
    """Valori delle voci dopo CONTROLLO cicli da un solo modello VPI della fase 1, stesso banco. riusa: cartella di
    un modello VPI già compilato da fase1/banco/verilator.py (libvl.so) dallo stesso Verilog, controllato con cmp."""
    obj = os.path.join(lavoro, 'misura')
    with open(os.path.join(obj, f'V{top}.h')) as f:
        porte = [(m.group(1), m.group(2), int(m.group(3)) - int(m.group(4)) + 1) for m in V._PORTA.finditer(f.read())]
    clock = 'clk' if top == 'picorv32' else 'clock'
    ingressi = [(n, w) for k, n, w in porte if k == 'IN' and n != clock]
    uscite = [(n, w) for k, n, w in porte if k == 'OUT']
    if riusa:
        sv_vecchio = os.path.join(os.path.dirname(os.path.abspath(riusa)), os.path.basename(file_v))
        if subprocess.run(['cmp', '-s', sv_vecchio, file_v]).returncode != 0:
            raise ErroreMisura(f'--riusa-vl0: {sv_vecchio} diverso da {file_v}')
        so = os.path.join(riusa, 'libvl.so')
    else:
        so = V.compila([file_v], top, os.path.join(lavoro, 'vl0'), ingressi, uscite, clock, definizioni=definizioni,
                       x_assign='0', x_initial='0')
    m = V.ModelloVerilator(so, top, ingressi, uscite, clock)
    try:
        if top == 'picorv32':
            from banco_pico import BancoPico
            with open(fw, 'rb') as f:
                banco = BancoPico(f.read())
        else:
            from prova_rocket import BancoReset
            banco = BancoReset(20, 10 ** 12)               # reset solo nei primi 20 cicli, come il main
        for k in range(CONTROLLO):
            m.imposta(banco.ingressi(k))
            banco.osserva(k, m.valuta())
            m.fronte()
        regs, mems = m.stato_grezzo()
    finally:
        m.chiudi()
    v = []
    for n, prof in voci:
        nome = 'TOP.' + n.replace('__DOT__', '.')
        if prof is None:
            if nome not in regs:
                raise ErroreMisura(f'VPI: registro {nome} non trovato')
            v.append(regs[nome])
        else:
            if nome not in mems:
                raise ErroreMisura(f'VPI: memoria {nome} non trovata')
            sin, des, parole = mems[nome]
            if abs(sin - des) + 1 != prof:
                raise ErroreMisura(f'VPI: {nome} ha {abs(sin - des) + 1} parole, il modello {prof}')
            base = min(sin, des)
            v += [parole[base + i] for i in range(prof)]
    return v


def main():
    a = argparse.ArgumentParser()
    a.add_argument('chip', choices=sorted(CORE))
    a.add_argument('--lavoro', required=True)
    a.add_argument('--n1', type=int)
    a.add_argument('--n2', type=int)
    a.add_argument('--tempo', type=int, help='cicli delle corse a tempo senza callgrind')
    a.add_argument('--ripiego', choices=['B', 'C'], help='catena del piano §4')
    a.add_argument('--uscita')
    a.add_argument('--lavori', type=int, default=4, help='make -j (64 core: meno, per la memoria)')
    a.add_argument('--riusa-vl0', help='modello VPI della fase 1 già compilato dallo stesso Verilog (64 core)')
    x = a.parse_args()
    n1, n2 = x.n1 or FINESTRA[x.chip][0], x.n2 or FINESTRA[x.chip][1]
    if not CONTROLLO <= n2 or not n1 < n2:
        raise SystemExit(f'serve n1 < n2 e n2 >= {CONTROLLO}')
    lavoro = os.path.abspath(x.lavoro)
    os.makedirs(lavoro, exist_ok=True)
    righe, errori = [], []

    def scrivi(r):
        righe.append(r)
        print(r, flush=True)

    file_v, top, definizioni, fw = verilog(x.chip, lavoro)
    scrivi(f'# T9 {x.chip}: {file_v} (top {top}), Verilator 5.054, ripiego {x.ripiego or "nessuno"}')
    binario, voci, mmio, core, info = costruisci(file_v, top, definizioni, lavoro, x.ripiego, x.chip, x.lavori)
    for r in info:
        scrivi(r)

    # callgrind a N1 e N2 (piano §1), poi la corsa senza callgrind dello stesso binario per il controllo (a)
    ir, ev, imp_cg = {}, {}, {}
    mezzo = (n1 + n2) // 2
    for n in (n1, mezzo, n2):
        cg = os.path.join(lavoro, f'cg_{n}.out')
        uscita, sec = corri(binario, n, fw, callgrind=cg)
        ir[n], ev[n] = ir_totale(cg), ir_eval(cg, top)
        l = leggi(uscita)
        imp_cg[n] = l
        scrivi(f'callgrind {n} cicli: Ir processo {ir[n]}, Ir eval {ev[n]}, {sec:.0f} s (MISURATO)')
    l2, _ = corri(binario, n2, fw)
    l2 = leggi(l2)
    for c in sorted({CONTROLLO, n2}):
        uguale = imp_cg[n2]['impronta'].get(c) == l2['impronta'].get(c) is not None
        scrivi(f'controllo (a) ciclo {c}: impronta con callgrind {imp_cg[n2]["impronta"].get(c)}, senza '
               f'{l2["impronta"].get(c)}: {"uguali" if uguale else "DIVERSE"}')
        if not uguale:
            errori.append(f'controllo (a) ciclo {c}')
    if l2.get('core') != CORE[x.chip]:
        errori.append(f'core nel main {l2.get("core")}, attesi {CORE[x.chip]}')

    # controllo (b): VPI della fase 1
    t0 = time.time()
    rif = riferimento_vpi(file_v, top, definizioni, lavoro, fw, voci, x.riusa_vl0)
    mio = l2['valori'][CONTROLLO]
    diversi = [i for i, (p, q) in enumerate(zip(mio, rif)) if p != q]
    ok_b = len(mio) == len(rif) and not diversi
    scrivi(f'controllo (b) ciclo {CONTROLLO}: {len(rif)} valori letti via VPI (modello della fase 1, '
           f'{time.time() - t0:.0f} s), {"tutti uguali" if ok_b else f"DIVERSI {len(diversi)}, primi {diversi[:5]}"}'
           f'; valori non nulli {sum(1 for v in rif if v)}')
    if not ok_b:
        errori.append('controllo (b)')

    # guasto (prova 3): lo stesso binario senza fronte di clock
    lg, _ = corri(binario, CONTROLLO, fw, senza_clock=True)
    lg = leggi(lg)
    preso = lg['valori'].get(CONTROLLO) is not None and lg['valori'][CONTROLLO] != rif
    scrivi(f'guasto senza clock: impronta {lg["impronta"].get(CONTROLLO)}, '
           f'{"preso (valori diversi da VPI)" if preso else "NON PRESO"}')
    if not preso:
        errori.append('guasto non preso')

    # tempo vero e lavoro giusto (S2, S3)
    nt = x.tempo or TEMPO[x.chip]
    tempi, fine = [], None
    for _ in range(3):
        u, sec = corri(binario, nt, fw)
        tempi.append(sec)
        fine = leggi(u)['fine']
    med = statistics.median(tempi)
    ipc = (ir[n2] - ir[n1]) / (n2 - n1)
    # piano §3 prova 3: linearità solo come informazione (un ciclo vuoto è lineare anche lui)
    atteso = ir[n1] + ipc * (mezzo - n1)
    scrivi(f'linearità (informazione): Ir a {mezzo} cicli {ir[mezzo]}, retta fra N1 e N2 {atteso:.0f}, scarto '
           f'{(ir[mezzo] - atteso) / (ir[n2] - ir[n1]) * 100:+.3f}% del tratto N1-N2')
    ipc_e = (ev[n2] - ev[n1]) / (n2 - n1)
    scrivi(f'tempo {nt} cicli senza callgrind: {", ".join(f"{t:.3f}" for t in tempi)} s, mediana {med:.3f} s, '
           f'{int(float(f"{nt / med:.3g}"))} cicli/s (MISURATO, avvio del processo compreso; fra corse circa ±5%); con {ipc:.0f} istruzioni per ciclo: {ipc * nt / med / 1e9:.2f} x 10^9 '
           f'istruzioni/s (STIMATO: misura su finestre diverse)')
    if fine:
        scrivi(f'corsa a tempo: {fine}')
    if x.chip == 'pico':
        attesa = f'fine testo ok\\n trap {PICO_TRAP} valore {PICO_FINE}'
        if fine != attesa:
            errori.append(f'PicoRV32: atteso "{attesa}", avuto "{fine}"')
    elif x.chip in ('piccolo', 'grande'):
        from prova_rocket import controllo_atteso
        m = re.match(r'fine segno (\S+) valore (\S+)', fine or '')
        if not m or int(m.group(1), 16) != 0xC0FFEE01 or int(m.group(2), 16) != controllo_atteso():
            errori.append(f'Rocket: atteso segno 0xc0ffee01 valore {controllo_atteso():#x}, avuto "{fine}"')
    scrivi(f'RISULTATO {x.chip} n1 {n1} n2 {n2} ir1 {ir[n1]} ir2 {ir[n2]} ev1 {ev[n1]} ev2 {ev[n2]} core {core} '
           f'istruzioni/ciclo {ipc:.0f} eval {ipc_e:.0f} per-core {ipc / core:.0f} (MISURATO)')
    scrivi('ESITO ' + ('tutti i controlli passati' if not errori else 'ERRORI: ' + '; '.join(errori)))
    if x.uscita:
        with open(x.uscita, 'a') as f:
            f.write('\n'.join(righe) + '\n\n')
    return 1 if errori else 0


if __name__ == '__main__':
    sys.exit(main())
