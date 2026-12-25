"""Proof G: a circuit without images gives the same bytes as before, from the translator to the files of the compiled program.

    python3 -I same.py TREE BASE WORK [--one-in 12] [--front-only] [--part 1/1] [--jobs 3]

The circuits are one in N of traduttore-radice/casi (circuits written for the reviews of the translator, in the order of their paths). In TREE and in BASE each of them
goes through the translator (text of version 2 and of version 0, or the message with which it stops), then without a word about images, as somebody who does not
know them would do, through the compilers of phase 2 (2 FPGAs), of the v4 (1 and 2 FPGAs) and of the lane (1 FPGA): documents, instructions and .fnxm files.
In each compiler at least one circuit must get to the end in BASE: if they all stop in the same way nothing has been compared, and that is an error. This is what happens
on the common branch before the translator is grafted, without `build_tree.py --front`, or without KaHyPar.
The only difference allowed: BASE stops because of the first contents of a memory; TREE gives a circuit with images, or says what is wrong with the file."""
import argparse
import concurrent.futures
import contextlib
import hashlib
import io
import json
import os
import random
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
COMPILERS = 'phase 2', 'v4, 1 FPGA', 'v4, 2 FPGAs', 'lane'
CLOCKS = 'clk', 'clka', 'clock', 'clk_i', 'c', 'ck'


def sha(x):
    return hashlib.sha256(x if type(x) is bytes else x.encode()).hexdigest()[:16]


def attempt(fn):
    """what fn gives, or how it stops"""
    try:
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            return fn()
    except (Exception, SystemExit) as e:                            # noqa: BLE001     a refusal is a result too: it has to be the same
        return f'stop {type(e).__name__}: {str(e)[:300]}'


def front(root, path, out):
    """the text of version 2 and of version 0"""
    sys.path.insert(0, os.path.join(root, 'traduttore-radice', 'front'))
    sys.setrecursionlimit(20000)
    import check
    import netlist
    import tree
    import abbassa
    folder = out + '.model'
    os.makedirs(folder)

    def translate():
        tops = [m for m in check.re.findall(r'^\s*module\s+(\w+)', open(path, encoding='utf-8', errors='replace').read(), check.re.M)]     # noqa: SIM115
        top = 'top' if 'top' in tops else 'dut' if 'dut' in tops else tops[-1]
        tree.verilator([path], top, folder)
        t = tree.load(folder, ([path], top, ()))
        names = [c for c in CLOCKS if check.re.search(rf'edge\s+{c}\b', open(path, encoding='utf-8', errors='replace').read())]             # noqa: SIM115
        f, net = netlist.translate(t, {c: (10 + 4 * i, 0) for i, c in enumerate(names)}, lambda: tree.divisions([path], top, ()))
        with open(out + '.v2.fnx', 'w', encoding='utf-8') as h:
            h.write(f.testo())
        with open(out + '.v0.fnx', 'w', encoding='utf-8') as h:
            h.write(abbassa.abbassa(f)[0].testo())
        return 'done ' + ' | '.join(net.notes())
    said = str(attempt(translate)).replace(path, 'FILE').replace(root, 'ROOT').replace(out, 'OUT')
    return {'front': check.re.sub(r'\S+: a loop of logic', 'a loop of logic', said)}   # which signal of the loop it names changes from one run of BASE to the next


def compile_(root, out):
    """phase 2 with 2 FPGAs, v4 compiler with 1 and 2 FPGAs"""
    sys.path.insert(0, os.path.join(root, 'compilatore-v4'))
    import percorsi  # noqa: F401
    import compila4 as C
    import compila_fpga
    import dividi_fpga as DF
    import esporta
    import fnx
    import modello_rif as M
    with open(out + '.v0.fnx', encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read())

    def two():
        doc, prog, _i = compila_fpga.compila_fpga(f, 2, k=2)
        return sha(json.dumps(doc)) + ' ' + sha(repr(prog))

    def v4(F):
        doc, prog, _i = C.compila(f, F, C.Opzioni(2, 2, 1, (1,), (1,)), divisione=(lambda g: DF.dividi_fpga(g, F, a_caso=random.Random(0))) if F > 1 else None)
        M.scrivi_file(out + f'.p{F}', doc, prog, C.ISA.leggi_tabella())
        text = esporta.testo(M.Programma.da_file(out + f'.p{F}'))
        return ' '.join(sha(open(out + f'.p{F}.fnxp.{x}', 'rb').read()) for x in ('json', 'bin')) + ' ' + sha(text)                         # noqa: SIM115
    return {'phase 2': attempt(two), 'v4, 1 FPGA': attempt(lambda: v4(1)), 'v4, 2 FPGAs': attempt(lambda: v4(2))}


