"""lr10-fnxir: il chip senza stato morto (togli_morti.py) fa le stesse cose di quello intero? I due FNX-IR nell'interprete della
fase 1, stesso stato a caso (registri e memorie rimasti; quelli tolti hanno valori a caso solo nell'intero) e stessi ingressi a
caso: a ogni ciclo uscite e stato rimasto uguali. Stato nuovo ogni 10 cicli.
Uso: python3 -I prova_togli_morti.py INTERO.fnx SENZA.fnx [CICLI=60] [guasto]   (guasto: una and dell'intero diventa or)
"""
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'fase1', 'fnxir')]
import fnx  # noqa: E402
import interprete  # noqa: E402

F = [fnx.leggi_testo(open(n).read()) for n in sys.argv[1:3]]
cicli = int(sys.argv[3]) if len(sys.argv) > 3 else 60
if sys.argv[4:] == ['guasto']:
    i = [i for i, n in F[0].nodi.items() if n[0] == 'and'][777]
    F[0].nodi[i] = ('or',) + tuple(F[0].nodi[i][1:])
if F[0].ingressi != F[1].ingressi:
    sys.exit('ingressi diversi')
r, it, n = random.Random(1), [interprete.Interprete(f) for f in F], 0
for c in range(cicli):
    if c % 10 == 0:
        regs = {d['nome']: r.getrandbits(d['larghezza']) for d in F[0].regs.values()}
        mems = {d['nome']: [r.getrandbits(d['larghezza']) for _ in range(d['profondita'])] for d in F[0].mems.values()}
        for f, x in zip(F, it):
            x.R = {i: regs[d['nome']] for i, d in f.regs.items()}
            x.M = {i: list(mems[d['nome']]) for i, d in f.mems.items()}
    val = {nome: r.getrandbits(w) for _i, nome, w in F[0].ingressi}
    u = []
    for x in it:
        x.imposta(val)
        u.append(dict(x.valuta()))
        x.fronte()
    s0, s1 = it[0].stato(), it[1].stato()
    diversi = [k for k, v in u[1].items() if u[0][k] != v] + [k for k, v in s1.items() if s0[k] != v]
    if diversi or u[0].keys() != u[1].keys():
        sys.exit(f'ciclo {c}: DIVERSI {diversi[:5]}')
    n += len(u[1]) + len(s1)
print(f'{cicli} cicli, stato nuovo a caso ogni 10: {n} confronti, 0 diversi (stato intero {len(s0)}, senza morti {len(s1)})')
