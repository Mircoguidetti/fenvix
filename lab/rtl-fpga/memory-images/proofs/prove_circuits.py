"""Proof B, and D for the small circuits: every circuit of ../circuits through the whole chain, in copy.

    python3 -I prove_circuits.py TREE WORK [--cycles 200] [--jobs 4] [CIRCUIT ...]

translator -> version 2 -> version 0 -> compiler with 1 and 2 FPGAs -> Python and C++ models, against Verilator 5.054 on the source, at every
cycle from cycle 0: outputs, registers and memories. Then the same circuit and the SAME compiled program with a second image, against Verilator
started again with that file. A circuit that is not translated must say why (`stop` in its header)."""
import argparse
import concurrent.futures
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import common  # noqa: E402


def step(program, tree, work, name, cycles):
    r = subprocess.run([sys.executable, '-I', os.path.join(HERE, program), tree, work, name, '--cycles', str(cycles)], capture_output=True, text=True)
    lines = r.stdout.strip().split('\n')
    try:
        return json.loads(lines[-1])
    except ValueError:
        return {'circuit': name, 'errors': [f'{program} died: {(r.stderr.strip() or "no message").splitlines()[-1][:300]}']}


def one(tree, work, c, cycles):
    a = step('reference.py', tree, work, c.name, cycles)
    if c.stop or 'A' not in a:
        return a, None
    return a, step('compiled.py', tree, work, c.name, cycles)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('tree')
    p.add_argument('work')
    p.add_argument('names', nargs='*')
    p.add_argument('--cycles', type=int, default=200)
    p.add_argument('--jobs', type=int, default=4)
    a = p.parse_args()
    os.makedirs(a.work, exist_ok=True)
    tree, work, all_, bad, results = os.path.abspath(a.tree), os.path.abspath(a.work), common.circuits(a.names), 0, {}
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as pool:
        for c, (first, second) in zip(all_, pool.map(lambda c: one(tree, work, c, a.cycles), all_)):
            errors = first['errors'] + (second or {}).get('errors', [])
            bad += bool(errors)
            results[c.name] = first, second
            text = f'stops: {first["stop"]}' if 'stop' in first else \
                f'images {", ".join(f"{n} {k}" for n, k in c.images.items())}; second image {"refused" if "refused" in first else "equal" if "B" in first else "none"}' + \
                (f'; early reads {second["early"]}' if second and 'early' in second else '')
            print('OK ' if not errors else 'BAD', c.name, '-', text.replace(work, 'WORK'), *(f'\n      {e}' for e in errors), flush=True)
    common.save(os.path.join(work, 'circuits.json'), results)
    print(f'{len(all_)} circuits, {bad} wrong')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
