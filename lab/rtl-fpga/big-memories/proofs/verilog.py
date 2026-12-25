"""Proofs 1, 2 and 4: the circuits of ../circuits, with memories really bigger than a core, against Verilator 5.054 from cycle 0.

    python3 -I verilog.py TREE WORK reference CIRCUIT [--cycles 300]
    python3 -I verilog.py TREE WORK v4|p2|lane F CIRCUIT                    after `reference`; the lane has 1 FPGA only
    python3 -I verilog.py TREE WORK all [CIRCUIT ...] [--jobs 3]

`reference` makes two files of random contents for each memory with an image, A and B, translates the source, runs Verilator with one and with the other, and the
interpreter of phase 1 next to it. The addresses come from a short list: both sides of every boundary of 32,768 entries, the first and the last entry, entries that differ
only in the high bits, entries past the end. So what is read has often been written: it is counted, and a boundary where that has not happened on both sides is an error.
The other steps compile the circuit once, with the ordinary banks, and run the SAME program with the contents A and then B: outputs and registers at every cycle, the whole
memories in the middle and at the end; the Python model of phase 2 only the first 30 cycles, without the memories. `cycles` in the line says how many, for A and for B:
[cycles, after which ones the memories, cycles of the Python model]. Each step prints one line of JSON and exits with 1 if anything is wrong."""
import concurrent.futures
import ctypes
import json
import os
import random
import re
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
CIRCUITS = os.path.join(HERE, '..', 'circuits')
BANK = 32768
SLOW = 30                                                           # cycles of the Python model, which copies the whole state at each one


