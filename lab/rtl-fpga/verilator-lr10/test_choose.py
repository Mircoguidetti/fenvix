"""choose.py and choose.awk: known answers, then the same answers on many random result files.

Usage: python3 test_choose.py [number of random files, default 300]
"""
import os
import random
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
QUESTIONS = ('top4', 'winner-select', 'winner-clang', 'winner-all', 'report')


def ask(lines):
    with tempfile.NamedTemporaryFile('w', suffix='.txt') as f:
        f.write(''.join(x + '\n' for x in lines))
        f.flush()
        out = {}
        for q in QUESTIONS:
            a = subprocess.run([sys.executable, '-I', f'{HERE}/choose.py', q, f.name], capture_output=True, text=True, check=True).stdout
            b = subprocess.run(['awk', '-v', f'question={q}', '-f', f'{HERE}/choose.awk', f.name], capture_output=True, text=True, check=True).stdout
            assert a == b, f'{q}: python {a!r} awk {b!r}\n' + '\n'.join(lines)
            out[q] = a.splitlines()
        return out


def runs(stage, conf, n, pin, *khz, ok='ok'):
    return [f'RUN|{stage}|{conf}|{n}|{pin}|{k:.4f}|1.0|{ok}|' for k in khz]


scan = [x for n, k in ((8, 5), (16, 8), (24, 10), (28, 11), (32, 10.5)) for x in runs('scan', 'guide', n, 'pinned', k)]
select = runs('select', 'guide', 28, 'pinned', 10, 10.2, 12) + runs('select', 'guide', 32, 'pinned', 10.4, 10.3, 10.5)
options = runs('options', 'paper', 32, 'pinned', 7, 8, 9) + runs('options', 'thread-pgo', 32, 'pinned', 11, 11.1, 11.2)
final = runs('final', 'thread-pgo', 32, 'pinned', 11, 11.3, 10.9, 12, 11.2)

r = ask(scan)
assert [x.split()[1] for x in r['top4']] == ['28', '32', '24', '16'] and r['winner-select'] == ['guide 28 pinned 11.0000'], r
r = ask(scan + select)
assert r['winner-select'] == ['guide 32 pinned 10.4000'], r                     # the median wins, not the luckiest run
r = ask(scan + select + options + final)
assert r['winner-all'] == ['thread-pgo 32 pinned 11.1000'] and r['report'] == [
    'NUMBER|11.2000 kHz|thread-pgo|32|pinned|median of 5 new runs|min 10.9000|max 12.0000',
    'REFERENCE|11.2000 kHz|the highest of the medians of this run and 9.27|5.5x = 61.60 kHz',
    'NO_PROFILES|guide 32 pinned 10.4000', 'PAPER|paper 32 pinned 8.0000', 'UNSTEADY|the number may be too low|guide-28-pinned 10.0000-12.0000, paper-32-pinned 7.0000-9.0000',
    'MISSING|the number is "at least"|guide-gcc full-pgo control guide-24-pinned(select) guide-16-pinned(select)'], r
r = ask(scan + select + options + final[:4])
assert r['report'][0].startswith('NUMBER|none|'), r    # four runs are not five
assert r['report'][1].startswith('REFERENCE|11.1000 kHz'), r                       # but the speeds already reached still count
r = ask(scan + select + options + final + runs('final', 'thread-pgo', 32, 'pinned', 99, ok='wrong'))
assert r['report'][0].startswith('NUMBER|none|') and r['winner-all'] == ['guide 32 pinned 10.4000'], r             # one wrong run and the build is out
r = ask(scan + select + runs('scan', 'guide', 32, 'auto', 0, ok='wrong'))
assert r['winner-select'] == ['guide 28 pinned 10.2000'], r                     # out in the other placement too: the build is the same
r = ask(runs('final', 'guide', 28, 'auto', 5, 5, 5, 5, 5))
assert r['report'][1] == 'REFERENCE|9.2700 kHz|the highest of the medians of this run and 9.27|5.5x = 50.98 kHz' or r['report'][1].endswith('50.99 kHz'), r
ask([])


def disturbed(*parts):
    """REFERENCE and UNSTEADY of a run with one known disturbance"""
    out = {x.split('|')[0]: x for x in ask([x for p in parts for x in p])['report']}
    return float(out['REFERENCE'].split('|')[1].split()[0]), out['UNSTEADY'].split('|', 2)[-1]


