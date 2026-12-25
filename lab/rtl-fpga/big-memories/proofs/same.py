"""Proof 6: circuits without a big memory give the same bytes as before, in every route of the compiler and in the model files.

    python3 -I same.py TREE BEFORE WORK [--one-in 12] [--jobs 4]        BEFORE: build_tree.py BEFORE --base

The circuits are one in N of traduttore-radice/casi, and those of memory-images, with their first contents. The translator is the same in the two trees (compared file by file), so they are
translated once. Then, in each tree: phase 2 with 1 and 2 FPGAs, programma.py of the UVM path with 1 and 2, compila_v2.py, the v4 compiler with 1 and 2, the lane
compiler with and without the lane; documents, instructions, .fnxm files, or the message with which they stop. A circuit with a memory of more than 32,768
words is not compared: BEFORE must stop on it in every route, and its name is printed. Exits with 1 if something is different, or if a route has compared nothing."""
import argparse
import concurrent.futures
import contextlib
import filecmp
import hashlib
import io
import json
import os
import random
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
CLOCKS = 'clk', 'clka', 'clock', 'clk_i', 'c', 'ck'
FAMILIES = {'phase2': ('phase 2, 1 FPGA', 'phase 2, 2 FPGAs', 'programma.py, 1 FPGA', 'programma.py, 2 FPGAs'), 'v2': ('compila_v2.py',),
            'v4': ('v4, 1 FPGA', 'v4, 2 FPGAs'), 'lane': ('lane', 'lane compiler without lane')}


def sha(x):
    return hashlib.sha256(x if type(x) is bytes else x.encode()).hexdigest()[:16]


def files(base, *ends):
    out = []
    for x in ends:
        if os.path.exists(base + x):
            with open(base + x, 'rb') as h:
                out.append(sha(h.read()))
            os.remove(base + x)
    return ' '.join(out)


def attempt(fn, root, out):
    """what fn gives, or how it stops"""
    try:
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            return fn()
    except (Exception, SystemExit) as e:                            # noqa: BLE001     a refusal is a result too: it has to be the same
        return f'stop {type(e).__name__}: {str(e)[:300]}'.replace(root, 'ROOT').replace(out, 'OUT')


def translate(root, work, items):
    sys.path.insert(0, os.path.join(root, 'traduttore-radice', 'front'))
    sys.setrecursionlimit(20000)
    import netlist
    import tree
    import abbassa
    for i, path in items:
        out = os.path.join(work, str(i))

        def run():
            with open(path, encoding='utf-8', errors='replace') as h:                                   # noqa: B023
                text = h.read()
            tops = re.findall(r'^\s*module\s+(\w+)', text, re.M)
            top = 'top' if 'top' in tops else 'dut' if 'dut' in tops else tops[-1]
            os.makedirs(out + '.model')                                                                 # noqa: B023
            os.chdir(os.path.dirname(path))                                                             # noqa: B023     where the files of $readmem are
            tree.verilator([path], top, out + '.model')                                                 # noqa: B023
            t = tree.load(out + '.model', ([path], top, ()))                                            # noqa: B023
            names = [c for c in CLOCKS if re.search(rf'edge\s+{c}\b', text)]
            f, _net = netlist.translate(t, {c: (10 + 4 * k, 0) for k, c in enumerate(names)}, lambda: tree.divisions([path], top, ()))      # noqa: B023
            v0 = abbassa.abbassa(f)[0].testo()
            with open(out + '.fnx', 'w', encoding='utf-8') as h:                                        # noqa: B023
                h.write(v0)
        attempt(run, root, out)
    return {}


