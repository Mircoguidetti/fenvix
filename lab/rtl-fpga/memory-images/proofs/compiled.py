"""Second half of proofs B and D: the circuit of reference.py, compiled with 1 and 2 FPGAs, in the Python and C++ models against Verilator.

    python3 -I compiled.py TREE WORK CIRCUIT [--cycles 200] [--no-batches]

Reads WORK/CIRCUIT/v0.fnx and the traces. Every program is written on disk and read back. With 2 FPGAs the division is made at random, with the
first seed that puts a memory and somebody who needs its word on different FPGAs: only then a read is moved ahead. If the compiler has the batches
(`--exchange`), once more with 2 FPGAs and the schedule that sends early, in memory and on disk, and a circuit with a `road` with the options that it asks
for. Then the two compilers of before, that change 2 opens too: compila_fpga.py with 1 and 2 FPGAs, compila_v2.py. Prints one line of JSON."""
import json
import os
import random
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import common  # noqa: E402

TREE = os.path.join(os.path.abspath(sys.argv[1]), 'lab', 'rtl-fpga')
sys.path[:0] = [os.path.join(TREE, 'compilatore-v4')]
import percorsi  # noqa: E402, F401
import compila4 as C  # noqa: E402
import compila_fpga  # noqa: E402
import dividi_fpga as DF  # noqa: E402
import fnx  # noqa: E402
import modello_rif as M  # noqa: E402
import veloce  # noqa: E402
sys.path.append(os.path.join(TREE, 'fase3', 'programmi'))
import compila_v2  # noqa: E402

NO_BATCHES = '--no-batches' in sys.argv


def options(keep, wide):
    return C.Opzioni(4 if wide else 2, 2, 1, (1,), (1,), tieni_parole=keep)


def compile_(f, F, keep, want, path, wide, seeds=40):
    """(program on disk, number of early reads); keep: nothing is taken away as useless; wide: many big memories, that want more cores"""
    best = None
    for s in range(seeds if F > 1 else 1):
        doc, prog, _info = C.compila(f, F, options(keep, wide), tieni_stato=keep, divisione=(lambda g: DF.dividi_fpga(g, F, a_caso=random.Random(s))) if F > 1 else None)  # noqa: B023
        n = len(doc.get('derivati', ()))
        if best is None or n > best[0]:
            best = n, doc, prog
        if n >= want:
            break
    n, doc, prog = best
    M.scrivi_file(path, doc, prog, C.ISA.leggi_tabella(), images=True)
    return M.Programma.da_file(path, images=True), n


def early_sends(f, c, here, want, traces, seeds=40):
    """the roads that only the compiler with the batches has, in memory and on disk. traces: [(name, trace, function that puts its image in a program)] -> errors"""
    if not hasattr(C.Opzioni(2, 2), 'exchange'):
        return ['this compiler has no batches, and the road of this circuit is one of theirs (--no-batches: it is right that it has none)'] if c.road and not NO_BATCHES else []
    errors, more = [], {k: int(v) for k, v in (x.split('=') for x in c.road[1:])} if c.road else {}
    F = more.pop('F', 2)
    given = dict(NX=2, NY=1 if c.road else 2, N=1, semi=(1,), passi=(1,), exchange=40)
    if c.road:
        given.update(more, passi=(2,))
    for s in range(1 if c.road else seeds):
        divide, said = None if c.road else lambda g, s=s: DF.dividi_fpga(g, F, a_caso=random.Random(s)), []
        doc, prog, info = C.compila(f, F, C.Opzioni(**given), divisione=divide, detto=said.append)
        if c.road or len(doc.get('derivati', ())) >= want:
            break
    if not any(r.get('exchange') for r in info['candidati']):
        errors.append('no schedule that sends early was tried')
    took = {'again': any(r and r.get('level') for r in info['scelti']), 'moved': any('memories moved to FPGAs with more room' in x for x in said)}
    if c.road and not took[c.road[0]]:
        errors.append(f'the compiler has not taken the road {c.road[0]}')
    if len(doc.get('derivati', ())) < (c.early if c.road else 0):
        errors.append(f'{len(doc["derivati"])} early reads on that road, expected {c.early}')
    with tempfile.TemporaryDirectory(dir=here) as d:
        out = os.path.join(d, 'x')
        disk = C.compila_su_disco(os.path.join(here, 'v0.fnx'), out, F, C.Opzioni(**given), divisione=divide, processi=2, detto=lambda *_: None)
        if disk[:2] != (doc, prog):
            return [f'{F} FPGA, --exchange: another program on disk']
        p = M.Programma.da_file(out, images=True)
    for name, tr, put in traces:
        try:
            q = put(p)
        except M.ErroreModello as e:                                # said like the others, or it would hide what they have found
            errors.append(f'{name} refused: {e}')
            continue
        errors += [f'{name}, {k}: {v}' for k, v in compare(q, tr, False).items()]
    return [f'{F} FPGA, --exchange: {e}' for e in errors]


