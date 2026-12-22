"""Scambio dentro la macchina con i lotti veri di Rocket: 8 FPGA da 12 x 8 core, parole fra le FPGA dalla matrice di A2
(docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md, valori in comune), un lotto di stato per coppia, `voci` nell'ordine degli XSEND.
Il programma è finto (quando partono gli XSEND e dove vanno le parole lo sceglie questo file), le quantità no.
Per ogni forma dice il conto del caricatore e quanto misura l'RTL, con il trasporto più corto possibile (1 ciclo).
Uso: python3 scambio_a2.py [insieme|fondo|sparsi ...]"""
import collections
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, 'modello'), os.path.join(QUI, 'banco')]
import carica4  # noqa: E402
import prove4  # noqa: E402
import rtl4  # noqa: E402

A2 = [[0, 432, 261, 356, 261, 261, 270, 261], [353, 0, 252, 292, 252, 252, 260, 252], [292, 292, 0, 332, 292, 292, 300, 292],
      [624, 619, 619, 0, 623, 619, 625, 619], [272, 272, 272, 317, 0, 416, 332, 272], [265, 265, 265, 305, 313, 0, 273, 265],
      [451, 451, 451, 491, 465, 451, 0, 451], [335, 335, 335, 376, 335, 335, 344, 0]]
VCPL, X = 4700, 2400


def programma(forma, conf):
    """la FPGA f ha max(A2[f]) valori, messi in giro sui core, e ne manda i primi A2[f][g] alla FPGA g."""
    r, L, nc = random.Random(forma), conf['L'], conf['NX'] * conf['NY']
    istr, regs, cassetta, init, lotti, occupati = collections.defaultdict(list), {}, collections.defaultdict(list), {}, [], collections.Counter()
    for f, manda in enumerate(A2):
        n = max(manda)
        righe, quando = -(-n // nc), {}
        for c in range(nc):
            miei = range(c, n, nc)
            init[f, c] = [[1, 1]] + [[100 + q // nc, q * 7 + f] for q in miei]
            if forma == 'insieme':
                cicli = range(righe + L, righe + L + len(miei))
            elif forma == 'fondo':
                cicli = range(VCPL - L - len(miei), VCPL - L)
            else:
                cicli = sorted(r.sample(range(righe + L, VCPL - L), len(miei)))
            for q, t in zip(miei, cicli):
                istr[f, c] += [(q // nc, 'ADD', dict(rd=100 + q // nc, a=100 + q // nc, b=1)), (t, 'XSEND', dict(slot=q, a=100 + q // nc))]
                regs[f'r{f}_{q}'], quando[q] = dict(w=16, padrone=[[f, c, 100 + q // nc]], copie=[]), t
        for g in range(len(A2)):
            if g != f:
                voci = []
                for q in sorted(range(manda[g]), key=lambda q: (quando[q], q % nc)):
                    c = r.randrange(nc)
                    voci.append(dict(casella=q, stato=[f'r{f}_{q}', 0], posti=[[c, occupati[g, c]]]))
                    cassetta[g, c].append([occupati[g, c], q * 7 + f])
                    occupati[g, c] += 1
                lotti.append(dict(tipo='stato', da=f, a=g, scadenza=max(0, max(quando[v['casella']] for v in voci) + L + X - VCPL), voci=voci))
    for g in range(len(A2)):
        istr[g, 0].append((VCPL - L, 'XRCV', dict(rd=20, posto=0)))
    doc, parole = prove4.a_mano(conf, istr, lotti, X=X, Q=4, F=len(A2), vcpl=VCPL, registri=regs, cassetta=cassetta)
    for k in doc['core']:
        k['init'] = init[k['fpga'], k['core']]
    return doc, parole


def main():
    conf = prove4.GRANDE
    for forma in sys.argv[1:] or ('insieme', 'fondo', 'sparsi'):
        car = carica4.Caricatore(*programma(forma, conf), prove4.limiti(conf))
        prove4.valida(car, 1)
        m = rtl4.Macchina(car, 1, DP=conf['DP'], ritardo=(1, 1))
        m.corsa(2)
        print(f'{forma}: passi di raccolta al più {max(map(len, car.raccolta.values()))}, di consegna {max(map(len, car.consegna.values()))}; '
              f'conto del caricatore senza trasporto {car.scambio_massimo(0, conf["DP"])}; misurato sull\'RTL {m.conti["scambio_max"]} '
              f'(trasporto 1 compreso), pause {m.conti["pause"]}', flush=True)


if __name__ == '__main__':
    main()