g, f = ('guide', 28, 'pinned'), ('full-pgo', 28, 'pinned')
calm = runs('select', *g, 12, 12.1, 11.9)
assert disturbed(calm, runs('control', *g, 12), runs('final', *g, 12, 12, 12, 12, 12)) == (12, 'nothing')
assert disturbed(calm, runs('final', *g, 9, 9, 9, 9, 9)) == (12, 'guide-28-pinned 9.0000-12.1000')                      # slow final runs
assert disturbed(runs('select', *g, 5, 6, 5.5), runs('final', *g, 12, 12, 12, 12, 12)) == (12, 'guide-28-pinned 5.0000-12.0000')   # slow selection
assert disturbed(calm, runs('options', *f, 8, 15.6, 7), runs('final', *g, 12, 12, 12, 12, 12)) == (12, 'full-pgo-28-pinned 7.0000-15.6000')
assert disturbed(calm, runs('options', *f, 7, 7, 7), runs('control', *g, 6), runs('final', *g, 12, 12, 12, 12, 12)) == (12, 'guide-28-pinned 6.0000-12.1000')
assert disturbed(calm, runs('options', *f, 12.2, 12.2, 12.2), runs('final', *f, 11.6, 11.6, 11.6, 11.6, 11.6)) == (12.2, 'nothing')   # never below another median
r = ask(runs('select', 'guide', 28, 'pinned', 10, 10, 10) + runs('select', 'guide', 32, 'pinned', 11, 11))
assert r['winner-select'] == ['guide 28 pinned 10.0000'], r                      # two runs are not three
r = ask(calm + runs('options', 'paper', 28, 'pinned', 20, 20, 20) + runs('options', 'guide-gcc', 28, 'pinned', 21, 21, 21))
assert r['winner-clang'] == ['guide 28 pinned 12.0000'], r                       # "full-pgo" never starts from a g++ build
r = ask(calm + runs('options', 'thread-pgo', 28, 'pinned', 13, 13, 13))
assert r['winner-clang'] == ['thread-pgo 28 pinned 13.0000'], r
late = runs('control', *g, 0, ok='late')                                        # out of time later on: the median already measured still counts
assert disturbed(calm, runs('options', *f, 11, 11, 11), late, runs('final', *f, 11, 11, 11, 11, 11))[0] == 12
assert disturbed(calm, runs('options', *f, 11, 11, 11), runs('control', *g, 0, ok='wrong'), runs('final', *f, 11, 11, 11, 11, 11))[0] == 11   # a wrong build never counts
plan = [f'PLAN|guide|{n}|{p}' for n in (28, 32) for p in ('pinned', 'auto')]
r = ask(plan + scan + select + options + final)
assert r['report'][-1] == 'MISSING|the number is "at least"|guide-gcc full-pgo control guide-28-auto guide-32-auto guide-24-pinned(select) guide-16-pinned(select)', r
r = ask(plan + scan + select + runs('scan', 'guide', 32, 'auto', 0, ok='late'))
assert r['winner-select'] == ['guide 32 pinned 10.4000'], r                     # out of time: only that placement is out


def by_hand(lines):
    """REFERENCE and what is in UNSTEADY, straight from points 6, 9 and 10 of the plan: only the good runs of builds that never gave a wrong result"""
    rows = [x.split('|') for x in lines if x.startswith('RUN|')]
    wrong = {tuple(r[2:4]) for r in rows if r[7] == 'wrong'}
    good = [(r[1], '-'.join(r[2:5]), float(r[5])) for r in rows if r[7] == 'ok' and tuple(r[2:4]) not in wrong]
    top, apart = 9.27, set()
    for stage, thing, _ in good:
        v = sorted(k for s, t, k in good if (s, t) == (stage, thing))
        if len(v) >= {'select': 3, 'options': 3, 'final': 5}.get(stage, 99):
            top = max(top, (v[(len(v) - 1) // 2] + v[len(v) // 2]) / 2)
        v = [k for _, t, k in good if t == thing]
        if min(v) < 0.9 * max(v):
            apart.add(thing)
    return f'{top:.4f}', apart


def one(seed):
    g = random.Random(seed)
    lines = [f'PLAN|guide|{n}|{p}' for n in (8, 28, 32) for p in ('pinned', 'auto') if g.random() < 0.8]
    for stage, count in (('scan', g.randint(0, 20)), ('select', g.randint(0, 16)), ('options', g.randint(0, 24)), ('control', g.randint(0, 1)), ('final', g.randint(0, 14))):
        for _ in range(count):
            conf = 'guide' if stage in ('scan', 'select', 'control') else g.choice(('guide', 'paper', 'guide-gcc', 'thread-pgo', 'full-pgo'))
            lines += runs(stage, conf, g.choice((8, 28)), g.choice(('pinned', 'auto')), g.choice((g.uniform(1, 20), g.randint(5, 8))), ok=g.choice(('wrong', 'late')) if g.random() < 0.03 else 'ok')
    out = {x.split('|')[0]: x.split('|') for x in ask(lines)['report']}
    top, apart = by_hand(lines)
    assert out['REFERENCE'][1] == f'{top} kHz' and {x.split()[0] for x in out['UNSTEADY'][-1].split(', ')} == (apart or {'nothing'}), (seed, out, top, apart)


number = int(sys.argv[1]) if len(sys.argv) > 1 else 300
with ThreadPoolExecutor(os.cpu_count()) as pool:
    list(pool.map(one, range(number)))
print(f'choose: known cases and {number} random files, the two ways agree')
