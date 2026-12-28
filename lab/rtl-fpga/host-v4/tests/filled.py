"""Programs with first contents for their memories (isa 104, and 105 with the lane: ISA §8.1) and with memories cut in pieces (`pezzi`, ISA §6), for the tests of
this folder and of `host-lane`. The programs are those of `chip.py` and `chip5.py`, where every memory starts from 0 and is whole; here some get images, some are
cut where they are, some have their words mixed in one memory over several cores and FPGAs. In the programs with derived registers the file has the values of empty
memories: only the library, which computes them again after the images, makes them right.

The reference is the C++ model loaded with the words of the program as it was; the images are written in it by `modello_v4.py`, which knows the pieces, and for the
circuits that keep their memories their interpreter, which knows nothing of the ISA, says the same.

Usage: python3 filled.py words [--programs 200] [--first 0] [--processes 4]          the words of the programs with the lane; for the others: `loader.py`
       python3 filled.py runs|runs5 ARGUMENTS OF runs.py                             random sequences on the model of the core, without and with the lane
       python3 filled.py runs8 ARGUMENTS OF runs.py                                  the same on 4-8 FPGAs, with and without the lane
       python3 filled.py cl|cl5 ARGUMENTS OF cl.py                                   random sequences on the whole CL in Verilator"""
import argparse
import collections
import concurrent.futures
import copy
import multiprocessing
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, '..', '..', 'host-lane')]
import chip  # noqa: E402
import programs  # noqa: E402
import runs  # noqa: E402

MV = programs.MV


class Reference(chip.Reference):
    def __init__(self, program, so=None):
        super().__init__(program, so)
        self.m.p = program.named
        self.fill()

    def load(self):
        super().load()
        self.fill()

    def fill(self):
        for n, v in self.c.images.items():
            self.m._scrivi_voci(self.m.p.memorie[n], 0, v)
            if self.other:
                self.other.M[int(n[1:])][:] = v
        self.m.deposita()                                       # only the derived registers
        if self.other:
            self.same_circuit()


class Filled:
    def reference(self, so):
        return Reference(self, so)

    def some_contents(self, r, n):
        return programs.some_contents(r, self.memories[n]['w'], self.memories[n]['profondita'])


def filled(x, r):
    """a `chip.Program` with images, pieces or both; None if it has no memories"""
    if not x.memories:
        return None
    y, doc, what = copy.copy(x), x.doc, [f'isa {x.doc["isa"]}']
    how = r.choice([None, programs.cut_in_place, programs.cut_and_mixed, programs.cut_and_mixed])
    if how and (cut := how(doc, r, *[x.car.lim.get('SENZA_MEM', 0)] * (how is programs.cut_and_mixed))):
        doc = cut
        what.append('pieces across FPGAs' if any(len({p['fpga'] for p in m.get('pezzi', ())}) > 1 for m in doc['memorie'].values()) else 'pieces')
        if how is programs.cut_and_mixed:
            y.circuit = None                                    # its interpreter has the memories of before
    y.named = type(x.p)(doc, x.words if hasattr(x, 'words') else x.instructions, *([x.data] if getattr(x, 'data', None) is not None else []))
    y.images = {}
    if len(what) == 1 or r.random() < .8:
        doc, y.images = programs.with_images(doc, r)
        what[1:1] = ['images']
        if any(d['memoria'] in y.images for d in doc['derivati']):
            what.append('derived')
    y.doc, y.memories, y.loadable = doc, doc['memorie'], doc.get('loadable', [])
    y.title = f'{", ".join(what)}: {x.title}'
    y.__class__ = type('FilledProgram', (Filled, type(x)), {})
    return y


def lane_programs():
    global chip5, programs5
    import chip5
    import programs5


def ahead5(seed, r, conf):
    """a circuit with the lane and with its reads of the memories computed a cycle before: with derived registers, which `chip5.life` does not have"""
    G5 = programs5.G5
    while True:
        circuit = G5.Circuito(seed)
        par = {k: conf[k] for k in ('NX', 'NY', 'L', 'Lf', 'Sc')} if conf else {}
        try:
            doc, (words, data) = G5.compila(G5.anticipa(circuit), seed, F=r.choice([1, 2, 2, 3]), **par)
        except G5.NonSta:
            seed += 100000
            continue
        doc = dict(doc, loadable=[n for n in doc.get('loadable', []) if r.random() < .8])
        return chip5.Program(f'ahead5 {seed}', doc, (words, data), {k: x for k, x in conf.items() if k in programs5.C4.LIMITI} if conf else {}, circuit)


def life(seed, r, conf=None, lane=False):
    while True:
        if not lane:
            x = chip.Program(*chip.life(seed, r, (conf,), ('circuit', 'ahead', 'ahead', 'dense', 'dense', 'silent', 'mute')) if conf else chip.life(seed, r))
        else:
            x = ahead5(seed, r, conf) if r.random() < .5 else chip5.life(seed, r, [conf] if conf else None)
        if y := filled(x, r):
            return y
        seed += 1000000


def life5(seed, r):
    return life(seed, r, lane=True)


def many(x):
    return runs.many(x, life)


def many5(x):
    return runs.many(x, life5)


