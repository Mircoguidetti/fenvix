"""Test 4: the reset of cl-v4-exchange/RISULTATI.md §3 with the exchange full. Every FPGA sends the host more than the ring, the exchange and
its own queue can hold; the host stops looking until nobody has room (register 23 of the exchange), an error of the CL is lit on purpose, and
the run is abandoned there. Then a load and other runs, the first with the same number as the abandoned one: everything must be that of the
model at the first attempt. The programs are those of cl-v4-exchange/bench/cl_cores.py.

Two ways: machines that wait for each other and are still running, and machines that have ended their run with old lines in their queue.

Usage: python3 reset.py [--cases 24] [--first 0] [--processes 4] [--one]"""
import argparse
import collections
import ctypes as C
import importlib.util
import os
import random
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import chip  # noqa: E402
import cl  # noqa: E402
import circuit  # noqa: E402
from chip import L, lib  # noqa: E402

os.environ.setdefault('XCL_BUILD', os.path.join(circuit.BUILD, 'cl-v4-exchange'))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'cl-v4-exchange', 'bench'))
spec = importlib.util.spec_from_file_location('cl_cores', os.path.join(sys.path[0], 'cl_cores.py'))
cl_cores = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cl_cores)

L.v4_test_run_of.argtypes, L.v4_test_run_of.restype = [C.c_void_p], C.c_uint16
# with fewer than 4 lanes the collection of the long batches does not fit in its steps
CONFS = [cl.CONFS[0], dict(cl.CONFS[1], CN=4)]


def abandoned_run(s, r, linked):
    """a run given up with every ring full; True if the machines had ended it. Straight to the backend: the core would go on after a bench that says no"""
    m, p, full = s.f, s.c.p, []
    s.held_inputs()
    ended = not linked and r.random() < .5
    if ended:                                                       # a good run first, that leaves the held inputs in the mailboxes
        s.run(1, chip.sequences.HELD)
        s.rt.drop()
        m.cl.bench_fill_at_start(m.b, 400000)

    def group(_n, k, val):
        if k - s.ref.j == p.Q:                                      # it has sent as many groups as it can: enough to fill everything
            full.append(m.cl.bench_fill(m.b, 400000))
            return 1
        for i in range(p.F):
            val[i] = r.getrandbits(16)
        return 0
    a, b = lib.F_GROUP(group), lib.F_OUTPUTS(lambda *_: 1)
    run, done, err = lib.Run(s.ref.j, p.Q if ended else 1000, 0, ended, 0, None, a, b), C.c_uint32(), C.create_string_buffer(cl.ERR)
    code = m.backend.run(m.backend.x, C.byref(run), C.byref(done), err)
    if ended:
        full.append(m.cl.bench_filled(m.b))
    assert code == lib.EBACKEND and full == [0], f'the run has not been given up with the exchange full: {code} {err.value.decode()} {full}'
    for f in range(m.used):
        if r.random() < .7:
            m.cl.bench_error(m.b, f)
    return ended


def case(i):
    r, tally, t0 = random.Random(f'reset {i}'), collections.Counter(), time.time()
    conf, F = CONFS[i % 2], i // 2 % 3 + 1
    linked = F > 1 and i // 6 % 2 == 0
    machine, title = None, f'{F} FPGAs, {"linked" if linked else "alone"}'
    with tempfile.TemporaryDirectory(prefix='host-v4-') as folder:
        try:
            doc, istr = cl_cores.full_program(conf, F, linked)
            p = chip.Program(title, doc, istr, chip.programs.prove4.limiti(conf))
            machine = cl.Machine(r, F, dict(cl.sizes_of(p.car), DP=conf['DP']), a=9)
            s = cl.Scenario(i, r, p, machine, folder)
            try:
                for _ in range(2):
                    if r.random() < .7:
                        s.run(r.randint(1, 3))
                    ended = abandoned_run(s, r, linked)
                    number, before = L.v4_test_run_of(machine.v), machine.resets
                    machine.new_pace()
                    s.load()
                    assert machine.resets == before + 1, f'{machine.resets - before} resets to load again'
                    assert L.v4_test_run_number(machine.v, (number - 1) & 0xffff) == 0, 'after the load something is still on its way'
                    s.check_same()
                    s.run(r.randint(1, 4))
                    s.check_same()
                    s.run(r.randint(1, 4))
                    s.check_same()
                    if x := machine.same(s.ref, always=True):
                        raise AssertionError(x)
                    tally[f'resets with the exchange full, {title}, {"ended" if ended else "running"}'] += 1
                cl.not_written(s, 3)
                s.load()
                s.check_same()
                # the sessions start again from 1 with the AFI, and in the rings there are messages of session 1: the program before had one only
                for _ in range(2):
                    s.reopen('loads the AFI')
                    s.close()
                    s = cl.Scenario(i, r, p, machine, folder)
                    s.run(r.randint(1, 4))
                    s.check_same()
                tally['AFIs loaded with full rings of the same session'] += 1
            finally:
                s.close()
            machine.close()
        except BaseException as e:
            return collections.Counter(), f'case {i}, {title}: {type(e).__name__} {e} | {machine.wrong() if machine else ""}'
    tally['seconds of one CPU'] += round(time.time() - t0)
    return tally, None


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--cases', type=int, default=24)
    a.add_argument('--first', type=int, default=0)
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--one', action='store_true')
    a = a.parse_args()
    t0 = time.time()
    chip.motore4.libreria()                                         # built once, before the processes
    return cl.tell(*cl.all_of(range(a.first, a.first + a.cases), case, a), t0)


if __name__ == '__main__':
    sys.exit(main())
