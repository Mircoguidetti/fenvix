#!/usr/bin/env python3
"""G3: the SystemVerilog that cone.py writes for each operation of the FNX-IR against the function of that operation in
fase1/fnxir/ops.py (the one of the interpreter and of the converter's tests), on random graphs with every operation, from 1
to 200 bits, with corner values (0, 1, all ones, the smallest signed number) and memories read after their end too.
--broken: one expression is wrong in each graph (a sign lost, no check of a division by zero or of the end of a memory, a
bit off): every kind must be found.
Usage: prova_cone.py [--graphs 60] [--vectors 200] [--seed 1] [--broken]      about 40 s on 4 cores
"""
import argparse
import os
import random
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import programma  # noqa: E402,F401  (the paths of the other phases)
import fnx  # noqa: E402
from cone import Cone, net  # noqa: E402
from ops import OPS  # noqa: E402

VERILATOR = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'inst', 'bin', 'verilator')
WIDTHS = [1, 1, 2, 3, 7, 8, 16, 31, 32, 33, 63, 64, 65, 95, 128, 200]
BROKEN = {      # kind: (operations, change of the text)
    'sign': (('slt', 'sle', 'sgt', 'sge', 'shrs', 'divs', 'mods'), lambda x: x.replace('$signed', '')),
    'zero': (('divu', 'modu', 'divs', 'mods'), lambda x: x.replace("'h0 ? ", "'h0 ? ~", 1)),
    'end': (('memr',), lambda x: x.split(' ? ')[1].split(' : ')[0] if ' ? ' in x else x),
    'bit': (('xor',), lambda x: x.replace('^', '|')),
    'order': (('concat', 'sub', 'mux'), lambda x: None)}


class Broken(Cone):
    kind = node = None

    def expression(self, i, reduced=()):
        x = super().expression(i, reduced)
        if i != self.node:
            return x
        if self.kind == 'order':
            op, _w, a, _k = self.nodes[i]
            a = [net(y) for y in a]
            return {'concat': '{' + ', '.join(a[::-1]) + '}', 'sub': f'{a[-1]} - {a[0]}', 'mux': f'{a[0]} ? {a[-1]} : {a[1 % len(a)]}'}[op]
        return BROKEN[self.kind][1](x)


