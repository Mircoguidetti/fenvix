"""Quanto posto prende la CL con il core v4, stimato con Yosys (PIANO-sintesi-v4.md §6). Non è Vivado: serve solo a sapere se 8 x 8
core possono stare, e se una catena di logica è troppo lunga (tempi_yosys.py), prima di pagare la sintesi.

Ogni pezzo da solo, con le porte libere (niente viene tolto), poi la somma per 64 core. Il core di oggi si rifà con lo stesso
lettore (`read_slang`). Controllo per un'altra strada: la CL intera 2 x 2 contro la somma dei suoi pezzi 2 x 2.

Uso: python3 stima_yosys.py [--processi 3]      (scrive risultati/stima-yosys.txt; circa 5 minuti)
"""
import argparse
import multiprocessing
import os
import re
import shutil
import subprocess
import tempfile
import time

import tempi_yosys

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.normpath(os.path.join(QUI, '..', '..', '..'))
YOSYS = os.environ.get('FNX_YOSYS', '/home/claude/strumenti/venv-yosys/bin/yowasp-yosys')
V4 = [x.strip() for x in open(os.path.join(QUI, 'sorgenti.txt')) if x.strip() and x[0] != '#']
OGGI = ['lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v', 'lab/rtl-fpga/fase3/rtl/fnx_core.sv']
VOCI = ('LUT', 'LUTRAM', 'SRL', 'FF', 'BRAM36', 'DSP')
LUT_CHIP, BRAM_CHIP, BRAM_LIBERE = 1303680, 2016, 1680     # BRAM libere con la shell: CONFRONTO-D4.md; per le LUT si suppone la stessa parte (STIMATO)
SOGLIA = 0.90
TROPPO = 1.10                                              # un pezzo può essere più lento del core di oggi al più del 10 %
# etichetta: (file, modulo, parametri, volte nella CL 8 x 8, volte nella CL 2 x 2)
PEZZI = {
    'core v4': (V4, 'fnx4_core', '', 64, 4),
    'nodo': (V4, 'fnx_nodo', '-GNX=8', 64, 4),
    'passo 8 x 8': (V4, 'fnx4_passo', '-GDP=3 -GHMAX=14', 1, 0),
    'raccolta 8 x 8': (V4, 'fnx4_raccolta', '-GN=64 -GDT=2', 1, 0),
    'consegna 8 x 8': (V4, 'fnx4_consegna', '-GN=64', 1, 0),
    'anello': (V4, 'fnx4_anello', '', 1, 1),
    'passo 2 x 2': (V4, 'fnx4_passo', '-GDP=3 -GHMAX=2', 0, 1),
    'raccolta 2 x 2': (V4, 'fnx4_raccolta', '-GN=4 -GDT=2', 0, 1),
    'consegna 2 x 2': (V4, 'fnx4_consegna', '-GN=4', 0, 1),
    'CL intera 2 x 2': (V4, 'fnx_cl', '-GNX=2 -GNY=2', 0, 0),
    'core di oggi': (OGGI, 'fnx_core', '', 0, 0),
}


