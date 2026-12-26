"""P6 of docs/rtl-fpga/lr10-v4-run/PIANO.md, on the 6-core chip: who sees a fault in the compiled program?

    python faults.py none|lane [--instructions 25] [--bits 10] [--processes 4]     after check_3x3.sh, which leaves the right run in W/3x3/short.KIND.*

instructions: one instruction of the program, chosen by the seed, computes something else (`export.py --fault`), in the whole run.
bits: one bit of one word of state, chosen by the seed, flips after a cycle, not in the reset (`run_v4 --fault`).
Each run goes to its end, or to 2,000 cycles more than the right one. It is compared with the right run: the outputs (what the comparison with Verilator sees), the marks of the registers at every cycle
(what the comparison between the two programs sees), those of the memories, the state at the end.
Rules: every bit is in the marks at its cycle; whoever changes the outputs or the final state changes the marks, of the registers or of the memories. Exit code 1 if not.
"""
import argparse
import concurrent.futures as cf
import itertools
import os
import random
import subprocess
import sys

HERE, W = os.path.dirname(os.path.abspath(__file__)), os.environ.get('W', '/tmp/lr10p')


def first_different(a, b, fields=None):
    """(number of the first line that is not the same, or None)"""
    with open(a, encoding='ascii') as x, open(b, encoding='ascii') as y:
        for i, (p, q) in enumerate(itertools.zip_longest(x, y)):
            if p is None or q is None or (p != q if fields is None else p.split()[fields] != q.split()[fields]):
                return i
    return None


def one(job):
    kind, what, seed, cycles, words = job
    d = os.path.join(W, '3x3')
    o, program, extra, said = os.path.join(d, f'fault.{kind}.{what}.{seed}'), os.path.join(d, kind + '.run'), [], ''
    if what == 'instruction':
        program = o + '.run'
        x = subprocess.run([sys.executable, '-B', os.path.join(HERE, 'export.py'), os.path.join(d, kind), program, '--fault', str(seed)], check=True, capture_output=True, text=True)
        said = x.stdout.splitlines()[0]
    else:
        r = random.Random(f'bit {seed}')
        cycle, word, bit = r.randrange(cycles // 10, cycles * 9 // 10), r.randrange(words), 0        # bit 0: every word has it
        extra, said = ['--fault', f'{cycle}:{word}:{bit}'], f'fault: word of state {word}, bit {bit}, after cycle {cycle}'
    x = subprocess.run([os.path.join(W, 'run_v4'), program, os.path.join(d, 'short.hex'), '--cycles', str(cycles + 2000), '--threads', '1', '--trace', o + '.txt', '--marks', o + '.marks',
                        '--state', o + '.state', *extra], capture_output=True, text=True)
    right = os.path.join(d, 'short.' + kind)
    stopped = x.returncode == 1
    if x.returncode not in (0, 1, 3):
        raise RuntimeError(x.stdout + x.stderr)
    seen = {'outputs': first_different(o + '.txt', right + '.txt'), 'registers': first_different(o + '.marks', right + '.marks', 1), 'memories': first_different(o + '.marks', right + '.marks', slice(2, 3)),
            'stopped': stopped or None}
    seen['state'] = stopped or open(o + '.state', 'rb').read() != open(right + '.state', 'rb').read() or None
    if seen['outputs'] is not None:
        seen['outputs'] -= 1                                    # the first line of a trace has the names
    for n in ('.run', '.txt', '.marks', '.state'):
        if os.path.exists(o + n):
            os.remove(o + n)
    wrong = (what == 'bit' and seen['registers'] != cycle_of(extra)) or (seen['registers'] is None and seen['memories'] is None and (seen['outputs'] is not None or seen['state']) and not stopped)
    return what, seed, said, seen, bool(wrong)


def cycle_of(extra):
    return int(extra[1].split(':')[0]) if extra else None


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('kind', choices=('none', 'lane'))
    a.add_argument('--instructions', type=int, default=25)
    a.add_argument('--bits', type=int, default=10)
    a.add_argument('--processes', type=int, default=4)
    x = a.parse_args()
    sys.path.insert(0, HERE)
    from common import read_program
    doc = read_program(os.path.join(W, '3x3', x.kind), words=False)
    words = sum(len(r['padrone']) for r in doc['registri'].values())
    with open(os.path.join(W, '3x3', f'short.{x.kind}.marks'), encoding='ascii') as f:
        cycles = sum(1 for _ in f)
    jobs = [(x.kind, 'instruction', s, cycles, words) for s in range(x.instructions)] + [(x.kind, 'bit', s, cycles, words) for s in range(x.bits)]
    count, bad = {}, 0
    with cf.ThreadPoolExecutor(x.processes) as pool:
        for what, seed, said, seen, wrong in pool.map(one, jobs):
            bad += wrong
            print(f'{x.kind} {what} {seed}: {said}; first cycle in the outputs {seen["outputs"]}, registers {seen["registers"]}, memories {seen["memories"]}; final state '
                  f'{"different" if seen["state"] else "equal"}{"; the engine stopped" if seen["stopped"] else ""}{"; AGAINST THE RULES" if wrong else ""}', flush=True)
            c = count.setdefault(what, dict.fromkeys(('all', 'outputs', 'registers', 'state', 'nobody'), 0))
            c['all'] += 1
            for n in ('outputs', 'registers', 'state'):
                c[n] += seen[n] is not None
            c['nobody'] += all(v is None for v in seen.values())
    for what, c in count.items():
        print(f'{x.kind}, {c["all"]} faults of one {what}: seen in the outputs {c["outputs"]}, in the marks of the registers {c["registers"]}, in the state at the end {c["state"]}, by nobody {c["nobody"]}')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