def lane(root, out):
    sys.path.insert(0, os.path.join(root, 'lane-compiler'))
    import compile_lane

    def run():
        said = io.StringIO()
        with contextlib.redirect_stdout(said), contextlib.redirect_stderr(said):
            code = compile_lane.main([out + '.v0.fnx', '--torus', '2x2', '--memories-every', '1', '--seeds', '1', '--out', out + '.lane'])
        if code:
            return f'stop {code}: ' + said.getvalue().replace(out, 'OUT').replace(root, 'ROOT')[-300:]
        return ' '.join(sha(open(out + '.lane' + x, 'rb').read()) if os.path.exists(out + '.lane' + x) else '-' for x in ('.fnxp.json', '.fnxp.bin', '.fnxc.bin'))     # noqa: SIM115     without a lane there is no .fnxc.bin
    return {'lane': attempt(run)}


def one(root, path, out, front_only):
    """each step in a process of its own: modules of different folders have the same name"""
    r = {}
    for step, *more in (('front', path, out), ('compile_', out), ('lane', out))[:1 if front_only else 3]:
        if step != 'front' and not os.path.exists(out + '.v0.fnx'):
            break
        p = subprocess.run([sys.executable, '-I', os.path.abspath(__file__), '--step', step, root, *more], capture_output=True, text=True)
        r.update(json.loads(p.stdout.strip().split('\n')[-1]) if p.returncode == 0 else {step: 'died: ' + p.stderr[-500:]})
    for v in 'v2', 'v0':
        if os.path.exists(f'{out}.{v}.fnx'):
            with open(f'{out}.{v}.fnx', encoding='utf-8') as h:
                r[v] = h.read()
    shutil.rmtree(out + '.model', ignore_errors=True)
    return r


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for x in 'tree', 'base', 'work':
        p.add_argument(x, type=os.path.abspath)
    p.add_argument('--one-in', type=int, default=12)
    p.add_argument('--jobs', type=int, default=3)
    p.add_argument('--front-only', action='store_true', help='only the translator')
    p.add_argument('--part', default='1/1')
    a = p.parse_args()
    roots = [os.path.join(x, 'lab', 'rtl-fpga') for x in (a.tree, a.base)]
    cases = sorted(os.path.relpath(os.path.join(d, f), roots[1]) for d, _s, fs in os.walk(os.path.join(roots[1], 'traduttore-radice', 'casi')) for f in fs if f.endswith('.sv'))
    k, n = map(int, a.part.split('/'))
    cases = cases[::a.one_in][k - 1::n]
    for x in 'tree', 'base':
        os.makedirs(os.path.join(a.work, x))
    count, wrong, opened = {}, [], 0
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as pool:
        both = [[pool.submit(one, root, os.path.join(roots[1], c), os.path.join(a.work, x, str(i)), a.front_only) for x, root in zip(('tree', 'base'), roots)] for i, c in enumerate(cases)]
        for c, pair in zip(cases, both):
            new, old = (x.result() for x in pair)
            if 'v2' not in old and (new.get('v2', '').startswith('fnxir 102') or 'READMEM is not supported' in old['front']):
                opened += 1
                if not str(new.get('front')).startswith(('done', 'stop Stop')):
                    wrong.append(f'{c}: front: {str(new.get("front"))[:200]!r}')
                continue
            for k in sorted(set(new) | set(old)):
                same = new.get(k) == old.get(k)
                good = not str(old.get(k)).startswith(('stop', 'died'))
                count.setdefault(k, [0, 0])[not good] += same
                if not same or str(old.get(k)).startswith('died'):
                    wrong.append(f'{c}: {k}: {str(old.get(k))[:200]!r} -> {str(new.get(k))[:200]!r}')
    wrong += [f'{k}: no circuit gets to the end, nothing compared' for k in (('front',) if a.front_only else COMPILERS) if not count.get(k, [0])[0]]
    print(f'{len(cases)} circuits, {opened} that stopped before because of the contents of a memory')
    print(*(f'  {k}: {g} equal, {s} stopped with the same message' for k, (g, s) in count.items()), sep='\n')
    print(f'{len(wrong)} different', *wrong[:20], sep='\n  ')
    return bool(wrong)


if __name__ == '__main__':
    if sys.argv[1] == '--step':
        print(json.dumps(globals()[sys.argv[2]](*sys.argv[3:])))
    else:
        sys.exit(main())
