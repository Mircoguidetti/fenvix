"""The v4 core and its lane: the small circuits through lane-compiler/compile_lane.py (1 FPGA) and the Python models of the two contracts, against Verilator.

    python3 -I lane.py TREE WORK [CIRCUIT ...]       after prove_circuits.py TREE WORK

With the lane (`isa` 105) and without it (104); then the same program with the second image, or refused where the memory is `fixed`. 40 cycles each: these
models go through every true cycle of the machine and are slow. Prints one line of JSON."""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import common  # noqa: E402

sys.path.insert(0, os.path.join(os.path.abspath(sys.argv[1]), 'lab', 'rtl-fpga', 'lane-compiler'))
import compile_lane as C  # noqa: E402
import fnx  # noqa: E402
import modello_v5 as V5  # noqa: E402
import paths  # noqa: E402

CYCLES = 40


def runner(q, model):
    m = model.Macchina(q)

    def run(x):
        m.corsa(1, ingressi=lambda _k: {n: v for n, v in x.items() if n in q.ingressi})
        s = m.fotografia()
        return s['uscite'], s['registri'], s['memorie']
    return run


def prove(work, c, lane):
    here, errors = os.path.join(work, c.name), []
    trace = lambda x: {k: v[:CYCLES + 1] for k, v in common.load(os.path.join(here, x + '.trace.json')).items()}
    with open(os.path.join(here, 'v0.fnx'), encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read(), images=True)
    p = C.compile_chip(f, 2, 2, 1, (1,), lane=lane, keep_dead_state=True)
    C.write_files(os.path.join(here, f'lane{int(lane)}'), p)
    five = p.doc['isa'] == 105                                  # a circuit with nothing for the lane stays a program of the v4
    model = V5 if five else paths.MODEL4
    q = V5.Programma.da_file(os.path.join(here, 'lane1'), images=True) if five else p.machine
    if p.doc['isa'] not in (104, 104 + lane):
        errors.append(f'isa {p.doc["isa"]}')
    errors += [f'A: {x}' for x in common.differences(trace('A'), runner(q, model))]
    if not c.second:
        return five, errors
    images = f.take_images()[1]
    memories = c.loadable or common.filled_by(images, c.second[0])
    fixed = [n for n in memories if not images[n].loadable]
    try:
        for n in memories:
            q = q.load_image(n, os.path.join(here, 'B', c.second[1]), 'hex' if c.second[0] == '-' else None)
    except Exception as e:
        if type(e).__name__ != 'ErroreV4':
            raise
        return five, errors if fixed else [*errors, f'B refused: {e}']
    return five, [*errors, *([f'{fixed} fixed, and a new image was accepted'] if fixed else []), *(f'B: {x}' for x in common.differences(trace('B'), runner(q, model)))]


def main():
    work, out, fives = os.path.abspath(sys.argv[2]), {}, 0
    for c in common.circuits(sys.argv[3:]):
        if not c.stop and c.images:                                 # without images there is no lane program to compare: same.py does it
            for lane in (True, False):
                try:
                    five, out[f'{c.name} {104 + lane}'] = prove(work, c, lane)
                    fives += five
                except Exception as e:                          # a circuit too big for this small grid, for example: it must be seen, not hidden
                    out[f'{c.name} {104 + lane}'] = [f'{type(e).__name__}: {e}'[:300]]
    common.loaded_from(sys.argv[1])
    print(json.dumps({'programs': len(out), 'with the lane': fives, 'errors': {k: v for k, v in out.items() if v}}))
    return any(out.values())


if __name__ == '__main__':
    sys.exit(main())
