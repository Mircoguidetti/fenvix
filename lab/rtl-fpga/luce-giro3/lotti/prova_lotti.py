"""Prova di equivalenza dei lotti (revisione gstack del giro 1, scritta dall'agente della skill `review` e copiata qui):
FNX-IR casuale con larghezze 1-130 bit, tutte le operazioni, 2 memorie e registri larghi; stimoli DIVERSI in ogni
corsia (metà valori limite); l'interprete di riferimento (fase1/fnxir/interprete.py), corsia per corsia, contro il
C++ generato da genera_lotti.py, a ogni ciclo e su ogni valore (ogni nodo è un'uscita).
Uso: python3 -I prova_lotti.py SEME_DA SEME_A   (scrive in /tmp/prova_lotti/sSEME)
"""
import os, sys, random, subprocess
QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
sys.path.insert(0, QUI)
import fnx as FNX
from interprete import Interprete
import genera_lotti as GL

def build(seed, nops=60, allow=None):
    R = random.Random(seed)
    f = FNX.Fnx(); f.nome = 't'; f.clock = 'clk'
    widths = [1, 3, 8, 31, 32, 33, 63, 64, 65, 70, 96, 128, 130]
    vals = []
    for j, w in enumerate(widths):
        vals.append(f.ingresso(f'i{j}', w))
    regs = []
    for j, w in enumerate([5, 64, 77, 130]):
        r = f.registro(f'r{j}', w, R.getrandbits(w)); regs.append(r); vals.append(r)
    mem = f.memoria('m', 70, 5, 'm'); mem2 = f.memoria('n', 16, 4, 'n')
    W = f.larghezze
    def pick(pred=lambda w: True):
        c = [v for v in vals if pred(W[v])]
        return R.choice(c) if c else None
    ops = allow or ['const','and','or','xor','add','sub','mul','divu','divs','modu','mods','shl','shru','shrs',
           'eq','ne','ult','ule','ugt','uge','slt','sle','sgt','sge','mux','extract','concat','repl','memr']
    nodes = []
    tries = 0
    while len(nodes) < nops and tries < 10000:
        tries += 1
        o = R.choice(ops)
        try:
            if o == 'const':
                w = R.choice(widths); n = f.op(o, w, [], [R.getrandbits(w)])
            elif o in ('and','or','xor','add','sub'):
                a = pick(); b = pick(lambda w: w == W[a]); n = f.op(o, W[a], [a, b])
            elif o in ('mul','divu','divs','modu','mods'):
                a = pick(lambda w: w <= 64); b = pick(lambda w: w == W[a]); n = f.op(o, W[a], [a, b])
            elif o in ('shl','shru'):
                a = pick(); b = pick(lambda w: w <= 64) if W[a] <= 64 else pick()
                n = f.op(o, W[a], [a, b])
            elif o == 'shrs':
                a = pick(lambda w: w <= 64); b = pick(lambda w: w <= 64); n = f.op(o, W[a], [a, b])
            elif o in ('eq','ne','ult','ule','ugt','uge'):
                a = pick(); b = pick(lambda w: w == W[a]); n = f.op(o, 1, [a, b])
            elif o in ('slt','sle','sgt','sge'):
                a = pick(lambda w: w <= 64); b = pick(lambda w: w == W[a]); n = f.op(o, 1, [a, b])
            elif o == 'mux':
                c = pick(lambda w: w == 1); a = pick(); b = pick(lambda w: w == W[a]); n = f.op(o, W[a], [c, a, b])
            elif o == 'extract':
                a = pick(); w = R.randint(1, W[a]); lo = R.randint(0, W[a] - w); n = f.op(o, w, [a], [lo])
            elif o == 'concat':
                k = R.randint(1, 3); args = [pick() for _ in range(k)]; n = f.op(o, sum(W[x] for x in args), args)
            elif o == 'repl':
                a = pick(lambda w: w <= 70); n = f.op(o, W[a] * R.randint(1, 3), [a])
            elif o == 'memr':
                m = R.choice([mem, mem2]); a = pick(lambda w: w <= 70)
                n = f.op(o, f.mems[m]['larghezza'], [m, a])
        except (TypeError, KeyError, IndexError):
            continue
        nodes.append(n); vals.append(n)
    for j, r in enumerate(regs):
        cand = [v for v in nodes if W[v] == W[r]]
        nx = R.choice(cand) if cand else f.op('xor', W[r], [r, r]) if False else None
        if nx is None:
            nx = f.op('const', W[r], [], [R.getrandbits(W[r])])
        f.prossimo(r, nx)
    # memory writes from nodes only (generator refuses registers)
    for m in (mem, mem2):
        wm = f.mems[m]['larghezza']
        for _ in range(3):
            en = R.choice([v for v in nodes + [f.op('const',1,[],[1])] if W[v] == 1 and v in f.nodi])
            ind = R.choice([v for v in nodes if W[v] <= 8] or [f.op('const', 3, [], [R.randint(0, 7)])])
            dd = [v for v in nodes if W[v] == wm]
            dato = R.choice(dd) if dd else f.op('extract', wm, [f.op('const', 130, [], [R.getrandbits(130)])], [R.randint(0, 130 - wm)])
            f.scrivi(m, en, ind, dato)
    for v in list(f.nodi) + regs:
        f.uscita(f'o{v}', v)
    return f

