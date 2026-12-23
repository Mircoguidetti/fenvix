"""Quante istruzioni compilate vale ogni operazione del grafo (rilievo del revisore, giro 4): contare le operazioni sbaglia la FPGA più carica,
perché una costante non costa niente e i contatori impacchettati costano più di quel che sembra.

Di ogni operazione si prendono le istruzioni che fa nascere la legalizzazione vera (fase2/compilatore/costo.py). Le LUT poi ne tolgono una parte,
diversa per classe (tipo, larghezza, solo per i contatori o no): quel fattore si trova con i minimi quadrati non negativi sui coni dei registri,
da una parte le operazioni del grafo, dall'altra le istruzioni vere dello stesso registro nei programmi compilati (dopo le LUT).

Uso (python3 con PYTHONPATH sul venv): python3 pesi.py ROCKET.fnx GRAFO.pkl USCITA.pkl CARTELLA_PER_IMPARARE [CARTELLA_DI_CONTROLLO ...]
Una cartella è quella di prepara.py o prepara_corta.py. In ognuna serve anche divisione.pkl, la divisione da cui viene. Alla fine confronta le urgenti per FPGA, stimate e vere.
"""
import collections
import os
import pickle
import random
import sys

import numpy as np

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'quota-scambio')]
import ridividi as R  # noqa: E402  (mette nel percorso compilatore, motore e fnxir)
import anticipa as ANT  # noqa: E402
import catene_mux  # noqa: E402
from costo import costi  # noqa: E402
import dividi as D  # noqa: E402
import fnx  # noqa: E402
sys.path.append(os.path.join(QUI, '..', 'fase3a', 'a2'))
import impacchetta as IP  # noqa: E402
from dividi_urgenti import Grafo  # noqa: E402
from legalizza import CAMPI_REG  # noqa: E402


def classi(fnx_file, g):
    """(classe di ogni operazione, moltiplicatore per larghezza, {registro impacchettato: contatori})."""
    f0 = fnx.leggi_testo(open(fnx_file).read())
    pacchi = collections.defaultdict(list)
    for c, (p, _j) in IP.impacchetta(f0)[1].items():
        pacchi[p].append(c)
    h, _l = ANT.anticipa(catene_mux.catene_mux(f0)[0])
    assert [r['nome'] for r in h.regs.values()] == g.nomi and len(h.nodi) == len(g.args), 'grafo di un altro chip'
    contatori = {c for v in pacchi.values() for c in v}
    ind, op = g.coni
    altri = np.zeros(len(g.args), bool)                      # serve anche a qualcosa che non è un contatore
    for k, v in g.pozzi.items():
        if not (k[0] == 'r' and k[1] in contatori):
            altri[op[ind[v]:ind[v + 1]]] = True
    costo = costi(h)['op']                                   # istruzioni che nascono da ogni operazione, prima delle LUT (costo.py)
    nome, molt = [], []
    for j, (i, (o, w, _a, _i)) in enumerate(h.nodi.items()):
        larga = 'n' if w > 16 else '16' if w > 1 else '1'
        nome.append('const' if o == 'const' else f'{"altro" if altri[j] else "contatore"} {o if o in ("mux", "eq", "ne", "extract", "concat", "memr", "mul") else "resto"} {larga}')
        molt.append(costo.get(i, 0))
    return nome, np.array(molt, float), pacchi


def istruzioni(W, prod, prima, radici):
    """le istruzioni (non SET) da cui dipendono quelle parole."""
    pila, v = [prod[x] for x in radici if x in prod], set()
    while pila:
        k = pila.pop()
        if k not in v and W.istr[k]['nome'] != 'SET':
            v.add(k)
            pila += prima[k]
    return len(v)