def older(f, want, traces, seeds=40):
    """the same circuit through the two compilers of before; with 2 FPGAs, divided so that at least `want` reads are moved ahead -> errors"""
    errors = []

    def two():
        best = None
        for s in range(seeds):
            r = compila_fpga.compila_fpga(f, 2, k=4, divisione=lambda g, s=s: DF.dividi_fpga(g, 2, a_caso=random.Random(s)))
            n = len(r[0].get('derivati', ()))
            best = max(best or (n, r), (n, r), key=lambda x: x[0])
            if n >= want:
                return r
        errors.append(f'compila_fpga.py, 2 FPGAs: {best[0]} early reads, expected {want}')
        return best[1]
    for road, build in (('compila_fpga.py, 1 FPGA', lambda: compila_fpga.compila_fpga(f, 1, k=4)), ('compila_fpga.py, 2 FPGAs', two),
                        ('compila_v2.py', lambda: compila_v2.compila(f, k=4))):
        doc, prog, _info = build()
        p = M.Programma(doc, prog, images=True)
        for name, tr, put in traces:
            try:
                errors += [f'{road}, {name}, {k}: {v}' for k, v in compare(put(p), tr, False).items()]
            except M.ErroreModello as e:
                errors.append(f'{road}, {name} refused: {e}')
    return errors


def runner(p, Machine):
    m = Machine(p)

    def run(x):
        m.scrivi_ingressi({n: v for n, v in x.items() if n in p.ingressi})
        r = m.vcycle()
        return r['uscite'], r['registri'], r['memorie']
    return run


def compare(p, tr, keep):
    out = {}
    names = p.registri, p.memories_with_images()[0]
    for name, Machine in (('python', M.Macchina), ('C++', veloce.Macchina)):
        d = common.differences(tr, runner(p, Machine))
        if d:
            out[name] = d
    left = common.coverage(tr, *names)
    if keep and left:
        out['coverage'] = left
    return out


def prove(name, work, cycles):
    here = os.path.join(work, name)
    c, = common.circuits([name])
    out = {'circuit': name, 'errors': [], 'early': 0}
    with open(os.path.join(here, 'v0.fnx'), encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read(), images=True)
    a = common.load(os.path.join(here, 'A.trace.json'))
    b = common.load(os.path.join(here, 'B.trace.json')) if c.second else None
    for keep in (True, False):
        for F in (1, 2):
            where = f'{F} FPGA, {"all kept" if keep else "useless state taken away"}'
            p, n = compile_(f, F, keep, c.early or 1, os.path.join(here, f'p{F}{"k" if keep else ""}'), bool(c.road))
            if F == 2:
                out['early'] = max(out['early'], n)
            out['errors'] += [f'{where}, A, {k}: {v}' for k, v in compare(p, a, keep).items()]
            if not b:
                continue
            memories = c.loadable or common.filled_by(f.take_images()[1], c.second[0])
            fixed = [n for n in memories if not f.take_images()[1][n].loadable]
            try:
                q = p
                for n in memories:
                    q = q.load_image(n, os.path.join(here, 'B', c.second[1]), 'hex' if c.second[0] == '-' else None)
            except M.ErroreModello as e:
                if not fixed:
                    out['errors'].append(f'{where}, B refused: {e}')
                continue
            if fixed:
                out['errors'].append(f'{where}: {fixed} fixed, and a new image was accepted')
            out['errors'] += [f'{where}, B, {k}: {v}' for k, v in compare(q, b, keep).items()]
    traces = [('A', a, lambda p: p)]
    if b and not fixed:
        def second(p):
            for n in memories:
                p = p.load_image(n, os.path.join(here, 'B', c.second[1]), 'hex' if c.second[0] == '-' else None)
            return p
        traces.append(('B', b, second))
    out['errors'] += early_sends(f, c, here, min(c.early or 1, out['early']), traces)
    out['errors'] += older(f, min(c.early, 1), traces)
    if out['early'] < c.early:
        out['errors'].append(f'{out["early"]} early reads, expected {c.early}')
    return out


def main():
    cycles = int(sys.argv[sys.argv.index('--cycles') + 1]) if '--cycles' in sys.argv else 200
    r = prove(sys.argv[3], os.path.abspath(sys.argv[2]), cycles)
    common.loaded_from(sys.argv[1])
    print(json.dumps(r))
    return bool(r['errors'])


if __name__ == '__main__':
    sys.exit(main())
