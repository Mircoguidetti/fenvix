"""O5 (N4 di CONTROLLO.md): quanta parte di un chip sta in blocchi ripetuti uguali, misurata sul FNX-IR con la mappa
delle istanze (`fase1/fnxir/istanze.py`, file X.ist.json scritto da converti.py --mappa-istanze).

Blocco ripetuto = istanza il cui percorso corrisponde all'espressione data (es. `ldut/tile_prci_domain(_\\d+)?/` per i
64 core Rocket, `/mesh/mesh/mesh_\\d+_\\d+/` per le 256 PE di Gemmini 16×16). Conta in due unità:
  1. operazioni FNX-IR (nodi) per copia;
  2. istruzioni FNX-W dopo `legalizza` (prima di catene, bilanciamento e LUT: solo lì `W.da_dove` dice da quale nodo
     nasce ogni istruzione, `fase2/compilatore/costo.py` r. 6); le istruzioni di `next`/`memw`/uscite contano nel blocco
     del registro, della memoria o di nessuno (uscite).
Se l'espressione ha un gruppo, la copia è il gruppo (pezzi con nomi diversi della stessa copia, es. le 16 corsie
dell'unità di scala di Gemmini). Controlla che tutte le copie abbiano lo stesso numero di operazioni (se no, non sono uguali e lo scrive).
Uso: python -I quota_ripetuta.py X.fnx X.ist.json ESPRESSIONE [--senza-w] [--scrivi-w FILE]
--scrivi-w scrive, per ogni istruzione FNX-W, da dove nasce (tipo e nome o numero), per il secondo modo (quota_w.sh).
"""
import argparse
import collections
import json
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'fase2', 'compilatore'))
sys.path.insert(0, os.path.join(QUI, '..', 'fase2', 'motore'))
sys.path.insert(0, os.path.join(QUI, '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('ist')
    a.add_argument('espressione')
    a.add_argument('--senza-w', action='store_true')
    a.add_argument('--scrivi-w')
    o = a.parse_args()
    rx = re.compile(o.espressione)
    m = json.load(open(o.ist))
    nodi = m['nodi']

    def copia(percorso):
        x = rx.search('/' + (percorso or '') + '/')
        if not x:
            return None
        return 'copia' + (x.group(1) or '') if rx.groups else x.group(0)  # con un gruppo, il gruppo è il numero della copia

    per_copia = collections.Counter(copia(p) for p in nodi.values())
    fuori = per_copia.pop(None, 0)
    tot = fuori + sum(per_copia.values())
    conti = collections.Counter(per_copia.values())
    print(f'# {o.fnx}; blocco: {o.espressione}')
    print(f'operazioni FNX-IR: {tot}; copie {len(per_copia)}; operazioni per copia {dict(conti)}; '
          f'nelle copie {tot - fuori} ({100 * (tot - fuori) / tot:.2f}%); fuori {fuori}')
    if len(conti) > 1:
        print('ATTENZIONE: copie con numeri di operazioni diversi (non tutte uguali)')
    if o.senza_w:
        return 0
    import legalizza
    f = fnx.leggi_testo(open(o.fnx).read())
    if len(f.nodi) != len(nodi):
        raise SystemExit(f'mappa e FNX-IR non allineati: {len(nodi)} contro {len(f.nodi)}')
    W = legalizza.legalizza(f)
    regs = {i: r['nome'] for i, r in f.regs.items()}
    mems = {i: x['nome'] for i, x in f.mems.items()}
    ist_reg, ist_mem = m['registri'], m['memorie']
    if o.scrivi_w:
        with open(o.scrivi_w, 'w') as out:
            for tipo, chi in W.da_dove:
                nome = regs.get(chi, '') if tipo == 'next' else mems.get(chi, '') if tipo == 'memw' else chi
                out.write(f'{tipo}\t{nome}\n')
    cw = collections.Counter()
    for tipo, chi in W.da_dove:
        if tipo == 'op':
            p = nodi.get(str(chi))
        elif tipo == 'next':
            p = ist_reg.get(regs.get(chi, ''), None)
        elif tipo == 'memw':
            p = ist_mem.get(mems.get(chi, ''), None)
        else:
            p = None
        cw[copia(p)] += 1
    fw = cw.pop(None, 0)
    tw = fw + sum(cw.values())
    print(f'istruzioni FNX-W (legalizza, senza catene né LUT): {tw}; per copia {dict(collections.Counter(cw.values()))}; '
          f'nelle copie {tw - fw} ({100 * (tw - fw) / tw:.2f}%); fuori {fw}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