def campioni(g, cartella, pacchi, quanti, seme=1):
    posto, r = {n: i for i, n in enumerate(g.nomi)}, random.Random(seme)
    for p in range(8):
        with open(os.path.join(cartella, f'fpga{p}.pkl'), 'rb') as f:
            W = pickle.load(f)['W']
        prod = D.produttori(W)
        prima = [[prod[i[c]] for c in CAMPI_REG if c in i and i[c] in prod] for i in W.istr]
        stato = [s for s in W.stato.values() if s['nome'] in posto or s['nome'] in pacchi]
        molti = [s for s in stato if s['nome'] in pacchi]
        for s in r.sample(stato, min(quanti, len(stato))) + molti:
            cono = g.cono([posto[n] for n in pacchi.get(s['nome'], [s['nome']])])
            if len(cono) >= 20:
                yield np.fromiter(cono, int), istruzioni(W, prod, prima, s['next'])


def main():
    g = Grafo(sys.argv[2])
    nome, molt, pacchi = classi(sys.argv[1], g)
    voci = sorted(set(nome))
    posto = {v: i for i, v in enumerate(voci)}
    K = np.array([posto[n] for n in nome])
    base = np.array([0 if v == 'const' else .7 for v in voci])
    X, Y = [], []
    for c, n in campioni(g, sys.argv[4], pacchi, 200):
        X.append(np.bincount(K[c], weights=molt[c], minlength=len(voci)))
        Y.append(n)
    X, Y = np.array(X), np.array(Y, float)
    S = 1 / np.sqrt(Y + 20)
    A, B = X * S[:, None], Y * S
    forza = .02 * np.trace(A.T @ A) / len(voci)
    H, q, w = A.T @ A + forza * np.eye(len(voci)), A.T @ B + forza * base, base.copy()
    w[voci.index('const')] = 0
    for _ in range(5000):
        for j in range(len(w)):
            if voci[j] != 'const':
                w[j] = max(0, w[j] - (H[j] @ w - q[j]) / H[j, j])
    for v, x, n in sorted(zip(voci, w, X.sum(0)), key=lambda t: -t[2])[:24]:
        print(f'  {v}: {x:.2f}')
    e = X @ w / Y
    print(f'{len(Y)} registri; stima / vero, centili 5 25 50 75 95: {np.percentile(e, [5, 25, 50, 75, 95]).round(2).tolist()}; con peso 1 per operazione: '
          f'{np.percentile(X.sum(1) / Y, [5, 25, 50, 75, 95]).round(2).tolist()}')
    peso = w[K] * molt
    # i singoli coni non dicono quanto costa la parte dei soli contatori (è piccola in ognuno): si prende dai totali della cartella per imparare
    conta = np.array([n.startswith('contatore') for n in nome])
    with open(os.path.join(sys.argv[4], 'divisione.pkl'), 'rb') as f:
        b = g.blocco(pickle.load(f)['blocco_pozzo'])
    man, manca, conto = g.mandati(b), 0, 0
    for p in range(8):
        with open(os.path.join(sys.argv[4], f'fpga{p}.pkl'), 'rb') as f:
            d = pickle.load(f)
        cono = np.fromiter(g.cono([r for r in man if b[g.padrone[r]] == p]), int)
        c = float(peso[cono[conta[cono]]].sum())
        if c > conto:                                       # la FPGA con più contatori
            conto, manca = c, len(R.urgenti(d['W'], d['esporta'])) - float(peso[cono].sum())
    peso[conta] *= 1 + manca / conto
    print(f'solo contatori: {conto:.0f} istruzioni stimate, ne mancano {manca:.0f}: fattore {1 + manca / conto:.2f}')
    with open(sys.argv[3], 'wb') as f:
        pickle.dump(peso, f)
    for c in sys.argv[4:]:
        with open(os.path.join(c, 'divisione.pkl'), 'rb') as f:
            b = g.blocco(pickle.load(f)['blocco_pozzo'])
        man, stima, vero = g.mandati(b), [], []
        for p in range(8):
            with open(os.path.join(c, f'fpga{p}.pkl'), 'rb') as f:
                d = pickle.load(f)
            vero.append(len(R.urgenti(d['W'], d['esporta'])))
            cono = g.cono([r for r in man if b[g.padrone[r]] == p])
            stima.append(round(float(peso[np.fromiter(cono, int)].sum())))
        print(f'{c}: urgenti stimati {stima}\n{" " * len(c)}  veri            {vero}', flush=True)


if __name__ == '__main__':
    main()
