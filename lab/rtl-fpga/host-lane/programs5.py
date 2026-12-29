"""Programs for a machine with the lane, for the tests of this folder: where they come from, their three files, and the Python loader that says what is right
(`lane-circuit/loader5.py`, over `corsia-v4/modello_v5.py`).

A program here is (name, document, instructions, words of the lane as bytes or None, sizes of the machine). None: a program of isa 4, on a machine with the lane.

    python3 programs5.py OUT --count N [--first 0]     programs of the compiler for several FPGAs (`multi-fpga`), in a file: in a process of its own, because its
                                                       modules have the names of others"""
import hashlib
import os
import pickle
import random
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.environ.get('FNX_LAB', os.path.join(HERE, '..'))
SHAPES = [(1, 1), (2, 1), (1, 3), (2, 2), (3, 2), (4, 3)]
if __name__ != '__main__':
    sys.path[:0] = [os.environ.get('HOST_V4_TESTS', os.path.join(LAB, 'host-v4', 'tests')), os.path.join(LAB, 'lane-circuit'), os.path.join(LAB, 'corsia-v4')]
    import loader  # noqa: E402  (of host-v4/tests)
    import programs  # noqa: E402
    import dense5  # noqa: E402
    import genera_v5 as G5  # noqa: E402
    import loader5  # noqa: E402
    V5, K, C4, MV = loader5.V5, loader5.K, loader5.C4, loader5.MV


# ---------------------------------------------------------------------------------------------- the programs
def from_circuit(seed, memories=True, **par):
    """a circuit of `corsia-v4/genera_v5.py`; None if it does not fit"""
    r = random.Random(f'host-lane {seed}')
    par.setdefault('F', r.choice([1, 1, 2, 2, 3, 3, 4, 6, 8]))
    try:
        doc, (words, data) = G5.compila(G5.Circuito(seed, memories), seed, **par)
    except G5.NonSta:
        return None
    return f'circuit {seed}', doc, words, data, {}


def dense(seed):
    """the lane full at every cycle, one FPGA"""
    r = random.Random(f'host-lane dense {seed}')
    NX, NY = r.choice([(4, 3), (5, 2), (3, 3), (2, 2)])
    L = r.choice([5, 8, 14])
    doc, (words, data), _count = dense5.generate(seed, NX, NY, L, r.randint(2, L - 1), r.randint(1, 6), cycles=60)
    return f'dense {seed}', doc, words, data, {}