def yosys(cart, comandi):
    r = subprocess.run([YOSYS, '-Q', '-T', '-p', comandi], cwd=cart, capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(f'{comandi[:200]}\n{r.stdout[-1500:]}{r.stderr[-1500:]}')


def pezzo(nome):
    t0, (file, modulo, par, *_) = time.time(), PEZZI[nome]
    cart = tempfile.mkdtemp(prefix='stima-yosys-')
    try:
        for f in file:
            shutil.copy(os.path.join(RADICE, f), cart)
        # due processi: in uno solo, dopo read_slang, la sintesi a volte finisce prima di scrivere il conto
        yosys(cart, f'read_slang --threads 1 --top {modulo} {par} {" ".join(os.path.basename(f) for f in file)}; write_rtlil a.il')
        yosys(cart, f'read_rtlil a.il; synth_xilinx -flatten -family xcup -top {modulo}; tee -q -o b.stat stat; write_json b.json')
        tempi = tempi_yosys.peggiore(os.path.join(cart, 'b.json'), modulo)
        c = {b: int(a) for a, b in re.findall(r'^ +(\d+) +([A-Z][A-Z0-9_]+)$', open(os.path.join(cart, 'b.stat')).read(), re.M)}
    finally:
        shutil.rmtree(cart, ignore_errors=True)
    som = lambda f: sum(n * f(k) for k, n in c.items())
    v = dict(LUT=som(lambda k: bool(re.fullmatch('LUT[1-6]', k))),
             LUTRAM=som(lambda k: {'RAM64M8': 8, 'RAM32M16': 8, 'RAM64M': 4, 'RAM32M': 4, 'RAM64X1D': 2, 'RAM128X1D': 4, 'RAM256X1D': 8, 'RAM32X1D': 2}.get(k, 0)),
             SRL=som(lambda k: k.startswith('SRL')), FF=som(lambda k: k.startswith('FD')),
             BRAM36=som(lambda k: {'RAMB36E2': 1, 'RAMB18E2': .5}.get(k, 0)), DSP=som(lambda k: k.startswith('DSP')))
    conosciute = re.compile(r'LUT[1-6]|RAM(64M8|32M16|64M|32M|64X1D|128X1D|256X1D|32X1D)|SRL\w+|FD\w+|RAMB(36|18)E2|DSP\w+|BUFG|IBUF|OBUF|INV|CARRY[48]|MUXF[789]')
    strane = [k for k in c if not conosciute.fullmatch(k)]
    assert not strane and v['LUT'], (nome, strane, c)
    return nome, v, tempi, time.time() - t0


if __name__ == '__main__':
    a = argparse.ArgumentParser()
    a.add_argument('--processi', type=int, default=3)
    a = a.parse_args()
    ordine = sorted(PEZZI, key=lambda n: ('intera' not in n, '8 x 8' not in n))
    with multiprocessing.get_context('fork').Pool(a.processi) as pool:
        ris = {n: (v, s, t) for n, v, t, s in pool.imap_unordered(pezzo, ordine, chunksize=1)}
    righe = [f'# {subprocess.run([YOSYS, "-V"], capture_output=True, text=True).stdout.split(" (")[0]}, read_slang, synth_xilinx -flatten -family xcup. '
             'MISURATO con Yosys; per Vivado è una STIMA',
             f'{"pezzo":18s}' + ''.join(f'{v:>9s}' for v in VOCI) + '   nella CL 8 x 8']
    for n, p in PEZZI.items():
        righe.append(f'{n:18s}' + ''.join(f'{ris[n][0][v]:9g}' for v in VOCI) + f'   x {p[3]}')
        print(f'{n}: {ris[n][1]:.0f} s', flush=True)
    somma = lambda k: {v: sum(ris[n][0][v] * p[k] for n, p in PEZZI.items()) for v in VOCI}
    t8, t2, intera = somma(3), somma(4), ris['CL intera 2 x 2'][0]
    resto = {v: intera[v] - t2[v] for v in VOCI}                # ponte, registri della macchina, letture dell'host
    riga = lambda n, d: f'{n:18s}' + ''.join(f'{d[v]:9g}' for v in VOCI)
    righe += ['', riga('somma 8 x 8', t8) + '   senza ponte e registri della macchina', riga('somma 2 x 2', t2), riga('intera 2 x 2', intera),
              riga('differenza', resto) + '   ponte e registri della macchina, meno quello che Yosys semplifica fra un pezzo e l\'altro']
    lut = t8['LUT'] + t8['LUTRAM'] + t8['SRL'] + resto['LUT'] + resto['LUTRAM'] + resto['SRL']
    bram, oggi = t8['BRAM36'] + max(0, resto['BRAM36']), ris['core di oggi'][0]
    lut_libere = LUT_CHIP * BRAM_LIBERE / BRAM_CHIP
    righe += ['', f'8 x 8: {lut:.0f} LUT in tutto ({100 * lut / LUT_CHIP:.1f} % del chip, {100 * lut / lut_libere:.1f} % di quelle libere, se la shell tiene delle LUT la stessa parte che delle BRAM)',
              f'8 x 8: {bram:g} BRAM36, {100 * bram / BRAM_LIBERE:.1f} % delle {BRAM_LIBERE} libere (soglia {100 * SOGLIA:.0f} %): {"ci sta" if bram <= SOGLIA * BRAM_LIBERE else "SOPRA LA SOGLIA"}',
              f'core di oggi, 64: {64 * (oggi["LUT"] + oggi["LUTRAM"] + oggi["SRL"])} LUT, {64 * oggi["BRAM36"]:g} BRAM36, senza nodi, ponte e macchina']
    metro = ris['core di oggi'][2][0]
    righe += ['', f'# Percorso peggiore dentro ogni pezzo, STIMATO dalla rete di Yosys (tempi_yosys.py); il metro è il core di oggi. Soglia {TROPPO:g} volte',
              f'{"pezzo":18s}{"ns":>6s}{"livelli":>9s}{"volte":>7s}  da -> a']
    lente = []
    for n in PEZZI:
        if not ris[n][2]:
            righe.append(f'{n:18s}  tutti i percorsi entrano da un altro pezzo: vedi la CL intera')
            continue
        ns, liv, da, a = ris[n][2]
        righe.append(f'{n:18s}{ns:6.2f}{liv:9d}{ns / metro:7.2f}  {da} -> {a}')
        lente += [n] * (ns > TROPPO * metro)
    righe += [f'TROPPO LENTI: {", ".join(lente)}' if lente else 'nessun pezzo oltre la soglia']
    os.makedirs(os.path.join(QUI, 'risultati'), exist_ok=True)
    with open(os.path.join(QUI, 'risultati', 'stima-yosys.txt'), 'w') as f:
        f.write('\n'.join(righe) + '\n')
    print('\n'.join(righe))
