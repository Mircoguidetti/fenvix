"""Misura del compilatore per F FPGA (FRA-FPGA.md prova 5): per un chip FNX-IR e i valori di F dati, compila con
`compila_fpga` (k scelto dalla regola di C5a, o `--k`) e stampa: operazioni prima e dopo le letture anticipate,
letture anticipate (solo le tagliate, X1 voce B), operazioni per FPGA e copie, vertice più grande, k, VCPL per FPGA e
della macchina, parole scambiate per ciclo (totale e coppia più carica), tempi, memoria di picco. Non esegue il
programma (la prova di correttezza è `prova_rocket_cpp.py --F`).

Uso (venv con KaHyPar): /home/claude/strumenti/venv/bin/python misura_fra_fpga.py FILE.fnx F [F ...] [--k K] [--alfa A]
"""
import argparse
import hashlib
import os
import resource
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import compila_fpga  # noqa: E402
import fnx  # noqa: E402


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('F', type=int, nargs='+')
    a.add_argument('--k', type=int)
    a.add_argument('--alfa', type=float, default=1.0)
    a.add_argument('--senza-sposta', action='store_true')     # voce C (SPOSTA.md §4)
    a = a.parse_args()
    testo = open(a.fnx).read()
    print(f'# {a.fnx} (sha {hashlib.sha256(testo.encode()).hexdigest()[:16]})', flush=True)
    f = fnx.leggi_testo(testo)
    for F in a.F:
        t = time.time()
        _doc, _prog, i = compila_fpga.compila_fpga(f, F, k=a.k, alfa=a.alfa, sposta=not a.senza_sposta)
        coppie = sorted(i['coppie'].items(), key=lambda x: -x[1])[:1] if F > 1 else []
        rip = {p: (r['giri'], r['candidati'], r['istruzioni'], r['prima'], r['dopo'])
               for p, r in i.get('riparto_registri', {}).items()}   # REGISTRI.md: giri, candidati, istruzioni, prima, dopo
        print(f'F={F}, alfa {a.alfa}: k {i["k"]}, VCPL {i["vcpl"]}' + (
            f' (per FPGA {i["vcpl_fpga"]}); operazioni {i["operazioni"]}, con le letture anticipate '
            f'{i["dopo_anticipa"]} ({i["letture_anticipate"]} letture anticipate su {i["letture_anticipabili"]}); '
            f'per FPGA {i["operazioni_fpga"]}, totale {sum(i["operazioni_fpga"])} = '
            f'{sum(i["operazioni_fpga"]) / i["operazioni"]:.3f} x il chip; vertice più grande {i["vertice_piu_grande"]}; km1 {i["km1"]:.0f}; divisione {i["divisione"]}; '
            f'parole scambiate {i["parole_scambiate"]}, coppia più carica {coppie}; '
            f'spostate {[(p, s["vcpl_prima"], s["vcpl_dopo"], t) for p, s, t in i["sposta"]]}; '
            f'riparto dei registri {rip}; tempi {{{", ".join(f"{x}: {y:.0f} s" for x, y in i["secondi"].items())}}}'
            if F > 1 else '') +
            f'; in tutto {time.time() - t:.0f} s, picco {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024} MiB',
            flush=True)


if __name__ == '__main__':
    main()
