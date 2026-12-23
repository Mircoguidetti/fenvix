"""lr10-fnxir: lo stesso chip convertito con la strada di luce-giro4 (memorie a più porte sciolte in un registro largo) e
con converti_lr10.py (memorie tenute) fa le stesse cose? Interprete della fase 1, usato da fuori.

A ogni giro: stato a caso (registri e memorie; il registro largo della strada vecchia = la memoria della nuova, elemento 0
nei bit bassi), ingressi a caso, un fronte; si confrontano tutte le uscite, tutti i registri e tutte le memorie.
Letture oltre l'ultimo elemento (H6: uno stato a caso le fa, il chip vero no; nel Verilog danno X, le due strade danno
valori diversi): la copia nuova si esegue 4 volte con un valore diverso per quelle letture (0, tutti 1, due a caso); gli
elementi che cambiano fra le 4 dipendono da quelle letture, si contano e non si confrontano. Tutti gli altri devono
essere uguali.
Con --guasto si cambia un'operazione della copia nuova (and -> or su una operazione a caso che cambia qualcosa): la prova
deve vederlo. Uso: python3 -I uguali_strade.py VECCHIO.fnx NUOVO.fnx [--giri 30] [--guasto N]
"""
import argparse
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402
from interprete import Interprete  # noqa: E402


class ConFuori(Interprete):
    """memr oltre la memoria dà M['fuori'] invece di 0."""

    def _espressione(self, i, nome, w, args, interi):
        if nome == 'memr':
            return f"(M{args[0]}[v{args[1]}] if v{args[1]} < {self.f.mems[args[0]]['profondita']} else M['fuori'] & {(1 << w) - 1})"
        return super()._espressione(i, nome, w, args, interi)


def main():
    p = argparse.ArgumentParser()
    p.add_argument('vecchio')
    p.add_argument('nuovo')
    p.add_argument('--giri', type=int, default=30)
    p.add_argument('--guasto', type=int)
    x = p.parse_args()
    a, b = (fnx.leggi_testo(open(n).read()) for n in (x.vecchio, x.nuovo))
    if x.guasto is not None:
        scelte = [i for i, n in b.nodi.items() if n[0] == 'and']
        i = scelte[x.guasto % len(scelte)]
        b.nodi[i] = ('or',) + tuple(b.nodi[i][1:])
        print(f'guasto messo: operazione %{i}, and -> or')
    ra, rb = ({d['nome']: i for i, d in f.regs.items()} for f in (a, b))
    ma, mb = ({d['nome']: i for i, d in f.mems.items()} for f in (a, b))
    sciolte = sorted(set(mb) - set(ma))
    ok = set(ma) <= set(mb) and set(ra) - set(rb) == set(sciolte) and set(rb) <= set(ra)
    ok = ok and all(a.regs[ra[n]]['larghezza'] == b.mems[mb[n]]['larghezza'] * b.mems[mb[n]]['profondita'] for n in sciolte)
    print(f'registri {len(ra)} e {len(rb)}, memorie {len(ma)} e {len(mb)}; sciolte in un registro dalla strada vecchia: '
          f'{len(sciolte)}; stessi nomi e misure per tutto il resto: {ok}')
    if not ok:
        sys.exit(1)
    A, B = Interprete(a), ConFuori(b)
    r = random.Random(1)
    diversi, confronti, saltati = set(), 0, 0
    piene = (1 << 512) - 1
    for _g in range(x.giri):
        R0 = {i: r.getrandbits(d['larghezza']) for i, d in b.regs.items()}
        M0 = {i: [r.getrandbits(d['larghezza']) for _ in range(d['profondita'])] for i, d in b.mems.items()}
        for n, i in ra.items():
            if n in rb:
                A.R[i] = R0[rb[n]]
            else:
                w = b.mems[mb[n]]['larghezza']
                A.R[i] = sum(v << (k * w) for k, v in enumerate(M0[mb[n]]))
        for n, i in ma.items():
            A.M[i] = list(M0[mb[n]])
        ing = {n: r.getrandbits(w) for _i, n, w in b.ingressi}
        if 'reset' in ing:
            ing['reset'] = int(r.random() < 0.1)
        A.imposta(ing)
        ua = A.valuta()
        A.fronte()
        va = {('uscita', n): v for n, v in ua.items()}
        va.update({('registro', n): A.R[ra[n]] for n in rb})
        for n, i in mb.items():
            w = b.mems[i]['larghezza']
            va[('memoria', n)] = tuple(A.M[ma[n]]) if n in ma else \
                tuple((A.R[ra[n]] >> (k * w)) & ((1 << w) - 1) for k in range(b.mems[i]['profondita']))
        copie = []
        for fuori in (0, piene, r.getrandbits(512), r.getrandbits(512)):
            B.R, B.M = dict(R0), {i: list(v) for i, v in M0.items()}
            B.M['fuori'] = fuori
            B.imposta(ing)
            ub = B.valuta()
            B.fronte()
            vb = {('uscita', n): v for n, v in ub.items()}
            vb.update({('registro', n): B.R[i] for n, i in rb.items()})
            vb.update({('memoria', n): tuple(B.M[i]) for n, i in mb.items()})
            copie.append(vb)
        for k, v in va.items():
            if any(c[k] != copie[0][k] for c in copie[1:]):
                saltati += 1
                continue
            confronti += 1
            if v != copie[0][k]:
                diversi.add(k)
    print(f'{x.giri} stati a caso: {confronti} confronti, {saltati} non confrontati (dipendono da letture oltre la '
          f'memoria), {len(diversi)} elementi diversi')
    for t, n in sorted(diversi)[:12]:
        print('  diverso:', t, n)
    sys.exit(1 if diversi else 0)


if __name__ == '__main__':
    main()
