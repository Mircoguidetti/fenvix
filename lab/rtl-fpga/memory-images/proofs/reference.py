"""First half of proofs B and D: one circuit through the translator, and what Verilator does with it.

    python3 -I reference.py TREE WORK CIRCUIT [--cycles 200]

Writes in WORK/CIRCUIT: `v2.fnx` and `v0.fnx` (the circuit, version 2 and lowered to 0), and for each image, A and B, `X.trace.json`: the inputs
of every cycle and what Verilator shows, outputs before the clock edge, registers and memories after it, the first state before cycle 0. For B
Verilator starts again with the other file in the place of the first one. Then the two interpreters run on the same trace, A as translated and B with
`load_image`. The clock is one, on its rising edge. Prints one line of JSON."""
import json
import os
import random
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import common  # noqa: E402

TREE = os.path.join(os.path.abspath(sys.argv[1]), 'lab', 'rtl-fpga')
sys.path.insert(0, os.path.join(TREE, 'traduttore-radice', 'front'))
sys.setrecursionlimit(20000)
import bench  # noqa: E402
import check  # noqa: E402
import netlist  # noqa: E402
import tree as TREE_OF  # noqa: E402
import abbassa  # noqa: E402
import images as IMAGES  # noqa: E402
import interprete  # noqa: E402
import interprete2  # noqa: E402

CLOCK = 'clk'


def model(files, top, folder, loadable=()):
    """(FNX-IR 2, function that gives a new Reference): the files of $readmemh are looked for in the current folder"""
    os.makedirs(folder)
    TREE_OF.verilator(files, top, folder)
    t = TREE_OF.load(folder, (files, top, ()))
    f, net = netlist.translate(t, {CLOCK: (10, 0)}, lambda: TREE_OF.divisions(files, top, ()), loadable=loadable)
    net.late = netlist.translate(t, {CLOCK: (10, 0)}, lambda: TREE_OF.divisions(files, top, ()), watch=True, loadable=loadable)[1]
    return f, net, bench.Reference(folder, net, f, {CLOCK: (10, 0)}, check.CACHE)


def names_of(f, net):
    """({element of a register: name}, {memory: name}, names left out). Left out: latches, whose register here takes at the clock edge the value that Verilator shows while they
    are open (`Netlist.watch`), and memories written through one. The bench of the translator compares them, with outputs that it adds for this: `judge` runs it."""
    g = f.take_images()[0]
    regs = {x: g.regs[i]['nome'] for x, i in net.state_ids.items() if x not in net.late.views}
    mems = {v: g.mems[i]['nome'] for v, i in net.memory_ids.items() if v not in net.late.late_writes}
    return regs, mems, sorted(g.regs[net.state_ids[x]]['nome'] for x in net.late.views) + sorted(g.mems[net.memory_ids[v]]['nome'] for v in net.late.late_writes)


def judge(files, top, resets=()):
    """the bench of the translator, as it is: random states too, latches too. Nothing if it finds nothing"""
    outcome, text = check.judge(files, top, list(resets), f'{CLOCK}=10')
    return [] if outcome == 'same' else [f'check.py: {outcome}: {text}']


def stimuli(ref, cycles, seed):
    r = random.Random(seed)
    data = [(x, s.width) for n, s in ref.inputs if n != CLOCK for x in bench.ports(n, s)]
    now, out = {n: 0 for n, _ in data}, []
    for k in range(cycles):
        now = {n: bench.random_value(r, w) if r.random() < 0.6 else now[n] for n, w in data}
        if 'resetn' in now:
            now['resetn'] = int(k >= 8)
        out.append(now)
    return out


def trace(f, net, ref, inputs):
    """(trace, what it leaves out, what should be there and Verilator does not show)"""
    regs, mems, left = names_of(f, net)

    def state():
        s = ref.read_state()
        return {'registers': {n: s[v][k] for (v, k), n in regs.items() if v in s}, 'memories': {n: list(s[v]) for v, n in mems.items() if v in s}}
    ref.start()
    out = {'inputs': inputs, 'outputs': [], 'states': [state()]}
    for x in inputs:
        ref.send(**x, **{CLOCK: 0})
        out['outputs'].append(ref.read_outputs())
        ref.send(**{CLOCK: 1})
        out['states'].append(state())
    return out, left, sorted(set(regs.values()) - set(out['states'][0]['registers']) | set(mems.values()) - set(out['states'][0]['memories']))


def interpreters(v2, v0, tr):
    """{interpreter: differences} from cycle 0, and what the comparison has not seen"""
    out = {}
    for name, f, make in (('version 2', v2, interprete2.Interprete2), ('version 0', v0, lambda f: interprete.Interprete(f, 'tabella'))):
        i, g = make(f), f.take_images()[0]
        known = {n for _, n, _ in f.ingressi}

        def run(x, i=i, g=g, known=known):
            i.imposta({n: v for n, v in x.items() if n in known})
            o = i.valuta()
            i.fronte()
            return o, {d['nome']: i.R[k] for k, d in g.regs.items()}, {d['nome']: i.M[k] for k, d in g.mems.items()}
        first = tr['states'][0]
        early = [('start', d['nome'], i.R[k], first['registers'][d['nome']]) for k, d in g.regs.items() if d['nome'] in first['registers'] and i.R[k] != first['registers'][d['nome']]]
        early += [('start', d['nome'], '', '') for k, d in g.mems.items() if d['nome'] in first['memories'] and list(i.M[k]) != first['memories'][d['nome']]]
        out[name] = early + common.differences(tr, run)
        left = common.coverage(tr, [d['nome'] for d in g.regs.values()], [d['nome'] for d in g.mems.values()])
        if left:
            out[name].append(('coverage', left))
    return out