class Circuit:
    def __init__(self, name):
        self.name, self.path = name, os.path.join(CIRCUITS, name + '.sv')
        with open(self.path, encoding='utf-8') as h:
            self.text = h.read()
        head = re.findall(r'^// (\w+): (.*)$', self.text, re.M)
        self.memories = {x[0]: (int(x[1]), int(x[2]), 'image' in x) for x in (v.split() for k, v in head if k == 'memory')}
        self.full = {f'{name}.{m}': x for m, x in self.memories.items()}
        self.cut = [n for n, (w, depth, _i) in self.full.items() if depth * -(-w // 16) > BANK]

    def addresses(self, width):
        out = {0, 1, 5, (1 << width) - 1}
        for _w, depth, _i in self.memories.values():
            out |= {depth - 1, depth, depth + 1}
            for b in range(BANK, depth, BANK):
                out |= {b - 1, b, b + 5}
        return sorted(a for a in out if 0 <= a < 1 << width)


def save(path, x):
    with open(path + '.part', 'w', encoding='utf-8') as h:
        json.dump(x, h)
    os.replace(path + '.part', path)


def load(path):
    with open(path, encoding='utf-8') as h:
        return json.load(h)


class Watched(list):
    """a memory of the interpreter that notes which entries are read after they have been written"""
    written = hits = None

    def __getitem__(self, k):
        if type(k) is int and k in self.written:
            self.hits[k] = self.hits.get(k, 0) + 1
        return list.__getitem__(self, k)

    def __setitem__(self, k, v):
        self.written.add(k)
        list.__setitem__(self, k, v)


def reference(tree, work, c, cycles):
    root = os.path.join(tree, 'lab', 'rtl-fpga')
    sys.path.insert(0, os.path.join(root, 'traduttore-radice', 'front'))
    sys.setrecursionlimit(20000)
    import bench
    import check
    import netlist
    import tree as TREE_OF
    import abbassa                                                  # found through the paths that the front adds
    import interprete
    here, clock = os.path.join(work, c.name), {'clk': (10, 0)}
    shutil.rmtree(here, ignore_errors=True)
    r = random.Random(c.name)
    for x in 'AB':
        os.makedirs(os.path.join(here, x))
        for m, (w, depth, image) in c.memories.items():
            if image:
                with open(os.path.join(here, x, m + '.hex'), 'w', encoding='utf-8') as h:
                    h.write('\n'.join(f'{r.getrandbits(w):x}' for _ in range(depth)) + '\n')
    os.chdir(os.path.join(here, 'A'))
    model = os.path.join(here, 'model')
    os.makedirs(model)
    TREE_OF.verilator([c.path], c.name, model)
    t = TREE_OF.load(model, ([c.path], c.name, ()))
    f, net = netlist.translate(t, clock, lambda: TREE_OF.divisions([c.path], c.name, ()))
    v0, _info = abbassa.abbassa(f)
    with open(os.path.join(here, 'v0.fnx'), 'w', encoding='utf-8') as h:
        h.write(v0.testo())
    ref = bench.Reference(model, net, f, clock, check.CACHE)
    g = f.take_images()[0]
    regs, mems = {x: g.regs[i]['nome'] for x, i in net.state_ids.items()}, {v: g.mems[i]['nome'] for v, i in net.memory_ids.items()}
    errors = [] if sorted(mems.values()) == sorted(c.full) else [f'memories {sorted(mems.values())}, expected {sorted(c.full)}']
    if f.take_images()[1].keys() != {n for n, x in c.full.items() if x[2]} or not all(x.loadable for x in f.take_images()[1].values()):
        errors.append(f'images: {list(f.take_images()[1])}')
    inputs = []
    for _ in range(cycles):
        inputs.append({n: r.choice(c.addresses(s.width)) if re.fullmatch('a[0-9]', n) else r.getrandbits(s.width) for n, s in ref.inputs if n != 'clk'})
    known, out = {n for _i, n, _w in v0.ingressi}, {'circuit': c.name, 'cycles': cycles}
    for x in 'AB':
        os.chdir(os.path.join(here, x))
        ref.start()

        def state(memories):
            s = ref.read_state()
            return {n: s[v][k] for (v, k), n in regs.items()}, {n: list(s[v]) for v, n in mems.items()} if memories else None
        tr = {'inputs': inputs, 'outputs': [], 'registers': [], 'memories': {}}
        h = v0
        for m, (_w, _d, image) in c.memories.items():
            if x == 'B' and image:
                h = h.load_image(f'{c.name}.{m}', os.path.join(here, 'B', m + '.hex'))
        i, g0 = interprete.Interprete(h, 'tabella'), h.take_images()[0]
        for k, d in g0.mems.items():
            i.M[k] = Watched(i.M[k])
            i.M[k].written, i.M[k].hits = set(), {}
        first = state(True)
        if any(list(i.M[k]) != first[1][d['nome']] for k, d in g0.mems.items()) or any(i.R[k] != first[0][d['nome']] for k, d in g0.regs.items() if d['nome'] in first[0]):
            errors.append(f'{x}: the interpreter does not start as Verilator')
        for k, y in enumerate(inputs):
            ref.send(**y, clk=0)
            o = ref.read_outputs()
            ref.send(clk=1)
            look = k in (cycles // 2, cycles - 1)
            rs, ms = state(look)
            tr['outputs'].append(o)
            tr['registers'].append(rs)
            if look:
                tr['memories'][str(k)] = ms
            i.imposta({n: v for n, v in y.items() if n in known})
            mine = i.valuta()
            i.fronte()
            if mine != o or any(i.R[q] != rs[d['nome']] for q, d in g0.regs.items() if d['nome'] in rs) or look and any(list(i.M[q]) != ms[d['nome']] for q, d in g0.mems.items()):
                errors.append(f'{x}: the interpreter is different at cycle {k}')
                break
        for q, d in g0.mems.items():
            n, depth = d['nome'], d['profondita']
            hits = i.M[q].hits
            edges = [e for b in range(BANK, depth, BANK) for e in (b - 1, b)]
            missing = [e for e in edges if e not in hits] if d['scritture'] and n in c.cut else []
            if missing:
                errors.append(f'{x}: {n}: never read after a write: {missing}')
            out.setdefault('reads of a written word, by bank', {})[f'{x} {n}'] = [sum(v for e, v in hits.items() if e // BANK == b) for b in range(-(-depth // BANK))]
        save(os.path.join(here, x + '.trace.json'), tr)
    first = [[load(os.path.join(here, x + '.trace.json'))[k][0] for k in ('outputs', 'registers')] for x in 'AB']
    if first[0] == first[1] and any(x[2] for x in c.full.values()):
        errors.append('at cycle 0 the two images give the same outputs and registers')
    return {**out, 'errors': errors}


def fast(veloce):
    """the C++ model, taking out of it the outputs and the registers at every cycle and the memories only when they are asked for"""
    class Fast(veloce.Macchina):
        def step(self, x):
            self.scrivi_ingressi(x)
            self.scritti = set()
            if self.so.fnxm_vcycle(self.h):
                raise RuntimeError(ctypes.string_at(self.so.fnxm_errore(self.h)).decode())
            self.so.fnxm_stato(self.h, self.buf)
            self.k += 1
            i, out = 0, ({}, {})
            for z, group, key in ((1, self.p.registri, 'padrone'), (0, self.p.uscite, 'parole')):
                for n, d in group.items():
                    k = len(d[key])
                    out[z][n] = int.from_bytes(ctypes.string_at(ctypes.addressof(self.buf) + 2 * i, 2 * k), 'little')
                    i += k
            return out[0], out[1], None
    return Fast


def compare(tr, run, where, cycles, final=True):
    """run(cycle, inputs, do you want the memories?) -> outputs, registers, memories"""
    out = []
    for k in range(min(cycles, len(tr['inputs']))):
        look = str(k) in tr['memories']
        o, rs, ms = run(tr['inputs'][k], look)
        out += [f'{where}: cycle {k}: {n} {got.get(n)}, Verilator {v}' for want, got in ((tr['outputs'][k], o), (tr['registers'][k], rs)) for n, v in want.items() if got.get(n) != v]
        for n, v in (tr['memories'][str(k)] if look else {}).items():
            got = ms.get(n) or []
            if len(got) != len(v):
                out.append(f'{where}: after cycle {k}: {n} has {len(got)} entries, Verilator {len(v)}')
            out += [f'{where}: after cycle {k}: {n}[{e}] {a}, Verilator {b}' for e, (a, b) in enumerate(zip(got, v)) if a != b][:3]
        if out:
            break
    return out[:4]


def compiled(tree, work, c, route, F):
    root = os.path.join(tree, 'lab', 'rtl-fpga')
    if route == 'v4':
        sys.path.insert(0, os.path.join(root, 'compilatore-v4'))
        import percorsi  # noqa: F401
        import compila4 as C
    elif route == 'p2':
        sys.path[:0] = [os.path.join(root, 'fase2', x) for x in ('modello', 'motore', 'compilatore')]
        import compila_fpga
    else:
        return lane(root, work, c)
    import dividi_fpga as DF
    import isa as ISA
    import modello_rif as M
    import veloce
    sys.path.append(os.path.join(root, 'fase1', 'fnxir'))
    import fnx
    here, t = os.path.join(work, c.name), time.time()
    with open(os.path.join(here, 'v0.fnx'), encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read(), images=True)
    for seed in range(40):                                          # with 2 FPGAs: the first division in which a cut memory has an early read
        divide = (lambda g: DF.dividi_fpga(g, 2, a_caso=random.Random(seed))) if F > 1 else None      # noqa: B023
        moved = early(f, divide, c) if F > 1 else 0
        if F > 1 and not moved:
            continue
        if route == 'v4':
            doc, prog, _i = C.compila(f, F, C.Opzioni(6, 6, 1, (1,), (1,)), tieni_stato=True, divisione=divide)
        else:
            doc, prog, _i = compila_fpga.compila_fpga(f, F, k=32, divisione=divide, sposta=False)
        break
    path = os.path.join(here, f'{route}-{F}')
    M.scrivi_file(path, doc, prog, ISA.leggi_tabella(), images=True)
    p = M.Programma.da_file(path, images=True)
    reads = sum(d['memoria'] in c.cut for d in doc['derivati']) if 'derivati' in doc else moved      # without images the program does not list them
    errors = [] if F == 1 or reads else ['no early read of a cut memory']
    errors += [f'{n}: is not cut' for n in c.cut if 'pezzi' not in doc['memorie'][n]]
    out = {'circuit': c.name, 'route': route, 'F': F, 'vcpl': doc['vcpl'], 'pieces': {n: len(doc['memorie'][n].get('pezzi', [0])) for n in c.full}, 'early reads of a cut memory': reads,
           'compiled in': round(time.time() - t)}
    for x in 'AB' if any(x[2] for x in c.full.values()) else 'A':
        q = p
        for n, (_w, _d, image) in c.full.items():
            if x == 'B' and image:
                q = q.load_image(n, os.path.join(here, 'B', n.split('.')[1] + '.hex'))
        tr = load(os.path.join(here, x + '.trace.json'))
        quick, slow = fast(veloce)(q), M.Macchina(q)

        def cpp(y, look):
            r = quick.step({n: v for n, v in y.items() if n in p.ingressi}) if not look else None        # noqa: B023
            if look:
                quick.scrivi_ingressi({n: v for n, v in y.items() if n in p.ingressi})                   # noqa: B023
                s = quick.vcycle()                                                                       # noqa: B023
                r = s['uscite'], s['registri'], s['memorie']
            return r

        def python(y, _look):
            slow.scrivi_ingressi({n: v for n, v in y.items() if n in p.ingressi})                        # noqa: B023
            s = slow.vcycle()                                                                            # noqa: B023
            return s['uscite'], s['registri'], s['memorie']
        errors += compare(tr, cpp, f'{x}, C++', 10 ** 9)
        out.setdefault('cycles', []).append([len(tr['inputs']), sorted(map(int, tr['memories'])), SLOW])
        short = dict(tr, memories={})
        errors += compare(short, python, f'{x}, python', SLOW)
        end = slow.p.memories_with_images()[0]
        if set(end) != set(c.full):
            errors.append('names')
    return {**out, 'seconds': round(time.time() - t), 'errors': errors}


def early(f, divide, c):
    """how many reads of a cut memory, at an address known before the cycle, does somebody on the other FPGA wait for?"""
    import anticipa
    import catene_mux
    g0, _i = catene_mux.catene_mux(f.take_images()[0])
    g, reads = anticipa.anticipa(g0)
    d = divide(g)
    ids = {x['nome']: i for i, x in g.regs.items()}
    return sum(g0.mems[g0.nodi[i][2][0]]['nome'] in c.cut and any(ids[n] in d.letti[p] for p in range(2) if p != d.fpga_reg[ids[n]]) for i, n in reads.items())


def lane(root, work, c):
    sys.path.insert(0, os.path.join(root, 'lane-compiler'))
    import compile_lane as L
    import fnx
    import modello_v5 as V5
    import paths
    here, t, errors, out = os.path.join(work, c.name), time.time(), [], {'circuit': c.name, 'route': 'lane', 'F': 1}
    with open(os.path.join(here, 'v0.fnx'), encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read(), images=True)
    for with_lane in (True, False):
        p = L.compile_chip(f, 6, 6, 1, (1,), lane=with_lane, keep_dead_state=True)
        isa = p.doc['isa']
        out.setdefault('programs', []).append([isa, p.doc['vcpl']])
        errors += [f'{n}: is not cut' for n in c.cut if 'pezzi' not in p.doc['memorie'][n]]
        for x in 'AB' if any(x[2] for x in c.full.values()) else 'A':
            q = p.machine
            for n, (_w, _d, image) in c.full.items():
                if x == 'B' and image:
                    q = q.load_image(n, os.path.join(here, 'B', n.split('.')[1] + '.hex'))
            m = (V5 if isa in (5, 105) else paths.MODEL4).Macchina(q)

            def run(y, look):
                m.corsa(1, ingressi=lambda _k: {n: v for n, v in y.items() if n in q.ingressi})          # noqa: B023
                return {n: m.leggi_uscita(n) for n in q.uscite}, {n: m.leggi_registro(n) for n in q.registri}, \
                    {n: m.leggi_memoria(n) for n in c.full} if look else None                                                                    # noqa: B023
            tr = load(os.path.join(here, x + '.trace.json'))
            errors += compare(tr, run, f'{x}, isa {isa}', 10 ** 9)
            out.setdefault('cycles', []).append([len(tr['inputs']), sorted(map(int, tr['memories']))])
    return {**out, 'seconds': round(time.time() - t), 'errors': errors}


def step(tree, work, *a):
    r = subprocess.run([sys.executable, '-I', os.path.abspath(__file__), tree, work, *a], capture_output=True, text=True)
    try:
        return json.loads(r.stdout.strip().split('\n')[-1])
    except ValueError:
        return {'step': a, 'errors': ['died: ' + (r.stderr.strip() or 'no message').splitlines()[-1][:400]]}


def main():
    args, cycles, jobs = sys.argv[1:], 300, 3
    for k, v in (('--cycles', 'cycles'), ('--jobs', 'jobs')):
        if k in args:
            n = int(args[args.index(k) + 1])
            del args[args.index(k):args.index(k) + 2]
            cycles, jobs = (n, jobs) if v == 'cycles' else (cycles, n)
    tree, work, what, *more = args
    tree, work = os.path.abspath(tree), os.path.abspath(work)
    if what != 'all':
        r = reference(tree, work, Circuit(more[0]), cycles) if what == 'reference' else compiled(tree, work, Circuit(more[1]), what, int(more[0]))
        print(json.dumps(r))
        return bool(r['errors'])
    os.makedirs(work, exist_ok=True)
    names, bad, total = more or sorted(x[:-3] for x in os.listdir(CIRCUITS) if x.endswith('.sv')), 0, 0
    with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
        first = {n: pool.submit(step, tree, work, 'reference', n, '--cycles', str(cycles)) for n in names}
        rest = []
        for n in names:
            r = first[n].result()
            bad, total = bad + bool(r['errors']), total + 1
            print('BAD' if r['errors'] else 'OK ', json.dumps(r), flush=True)
            if not r['errors']:
                rest += [pool.submit(step, tree, work, route, F, n) for route, F in (('v4', '1'), ('v4', '2'), ('p2', '1'), ('p2', '2'), ('lane', '1'))]
        for x in rest:
            r = x.result()
            bad, total = bad + bool(r['errors']), total + 1
            print('BAD' if r['errors'] else 'OK ', json.dumps(r), flush=True)
    print(f'{len(names)} circuits, {total} steps, {bad} wrong')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
