"""Come quota-scambio/prepara.py, ma con una divisione qualunque fra le 8 FPGA e senza la divisione fra i core di oggi, che
`ridividi.py` rifà comunque: per ogni FPGA salva programma FNX-W dopo le LUT, chi manda e chi legge. I passi sono gli stessi.
La divisione fra i core salvata qui è solo un segnaposto: insieme.py e gli altri vogliono quella vera, che ci mette metti_div.py.
Con --uguale-a CARTELLA controlla che programma, parole mandate e parole in arrivo siano quelli di quella cartella.

Uso (python del venv): python -I prepara_corta.py ROCKET.fnx ORDINE(a0|a1|a2) DIVISIONE.pkl USCITA [--processi 3] [--uguale-a CARTELLA]
"""
import argparse
import collections
import multiprocessing
import os
import pickle
import sys
import time
import types

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'fase3a', 'a2'), os.path.join(QUI, '..', 'fase2', 'compilatore'),
                os.path.join(QUI, '..', 'fase2', 'motore'), os.path.join(QUI, '..', 'fase1', 'fnxir')]
import fnx  # noqa: E402
import impacchetta as IP  # noqa: E402
import misura as M  # noqa: E402

F, K = 8, 96


def fa(p):
    import bilancia
    import compila_fpga as CF
    import legalizza
    import lut
    W, _b = bilancia.bilancia(legalizza.legalizza(PEZZI[p][0]))
    esporta = {x: CASELLE[p][(s['nome'], j)] for s in W.stato.values() for j, x in enumerate(s['parole']) if (s['nome'], j) in CASELLE[p]}
    arrivi = {}
    for q in W.ingressi.values():
        if q['nome'].startswith(CF.COPIA):
            nome = q['nome'][len(CF.COPIA):]
            for j, y in enumerate(q['parole']):
                arrivi[y] = (PADRONE[nome], CASELLE[PADRONE[nome]][(nome, j)])
    W, _il = lut.fondi(W)
    nx = next(i for i in range(1, K + 1) if i * i >= K)
    d = dict(W=W, div=types.SimpleNamespace(NX=nx, NY=(K + nx - 1) // nx, k=K, km1=0), esporta=esporta, arrivi=arrivi, vcpl=0)
    with open(os.path.join(USCITA, f'fpga{p}.pkl'), 'wb') as h:
        pickle.dump(d, h)
    uguale = None
    if CONFRONTO:
        with open(os.path.join(CONFRONTO, f'fpga{p}.pkl'), 'rb') as h:
            v = pickle.load(h)
        uguale = v['W'].istr == W.istr and v['esporta'] == esporta and v['arrivi'] == arrivi and (v['div'].NX, v['div'].NY) == (d['div'].NX, d['div'].NY)
    return len(W.istr), len(esporta), len(arrivi), uguale


def main():
    global PEZZI, CASELLE, PADRONE, USCITA, CONFRONTO
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('ordine', choices=['a0', 'a1', 'a2'])
    a.add_argument('divisione')
    a.add_argument('uscita')
    a.add_argument('--processi', type=int, default=3)
    a.add_argument('--uguale-a')
    x = a.parse_args()
    USCITA, CONFRONTO = x.uscita, x.uguale_a
    os.makedirs(USCITA, exist_ok=True)
    import anticipa as ANT
    import catene_mux
    import compila_fpga as CF
    import dividi_fpga as DF
    t0 = time.time()
    f0 = fnx.leggi_testo(open(x.fnx).read())
    div = M.carica(x.divisione, M.impronta_file(x.fnx))
    f, mappa = IP.impacchetta(f0)
    f = fnx.leggi_testo(f.testo())
    rinomina = {}
    if x.ordine != 'a0':
        f, rinomina = M.rimescola(f, int(x.ordine[1]), lambda n: 'count_pacco_' in n)
    f, _i = catene_mux.catene_mux(f)
    g, letture = ANT.anticipa(f)
    d = DF.dividi_fpga(g, F, fissa=M.fissa_per(g, div, rinomina, M.padroni_pacchi(mappa, div['fpga_nome'])))
    id_d = {r['nome']: i for i, r in g.regs.items()}
    tagliate = [i for i, n in letture.items() if any(id_d[n] in d.letti[p] for p in range(F) if p != d.fpga_reg[id_d[n]])]
    g, _l = ANT.anticipa(f, solo=tagliate)
    d = DF.dividi_fpga(g, F, fissa=d.blocco_pozzo)
    PEZZI = [CF.pezzo(g, d, p) for p in range(F)]
    legge = collections.defaultdict(set)
    for p, (_h, esterni) in enumerate(PEZZI):
        for n in esterni:
            legge[n].add(p)
    CASELLE, PADRONE = [dict() for _ in range(F)], {}
    matrice = [[0] * F for _ in range(F)]
    # niente deve sparire: ogni registro, memoria e uscita in una FPGA sola
    assert sum(len(q[0].regs) for q in PEZZI) == len(g.regs) and sum(len(q[0].mems) for q in PEZZI) == len(g.mems)
    assert sum(len(q[0].uscite) for q in PEZZI) == len(g.uscite)
    for i, r in g.regs.items():
        if legge[r['nome']]:
            o = PADRONE[r['nome']] = d.fpga_reg[i]
            for j in range(-(-r['larghezza'] // 16)):
                CASELLE[o][(r['nome'], j)] = len(CASELLE[o])
                for p in legge[r['nome']]:
                    matrice[o][p] += 1
    del f, f0, g, d
    print(f'divisa: {time.time() - t0:.0f} s, letture anticipate {len(tagliate)}, parole {sum(map(sum, matrice))}', flush=True)
    print('vcpl 1\nvcpl_senza_sposta 1')                         # segnaposto: otto.py --matrice le chiede, non entrano nel tempo di scambio
    for o, riga in enumerate(matrice):
        print(f'coppie_da_{o}', *riga)
    with multiprocessing.get_context('fork').Pool(x.processi, maxtasksperchild=1) as pool:
        r = pool.map(fa, range(F), chunksize=1)
    assert sum(q[2] for q in r) == sum(map(sum, matrice)), 'parole in arrivo diverse da quelle mandate'
    print(f'istruzioni per FPGA {[q[0] for q in r]}, {time.time() - t0:.0f} s', flush=True)
    if CONFRONTO:
        print(f'uguale a {os.path.basename(CONFRONTO)}: {[q[3] for q in r]}')
        assert all(q[3] for q in r)


if __name__ == '__main__':
    main()