def graph(r):
    f = fnx.Fnx()
    f.nome, f.clock = 'g', 'clk'
    values = {w: [f.ingresso(f'i{w}_{k}', w) for k in range(2)] for w in {1, *r.sample(WIDTHS, 5)}}
    memories = [f.memoria(f'm{k}', r.choice(WIDTHS), depth, f'm{k}') for k, depth in enumerate(r.sample([1, 2, 5, 8, 20, 32], 2))]

    def put(op, w, a, k=()):
        values.setdefault(w, []).append(f.op(op, w, a, k))

    def any_of(w=None):
        return r.choice(values[w] if w else [x for xs in values.values() for x in xs])
    order = [op for op in OPS for _ in range(2)]
    r.shuffle(order)
    for op in order:
        w = r.choice(list(values))
        if op == 'const':
            put(op, w, [], [corner(r, w)])
        elif op == 'mux':
            put(op, w, [any_of(1), any_of(w), any_of(w)])
        elif op == 'extract':
            x = any_of()
            have = f.larghezze[x]
            w = r.randint(1, have)
            put(op, w, [x], [r.randint(0, have - w)])
        elif op == 'concat':
            xs = [any_of() for _ in range(r.randint(1, 4))]
            put(op, sum(f.larghezze[x] for x in xs), xs)
        elif op == 'repl':
            x = any_of()
            n = r.randint(1, max(1, 200 // f.larghezze[x]))
            put(op, n * f.larghezze[x], [x])
        elif op == 'memr':
            m = r.choice(memories)
            put(op, f.mems[m]['larghezza'], [m, any_of()])
        else:
            comparison = op in ('eq', 'ne') or op[0] in 'us' and op[1:] in ('lt', 'le', 'gt', 'ge')
            put(op, 1 if comparison else w, [any_of(w), any_of(w)])
    for i in f.nodi:
        f.uscita(f'o{i}', i)
    return f


def corner(r, w):
    return r.choice([r.getrandbits(w), r.getrandbits(w), 0, 1, (1 << w) - 1, 1 << w - 1, min(r.randrange(9), (1 << w) - 1)])


def evaluate(f, inputs, memories):
    v = dict(inputs)
    for i, (op, w, a, k) in f.nodi.items():
        if op == 'memr':
            m = memories[a[0]]
            v[i] = m[v[a[1]]] if v[a[1]] < len(m) else 0
        else:
            v[i] = OPS[op][2](w, [f.larghezze[x] for x in a], [v[x] for x in a], k)
    return v


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--graphs', type=int, default=60)
    a.add_argument('--vectors', type=int, default=200)
    a.add_argument('--seed', type=int, default=1)
    a.add_argument('--broken', action='store_true')
    a = a.parse_args()
    r = random.Random(a.seed)
    text, bench, want, kinds, files = [], [], [], [], {}
    with tempfile.TemporaryDirectory(prefix='fnx_cone_') as d:
        for g in range(a.graphs):
            f = graph(r)
            cone = (Broken if a.broken else Cone)(f, list(f.nodi))
            kinds.append(None)
            if a.broken:
                kind = list(BROKEN)[g % len(BROKEN)]
                some = [i for i, n in f.nodi.items() if n[0] in BROKEN[kind][0]]
                cone.kind = kind
                for cone.node in r.sample(some, len(some)):
                    if cone.expression(cone.node) != Cone.expression(cone, cone.node):
                        break
                else:
                    kind = None
                kinds[-1] = kind
            memories = {m: [corner(r, y['larghezza']) for _ in range(y['profondita'])] for m, y in f.mems.items()}
            ports = [f'input [{w - 1}:0] {n}' for _i, n, w in f.ingressi] + [f'output [{f.larghezze[i] - 1}:0] {n}' for n, i in f.uscite]
            text += [f'module g{g}({", ".join(ports)});', *cone.declarations({}), *(f'  assign {n} = {net(i)};' for n, i in f.uscite),
                     '  initial begin #1', *(f"    fnx_m_{m}[{k}] = {f.mems[m]['larghezza']}'h{x:x};" for m in cone.memories
                                             for k, x in enumerate(memories[m])), '  end', 'endmodule']
            bench += [f'  reg [{w - 1}:0] g{g}_{n};' for _i, n, w in f.ingressi] + \
                [f'  wire [{f.larghezze[i] - 1}:0] g{g}_{n};' for n, i in f.uscite] + \
                [f'  g{g} u{g}(' + ', '.join(f'.{n}(g{g}_{n})' for n in [y[1] for y in f.ingressi] + [n for n, _i in f.uscite]) + ');',
                 '  initial begin #2;']
            width = sum(w for _i, _n, w in f.ingressi)
            vectors = []
            for _ in range(a.vectors):
                inputs = {i: corner(r, w) for i, _n, w in f.ingressi}
                packed = 0
                for i, _n, w in f.ingressi:
                    packed = packed << w | inputs[i]
                vectors.append(f'{packed:x}')
                v = evaluate(f, inputs, memories)
                want.append(f'{g} ' + ' '.join(f'{v[i]:x}' for _n, i in f.uscite))
            files[f'g{g}.hex'] = '\n'.join(vectors) + '\n'
            names = '{' + ', '.join(f'g{g}_{n}' for _i, n, _w in f.ingressi) + '}'
            bench.insert(0, f'  reg [{width - 1}:0] v{g} [0:{a.vectors - 1}]; initial $readmemh("{d}/g{g}.hex", v{g});')
            bench += [f'    #{g * 1000 + 1} for (int k = 0; k < {a.vectors}; k++) begin {names} = v{g}[k]; #1 $display("{g} ' +
                      ' '.join('%0h' for _x in f.uscite) + '", ' + ', '.join(f'g{g}_{n}' for n, _i in f.uscite) + '); end', '  end']
        files['t.sv'] = '\n'.join([*text, 'module tb;', *bench, 'endmodule']) + '\n'
        for n, x in files.items():
            open(os.path.join(d, n), 'w').write(x)
        # -Wall: the wrapper gives no warning to a bench built with it (those two are off in the wrapper)
        b = subprocess.run([VERILATOR, '--binary', '-Wall', '-Wno-DECLFILENAME', '-Wno-UNUSEDSIGNAL', '-Wno-STMTDLY', '-Wno-CMPCONST', '-Wno-UNSIGNED',
                            '-j', '4', '-CFLAGS', '-O0',
                            '--top-module', 'tb', '-Mdir', f'{d}/obj', f'{d}/t.sv'], capture_output=True, text=True)
        if b.returncode:
            print(b.stdout[-1500:], b.stderr[:3000])
            return 1
        got = [x for x in subprocess.run([f'{d}/obj/Vtb'], capture_output=True, text=True).stdout.splitlines() if x[:1].isdigit()]
    if len(got) != len(want):
        print(f'{len(got)} lines, {len(want)} expected')
        return 1
    bad = {}
    for x, y in zip(got, want):
        if x != y:
            bad.setdefault(int(y.split()[0]), (x, y))
    if a.broken:
        found = {k: sum(kinds[g] == k for g in bad) for k in BROKEN}
        print(f'broken graphs found, by kind: {found} of { {k: kinds.count(k) for k in BROKEN} }; right graphs that differ: '
              f'{sum(kinds[g] is None for g in bad)}')
        return 0 if all(found.values()) and not any(kinds[g] is None for g in bad) else 1
    for g, (x, y) in list(bad.items())[:3]:
        k = next(k for k, (p, q) in enumerate(zip(x.split(), y.split())) if p != q)
        print(f'graph {g}, output {k - 1}: SystemVerilog {x.split()[k]}, ops.py {y.split()[k]}')
    print(f'{a.graphs} graphs, each operation twice in each, {len(want)} vectors, {len(bad)} graphs differ')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