def life8(seed, r):
    """on 4-8 FPGAs, where `chip.py` and `chip5.py` never go; one sequence in two with the lane"""
    lane = seed // 10 % 2
    while True:
        F, conf = r.choice([4, 5, 6, 8]), r.choice(programs.CONF)
        try:
            if lane:
                circuit = programs5.G5.Circuito(seed)
                doc, (code, data) = programs5.G5.compila(programs5.G5.anticipa(circuit) if r.random() < .5 else circuit, seed, F=F)
                x = chip5.Program(f'far {seed}', doc, (code, data), {}, circuit)
            else:
                x = chip.Program(f'far dense {seed}', *programs.dense(seed, conf, F=F), programs.prove4.limiti(conf))
            if y := filled(x, r):
                return y
        except (programs.denso4.NonSta, programs5.G5.NonSta):
            pass
        seed += 1000000


def many8(x):
    return runs.many(x, life8, 8)


def cl_sequence(seed, steps):
    import cl
    return cl.sequence(seed, steps, lambda s, r, conf: cl.with_sizes(life(s, r, conf), conf), cl.CONFS)


def cl_sequence5(seed, steps):
    import cl
    import cl_lane
    return cl.sequence(seed, steps, lambda s, r, conf: cl.with_sizes(life(s, r, conf, True), conf), cl_lane.CONFS)


def words(x):
    """a program with the lane: the words in C against those of the Python loader and the images, for 1-8 FPGAs"""
    seed, (name, doc, istr, data, _lim) = x
    import loader
    r = random.Random(f'filled {seed} {name}')
    s = programs5.sizes(doc)
    try:
        plain = programs5.python(doc, istr, s, data)
        assert plain[0] == 'good', plain[:2]
        kind, new, contents = r.choice(['images', 'both', 'both', 'pieces']), doc, {}
        if kind != 'images':
            new = (programs.cut_in_place if r.random() < .3 else programs.cut_and_mixed)(new, r) or new
        if kind != 'pieces' or new is doc:
            new, contents = programs.with_images(loader.narrow(new, r), r)
        programs5.V5.Programma(new, istr, data, images=True)
        loader.filled_words(name, new, contents, plain[1], s, lambda path, d: programs5.write(path, d, istr, data))
    except AssertionError as e:
        return None, f'{name}: {e}'
    except Exception as e:                                      # noqa: BLE001  (the name of the program is needed)
        return None, f'{name}: {type(e).__name__} {e}'
    across = any(len({p['fpga'] for p in m.get('pezzi', ())}) > 1 for m in new['memorie'].values())
    return f'isa {new["isa"]}, {doc["F"]} FPGAs' + (', pieces across FPGAs' if across else ', pieces' if any('pezzi' in m for m in new['memorie'].values()) else ''), None


def main_words(argv):
    a = argparse.ArgumentParser()
    a.add_argument('--programs', type=int, default=200)
    a.add_argument('--first', type=int, default=0)
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args(argv)
    some = [(i, x) for i, x in enumerate(programs5.sources(a.programs, a.first)) if x[3] is not None and x[1]['memorie'] and not x[1].get('derivati')]
    with concurrent.futures.ProcessPoolExecutor(a.processes, multiprocessing.get_context('fork')) as pool:
        out = list(pool.map(words, some, chunksize=4))
    tally, bad = collections.Counter(x for x, _e in out if x), [e for _x, e in out if e]
    for k in sorted(tally):
        print(f'{tally[k]:7} {k}')
    if a.programs >= 200:
        bad += [f'never seen: {x}' for x in ('isa 105, 1', 'isa 105, 2', 'isa 105, 8', 'isa 5,', 'across') if not any(x in k for k in tally)]
    for e in bad[:12]:
        print('DIFFERENT:', e[:600])
    print('RIGHT' if not bad else f'WRONG: {len(bad)}')
    return bool(bad)


def main():
    what = sys.argv[1] if len(sys.argv) > 1 else ''
    del sys.argv[1:2]
    if what in ('words', 'runs5', 'runs8', 'cl5'):
        lane_programs()
    number = '5' if what.endswith('5') else '4'
    wanted = [f'isa {number}, images, derived', f'isa {number}, images, pieces', f'isa {number}, pieces', f'isa {number}, images, pieces across FPGAs', '^images$']
    if what == 'words':
        return main_words(sys.argv[1:])
    if what in ('runs', 'runs5'):
        few = '--sequences' in sys.argv and int(sys.argv[sys.argv.index('--sequences') + 1]) < 300
        return runs.main(many5 if what == 'runs5' else many, () if few else wanted)
    if what == 'runs8':
        few = '--sequences' in sys.argv and int(sys.argv[sys.argv.index('--sequences') + 1]) < 300
        return runs.main(many8, () if few else [f'isa {n}, images, pieces across FPGAs' for n in (4, 5)] + [f'programs with {n} FPGAs' for n in (4, 5, 6, 8)])
    if what == 'cl':
        import cl
        return cl.main(cl_sequence)
    if what == 'cl5':
        import cl
        return cl.main(cl_sequence5)
    sys.exit(__doc__)


if __name__ == '__main__':
    sys.exit(main())
