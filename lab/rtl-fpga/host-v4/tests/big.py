"""The proof that closes docs/rtl-fpga/host-memories/PIANO.md: memories really bigger than a core, filled from a file, against Verilator from cycle 0.

    python3 big.py TREE WORK [--circuits opening pair] [--fpgas 1 2] [--isa 104 105] [--cycles 300] [--jobs 2] [--lie]
        TREE: made by `memory-images/build_tree.py TREE --at HEAD --front --only 7` (the translator that knows `$readmemh`), with numpy and KaHyPar as for it

`opening` (of big-memories/circuits) is one memory of 131,072 x 76 bits: 20 pieces, all of them full. `pair` (of circuits/) is two memories that nobody reads
together: with 2 FPGAs there is one in each. For each circuit:
  reference  `big-memories/proofs/verilog.py`: two files of random contents for each memory, A and B; Verilator 5.054 with one and with the other; the inputs come from
             a short list with both sides of every boundary between two pieces, and it is counted that each side has been written and read again
  compile    the circuit once for each number of FPGAs and each isa, with `multi-fpga/compile_multi.py`. It does not cut memories by itself: here they are cut before
             it and put together after it, with `split_memories.py`, as the compilers of one FPGA do
  host       the C host program loads the files on `machines/model.cpp` and runs, one cycle at a time: outputs and registers of every cycle, whole memories half way and
             at the end, are those of Verilator. Then the image B in the same open program, and the same. Then all the cycles in one run, with inputs at every cycle
--lie: one bit of one image is changed: it must be seen."""
import argparse
import concurrent.futures
import ctypes as C
import json
import os
import random
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.join(HERE, '..', '..')


def circuit(verilog, name):
    if not os.path.exists(os.path.join(verilog.CIRCUITS, name + '.sv')):
        verilog.CIRCUITS = os.path.join(HERE, 'circuits')
    return verilog.Circuit(name)


def proofs():
    sys.path.insert(0, os.path.join(LAB, 'big-memories', 'proofs'))
    import verilog
    return verilog


def reference(tree, work, name, cycles):
    verilog = proofs()
    return verilog.reference(tree, work, circuit(verilog, name), cycles)


def compile_one(_tree, work, name, F, isa):
    verilog = proofs()
    full = circuit(verilog, name).full
    sys.path.insert(0, os.path.join(LAB, 'multi-fpga'))
    import lane  # noqa: F401  (it puts every other folder in the path)
    import compile_multi
    import compile_lane
    import dividi_fpga
    import fnx
    import fronte
    import program_images
    import split_memories
    with open(os.path.join(work, name, 'v0.fnx'), encoding='utf-8') as f:
        chip = fnx.leggi_testo(f.read(), images=True)
    big, prepare, attach, t = split_memories.big(chip.take_images()[0]), fronte.prepara, program_images.attach, time.time()
    fronte.prepara = lambda *a, **k: prepare(*a, **dict(k, split=True))
    program_images.attach = lambda doc, images, derived: attach(dict(doc, memorie=split_memories.join(doc['memorie'], big)), images, derived)
    for seed in range(40):                                      # the first division in which both FPGAs have something to say to the other, and with two memories one each
        divide = (lambda g: dividi_fpga.dividi_fpga(g, 2, a_caso=random.Random(seed))) if F > 1 else None      # noqa: B023
        p = compile_multi.compile_chip(chip, F, compile_multi.Options(6, 6, 1, (1,), 200, lane=isa == 105), keep_dead_state=True, partition=divide)
        there = {n: sorted({x['fpga'] for x in p.doc['memorie'][n]['pezzi']}) for n in full}
        if F == 1 or any(b['tipo'] == 'stato' for b in p.doc['lotti']) and (len(full) == 1 or len({y for x in there.values() for y in x}) == F):
            break
    else:
        return {'errors': ['no division is good']}
    compile_lane.write_files(os.path.join(work, name, f'{isa}-{F}'), p)
    errors = [] if p.doc['isa'] == isa else [f'it is isa {p.doc["isa"]}']
    return {'vcpl': p.doc['vcpl'], 'pieces': {n: len(p.doc['memorie'][n]['pezzi']) for n in full}, 'FPGAs of the pieces': there, 'derived registers': len(p.doc['derivati']),
            'seconds': round(time.time() - t), 'errors': errors}


