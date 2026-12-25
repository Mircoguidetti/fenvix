"""Second half of proofs B and D: the circuit of reference.py, compiled with 1 and 2 FPGAs, in the Python and C++ models against Verilator.

    python3 -I compiled.py TREE WORK CIRCUIT [--cycles 200]

Reads WORK/CIRCUIT/v0.fnx and the traces. Every program is written on disk and read back. With 2 FPGAs the division is made at random, with the
first seed that puts a memory and somebody who needs its word on different FPGAs: only then a read is moved ahead. Prints one line of JSON."""
import json
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import common  # noqa: E402

TREE = os.path.join(os.path.abspath(sys.argv[1]), 'lab', 'rtl-fpga')
sys.path[:0] = [os.path.join(TREE, 'compilatore-v4')]
import percorsi  # noqa: E402, F401
import compila4 as C  # noqa: E402
import dividi_fpga as DF  # noqa: E402
import fnx  # noqa: E402
import modello_rif as M  # noqa: E402
import veloce  # noqa: E402


def options(keep):
    return C.Opzioni(2, 2, 1, (1,), (1,), tieni_parole=keep)


def compile_(f, F, keep, want, path, seeds=40):
    """(program on disk, number of early reads); keep: nothing is taken away as useless"""
    best = None
    for s in range(seeds if F > 1 else 1):
        doc, prog, _info = C.compila(f, F, options(keep), tieni_stato=keep, divisione=(lambda g: DF.dividi_fpga(g, F, a_caso=random.Random(s))) if F > 1 else None)  # noqa: B023
        n = len(doc.get('derivati', ()))
        if best is None or n > best[0]:
            best = n, doc, prog
        if n >= want:
            break
    n, doc, prog = best
    M.scrivi_file(path, doc, prog, C.ISA.leggi_tabella(), images=True)
    return M.Programma.da_file(path, images=True), n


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
            p, n = compile_(f, F, keep, c.early or 1, os.path.join(here, f'p{F}{"k" if keep else ""}'))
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
