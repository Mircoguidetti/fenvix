"""Proof 2b: random circuits with banks of 4 to 64 entries, so that every entry and every boundary is touched, against the interpreter of phase 1.

    python3 -I small.py TREE ROUTE FROM COUNT WORK     ROUTE: ir, v4, p2, v2, lane

ir    the cut circuit in the interpreter, nothing else
v4    compiler v4 with 1 and 2 FPGAs, program on disk, Python and C++ models of phase 3; then other contents from a file, without compiling again
p2    the same with the compiler and the models of phase 2
v2    fase3/programmi/compila_v2.py, 1 FPGA
lane  the compiler with the lane and without it, model of the v4 and v5; some words written and a snapshot taken back
Only the size of a bank is changed (`split_memories.WORDS` and `BANK`), not the code. Prints one line of JSON; exits with 1 if anything is different."""
import json
import os
import random
import sys
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import randoms  # noqa: E402

ROOT = os.path.join(os.path.abspath(sys.argv[1]), 'lab', 'rtl-fpga')
ROUTE = sys.argv[2]
at = lambda *x: os.path.join(ROOT, *x)
if ROUTE in ('v4', 'v2'):
    sys.path.insert(0, at('compilatore-v4'))
    import percorsi  # noqa: E402, F401
    import compila4 as C  # noqa: E402
elif ROUTE == 'lane':
    sys.path.insert(0, at('lane-compiler'))
    import compile_lane as L  # noqa: E402
    import modello_v5 as V5  # noqa: E402
    import paths  # noqa: E402
elif ROUTE == 'p2':
    sys.path[:0] = [at('fase2', 'modello'), at('fase2', 'motore'), at('fase2', 'compilatore')]
if ROUTE == 'v2':
    sys.path.append(at('fase3', 'programmi'))
    import compila_v2  # noqa: E402
sys.path.append(at('fase1', 'fnxir'))
import fnx  # noqa: E402
import images  # noqa: E402
import interprete  # noqa: E402
import split_memories as S  # noqa: E402
if ROUTE in ('v4', 'v2', 'p2'):
    import compila_fpga as CF  # noqa: E402
    import dividi_fpga as DF  # noqa: E402
    import isa as ISA  # noqa: E402
    import modello_rif as M  # noqa: E402
    import veloce  # noqa: E402

CYCLES = 40
SEEN = {'circuits': 0, 'cut': 0, 'early': 0, 'early of a cut memory': 0, 'second image': 0}


def differences(want, run, where, first=0):
    out = []
    for k, (o, rs, ms) in enumerate(want):
        a, b, c = run(k)
        for kind, x, y in (('output', o, a), ('register', rs, b), ('memory', ms, c)):
            for n, v in (x or {}).items():
                if y.get(n) != v:
                    w = next((i for i, (p, q) in enumerate(zip(v, y.get(n) or [])) if p != q), None) if kind == 'memory' else None
                    out.append(f'{where}: cycle {k} {kind} {n}{"" if w is None else f"[{w}]"}')
        if out:
            return out[:3]
    return out


def model(Machine, p, xs):
    m = Machine(p)

    def run(k):
        m.scrivi_ingressi({n: v for n, v in xs[k].items() if n in p.ingressi})
        s = m.vcycle()
        return s['uscite'], s['registri'], s['memorie']
    return run


def second(f, r, folder):
    """other contents for a memory that has some: (name, file)"""
    had = f.take_images()[1]
    names = [n for n, x in had.items() if x.loadable]
    if not names:
        return None
    n = r.choice(names)
    d = next(d for d in f.take_images()[0].mems.values() if d['nome'] == n)
    path = os.path.join(folder, f'{n}.hex')
    with open(path, 'w', encoding='utf-8') as h:
        h.write('\n'.join(f'{r.getrandbits(d["larghezza"]):x}' for _ in range(d['profondita'])) + '\n')
    return n, path


def programs(f, xs, want, cut, folder, r):
    errors = []
    other = second(f, r, folder)
    want2 = randoms.interpret(interprete, f.load_image(*other, warn=lambda _t: None), xs) if other else None
    for F in (1, 2) if ROUTE != 'v2' else (1,):
        divide = (lambda g, s=r.getrandbits(20): DF.dividi_fpga(g, 2, a_caso=random.Random(s))) if F > 1 else None
        if ROUTE == 'v4':
            doc, prog, _i = C.compila(f, F, C.Opzioni(2, 2, 1, (1,), (1,)), tieni_stato=True, divisione=divide)
        elif ROUTE == 'v2':
            doc, prog, _i = compila_v2.compila(f, k=4)
        else:
            doc, prog, _i = CF.compila_fpga(f, F, k=4, divisione=divide)
        for n in cut:
            if 'pezzi' not in doc['memorie'][n]:
                errors.append(f'{F} FPGA: {n} is not cut')
        early = doc.get('derivati', [])
        SEEN['early'] += len(early)
        SEEN['early of a cut memory'] += sum(d['memoria'] in cut for d in early)
        path = os.path.join(folder, f'p{F}')
        M.scrivi_file(path, doc, prog, ISA.leggi_tabella(), images=True)
        p = M.Programma.da_file(path, images=True)
        for name, Machine in (('python', M.Macchina), ('C++', veloce.Macchina)):
            errors += differences(want, model(Machine, p, xs), f'{F} FPGA, {name}')
        if other and other[0] in doc.get('loadable', []):
            q = p.load_image(*other, warn=lambda _t: None)
            SEEN['second image'] += 1
            for name, Machine in (('python', M.Macchina), ('C++', veloce.Macchina)):
                errors += differences(want2, model(Machine, q, xs), f'{F} FPGA, {name}, second image')
    return errors


