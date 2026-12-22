"""Passo 1 (docs/rtl-fpga/quota-scambio/PIANO.md §3): le compilazioni di A2 (a) a k 96 rifatte, e per ogni FPGA quello che
serve a rifare il calendario: programma FNX-W dopo le LUT, divisione fra i core dopo lo spostamento, chi manda e chi legge.

Il compilatore della fase 2 e misura.py di A2 si usano da fuori. I passi sono quelli di `compila_fpga.compila_fpga` con F = 8, k dato,
catene, bilanciamento, LUT, `solo_tagliate` e spostamento; di diverso c'è solo che le 8 FPGA si compilano in processi separati.
Si ferma se VCPL per FPGA o matrice delle parole non sono quelli salvati da A2 (fase3a/risultati/a2-misura/).

Uso: python -I prepara.py FNX ORDINE(a0|a1|a2) --divisione-oggi FILE.pkl --uscita CARTELLA [--processi N]
"""
import argparse
import collections
import multiprocessing
import os
import pickle
import resource
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
A2 = os.path.join(QUI, '..', 'fase3a', 'a2')
sys.path[:0] = [A2, os.path.join(QUI, '..', 'fase2', 'compilatore'), os.path.join(QUI, '..', 'fase2', 'motore'),
                os.path.join(QUI, '..', 'fase1', 'fnxir')]
import fnx  # noqa: E402
import impacchetta as IP  # noqa: E402
import misura as M  # noqa: E402

F, K, L = 8, 96, 14


def compila_una(p):
    """FPGA p: legalizza, bilancia, compila senza spostamento (come `compila_fpga.tutte`). Il programma non serve: si butta."""
    import bilancia
    import compila
    import legalizza
    W, _b = bilancia.bilancia(legalizza.legalizza(PEZZI[p][0]))
    esporta = {x: CASELLE[p][(s['nome'], j)] for s in W.stato.values() for j, x in enumerate(s['parole']) if (s['nome'], j) in CASELLE[p]}
    _doc, _prog, info = compila.compila(W, k=K, L=L, esporta=esporta, sposta=False)
    return W, esporta, info


def main():
    global PEZZI, CASELLE
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('ordine', choices=['a0', 'a1', 'a2'])
    a.add_argument('--divisione-oggi', required=True)
    a.add_argument('--uscita', required=True)
    a.add_argument('--processi', type=int, default=3)
    x = a.parse_args()
    import anticipa as ANT
    import catene_mux
    import compila_fpga as CF
    import dividi_fpga as DF
    import isa as ISA
    import lut
    t0 = time.time()
    f0 = fnx.leggi_testo(open(x.fnx).read())
    oggi = M.divisione_oggi(f0, x.divisione_oggi, M.impronta_file(x.fnx))
    print(f'divisione di oggi: km1 {oggi["km1"]}, {time.time() - t0:.0f} s', flush=True)
    f, mappa = IP.impacchetta(f0)
    f = fnx.leggi_testo(f.testo())
    rinomina = {}
    if x.ordine != 'a0':
        f, rinomina = M.rimescola(f, int(x.ordine[1]), lambda n: 'count_pacco_' in n)
    pacchi = M.padroni_pacchi(mappa, oggi['fpga_nome'])
    # da qui: compila_fpga.compila_fpga, passo per passo
    f, _i = catene_mux.catene_mux(f)
    g, letture = ANT.anticipa(f)
    d = DF.dividi_fpga(g, F, fissa=M.fissa_per(g, oggi, rinomina, pacchi))
    id_d = {r['nome']: i for i, r in g.regs.items()}
    tagliate = [i for i, n in letture.items() if any(id_d[n] in d.letti[p] for p in range(F) if p != d.fpga_reg[id_d[n]])]
    g, _l = ANT.anticipa(f, solo=tagliate)
    d = DF.dividi_fpga(g, F, fissa=d.blocco_pozzo)
    PEZZI = [CF.pezzo(g, d, p) for p in range(F)]
    legge = collections.defaultdict(set)
    for p, (_h, esterni) in enumerate(PEZZI):
        for n in esterni:
            legge[n].add(p)
    CASELLE, padrone = [dict() for _ in range(F)], {}
    for i, r in g.regs.items():
        if legge[r['nome']]:
            o = padrone[r['nome']] = d.fpga_reg[i]
            for j in range(-(-r['larghezza'] // 16)):
                CASELLE[o][(r['nome'], j)] = len(CASELLE[o])
    del f, f0, g, d
    print(f'divisa: {time.time() - t0:.0f} s', flush=True)
    with multiprocessing.get_context('fork').Pool(x.processi, maxtasksperchild=1) as pool:
        r = pool.map(compila_una, range(F), chunksize=1)
    print(f'compilate: {time.time() - t0:.0f} s', flush=True)
    risultati = [(None, None, info) for _W, _e, info in r]
    prima = [info['vcpl'] for _a, _b, info in risultati]
    spostate = CF.sposta_piu_lente([(W, e) for W, e, _i in r], risultati, K, L, ISA.leggi_tabella(), True)
    vcpl = [info['vcpl'] for _a, _b, info in risultati]
    print(f'vcpl per FPGA {vcpl}, prima dello spostamento {prima}, spostate {[(p, ok) for p, _s, ok in spostate]}, {time.time() - t0:.0f} s', flush=True)
    os.makedirs(x.uscita, exist_ok=True)
    coppie = collections.Counter()
    for p, (W, esporta, _i) in enumerate(r):
        arrivi = {}                                      # parola che arriva -> (FPGA che la manda, casella)
        for q in W.ingressi.values():
            if q['nome'].startswith(CF.COPIA):
                nome = q['nome'][len(CF.COPIA):]
                for j, y in enumerate(q['parole']):
                    arrivi[y] = (padrone[nome], CASELLE[padrone[nome]][(nome, j)])
                    coppie[padrone[nome], p] += 1
        W, _il = lut.fondi(W)                            # come fa compila.compila prima della divisione
        with open(os.path.join(x.uscita, f'fpga{p}.pkl'), 'wb') as h:
            pickle.dump(dict(W=W, div=risultati[p][2]['div'], esporta=esporta, arrivi=arrivi, vcpl=vcpl[p]), h)
    # controllo contro A2
    att = dict(l.split(None, 1) for l in open(os.path.join(A2, '..', 'risultati', 'a2-misura', f'A2-k{K}-a-{x.ordine}.txt')) if ' ' in l)
    assert vcpl == list(map(int, att['vcpl_fpga'].split())), f'VCPL per FPGA diversi da A2: {vcpl} contro {att["vcpl_fpga"]}'
    for o in range(F):
        mia = [coppie[o, p] for p in range(F)]
        assert mia == list(map(int, att[f'coppie_da_{o}'].split())), f'parole dalla FPGA {o}: {mia}, in A2 {att[f"coppie_da_{o}"]}'
    print(f'UGUALE ad A2 k {K} {x.ordine}: VCPL per FPGA e {sum(coppie.values())} parole; '
          f'{time.time() - t0:.0f} s, picco {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024} MiB')


if __name__ == '__main__':
    main()