def compile_(root, work, family, side, items):
    if family == 'phase2':
        sys.path.insert(0, os.path.join(root, 'g1-g2'))
        import programma as PR
        import compila_fpga
        M = PR.modello_rif
    elif family == 'v2':
        sys.path.insert(0, os.path.join(root, 'fase3', 'programmi'))
        import compila_v2
    elif family == 'v4':
        sys.path.insert(0, os.path.join(root, 'compilatore-v4'))
        import percorsi  # noqa: F401
        import compila4 as C
        import dividi_fpga as DF
        import esporta
        import modello_rif as M
    else:
        sys.path.insert(0, os.path.join(root, 'lane-compiler'))
        import compile_lane as L
    sys.path.append(os.path.join(root, 'fase1', 'fnxir'))
    import fnx
    result = {}
    for i, _path in items:
        out = os.path.join(work, f'{i}.{family}.{side}')
        try:
            with open(os.path.join(work, f'{i}.fnx'), encoding='utf-8') as h:
                f = fnx.leggi_testo(h.read(), images=True)
        except FileNotFoundError:
            continue

        def phase2(F):
            doc, prog, _i = compila_fpga.compila_fpga(f, F, k=2)                                        # noqa: B023
            return sha(json.dumps(doc)) + ' ' + sha(repr(prog))

        def uvm(F):
            PR.prepara(f, out + '.uvm', 'x', F=F, k=2)                                                  # noqa: B023
            return files(os.path.join(out + '.uvm', 'chip-x'), '.fnxp.json', '.fnxp.bin') + files(os.path.join(out + '.uvm', 'x'), '.fnxm', '.fnx')        # noqa: B023

        def v2():
            doc, prog, _i = compila_v2.compila(f, k=2)                                                  # noqa: B023
            return sha(json.dumps(doc)) + ' ' + sha(repr(prog))

        def v4(F):
            doc, prog, _i = C.compila(f, F, C.Opzioni(2, 2, 1, (1,), (1,)), divisione=(lambda g: DF.dividi_fpga(g, F, a_caso=random.Random(0))) if F > 1 else None)      # noqa: B023
            M.scrivi_file(out, doc, prog, C.ISA.leggi_tabella(), images=True)                           # noqa: B023
            text = esporta.testo(M.Programma.da_file(out, images=True), images=True)                    # noqa: B023
            return files(out, '.fnxp.json', '.fnxp.bin') + ' ' + sha(text)                              # noqa: B023

        def lane(with_lane):
            p = L.compile_chip(f, 2, 2, 1, (1,), lane=with_lane)                                        # noqa: B023
            return sha(json.dumps(p.doc)) + ' ' + sha(repr(sorted(p.words.items()))) + ' ' + sha(bytes(p.data or b''))
        run = {'phase2': (lambda: phase2(1), lambda: phase2(2), lambda: uvm(1), lambda: uvm(2)), 'v2': (v2,), 'v4': (lambda: v4(1), lambda: v4(2)),
               'lane': (lambda: lane(True), lambda: lane(False))}[family]
        result[i] = {n: attempt(fn, root, out) for n, fn in zip(FAMILIES[family], run)}
        depths = [d['profondita'] * -(-d['larghezza'] // 16) for d in f.take_images()[0].mems.values()]
        result[i]['big'], result[i]['images'] = max(depths, default=0) > 32768, bool(f.take_images()[1])
    return result


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for x in 'tree', 'before', 'work':
        p.add_argument(x, type=os.path.abspath)
    p.add_argument('--one-in', type=int, default=12)
    p.add_argument('--jobs', type=int, default=4)
    a = p.parse_args()
    roots = {x: os.path.join(y, 'lab', 'rtl-fpga') for x, y in (('new', a.tree), ('old', a.before))}
    listing = lambda root: {os.path.relpath(os.path.join(d, n), root) for d, _s, ns in os.walk(root) for n in ns if '__pycache__' not in d}
    for d in 'traduttore-radice', 'n5-clock/fnxir2':
        new, old = (os.path.join(r, d) for r in roots.values())
        assert listing(new) == listing(old) and all(filecmp.cmp(os.path.join(new, x), os.path.join(old, x), False) for x in listing(new)), f'{d} is not the same in the two trees'
    folder = os.path.join(roots['old'], 'traduttore-radice', 'casi')
    cases = sorted(os.path.join(d, n) for d, _s, ns in os.walk(folder) for n in ns if n.endswith('.sv'))[::a.one_in]
    big_case = [x for d, _s, ns in os.walk(folder) for n in ns for x in [os.path.join(d, n)] if n == '15_init16.sv']      # the big one of the collection: always
    mine = os.path.join(HERE, '..', '..', 'memory-images', 'circuits')                                      # these have first contents, with their files next to them
    with_files = sorted(os.path.abspath(os.path.join(mine, n)) for n in os.listdir(mine) if n.endswith('.sv'))
    cases = list(enumerate(cases + [x for x in big_case if x not in cases] + with_files))
    os.makedirs(a.work)
    parts = [cases[k::4 * a.jobs] for k in range(4 * a.jobs)]

    def step(*command, items):
        r = subprocess.run([sys.executable, '-I', os.path.abspath(__file__), '--step', *command], input=json.dumps(items), capture_output=True, text=True)
        if r.returncode:
            raise SystemExit(f'{command[:1]}: {r.stderr[-1500:]}')
        return json.loads(r.stdout.strip().split('\n')[-1])
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as pool:
        list(pool.map(lambda x: step('translate', roots['old'], a.work, items=x), parts))
        jobs = {(side, family, k): pool.submit(step, 'compile_', root, a.work, family, side, items=x) for k, x in enumerate(parts) for family in FAMILIES for side, root in roots.items()}
        done = {side: {} for side in roots}
        for (side, _f, _k), x in jobs.items():
            for i, r in x.result().items():
                done[side].setdefault(int(i), {}).update(r)
    names, count, wrong, big = dict(cases), {}, [], []
    images = sum(x['images'] for x in done['old'].values())
    for i in sorted(done['old']):
        new, old, name = done['new'][i], done['old'][i], os.path.relpath(names[i], folder)
        routes = [k for k in old if k not in ('big', 'images')]
        if old['big']:
            big.append(name)
            wrong += [f'{name}: {k}: compiled before, with a big memory' for k in routes if not old[k].startswith('stop')]
            print(f'big: {name}: ' + ', '.join(f'{k}: ' + (new[k][:90] if new[k].startswith('stop') else 'compiles') for k in routes))
            continue
        for k in routes:
            good = not old[k].startswith('stop')
            count.setdefault(k, [0, 0])[not good] += new[k] == old[k]
            if new[k] != old[k]:
                wrong.append(f'{name}: {k}: {old[k]} -> {new[k]}')
    print(f'{len(cases)} circuits, {len(done["old"])} translated, {images} of them with first contents, {len(big)} with a big memory')
    print(*(f'  {k}: {g} equal byte by byte, {s} stopped with the same message' for k, (g, s) in count.items()), sep='\n')
    wrong += [f'{k}: nothing compared' for f in FAMILIES.values() for k in f if not count.get(k, [0])[0]]
    print(f'{len(wrong)} different', *wrong[:20], sep='\n  ')
    return bool(wrong)


if __name__ == '__main__':
    if sys.argv[1] == '--step':
        print(json.dumps(globals()[sys.argv[2]](*sys.argv[3:], json.load(sys.stdin))))
    else:
        sys.exit(main())
