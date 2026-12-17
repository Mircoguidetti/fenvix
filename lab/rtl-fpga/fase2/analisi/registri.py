"""Salvataggio dei registri (PROGETTO-fase2.md T3 passo 5): di che cosa sono fatti i registri dei core più carichi?
Compila un FNX-IR come misura_fra_fpga.py (F, k per FPGA) e, al posto dell'allocazione dei registri del compilatore,
misura per ogni core (stesso conto di calendario._registri, copiato qui senza il tetto di 2.048):
  - fissi: parole di stato (padrone e copie), costanti, ingressi (oggi tenuti per tutto il Vcycle);
  - picco dei valori temporanei (scansione lineare sui tempi veri);
  - registri usati dal compilatore di oggi (fissi + temporanei);
  - con le parole di stato vive solo prima dell'ultima lettura e dopo la scrittura del valore nuovo ("buchi"):
    picco del numero di valori vivi nello stesso istante (limite inferiore per qualsiasi allocazione senza memoria).
Il compilatore non si tocca: si sostituisce calendario._registri solo in questo processo e poi si richiama
l'originale con il tetto (che si ferma come oggi se un core supera 2.048).
Uso: venv/python analisi/registri.py file.fnx F K [--primi N]
"""
import argparse
import collections
import hashlib
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import calendario  # noqa: E402
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402

INF = calendario.INF
RIGHE = []
DETTAGLI = []


def misura(P, W):
    nodi = P.nodi
    fine_lettura = collections.defaultdict(lambda: -1)
    for z in nodi:
        for x in z.legge:
            fine_lettura[(z.core, x)] = max(fine_lettura[(z.core, x)], z.t)
    stato = collections.defaultdict(set)
    for x, o in P.padrone.items():
        stato[o].add(x)
        for c in P.copie[x]:
            stato[c].add(x)
    scritto = {}                                         # (core, parola di stato) -> istante della scrittura
    for z in nodi:
        if z.tipo in ('scrivi', 'copia'):
            c = z.core if z.tipo == 'scrivi' else z.dest
            scritto[(c, z.x)] = z.t
    vite = collections.defaultdict(list)
    uscite = {x for _n, _w, xs in W.uscite for x in xs}
    for z in nodi:
        if z.tipo == 'op' and z.scrive is not None:
            fine = INF if z.scrive in uscite else fine_lettura[(z.core, z.scrive)]
            vite[z.core].append((z.t, max(fine, z.t), z.scrive))
        elif z.tipo == 'invio':
            vite[z.dest].append((z.t, fine_lettura[(z.dest, z.x)], z.x))
    tutti = set(vite) | set(stato) | set(P.cost) | set(P.ingr)
    per_core = []
    for c in tutti:
        st, co, ing = len(stato.get(c, ())), len(P.cost.get(c, {})), len(P.ingr.get(c, ()))
        eventi = []
        for a, b, _x in vite[c]:
            eventi += [(a, 1), (b, -1)]          # come calendario._registri: libero quando fine <= inizio
        eventi.sort()
        vivi = picco = 0
        for _t, d in eventi:
            vivi += d
            picco = max(picco, vivi)
        # con i buchi: stato vivo in [0, ultima lettura] e [scrittura, fine]; costanti e ingressi sempre
        ev2 = list(eventi)
        for x in stato.get(c, ()):
            ul = fine_lettura[(c, x)]
            sc = scritto.get((c, x))
            if sc is None or ul >= sc:
                ev2 += [(0, 1), (INF, -1)]
            else:
                ev2 += [(0, 1), (ul, -1), (sc, 1), (INF, -1)]
        ev2 += [(0, co + ing), (INF, -(co + ing))]
        ev2.sort()
        vivi = picco2 = 0
        for _t, d in ev2:
            vivi += d
            picco2 = max(picco2, vivi)
        per_core.append((st + co + ing + picco, c, st, co, ing, picco, picco2, len(vite[c])))
    per_core.sort(reverse=True)
    RIGHE.append(per_core)
    c_top = per_core[0][1]                       # da dove vengono gli ingressi del core con più registri
    nomi = collections.Counter(d['nome'] for d in W.ingressi.values() for x in d['parole']
                               if x in P.ingr.get(c_top, ()))
    DETTAGLI.append((c_top, len(W.ingressi), sum(len(d['parole']) for d in W.ingressi.values()),
                     nomi.most_common(8), len(nomi)))


def main():
    compila.RIPARO_REGISTRI = False             # REGISTRI.md §3 punto 4: si misura la divisione di KaHyPar com'è
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('F', type=int)
    a.add_argument('k', type=int)
    a.add_argument('--primi', type=int, default=10)
    x = a.parse_args()
    testo = open(x.fnx).read()
    print(f'# {x.fnx} (sha {hashlib.sha256(testo.encode()).hexdigest()[:16]}), F {x.F}, k {x.k} per FPGA')
    f = fnx.leggi_testo(testo)
    originale = calendario._registri

    def avvolta(P, W):
        misura(P, W)
        return originale(P, W)
    calendario._registri = avvolta
    t0 = time.time()
    esito = 'compilato'
    try:
        _d, _p, info = compila_fpga.compila_fpga(f, x.F, k=x.k)
        esito += f', VCPL {info["vcpl"]}'
    except calendario.ErroreCalendario as e:
        esito = f'ErroreCalendario: {e}'
    print(f'{esito}; {time.time() - t0:.0f} s; chiamate a pianifica misurate {len(RIGHE)} (con F > 1 una per FPGA; i passi dello spostamento ne aggiungono)')
    print('per chiamata a pianifica (colonna FPGA: numero della chiamata), i core con più registri (oggi = fissi + picco dei temporanei):')
    print('  FPGA core  oggi  stato costanti ingressi  temporanei  con-buchi  valori-scritti')
    for p, per_core in enumerate(RIGHE):
        for oggi, c, st, co, ing, picco, picco2, nv in per_core[:x.primi]:
            print(f'  {p:4d} {c:4d} {oggi:5d} {st:6d} {co:8d} {ing:8d} {picco:11d} {picco2:10d} {nv:15d}')
        sopra = sum(1 for r in per_core if r[0] > 2048)
        sopra2 = sum(1 for r in per_core if r[6] > 2048)
        print(f'  FPGA {p}: core sopra 2.048 oggi {sopra}, con i buchi {sopra2}, su {len(per_core)}')
        c_top, n_ing, n_par, primi, n_nomi = DETTAGLI[p]
        print(f'  FPGA {p}: ingressi del pezzo {n_ing} ({n_par} parole); il core {c_top} legge parole di {n_nomi} '
              f'ingressi, i primi {primi}')


if __name__ == '__main__':
    main()