def sources(n, first=0):
    """n circuits with lanes on all, some or none of the FPGAs, one dense program for every four, and one program without the lane for every four"""
    for s in range(first, first + n):
        x = from_circuit(s, **({'corsie': []} if s % 8 == 5 else {}))
        if x:
            yield x
        if s % 4 == 0:
            yield dense(s)
        if s % 4 == 1:
            conf = programs.CONF[s // 4 % len(programs.CONF)]
            try:
                doc, words = programs.dense(s, conf)
            except programs.denso4.NonSta:
                continue
            yield f'isa 4, {s}', doc, words, None, programs.prove4.limiti(conf)


def compiled(n, first=0):
    """programs of the compiler for several FPGAs"""
    with tempfile.TemporaryDirectory(prefix='host-lane-') as d:
        out = os.path.join(d, 'programs')
        subprocess.run([sys.executable, os.path.join(HERE, 'programs5.py'), out, '--count', str(n), '--first', str(first)], check=True)
        with open(out, 'rb') as f:
            return pickle.load(f)


# ---------------------------------------------------------------------------------------------- their files
def write(path, doc, words, data):
    programs.write(path, doc, words)
    if data is not None:
        with open(path + '.fnxc.bin', 'wb') as f:
            f.write(data)


def lanes(doc, data):
    """the lanes with the words of their slots, to be changed"""
    return [dict(c, posti=[[int.from_bytes(data[16 * i:16 * i + 16], 'little') for i in range(a, a + n)] for a, n in c['posti']]) for c in doc['corsie']]


def with_lanes(doc, some):
    """(document, bytes) with these lanes"""
    entries, data, _sum = K.scrivi_corsie(some)
    return dict(doc, corsie=entries, corsia_sha256=hashlib.sha256(data).hexdigest()), data


# ---------------------------------------------------------------------------------------------- the Python loader
def sizes(doc, lim=None, lane=None):
    """what the machine says of itself, as in `loader.sizes_of`; `lane`: its register 21"""
    if lane is None:
        lane = doc['Lf'] | doc['Sc'] << 8 | doc['Pc'] << 16 if doc.get('isa') == 5 else 4 | 4 << 8 | 4096 << 16
    return dict(loader.sizes_of(doc, lim or {}), lane=lane)


FIELDS = [(('L', 8), ('NX', 8), ('NY', 8), ('W', 16), ('CP', 16)), (('CN', 8), ('NLOT', 8), ('NAG', 16), ('XF', 16), ('NRIGHE', 16)),
          (('NRAC', 16), ('NCON', 16), ('P', 16), ('DT', 8), ('DP', 8))]


def python(doc, words, s, data, why=None):
    """as `loader.python`: ('wrong' | 'unsuitable', text), or ('good', [{address: word}], warnings). `why`: a list that gets the number of the rule (K)"""
    lim = {k: s[k] for k in C4.LIMITI}
    if data is None and s['lane']:                              # a program of isa 4 says nothing of the lane: any latency and crossing will do
        lim.update(LF=s['lane'] & 255, SC=s['lane'] >> 8 & 255)

    def reads(a):
        if a >> 31:
            if a & 31 == loader5.M_LANE:
                return s['lane']
            v = at = 0
            for n, b in FIELDS[(a & 31) - 18]:
                v |= s[n] << at
                at += b
            return v
        return 0 if s['SENZA_MEM'] >> (a >> 20) & 1 else s['W']
    try:
        p = V5.Programma(doc, words, data) if data is not None else MV.Programma(doc, words)
        init = {k: x['init'] for k, x in p.core.items()}
        for f, c in getattr(p, 'corsie', {}).items():
            p.core[f, p.base]['init'] = c['init']
        try:
            loader.starts_equal(p)
        finally:
            for k, x in init.items():
                p.core[k]['init'] = x
    except (V5.ErroreV4, loader.MV.ErroreV4, V5.Errore) as e:
        if why is not None:
            why.append(getattr(e, 'num', 0))
        return 'wrong', str(e)
    except (KeyError, TypeError, ValueError, IndexError, AttributeError) as e:
        if why is not None:
            why.append(-1)
        return 'wrong', f'{type(e).__name__} {e}'
    try:
        car = loader5.lane(p, lim) if data is not None else loader5.lane((doc, words), lim)
        car.controlla_misure(reads)
    except (C4.NonAdatto, V5.Errore) as e:                      # the second is K1 on register 21: right, but not for this machine
        if why is not None:
            why.append('machine')
        return 'unsuitable', str(e)
    out = []
    for f in range(p.F):
        w = car.scritture(f)
        out.append(dict(w))
        assert len(out[-1]) == len(w), 'the Python loader writes a word twice'
    return 'good', out, car.avvisi


def compare(name, doc, words, data, s, why=None, **k):
    """`loader.compare` with the lane"""
    return loader.compare(name, doc, words, s, reference=lambda d, w, z: python(d, w, z, data, why), write=lambda path, d, w: write(path, d, w, data), **k)


# ---------------------------------------------------------------------------------------------- in a process of its own
def compile_some(first, n):
    sys.path[:0] = [os.path.join(LAB, 'multi-fpga')]
    import tests as T
    out = []
    for seed in range(first, first + n):
        r = random.Random(f'host-lane compiled {seed}')
        (NX, NY), L = r.choice(SHAPES), r.choice([5, 8, 14])
        f = T.dense(seed, 24, 3) if seed % 4 == 3 else T.circuits.circuit(seed)
        o = T.C.Options(NX, NY, 1, (r.randint(1, 5),), r.choice([40, 90, 200]), L, r.randint(2, min(6, L - 1)), r.randint(1, 6), lane=True, levels=r.choice([1, 3, 7]), search=T.SHORT,
                        transport=r.choice([1, 20]), ports=2)
        try:
            p = T.C.compile_chip(f, seed % 8 + 1, o, keep_dead_state=True)
        except T.C.CompileError:
            continue
        out.append((f'compiled {seed}', p.doc, dict(p.words), p.data if p.doc['isa'] == 5 else None, {}))
    return out


def main():
    import argparse
    a = argparse.ArgumentParser()
    a.add_argument('out')
    a.add_argument('--count', type=int, required=True)
    a.add_argument('--first', type=int, default=0)
    a = a.parse_args()
    some = compile_some(a.first, a.count)
    with open(a.out, 'wb') as f:
        pickle.dump(some, f)


if __name__ == '__main__':
    main()
