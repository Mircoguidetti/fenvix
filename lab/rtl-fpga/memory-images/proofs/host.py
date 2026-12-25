"""The host library (runtime-host) on real programs: what it writes at the load, contents and derived registers, against the Python side.

    python3 -I host.py TREE WORK       after prove_circuits.py TREE WORK and `make` in TREE/lab/rtl-fpga/runtime-host

Every program with 2 FPGAs of prove_circuits.py is handed to the library as if it were for the v4 (the names, the places, the images and `derivati` have
the same shape; the library never looks at the instructions). Under it there is a machine that only holds words, and that at the load gives every early
register a wrong value on purpose. Expected: the memories and the registers of the program that Python has worked out, first with the image of the source,
then with the second one, which the library receives as values. Prints one line of JSON."""
import glob
import json
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import common  # noqa: E402

TREE = os.path.join(os.path.abspath(sys.argv[1]), 'lab', 'rtl-fpga')
sys.path[:0] = [os.path.join(TREE, 'runtime-host', 'tests'), os.path.join(TREE, 'fase1', 'fnxir')]
import fake  # noqa: E402
import images  # noqa: E402
import lib  # noqa: E402


class Words:
    """a machine that holds words and does nothing else"""

    def __init__(self, doc):
        self.doc, self.at = doc, {}
        s = self.backend = lib.Backend(x=None)
        for n in ('program', 'load', 'read', 'write', 'write_cycle', 'held_inputs', 'run'):
            setattr(s, n, lib.FUNCTIONS[n](getattr(self, n, lambda *_a: 0)))

    def load(self, _x, _err):
        self.at = {(c['fpga'], c['core'] << 20 | r): v for c in self.doc['core'] for r, v in c['init']}
        for d in self.doc['derivati']:
            for places in [self.doc['registri'][d['registro']]['padrone'], *self.doc['registri'][d['registro']]['copie']]:
                self.at.update({(f, c << 20 | r): 1 for f, c, r in places})
        return 0

    def read(self, _x, f, a, d, n, _err):
        for i in range(n):
            d[i] = self.at.get((f, a + i), 0)
        return 0

    def write(self, _x, f, a, d, n, _err):
        self.at.update({(f, a + i): d[i] for i in range(n)})
        return 0


def expected(doc):
    start = {(c['fpga'], c['core']): dict(c['init']) for c in doc['core']}
    regs = {n: [sum(start[f, c].get(r, 0) << 16 * j for j, (f, c, r) in enumerate(p)) for p in [d['padrone'], *d['copie']]] for n, d in doc['registri'].items()}
    words = {n: {i: int(v, 16) for i, v in x['words']} for n, x in doc['immagini'].items()}
    return regs, {n: [words.get(n, {}).get(i, 0) for i in range(d['profondita'])] for n, d in doc['memorie'].items()}


def compare(rt, machine, doc):
    regs, mems = expected(doc)
    out = [f'{n}: {rt.read(lib.STATE, n):x}, expected {v[0]:x}' for n, v in regs.items() if rt.read(lib.STATE, n) != v[0]]
    for n, v in regs.items():                                   # by name one sees the master only
        for places, x in zip([doc['registri'][n]['padrone'], *doc['registri'][n]['copie']], v):
            if sum((machine.at.get((f, c << 20 | r), 0) & 0xFFFF) << 16 * j for j, (f, c, r) in enumerate(places)) != x:
                out.append(f'{n}: a copy')
    return out + [n for n, v in mems.items() if rt.read(lib.STATE, n, 0, len(v)) != v]


def prove(path, c, rnd):
    here = os.path.dirname(path)
    doc = dict(common.load(path + '.fnxp.json'), isa=104, voli=1, uscite={})        # an output may share a place with a register only before the v4
    n = sum(x['lunghezza'] for x in doc['core'])
    name = os.path.join(here, 'host')
    fake.write_files(name, doc, [rnd.getrandbits(64) for _ in range(n)])
    machine = Words(doc)
    rt = lib.Rt(name, machine.backend)
    rt.load()
    errors, early = [f'A: {x}' for x in compare(rt, machine, doc)], len(doc['derivati'])
    given = 0
    for m, x in doc['immagini'].items() if c.second else ():
        if os.path.basename(x['path'] or '-') != c.second[0] or m not in doc['loadable']:
            continue
        file, form, d = os.path.join(here, 'B', c.second[1]), x['format'] or 'hex', doc['memorie'][m]
        words, _sha = images.read_file(file, form, d['w'], d['profondita'], x['lsb'] or 0, x['start'], x['end'])
        doc = images.replace_in_document(doc, m, file, form)
        rt.image(m, [words.get(i, 0) for i in range(d['profondita'])])
        given += 1
    if given:
        rt.load()
        errors += [f'B: {x}' for x in compare(rt, machine, doc)]
    for m in doc['memorie']:                                    # a memory whose contents the program does not let anybody change
        if m not in doc['loadable']:
            for wrong in (lambda: rt.image(m, [1]), lambda: rt.deposit([(m, 0, [1])])):         # noqa: B023
                try:
                    wrong()
                    errors.append(f'{m} is fixed, and was written')
                except lib.LibError as e:
                    if e.code != lib.EARGUMENT:
                        errors.append(str(e))
    rt.close()
    return errors, early, given


def main():
    out, early, given, count, rnd = {}, 0, 0, 0, random.Random(1)
    for path in sorted(glob.glob(os.path.join(os.path.abspath(sys.argv[2]), '*', 'p2k.fnxp.json'))):
        c, = common.circuits([os.path.basename(os.path.dirname(path))])
        if not c.images:
            continue
        errors, n, g = prove(path[:-len('.fnxp.json')], c, rnd)
        count, early, given = count + 1, early + n, given + g
        if errors:
            out[c.name] = errors
    common.loaded_from(sys.argv[1])
    print(json.dumps({'host': count, 'early': early, 'second images': given, 'errors': out}))
    return bool(out)


if __name__ == '__main__':
    sys.exit(main())
