"""Conta nei chip finti di prova_strette.py (con o senza --larghe) i nodi larghi (risultato o operando oltre 64 bit) di
mul/div/mod, shrs e confronti con segno, e quanti sono VISTI dalla prova: nel cono all'indietro di ciò che la prova
confronta (uscite e valore futuro di tutti i registri; scritture di una memoria se una sua lettura è nel cono).
Uso: python3 -I conta_larghe_finti.py SEME_DA SEME_A TILE... [--larghe]"""
import collections
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import prova_strette as PS  # noqa: E402

arg = [x for x in sys.argv[1:] if x != '--larghe']
if '--larghe' in sys.argv:
    PS.attiva_larghe()                                   # come prova_strette.py --larghe
OPS = PS.OPS_LARGHE


def cono(f):
    dentro, mem_viste = set(), set()
    pila = [v for _n, v in f.uscite] + [r['next'] for r in f.regs.values()]
    while pila:
        x = pila.pop()
        if x in dentro:
            continue
        dentro.add(x)
        if x in f.nodi:
            n, _w, a, _int = f.nodi[x]
            if n == 'memr':
                if a[0] not in mem_viste:
                    mem_viste.add(a[0])
                    for s in f.mems[a[0]]['scritture']:
                        pila += list(s)
                pila += list(a[1:])
            else:
                pila += list(a)
    return dentro


totale, visti, larghezze = collections.Counter(), collections.Counter(), collections.Counter()
for seme in range(int(arg[0]), int(arg[1])):
    for nt in map(int, arg[2:]):
        f, _ist = PS.costruisci(seme, nt)
        dentro = cono(f)
        c, v = collections.Counter(), collections.Counter()
        for i, (n, w, a, _int) in f.nodi.items():
            m = max([w] + [f.larghezze[x] for x in a]) if n in OPS else 0
            if m > 64:
                c[n] += 1
                larghezze[(n, m)] += 1
                if i in dentro:
                    v[n] += 1
        totale.update(c)
        visti.update(v)
        print(f'seme {seme} tile {nt}: nodi larghi {sum(c.values())}, visti dalla prova {sum(v.values())}')
print('totale per operazione:', {n: totale.get(n, 0) for n in OPS}, 'in tutto', sum(totale.values()))
print('visti dalla prova:    ', {n: visti.get(n, 0) for n in OPS}, 'in tutto', sum(visti.values()))
print('larghezze (operazione, larghezza massima) -> nodi:', sorted(larghezze.items()))