def contents(path, w, depth):
    """the file of an image: its values, and their words for the library"""
    with open(path, encoding='utf-8') as f:
        v = [int(x, 16) for x in f.read().split()]
    assert len(v) == depth
    return v, b''.join(x.to_bytes(4 * -(-w // 32), 'little') for x in v)


def host(_tree, work, name, F, isa, lie):
    sys.path.insert(0, HERE)
    import filled
    filled.lane_programs()
    from filled import chip, runs
    from chip import L, lib
    split_memories, chip5 = filled.MV.split_memories, filled.chip5
    here = os.path.join(work, name)
    full = circuit(proofs(), name).full
    path = os.path.join(here, f'{isa}-{F}')
    read_files = lambda doc, words, *_table: (doc, words)
    doc, words = chip5.V5.RIF.Programma.da_file.__func__(read_files, path)
    data = None
    if isa == 105:
        with open(path + '.fnxc.bin', 'rb') as f:
            data = f.read()
    plain = {k: v for k, v in doc.items() if k not in ('immagini', 'derivati', 'loadable')}
    plain.update(isa=isa - 100, memorie=split_memories.flat(doc['memorie']))
    x = chip5.Program(name, plain, (words, data), dict(DT=2)) if data is not None else chip.Program(name, plain, words, dict(DT=2))
    errors, out, order = [], {}, [n for n in full if n in doc['memorie']]
    m = runs.Machine(random.Random(1), F, x.sizes(), 60000000000)
    runs.SO.model_pace(m.m, 1, 0, 1)
    runs.SO.model_lane(m.m, x.lane)
    t = time.time()
    rt = lib.Rt(path, m.backend)
    m.program(x)
    out['opened in'] = round(time.time() - t, 1)

    def memory(n):
        w, depth, _image = full[n]
        size = 4 * lib.words(w)
        d = (lib.u32 * (size // 4 * depth))()
        rt._(L.fnxrt_read(rt.r, rt.h[lib.STATE, n], 0, depth, d))
        b = bytes(d)
        return [int.from_bytes(b[i:i + size], 'little') for i in range(0, len(b), size)]
    ins = [(y['name'], y['w'], y['place']) for y in rt.info if y['scope'] == lib.INPUT]
    outs = [(y['name'], y['w'], y['place']) for y in rt.info if y['scope'] == lib.OUTPUT]
    for which in 'AB':
        with open(os.path.join(here, which + '.trace.json'), encoding='utf-8') as f:
            tr = json.load(f)
        first = {n: contents(os.path.join(here, which, n.split('.')[1] + '.hex'), *full[n][:2]) for n in order if full[n][2]}
        for n, (_v, b) in first.items():
            if lie:
                b = bytes([b[0] ^ 1]) + b[1:] if lie == 'first' else b[:-8] + bytes([b[-8] ^ 1]) + b[-7:]
            if which == 'B' or lie:
                rt._(L.fnxrt_image(rt.r, rt.h[lib.STATE, n], full[n][1], (lib.u32 * (len(b) // 4)).from_buffer_copy(b)))
        calls, t = m.calls, time.time()
        rt.load()
        m.check()
        out.setdefault('loads', []).append([m.calls - calls, round(time.time() - t, 1)])            # calls of the port, seconds on the model
        errors += [f'{which}: at the load {n} is not its file' for n, (v, _b) in first.items() if memory(n) != v]
        for k, given in enumerate(tr['inputs']):
            for n, _w, _at in ins:
                rt.set_input(n, given[n])
            code, done, *_ = rt.run(1)
            if (code, done) != (0, 1):
                errors.append(f'{which}: cycle {k}: {code} {L.fnxrt_error(rt.r).decode()}')
                break
            got = {n: rt.read(lib.OUTPUT, n) for n in tr['outputs'][k]}, {n: rt.read(lib.STATE, n) for n in tr['registers'][k]}
            errors += [f'{which}: cycle {k}: {n} {a[n]:x}, Verilator {v:x}' for a, b in zip(got, (tr['outputs'][k], tr['registers'][k])) for n, v in b.items() if a[n] != v]
            for n, v in tr['memories'].get(str(k), {}).items():
                errors += [f'{which}: after cycle {k}: {n}[{e}] {a:x}, Verilator {b:x}' for e, (a, b) in enumerate(zip(memory(n), v)) if a != b][:3]
            if errors:
                break
        if errors:
            break
        rt.load()                                               # again, without stopping
        seen = []

        def give(_x, k, val):
            for n, w, at in ins:
                lib.put(val, at, tr['inputs'][k][n], lib.words(w))      # noqa: B023
            return 0

        def take(_x, k, val):
            seen.append({n: lib.from_words(val, lib.words(w), at) for n, w, at in outs} == tr['outputs'][k])     # noqa: B023
            return 0
        bench = lib.Bench(None, lib.F_GROUP(give), lib.F_BENCH_OUTPUTS(take), 0)
        code, done, *_ = rt.run(len(tr['inputs']), 0, bench)
        last = str(len(tr['inputs']) - 1)
        errors += [] if (code, done) == (0, len(seen)) and all(seen) and len(seen) == len(tr['inputs']) else [f'{which}: in one run: {code}, {done} cycles, {seen.count(False)} different']
        errors += [f'{which}: after one run: {n}' for n, v in tr['memories'][last].items() if memory(n) != v]
        errors += [f'{which}: after one run: {n}' for n, v in tr['registers'][-1].items() if rt.read(lib.STATE, n) != v]
        out.setdefault('cycles', []).append(len(seen))
    rt.close()
    if not errors:
        m.close()
    return {**out, 'errors': errors[:5]}


STEPS = {'reference': reference, 'compile': compile_one, 'host': host}


def step(what, tree, work, *a):
    r = subprocess.run([sys.executable, os.path.abspath(__file__), '--step', json.dumps([what, tree, work, *a])], capture_output=True, text=True)
    try:
        return json.loads(r.stdout.strip().split('\n')[-1])
    except (ValueError, IndexError):
        return {'errors': [f'died with {r.returncode}: ' + (r.stderr.strip() or 'no message').splitlines()[-1][:400]]}


def main():
    if sys.argv[1:2] == ['--step']:
        what, *a = json.loads(sys.argv[2])
        r = STEPS[what](*a)
        print(json.dumps(r))
        return bool(r['errors'])
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('tree', type=os.path.abspath)
    a.add_argument('work', type=os.path.abspath)
    a.add_argument('--circuits', nargs='+', default=['opening', 'pair'])
    a.add_argument('--fpgas', nargs='+', type=int, default=[1, 2])
    a.add_argument('--isa', nargs='+', type=int, default=[104, 105])
    a.add_argument('--cycles', type=int, default=300)
    a.add_argument('--jobs', type=int, default=2)
    a.add_argument('--lie', choices=['first', 'last'], default='')
    a.add_argument('--again', action='store_true', help='only the host: what WORK has from another time is good')
    a = a.parse_args()
    os.makedirs(a.work, exist_ok=True)
    bad = 0

    def say(r, *what):
        nonlocal bad
        bad += bool(r['errors'])
        print('BAD' if r['errors'] else 'OK ', *what, json.dumps(r), flush=True)
        return not r['errors']

    def one(name, F, isa):
        r = {'errors': []} if a.again else step('compile', a.tree, a.work, name, F, isa)
        return r, None if r['errors'] else step('host', a.tree, a.work, name, F, isa, a.lie)
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as pool:
        ready = {n: None if a.again else pool.submit(step, 'reference', a.tree, a.work, n, a.cycles) for n in a.circuits}
        good = [n for n, x in ready.items() if a.again or say(x.result(), 'Verilator', n)]
        todo = [((n, F, isa), pool.submit(one, n, F, isa)) for n in good for F in a.fpgas for isa in a.isa]
        for what, x in todo:
            compiled, ran = x.result()
            if say(compiled, 'compiled', *what):
                say(ran, 'host', *what)
    print('RIGHT' if not bad else f'WRONG: {bad}')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
