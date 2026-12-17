"""Traguardo M-GEN (PROGETTO-fase2, "Ordine dei lavori"; COMPILATORE.md §3): un chip FNX-IR legalizzato, con gli
alberi bilanciati (C5a, `--senza-bilancia` per toglierli) e i coni fusi in LUT (C5, `--senza-lut`), compilato con
il k scelto da `compila` (C5a: il più piccolo con VCPL al più 1,05 volte il migliore fino a `--k-max`), scritto su
file (JSON + binario, ISA §8), riletto ed eseguito nel modello Python di riferimento,
uguale all'interprete della fase 1 a ogni ciclo (uscite, registri, memorie, copie).

Ingressi come `fase1/prova_rocket.py`: `reset` alto nei primi 20 cicli e di nuovo per 20 cicli a metà prova, gli
altri ingressi (se ci sono) a caso con seme fisso.
Uso (KaHyPar è nel venv): /home/claude/strumenti/venv/bin/python mgen.py FILE.fnx [--cicli N] [--L 14] [--k K]
    [--k-max 256] [--senza-bilancia] [--senza-lut]
"""
import argparse
import collections
import hashlib
import os
import random
import resource
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, '..', 'motore'))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import bilancia  # noqa: E402
import catene_mux  # noqa: E402
import compila  # noqa: E402
import lut  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402
import isa as ISA  # noqa: E402
import legalizza  # noqa: E402
import modello_rif  # noqa: E402


def argomenti(argv=None):
    p = argparse.ArgumentParser()
    p.add_argument('fnx')
    p.add_argument('--cicli', type=int, default=300)
    p.add_argument('--L', type=int, default=14)
    p.add_argument('--k', type=int, default=None)
    p.add_argument('--k-max', type=int, default=compila.K_MAX)
    p.add_argument('--senza-bilancia', action='store_true')
    p.add_argument('--senza-catene', action='store_true')       # T6: senza le catene di mux ad albero
    p.add_argument('--senza-lut', action='store_true')
    p.add_argument('--senza-sposta', action='store_true')     # voce C: senza lo spostamento di alberi (SPOSTA.md §4)
    return p.parse_args(argv)


def main(argv=None):
    a = argomenti(argv)
    testo = open(a.fnx).read()
    print(f'chip {a.fnx}, sha256 {hashlib.sha256(testo.encode()).hexdigest()[:16]}, L = {a.L}, {a.cicli} cicli')
    t0 = time.time()
    f = fnx.leggi_testo(testo)
    W = legalizza.legalizza(f if a.senza_catene else catene_mux.catene_mux(f)[0])
    n_leg = len(W.istr)
    bil = None
    if not a.senza_bilancia:
        W, bil = bilancia.bilancia(W)
    t1 = time.time()
    tab = ISA.leggi_tabella()
    doc, prog, info = compila.compila(W, k=a.k, L=a.L, tab=tab, k_max=a.k_max, lut=not a.senza_lut,
                                    sposta=not a.senza_sposta)
    t2 = time.time()
    with tempfile.TemporaryDirectory() as d:
        nome = os.path.join(d, 'chip')
        modello_rif.scrivi_file(nome, doc, prog, tab)
        byte = os.path.getsize(nome + '.fnxp.bin') + os.path.getsize(nome + '.fnxp.json')
        m = modello_rif.Macchina(modello_rif.Programma.da_file(nome, tab))
    rif = interprete.Interprete(f)
    r = random.Random(1)
    altri = [(n, w) for _i, n, w in f.ingressi if n != 'reset']
    meta = a.cicli // 2
    t3 = time.time()
    for c in range(a.cicli):
        val = {n: r.getrandbits(w) for n, w in altri}
        if any(n == 'reset' for _i, n, _w in f.ingressi):
            val['reset'] = 1 if c < 20 or meta <= c < meta + 20 else 0
        rif.imposta(val)
        atteso = rif.valuta()
        rif.fronte()
        if val:
            m.scrivi_ingressi(val)
        s = m.vcycle()
        if s['uscite'] != atteso:
            raise SystemExit(f'ciclo {c}: uscite diverse')
        for n, v in rif.stato().items():
            if s['registri'].get(n, s['memorie'].get(n)) != v:
                raise SystemExit(f'ciclo {c}: {n} diverso')
    t4 = time.time()
    ist, nop, reg = info['istruzioni'], info['nop'], info['registri']
    Wc = W if a.senza_lut else lut.fondi(W)[0]           # il cammino del programma compilato (dopo la LUT)
    minimo = cammino(Wc) * a.L
    print(f'legalizzazione: {len(f.nodi)} operazioni FNX-IR -> {n_leg} istruzioni FNX-W; alberi bilanciati (C5a): '
          f'{bil["alberi"] if bil else "no (--senza-bilancia)"}; {len(W.istr)} istruzioni, {t1 - t0:.1f} s')
    print(f'compilazione: k = {info["k"]} (toro {info["NX"]} x {info["NY"]}), k scartati {info.get("scartati", "nessuno: k dato")}, '
          f'VCPL dei k provati {info.get("provati", "nessuno: k dato")}, '
          f'KaHyPar km1 {info["km1"]} in {info["kahypar_s"]:.1f} s, in tutto {t2 - t1:.1f} s')
    print(f'VCPL {info["vcpl"]} cicli del core; minimo del cammino critico {minimo} ({cammino(Wc)} istruzioni x L), '
          f'rapporto {info["vcpl"] / minimo:.3f}')
    print(f'parole di programma per core: max {max(ist.values())}, min {min(ist.values())}, in tutto '
          f'{sum(ist.values())}; di cui NOP: max {max(nop.values())}, in tutto {sum(nop.values())}')
    print(f'invii {info["invii"]}, copie dello stato {info["copie"]}, scritture del padrone '
          f'{info["scritture_padrone"]}; registri per core max {max(reg.values())}')
    if info.get('sposta'):
        print(f'spostamento di alberi (voce C): {dict((x, y) for x, y in info["sposta"].items() if x != "core_dividi")}')
    if info.get('riparto_registri'):
        rr = info['riparto_registri']
        print(f'riparto dei registri: giri {rr["giri"]}, candidati {rr["candidati"]}, istruzioni {rr["istruzioni"]}, '
              f'prima {rr["prima"]}, dopo {rr["dopo"]}')
    if info.get('lut'):
        print(f'LUT (C5): {info["lut"]}')
    print(f'file del programma: {byte} byte (JSON + binario), riletto con da_file')
    print(f'{a.cicli} cicli uguali all\'interprete (uscite, registri, memorie; copie controllate dal modello), '
          f'{t4 - t3:.1f} s')
    print(f'memoria massima del processo: {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1e6:.2f} GB')


def cammino(W):
    """cammino critico in istruzioni FNX-W senza le SET (le costanti sono in init, COMPILATORE.md C1)."""
    prod = {d['rd']: k for k, d in enumerate(W.istr) if d['rd'] is not None}
    prof = collections.defaultdict(int)
    for k, d in enumerate(W.istr):
        if d['nome'] == 'SET':
            continue
        prof[k] = 1 + max([prof[prod[d[c]]] for c in legalizza.CAMPI_REG if c in d and d[c] in prod], default=0)
    return max(prof.values(), default=1)


if __name__ == '__main__':
    main()