def lane(f, xs, want, cut, folder, r):
    errors = []
    other = second(f, r, folder)
    n = 12
    want2 = randoms.interpret(interprete, f.load_image(*other, warn=lambda _t: None), xs[:n]) if other else None
    for with_lane in (True, False):
        p = L.compile_chip(f, 2, 2, 1, (1,), lane=with_lane, keep_dead_state=True)
        model_ = V5 if p.doc['isa'] in (5, 105) else paths.MODEL4
        for m in cut:
            if 'pezzi' not in p.doc['memorie'][m]:
                errors.append(f'{m} is not cut')

        def machine(q, k0=0):
            m = model_.Macchina(q)                                  # noqa: B023

            def run(k):
                m.corsa(1, ingressi=lambda _k: {a: v for a, v in xs[k].items() if a in q.ingressi})
                s = m.fotografia()
                return s['uscite'], s['registri'], s['memorie']
            return m, run
        m, run = machine(p.machine)
        errors += differences(want[:n], run, f'isa {p.doc["isa"]}')
        photo = m.fotografia()
        m2, run2 = machine(p.machine)                               # a snapshot goes in another machine, and the run goes on
        m2.ripristina(photo)
        m2.avvelena()                                               # what is of no name takes any value
        errors += differences(want[n:n + 4], lambda k: run2(k + n), f'isa {p.doc["isa"]}, after a snapshot')
        if other and other[0] in p.doc.get('loadable', []):
            SEEN['second image'] += 1
            errors += differences(want2, machine(p.machine.load_image(*other, warn=lambda _t: None))[1], f'isa {p.doc["isa"]}, second image')
    return errors


def one(seed, folder):
    r = random.Random(f'{ROUTE} {seed}')
    S.WORDS = S.BANK = bank = r.choice([4, 8, 16, 64])
    if r.random() < 0.3:
        S.BANK = bank // 2
    f = randoms.circuit(fnx, images, r, S.BANK)
    xs = randoms.inputs(r, CYCLES)
    want = randoms.interpret(interprete, f, xs)
    cut = S.big(f.take_images()[0])
    SEEN['circuits'] += 1
    SEEN['cut'] += bool(cut)
    if ROUTE != 'ir':
        return (lane if ROUTE == 'lane' else programs)(f, xs, want, cut, folder, r)
    g, contents = f.take_images()
    h = S.split(g)
    if (h is g) == bool(cut) or any(d['profondita'] * S.slices(d['larghezza']) > S.WORDS for d in h.mems.values()):
        return ['the circuit is not cut as it should']
    names, whole = {}, {d['nome']: d for d in g.mems.values()}
    for i, d in h.mems.items():
        names[d['nome']] = i
    i, out = interprete.Interprete(h, 'tabella'), []
    places = {}
    for n, d in whole.items():
        w, depth, bank = cut.get(n, (d['larghezza'], d['profondita'], None))
        places[n] = lambda e, n=n, w=w, b=bank: [(names[n], e, 0, w)] if b is None else [(names[f'{n}#{e // b}.{s}'], e % b, 16 * s, min(16, w - 16 * s)) for s in range(S.slices(w))]
    for n, x in contents.items():
        for e, v in x.words.items():
            for mem, a, low, w in places[n](e):
                i.M[mem][a] = v >> low & (1 << w) - 1

    def run(k):
        i.imposta(xs[k])
        o = dict(i.valuta())
        i.fronte()
        return o, {d['nome']: i.R[q] for q, d in h.regs.items()}, {n: [sum(i.M[mem][a] << low for mem, a, low, _w in places[n](e)) for e in range(d['profondita'])] for n, d in whole.items()}
    return out + differences(want, run, 'cut circuit')


def main():
    first, count, work = int(sys.argv[3]), int(sys.argv[4]), os.path.abspath(sys.argv[5])
    errors = {}
    for seed in range(first, first + count):
        folder = os.path.join(work, f'{ROUTE}-{seed}')
        os.makedirs(folder, exist_ok=True)
        try:
            e = one(seed, folder)
        except Exception as x:                                      # noqa: BLE001     a crash is a result, and it must be seen
            e = [f'{type(x).__name__}: {str(x)[:300]} at {traceback.extract_tb(x.__traceback__)[-1][:3]}']
        if e:
            errors[seed] = e
        else:
            for n in os.listdir(folder):
                os.remove(os.path.join(folder, n))
            os.rmdir(folder)
    print(json.dumps({'route': ROUTE, 'from': first, **SEEN, 'wrong': len(errors), 'errors': dict(list(errors.items())[:5])}))
    return bool(errors)


if __name__ == '__main__':
    sys.exit(main())
