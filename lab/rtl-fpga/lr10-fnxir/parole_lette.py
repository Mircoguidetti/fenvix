"""lr10-fnxir, punti 3 e 4: le parole dello scambio che nella FPGA d'arrivo nessuno legge. Un registro largo si scambia intero
(dividi_fpga conta tutte le sue parole da 16 bit) anche se di là ne serve una sola. Per ogni FPGA (pezzi_lr10.py prepara),
senza dividere in core: parole di `x:...` che nessuna istruzione, nessun next e nessuna uscita legge, dopo le LUT.
Scrive le matrici 8 x 8: `letti` = parole scambiate meno quelle non lette; `letti_a` = in più, valori da meno di 16 bit che
restano impacchettati per padrone e insieme di FPGA che li leggono (regola a di misura_lr10.py).
Uso: python -I parole_lette.py una CARTELLA P               -> CARTELLA/lette-pP.tsv  (nome, parole totali, non lette)
     python -I parole_lette.py somma CARTELLA ATT.tsv       -> stampa i totali e le matrici
"""
import collections
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
F2 = os.path.join(QUI, '..', 'fase2')
sys.path[:0] = [os.path.join(F2, 'compilatore'), os.path.join(F2, 'motore'), os.path.join(QUI, '..', 'fase1', 'fnxir')]
F = 8


def una(cartella, p):
    import bilancia
    import compila_fpga as CF
    import dividi as D
    import fnx
    import legalizza
    import lut as LUT
    W, _b = bilancia.bilancia(legalizza.legalizza(fnx.leggi_testo(open(os.path.join(cartella, f'p{p}.fnx')).read())))
    W, _i = LUT.fondi(W)
    istr = {d[c] for d in W.istr if d['nome'] != 'SET' for c in D.CAMPI_REG if c in d}
    letti = istr | {n for s in W.stato.values() for n in s['next']} | {x for _n, _w, xs in W.uscite for x in xs}
    prod = D.produttori(W)
    senza = sum(1 for s in W.stato.values() for x, n in zip(s['parole'], s['next']) if n not in prod and x not in istr)
    tot = no = 0
    with open(os.path.join(cartella, f'lette-p{p}.tsv'), 'w') as h:
        for d in W.ingressi.values():
            if d['nome'].startswith(CF.COPIA):
                n = sum(1 for x in d['parole'] if x not in letti)
                h.write(f"{d['nome'][len(CF.COPIA):]}\t{len(d['parole'])}\t{n}\n")
                tot += len(d['parole'])
                no += n
    print(f'FPGA {p}: parole che arrivano {tot}, che nessuno legge {no}; altre parole di stato nel primo core {senza}')


def somma(cartella, att):
    non = [{} for _ in range(F)]
    for p in range(F):
        for r in open(os.path.join(cartella, f'lette-p{p}.tsv')):
            n, t, x = r.rstrip('\n').split('\t')
            non[p][n] = (int(t), int(x))
    m, a, gruppi = collections.Counter(), collections.Counter(), collections.Counter()
    tolte = 0
    for r in open(att):
        n, w, o, q = r.rstrip('\n').split('\t')
        w, o = int(w), int(o)
        chi = []
        for p in map(int, q.split(',')):
            t, x = non[p][n]
            if t != -(-w // 16):
                sys.exit(f'{n}: parole diverse fra la divisione e il pezzo {p}')
            tolte += x
            m[(o, p)] += t - x
            if w >= 16:
                a[(o, p)] += t - x
            elif not x:
                chi.append(p)
        if chi:
            gruppi[(o, tuple(chi))] += w
    for (o, q), bit in gruppi.items():
        for p in q:
            a[(o, p)] += -(-bit // 16)
    print(f'parole_non_lette {tolte}\nparole_scambiate_lette {sum(m.values())}\nparole_lette_e_stretti_impacchettati_a {sum(a.values())}')
    for nome, y in (('letti', m), ('letti_a', a)):
        for o in range(F):
            print(f'{nome}_da_{o}', ' '.join(str(y[(o, p)]) for p in range(F)))


if __name__ == '__main__':
    x = sys.argv[1:]
    if x[:1] == ['una'] and len(x) == 3:
        una(x[1], int(x[2]))
    elif x[:1] == ['somma'] and len(x) == 3:
        somma(x[1], x[2])
    else:
        sys.exit(__doc__)
