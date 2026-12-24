"""Compares two traces cycle by cycle and output by output; stops at the first difference and says where.

Usage: python3 -I compare.py MODEL.txt REFERENCE.txt [--original] [--partial N]
MODEL.txt: written by run_model. REFERENCE.txt: written by run_verilator (same FnxTop), or with --original the bus file written by
count_cycles.sh from the published Verilog. In the original the reset lasts 5 cycles, here as long as the load: the two are lined
up on the last cycle of reset. Outputs the original does not have (test_done, test_value, mmio_unexpected) must agree with the end
of its file: Parendi's $finish is executed at the edge that ends the cycle in which test_done rises, value 1.
It fails also if a trace is short, if outputs are missing, if test_done never comes (unless --partial N: exactly N cycles are
compared and the message says the run is not whole) or if nothing ever changes on the buses.
Exit code: 0 equal, 1 different (the message begins with DIFFERENT), 2 the comparison was not made (a file missing or unreadable).
"""
import argparse
import os
import sys
import traceback

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import OUTPUTS, RESULT  # noqa: E402
from prepare_original import BUS  # noqa: E402


def stop(message):
    sys.exit(f'DIFFERENT: {message}')


def lines(path):
    with open(path, encoding='ascii') as h:
        for line in h:
            if not line.endswith('\n'):
                stop(f'{path}: the last line is cut')
            yield line.split()


def model(path):
    """-> (cycle, reset, {name: value})"""
    it = lines(path)
    names = next(it)
    if names != ['cycle', 'reset'] + [n for n, _w in OUTPUTS]:
        stop(f'{path}: outputs are not those of FnxTop: {names[:6]}')
    for k, x in enumerate(it):
        if len(x) != len(names) or int(x[0]) != k:
            stop(f'{path}: line {k + 2} is not cycle {k}')
        yield k, int(x[1]), dict(zip(names[2:], (int(v, 16) for v in x[2:])))


def original(path):
    names = [n for n, _wire, _w in BUS]
    for k, x in enumerate(lines(path)):
        if len(x) != len(names) + 1:
            stop(f'{path}: line {k + 1} has {len(x)} fields')
        yield k, int(x[0]), dict(zip(names, (int(v, 16) for v in x[1:])))


def main():
    p = argparse.ArgumentParser()
    p.add_argument('model')
    p.add_argument('reference')
    p.add_argument('--original', action='store_true')
    p.add_argument('--partial', type=int)
    a = p.parse_args()
    left, right = model(a.model), (original if a.original else model)(a.reference)
    if a.original:                                         # line up the last cycle of reset of the two
        def from_last_reset(it):
            last, n = None, 0
            for x in it:
                if not x[1]:
                    if last is None:
                        stop('a trace does not begin with the reset')
                    yield last
                    yield x
                    break
                last, n = x, n + 1
            yield from it
        left, right = from_last_reset(left), from_last_reset(right)
    compared, values, done, first = 0, {}, None, None
    for x in left:
        y = next(right, None)
        if y is None:
            if a.original and done is not None:            # the original ends with $finish
                if x[0] != done[0] + 1:
                    stop(f'test_done at cycle {done[0]}, the reference ends {x[0] - 1 - done[0]} cycles later')
                break
            stop(f'the reference ends before cycle {x[0]}')
        first = first or (x[0], y[0])
        if x[1] != y[1]:
            stop(f'cycle {x[0]} (reference {y[0]}): reset {x[1]} and {y[1]}')
        for n, v in y[2].items():
            if x[2][n] != v:
                stop(f'cycle {x[0]} (reference {y[0]}), {n}: model {x[2][n]:x}, reference {v:x}')
            values.setdefault(n, set()).add(v)
        compared += 1
        if x[2]['test_done'] and done is None:
            done = (x[0], y[0], x[2]['test_value'])
            if x[2]['test_value'] != 1 or x[2]['mmio_unexpected']:
                stop(f'cycle {x[0]}: the test ends with value {x[2]["test_value"]}')
        elif x[2]['mmio_unexpected']:
            stop(f'cycle {x[0]}: unexpected write on the mmio bus')
        if a.partial and compared == a.partial:
            break
    if a.partial:
        if compared != a.partial:
            stop(f'{compared} cycles, asked {a.partial}')
    elif done is None:
        stop(f'test_done never comes in {compared} cycles')
    elif next(right, None) is not None:
        stop('the reference goes on after the end of the model')
    changed = sum(len(v) > 1 for v in values.values())
    if not changed:
        stop('no output ever changes: the comparison proves nothing')
    end = f'test_done at cycle {done[0]} (reference {done[1]}), value 1' if done else 'the test does NOT end: the run is NOT whole'
    print(f'EQUAL: {compared} cycles from cycle {first[0]} (reference {first[1]}), {len(values)} outputs, {changed} of them change; {end}')
    assert len(values) == len(BUS) + (0 if a.original else len(RESULT))


if __name__ == '__main__':
    try:
        main()
    except Exception:                                      # Python would exit with 1, the code of a difference
        traceback.print_exc()
        sys.exit(2)