def run(seed, B=4, NC=8, cicli=6, nops=60, allow=None):
    f = build(seed, nops, allow)
    f = FNX.leggi_testo(f.testo())   # same path as the tool
    d = f'/tmp/prova_lotti/s{seed}'; os.makedirs(d, exist_ok=True)
    open(f'{d}/t.fnx', 'w').write(f.testo())
    try:
        testo, g = GL.genera_file(f, 't.fnx')
    except SystemExit as e:
        return ('skip', str(e))
    open(f'{d}/modello.h', 'w').write(testo)
    R = random.Random(seed * 7 + 1)
    def sv(w):
        c = R.random()
        if c < 0.5:
            return R.choice([0, 1, 2, (1 << (w-1)), (1 << w) - 1, (1 << w) - 2, w, w - 1, 63, 64, 65, 31, 32, 128, 129, 130, (1<<(w-1))-1, R.randint(0, 7)]) & ((1 << w) - 1)
        return R.getrandbits(w)
    stim = [[{n: sv(w) for _i, n, w in f.ingressi} for _c in range(NC)] for _k in range(cicli)]
    # expected
    exp = []
    for c in range(NC):
        it = Interprete(f)
        row = []
        for k in range(cicli):
            it.imposta(stim[k][c]); u = it.valuta(); row.append(u); it.fronte()
        exp.append(row)
    # C++
    L = ['#include "modello.h"', '#include <cstdio>', 'int main(){', f'Lotti m({NC}/Lotti::B);']
    for k in range(cicli):
        L.append('for(int b=0;b<m.NB;++b){')
        for c in range(NC):
            for i, n, w in f.ingressi:
                v = stim[k][c][n] & ((1 << w) - 1)
                for q in range(GL.nparole(w)):
                    L.append(f'm.scrivi({g.off[i]},{c},0x{(v >> (64*q)) & (2**64-1):x}ULL,{q});')
        L.append('}')
        L.append('for(int b=0;b<m.NB;++b) m.eval(b);')
        for c in range(NC):
            for n, v in f.uscite:
                for q in range(GL.nparole(f.larghezze[v])):
                    L.append(f'printf("%llx\\n",(unsigned long long)m.leggi({g.off[v]},{c},{q}));')
        L.append('for(int b=0;b<m.NB;++b) m.fronte(b);')
    L.append('return 0;}')
    open(f'{d}/main.cpp', 'w').write('\n'.join(L) + '\n')
    subprocess.run(['g++', '-O1', '-std=c++17', f'-DBL={B}', f'-I{d}', '-o', f'{d}/a', f'{d}/main.cpp', '-Wno-psabi'], check=True)
    out = subprocess.run([f'{d}/a'], capture_output=True, text=True, check=True).stdout.split()
    pos = 0; bad = []
    for k in range(cicli):
        for c in range(NC):
            for n, v in f.uscite:
                w = f.larghezze[v]; got = 0
                for q in range(GL.nparole(w)):
                    got |= int(out[pos], 16) << (64 * q); pos += 1
                e = exp[c][k][n]
                if got != e:
                    bad.append((k, c, n, v, f.nodi.get(v, ('reg',))[:2], hex(e), hex(got)))
    return ('ok' if not bad else 'BAD', bad)

if __name__ == '__main__':
    a, b = int(sys.argv[1]), int(sys.argv[2])
    for s in range(a, b):
        st, info = run(s)
        if st == 'BAD':
            first = {}
            for x in info:
                first.setdefault(x[4][0], x)
            print(s, st, len(info), list(first.values())[:6])
        else:
            print(s, st, info if st == 'skip' else '')
