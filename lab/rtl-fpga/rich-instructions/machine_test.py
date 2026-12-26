#!/usr/bin/env python3
"""The circuits that `space.py` counts are a machine that works: programs of today give, in the machine made by `circuit.write_machine`, what they give in the model.
   machine_test.py REPO [--processes 2] [--programs 100]      rc 1 if one is different
REPO: like in space.py. The proofs are `random` and `one at a time` of lane-circuit/prove5.py: Verilator and C++ model, compared at every cycle. A program of today has zeros where the
bits of the step are, so this says that nothing old is broken, not that the step is right: that is in circuit_test.py.
Two changes, only here: bits 71:64 of the words are 0 until somebody writes them, because the loader of today does not; and they are written at one address only, because
these proofs also write at addresses that do not exist."""
import argparse
import multiprocessing
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, HERE)
import circuit  # noqa: E402

CHANGES = (('  logic [7:0]  high;', '  logic [7:0]  high = 0;'), ("h_sp == 2'd2 && h_off[17])", "h_sp == 2'd2 && h_off == 18'h20000)"))


def one(job):
    import prove5
    f, x = job
    try:
        getattr(prove5, f)(*x)
        return f, x, None
    except Exception as e:                                  # what is different, or why it does not start
        return f, x, f'{type(e).__name__}: {e}'


def main():
    a = argparse.ArgumentParser()
    a.add_argument('repo')
    a.add_argument('--processes', type=int, default=2)
    a.add_argument('--programs', type=int, default=100)
    a = a.parse_args()
    lab = os.path.join(os.path.abspath(a.repo), 'lab', 'rtl-fpga')
    with tempfile.TemporaryDirectory() as made:
        for folder in (os.path.join(lab, 'core-v4', 'rtl'), os.path.join(lab, 'lane-circuit', 'rtl')):
            for n in os.listdir(folder):
                with open(os.path.join(folder, n), encoding='utf-8') as f, open(os.path.join(made, n), 'w', encoding='utf-8') as g:
                    g.write(f.read())
        circuit.write_machine(made, os.path.join(lab, 'core-v4', 'rtl'), os.path.join(lab, 'lane-circuit', 'rtl', 'fnx5_lane.sv'))
        core = os.path.join(made, 'fnx4_core.sv')
        text = circuit.replaced(circuit.read(core), CHANGES)
        with open(core, 'w', encoding='utf-8') as f:
            f.write(text)
        os.environ['FNX4_RTL'] = made
        sys.path.insert(0, os.path.join(lab, 'lane-circuit'))
        import prove5
        jobs = [('case_one_at_a_time', (c,)) for c in prove5.CONF] + [('case_random', (s, prove5.CONF[s % len(prove5.CONF)])) for s in range(a.programs)]
        with multiprocessing.get_context('fork').Pool(a.processes) as pool:
            done = pool.map(one, jobs, chunksize=1)
    wrong = [x for x in done if x[2]]
    for f, x, e in wrong:
        print(f'DIFFERENT {f} {x}: {e}')
    print(f'{len(done)} proofs, {len(wrong)} different')
    return bool(wrong)


if __name__ == '__main__':
    sys.exit(main())
