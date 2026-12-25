"""First half of proofs C and D on PicoRV32: translation, Verilator to the end of the program, and the interpreters.

    python3 -I pico_reference.py TREE WORK [--state 1000]

Writes in WORK/pico: `v0.fnx`, the two images, and for each one `X.trace.json`: outputs of every cycle to the end of the program, registers and
memory after each of the first 1,000 cycles (of the memory, the words that have changed), and the state at the end."""
import json
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import common  # noqa: E402
import firmware  # noqa: E402
import reference as R  # noqa: E402

TOP, MEMORY, CYCLES = 'pico_memory', 'pico_memory.memory', 1000000


def run_verilator(f, net, ref, full):
    regs, mems, left = R.names_of(f, net)

    def state():
        s = ref.read_state()
        return {n: s[v][k] for (v, k), n in regs.items() if v in s}, {n: s[v] for v, n in mems.items() if v in s}
    ref.start()
    r, m = state()
    out = {'reset': 8, 'outputs': [], 'registers': [r], 'memories': m, 'changes': []}
    missing = set(regs.values()) ^ set(r) | set(mems.values()) ^ set(m)
    last = None
    for k in range(CYCLES):
        ref.send(resetn=int(k >= out['reset']), clk=0)
        o = ref.read_outputs()
        out['outputs'].append(o)
        ref.send(clk=1)
        if k < full:
            before, (r, m) = m, state()
            out['registers'].append(r)
            out['changes'].append([[n, i, b] for n in m if m[n] != before[n] for i, (a, b) in enumerate(zip(before[n], m[n])) if a != b])
        if o['trap']:
            last = last or k
        if last and k >= last + 3:                      # three cycles more, to see that it stays there
            break
    else:
        raise SystemExit('the program does not end')
    names = list(o)
    out['names'], out['outputs'] = names, [[x[n] for n in names] for x in out['outputs']]
    out['final'] = state()
    return out, left, sorted(missing)


def interpreter(f, version, tr, cycles):
    """differences: every cycle the outputs, for as long as the trace has them registers and memories, then the state at the end"""
    i = R.interprete2.Interprete2(f) if version == 2 else R.interprete.Interprete(f)
    g, out, expected = f.take_images()[0], [], {n: list(v) for n, v in tr['memories'].items()}
    def state(): return {d['nome']: i.R[k] for k, d in g.regs.items()}, {d['nome']: i.M[k] for k, d in g.mems.items()}  # noqa: E704

    def same(k, registers, memories):
        r, m = state()
        out.extend((k, n, r.get(n), v) for n, v in registers.items() if r.get(n) != v)
        out.extend((k, n) for n, v in memories.items() if list(m.get(n, ())) != v)
    same(-1, tr['registers'][0], expected)
    for k, o in enumerate(tr['outputs'][:cycles]):
        i.imposta({'resetn': int(k >= tr['reset'])})
        x = i.valuta()
        out.extend((k, n, x[n], v) for n, v in zip(tr['names'], o) if x[n] != v)
        i.fronte()
        if k < len(tr['changes']):
            for n, a, v in tr['changes'][k]:
                expected[n][a] = v
            same(k, tr['registers'][k + 1], expected)
        if len(out) > 5:
            return out[:5]
    if cycles >= len(tr['outputs']):
        same('end', *tr['final'])
    return out[:5]


def main():
    work = os.path.join(os.path.abspath(sys.argv[2]), 'pico')
    full = int(sys.argv[sys.argv.index('--state') + 1]) if '--state' in sys.argv else 1000
    os.makedirs(work)
    images = firmware.build(os.path.join(R.TREE, 'fase1', 'banco', 'firmware'), os.path.join(work, 'firmware'))
    os.chdir(os.path.dirname(images['A']))
    t = time.time()
    files = [os.path.join(HERE, '..', 'picorv32', 'pico_memory.sv'), os.path.join(os.environ['FNX_STRUMENTI'], 'src-picorv32', 'picorv32.v')]
    v2, net, ref = R.model([os.path.abspath(x) for x in files], TOP, os.path.join(work, 'model'))
    v0, _ = R.abbassa.abbassa(v2)
    with open(os.path.join(work, 'v0.fnx'), 'w', encoding='utf-8') as h:
        h.write(v0.testo())
    image, = v2.take_images()[1].values()
    out = {'errors': [], 'loadable': image.loadable, 'translated in': round(time.time() - t, 1)}
    circuits = {'A': (v2, v0)}
    circuits['B'] = tuple(f.load_image(MEMORY, images['B']) for f in circuits['A'])
    traces = {}
    for x in 'AB':
        os.chdir(os.path.dirname(images[x]))            # Verilator looks for firmware.hex here
        traces[x], out['latches'], missing = run_verilator(v2, net, ref, full)
        common.save(os.path.join(work, x + '.trace.json'), traces[x])
        done = dict(zip(traces[x]['names'], traces[x]['outputs'][-1]))
        out[x] = {'cycles': len(traces[x]['outputs']), 'result': done['result'], 'done': done['done']}
        if missing or not done['done']:
            out['errors'].append(f'{x}: not compared {missing}, done {done["done"]}')
    if traces['A']['outputs'][0] == traces['B']['outputs'][0] or out['A']['result'] == out['B']['result']:
        out['errors'].append('the two images are too much alike')
    os.chdir(os.path.dirname(images['A']))
    out['errors'] += R.judge([os.path.abspath(x) for x in files], TOP, ['resetn'])
    children = {}
    for x in 'AB':                                      # four interpreters side by side: version 0 to the end, version 2 as long as the state is there
        for version, f, cycles in ((2, circuits[x][0], full), (0, circuits[x][1], 1 << 60)):
            read, write = os.pipe()
            if not os.fork():
                try:
                    t = time.time()
                    d = interpreter(f, version, traces[x], cycles)
                    with os.fdopen(write, 'w') as h:
                        json.dump([d, round(time.time() - t)], h)
                finally:
                    os._exit(0)
            os.close(write)
            children[x, version] = read
    for (x, version), read in children.items():
        with os.fdopen(read) as h:
            text = h.read()
        d, seconds = json.loads(text) if text else (['the interpreter died'], 0)
        out[x][f'version {version}'] = f'{seconds} s'
        if d:
            out['errors'].append(f'{x}, version {version}: {d}')
    common.loaded_from(sys.argv[1])
    print(json.dumps(out))
    return bool(out['errors'])


if __name__ == '__main__':
    sys.exit(main())
