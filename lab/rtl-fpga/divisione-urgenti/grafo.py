"""Passo 0 (docs/rtl-fpga/divisione-urgenti/PIANO.md §3): il grafo del chip su cui il compilatore di oggi divide fra le 8 FPGA
(catene, tutte le letture anticipate, prima di impacchettare i contatori), messo in vettori e salvato una volta.

Si usa `dividi_fpga` com'è, dando al posto di KaHyPar un finto partizionatore che mette ogni vertice in una parte sua: così escono
i vertici veri, i loro coni, i registri che leggono e l'ipergrafo che il compilatore passa a KaHyPar, senza riscriverli.

Uso: python3 grafo.py ROCKET.fnx USCITA.pkl      (circa 6 minuti e 8 GB, una volta sola: da solo, non insieme a una compilazione)
"""
import os
import pickle
import sys
import time
import types

import numpy as np

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'fase3a', 'a2'), os.path.join(QUI, '..', 'fase2', 'compilatore'),
                os.path.join(QUI, '..', 'fase2', 'motore'), os.path.join(QUI, '..', 'fase1', 'fnxir')]
import anticipa as ANT  # noqa: E402
import catene_mux  # noqa: E402
import dividi_fpga as DF  # noqa: E402
import fnx  # noqa: E402
import impacchetta as IP  # noqa: E402
import misura as M  # noqa: E402


class _Uno_per_vertice:
    """al posto del generatore a caso: ogni vertice in una parte sua, in ordine."""

    def __init__(self):
        self.n = -1

    def randrange(self, _f):
        self.n += 1
        return self.n


def cattura(g):
    """(DivisioneFpga con una parte per vertice, argomenti che dividi_fpga dà a kahypar.Hypergraph)."""
    preso = {}

    class Ipergrafo:
        def __init__(self, nv, _n, ind, arc, _k, pesi_archi, pesi):
            preso.update(nv=nv, ind=ind, arc=arc, pesi_archi=pesi_archi, pesi=pesi)

        def blockID(self, v):
            return v % 2

    class Contesto:
        def __getattr__(self, _n):
            return lambda *_a: None
    vero = sys.modules.get('kahypar')
    sys.modules['kahypar'] = types.SimpleNamespace(Hypergraph=Ipergrafo, Context=Contesto, partition=lambda _h, _c: None)
    try:
        finta = DF.dividi_fpga(g, 2)
    finally:
        if vero is None:
            del sys.modules['kahypar']
        else:
            sys.modules['kahypar'] = vero
    assert finta.metodo == 'kahypar', 'il chip è troppo piccolo per questa prova'
    d = DF.dividi_fpga(g, preso['nv'], a_caso=_Uno_per_vertice())
    # la numerazione dei vertici è la stessa nelle due chiamate
    assert all(b % 2 == finta.blocco_pozzo[k] for k, b in d.blocco_pozzo.items()) and d.vertici == preso['nv']
    return d, preso


def _csr(liste, tipo=np.int32):
    ind = np.zeros(len(liste) + 1, np.int64)
    ind[1:] = np.cumsum([len(x) for x in liste])
    return ind, np.fromiter((y for x in liste for y in x), tipo, int(ind[-1]))


def main():
    f0 = fnx.leggi_testo(open(sys.argv[1]).read())
    t0 = time.time()
    _f, mappa = IP.impacchetta(f0)
    g, _l = ANT.anticipa(catene_mux.catene_mux(f0)[0])
    print(f'grafo: {len(g.nodi)} operazioni, {len(g.regs)} registri, {time.time() - t0:.0f} s', flush=True)
    d, h = cattura(g)
    nv = h['nv']
    op = {x: j for j, x in enumerate(g.nodi)}
    reg = {x: j for j, x in enumerate(g.regs)}
    ing = {i for i, _n, _w in g.ingressi}
    # argomenti delle operazioni: indice dell'operazione, oppure -1 - registro (gli ingressi del chip si saltano)
    arg = []
    for o in g.nodi.values():
        voci = [o[2][1]] if o[0] == 'memr' else o[2]
        arg.append([op[x] if x in op else -1 - reg[x] for x in voci if x not in ing])
    prossimo = [op[r['next']] if r['next'] in op else -1 - reg[r['next']] if r['next'] in reg else None for r in g.regs.values()]
    nomi = [r['nome'] for r in g.regs.values()]
    pacco = {}
    for c, (p, _j) in mappa.items():
        pacco.setdefault(p, []).append(d.blocco_pozzo[('r', c)])
    x = dict(nv=nv, ind=np.array(h['ind']), arc=np.array(h['arc'], np.int32), pesi_archi=np.array(h['pesi_archi']), pesi=np.array(h['pesi']),
             coni=_csr([sorted(op[y] for y in s) for s in d.ops[:nv]]), letti=_csr([sorted(reg[y] for y in s if y in reg) for s in d.letti[:nv]]),
             arg=_csr(arg), prossimo=prossimo, nomi=nomi, parole=np.array([-(-r['larghezza'] // 16) for r in g.regs.values()]),
             padrone=np.array([d.fpga_reg[i] for i in g.regs]), pozzi=d.blocco_pozzo, insieme=sorted({tuple(sorted(set(v))) for v in pacco.values() if len(set(v)) > 1}),
             fnx_sha=M.impronta_file(sys.argv[1]), costo=None)
    with open(sys.argv[2], 'wb') as u:
        pickle.dump(x, u, protocol=4)
    print(f'{nv} vertici, {len(h["ind"]) - 1} iperarchi, {len(x["coni"][1])} operazioni nei coni, {len(x["insieme"])} gruppi di contatori da tenere insieme, '
          f'{time.time() - t0:.0f} s', flush=True)


if __name__ == '__main__':
    main()
