"""Luce giro 4: prova delle operazioni larghe aggiunte in genera_lotti_pezzi.py (65-127 bit), contro l'interprete.

Usa da fuori la prova del giro 3 (`luce-giro3/lotti/prova_lotti.py`, funzione `run`: stimoli diversi in ogni corsia,
metà valori limite, confronto di ogni nodo a ogni ciclo con l'interprete della fase 1) con due cambi:
- il FNX-IR casuale ha soprattutto mul, add, sub, divu, divs, modu, mods, shrs e confronti con o senza segno a
  65, 66, 70, 96, 127 bit (più valori stretti mescolati);
- il generatore è quello del giro 4 (classe GeneratorePezzi), con le stesse operazioni del giro 3 per il resto.
Opzione --pezzi N: eval in pezzi di N nodi (blocchi { } separati) e uscite solo sui registri e su pochi nodi, così
si provano anche i valori salvati in T fra un pezzo e l'altro e gli operandi delle scritture che non sono uscite.
Uso: python3 -I prova_larghe.py SEME_DA SEME_A [--pezzi N]
"""
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, '..', '..', 'luce-giro3', 'lotti'), os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import fnx as FNX  # noqa: E402
import genera_lotti as GL  # noqa: E402
import genera_lotti_pezzi as GP  # noqa: E402
import prova_lotti as PL  # noqa: E402

GL.Generatore = GP.GeneratorePezzi
GL.genera_file = GP.genera_file          # fronte del giro 4 (scritture prima dei registri)
LARGHE = [65, 66, 70, 96, 127, 165, 200]


def build(seed, nops=60, allow=None):
    R = random.Random(seed)
    f = FNX.Fnx()
    f.nome = 't'
    f.clock = 'clk'
    vals = [f.ingresso(f'i{j}', w) for j, w in enumerate(LARGHE + [1, 7, 64])]
    r = f.registro('r0', 66, R.getrandbits(66))
    r1 = f.registro('r1', 1, 1)
    r2 = f.registro('r2', 3, 2)
    mem = f.memoria('m', 66, 8, 'm')
    vals += [r, r1, r2, f.op('memr', 66, [mem, r2])]
    W = f.larghezze
    ops = ['mul', 'add', 'sub', 'divu', 'divs', 'modu', 'mods', 'shrs', 'ult', 'ule', 'ugt', 'uge', 'slt', 'sle',
           'sgt', 'sge', 'extract', 'concat']
    nodes = []
    while len(nodes) < nops:
        o = R.choice(ops)
        a = R.choice(vals)
        if o in ('mul', 'add', 'sub', 'divu', 'divs', 'modu', 'mods'):
            if W[a] < 65 or W[a] > 127 and o not in ('add', 'sub'):
                continue
            b = R.choice([v for v in vals if W[v] == W[a]])
            n = f.op(o, W[a], [a, b])
        elif o == 'shrs':
            if W[a] < 65:
                continue
            b = R.choice(vals)
            n = f.op(o, W[a], [a, b])
        elif o in ('ult', 'ule', 'ugt', 'uge', 'slt', 'sle', 'sgt', 'sge'):
            if W[a] < 65 or W[a] > 127 and o[0] == 's':
                continue
            b = R.choice([v for v in vals if W[v] == W[a]])
            n = f.op(o, 1, [a, b])
        elif o == 'extract':
            w = R.choice([x for x in LARGHE if x <= W[a]] or [W[a]])
            n = f.op(o, w, [a], [R.randint(0, W[a] - w)])
        else:
            b = R.choice(vals)
            if W[a] + W[b] > 260:
                continue
            n = f.op(o, W[a] + W[b], [a, b])
        nodes.append(n)
        vals.append(n)
    f.prossimo(r, R.choice([v for v in nodes if W[v] == 66] or [f.op('const', 66, [], [5])]))
    uno = [v for v in nodes if W[v] == 1] or [f.op('const', 1, [], [1])]
    f.prossimo(r1, R.choice(uno))
    f.prossimo(r2, R.choice([v for v in nodes if W[v] == 3] or [f.op('extract', 3, [r], [R.randint(0, 63)])]))
    f.scrivi(mem, r1, r2, r)                  # scrittura con en, indirizzo e dato presi da registri
    f.scrivi(mem, R.choice(uno), r2, R.choice([v for v in nodes if W[v] == 66] or [r]))
    if POCHE_USCITE:
        for v in [r, r1, r2] + R.sample(nodes, min(3, len(nodes))):
            f.uscita(f'o{v}', v)
    else:
        for v in list(f.nodi) + [r, r1, r2]:
            f.uscita(f'o{v}', v)
    return f


POCHE_USCITE = False


PL.build = build

if __name__ == '__main__':
    a, b = int(sys.argv[1]), int(sys.argv[2])
    if '--pezzi' in sys.argv:
        GP.GeneratorePezzi.PEZZO_PROVA = int(sys.argv[sys.argv.index('--pezzi') + 1])
        POCHE_USCITE = True
    tot = {'ok': 0, 'BAD': 0, 'skip': 0}
    for s in range(a, b):
        st, info = PL.run(s)
        tot[st] += 1
        print(s, st, info[:3] if st != 'ok' else '')
    print('TOTALE', tot)