def with_file(source, name, top):
    """the circuit that is filled from outside, as somebody would write it with the file inside: what Verilator does with the image"""
    with open(source, encoding='utf-8') as h:
        text = h.read()
    at = text.rindex('endmodule')
    return text[:at] + f'  initial $readmemh("{name}", mem);\n' + text[at:]


def prove(c, work, cycles):
    out = {'circuit': c.name, 'errors': []}
    here = os.path.join(work, c.name)
    shutil.rmtree(here, ignore_errors=True)
    os.makedirs(here)
    folders = {x: os.path.join(here, x) for x in 'AB'}
    for x, folder in folders.items():
        os.makedirs(folder)
        for n in os.listdir(common.CIRCUITS):
            if not n.endswith('.sv'):
                shutil.copy(os.path.join(common.CIRCUITS, n), folder, follow_symlinks=False)
    os.chdir(folders['A'])
    try:
        v2, net, ref = model([c.path], c.name, os.path.join(here, 'model'), c.loadable)
    except TREE_OF.Stop as e:
        out['stop'] = str(e)
        if not c.stop or c.stop not in str(e):
            out['errors'].append(f'stopped: {e}')
        return out
    if c.stop:
        out['errors'].append(f'translated, and it had to stop with {c.stop!r}')
        return out
    v0, _info = abbassa.abbassa(v2)
    for name, f in (('v2', v2), ('v0', v0)):
        with open(os.path.join(here, name + '.fnx'), 'w', encoding='utf-8') as h:
            h.write(f.testo())
    found = {n: 'loadable' if x.loadable else 'fixed' for n, x in v2.take_images()[1].items()}
    if set(found) != set(c.images) or any(k not in (c.images[n], 'any') and c.images[n] != 'any' for n, k in found.items()):
        out['errors'].append(f'images {found}, expected {c.images}')
    if set(found) != set(c.images):
        return out
    inputs = stimuli(ref, min(cycles, c.cycles), c.name)
    a, out['latches'], missing = trace(v2, net, ref, inputs)
    out['errors'] += judge([c.path], c.name)
    if missing:
        out['errors'].append(f'not compared: {missing}')
    common.save(os.path.join(here, 'A.trace.json'), a)
    out['A'] = interpreters(v2, v0, a)
    if c.second:
        old, new = c.second
        os.chdir(folders['B'])
        if old == '-':
            with open(os.path.join(here, 'with_file.sv'), 'w', encoding='utf-8') as h:
                h.write(with_file(c.path, new, c.name))
            f, net, ref = model([os.path.join(here, 'with_file.sv')], c.name, os.path.join(here, 'model_b'))
            memories, form = c.loadable, 'hex'
        else:
            shutil.copy(new, old)
            f, memories, form = v2, common.filled_by(v2.take_images()[1], old), None
        b, _, _ = trace(f, net, ref, inputs)
        common.save(os.path.join(here, 'B.trace.json'), b)
        path = os.path.join(folders['B'], new)
        fixed = [n for n in memories if found[n] == 'fixed']
        out['memories'], out['file'], out['form'] = memories, path, form
        if a['outputs'] == b['outputs']:
            out['errors'].append('the two images give the same outputs: the second one proves nothing')
        first = lambda t: (t['outputs'][0], t['states'][1]['registers'])        # what cycle 0 leaves: a word may go to an output or into a register
        if c.early and (first(a) == first(b)) != c.outside:
            out['errors'].append('at cycle 0 the two images give ' + ('different values' if c.outside else 'the same values'))
        g2, g0 = v2, v0
        try:
            for n in memories:
                g2, g0 = g2.load_image(n, path, form), g0.load_image(n, path, form)
            if fixed:
                out['errors'].append(f'{fixed} fixed, and a new image was accepted')
            out['B'] = interpreters(g2, g0, b)
        except IMAGES.ImageError as e:
            out['refused'] = str(e)
            if not fixed or 'fixed' not in str(e) and 'fiss' not in str(e):
                out['errors'].append(f'refused: {e}')
        if fixed and out.get('refused'):
            out['B'] = {}
    for x in 'AB':
        for name, d in out.get(x, {}).items():
            if d:
                out['errors'].append(f'{x} {name}: {d[:3]}')
    return out


def main():
    work, name = os.path.abspath(sys.argv[2]), sys.argv[3]
    cycles = int(sys.argv[sys.argv.index('--cycles') + 1]) if '--cycles' in sys.argv else 200
    c, = common.circuits([name])
    r = prove(c, work, cycles)
    common.loaded_from(sys.argv[1])
    print(json.dumps(r))
    return bool(r['errors'])


if __name__ == '__main__':
    sys.exit(main())
