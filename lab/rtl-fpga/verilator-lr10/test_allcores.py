"""allcores.py and allcores.awk: known answers, then the same answers, also from the plain text of the rule, on many random files.

Usage: python3 test_allcores.py [number of random files, default 400]
"""
import os
import random
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))


def ask(lines, reference=9.27):
    with tempfile.NamedTemporaryFile('w', suffix='.txt') as f:
        f.write(''.join(x + '\n' for x in lines))
        f.flush()
        a = subprocess.run([sys.executable, '-I', f'{HERE}/allcores.py', f.name, f'{reference:.4f}'], capture_output=True, text=True, check=True).stdout
        b = subprocess.run(['awk', '-v', f'reference={reference:.4f}', '-f', f'{HERE}/allcores.awk', f.name], capture_output=True, text=True, check=True).stdout
    assert a == b, f'python {a!r}\nawk    {b!r}\n' + '\n'.join(lines)
    return a.splitlines()


def pairs(conf, *speeds, plan=True):
    """speeds: (A, B) of each pair in kHz; in the file the order alternates as in bench.sh"""
    out = [f'PLAN|{conf}|28|pinned'] if plan else []
    for i, (a, b) in enumerate(speeds, 1):
        two = [f'PAIR|{i}|{conf}|28|pinned|{x}|{v:.4f}|1|ok|' for x, v in (('A', a), ('B', b))]
        out += two if i % 2 else two[::-1]
    return out


def verdict(*ratios, a=10):
    return [x for x in ask(pairs('guide', *((a, a * r) for r in ratios))) if x.startswith('RATIO')][0].split('|')[3:]


assert verdict(1.10, 1.11, 1.12, 1.10, 1.11) == ['median +11.0%', 'CHANGES']
assert verdict(0.90, 0.91, 0.92, 0.90, 0.91) == ['median -9.0%', 'CHANGES']
assert verdict(1.108, 1.099, 1.014, 1.021, 1.021)[1].startswith('NOT DECIDED')          # the pairs of the free machines, and a fifth like the last
assert verdict(1.108, 1.099, 1.014, 1.021, 1.099)[1] == 'CHANGES'                       # and a fifth like the second
assert verdict(0.98, 1.02, 1.00, 1.03, 0.97) == ['median +0.0%', 'SAME']
assert verdict(1.001, 1.0011, 1.0012, 1.001, 1.0011)[1] == 'SAME'                       # steady but nothing
assert verdict(0.98, 1.02, 1.00, 1.04, 0.97)[1].startswith('NOT DECIDED')
assert verdict(1.2, 1.2, 1.2, 1.2, 0.99)[1].startswith('NOT DECIDED')
assert verdict(1.2, 1.2, 1.2, 1.2) == ['median +20.0%', 'NO ANSWER: 4 whole pairs of 5']
r = ask(pairs('full-pgo', *[(12, 13)] * 5) + pairs('guide', *[(10, 14)] * 5), 13.5)
assert r[4] == 'REFERENCE|14.0000 kHz|the highest of the reference above and of the medians of both programs here|5.5x = 77.00 kHz' and r[5] == 'MISSING|nothing', r
assert ask(pairs('guide', (10, 14), (10, 14)))[2].startswith('REFERENCE|9.2700')       # two runs are not three
bad = pairs('guide', *[(10, 14)] * 3) + ['PAIR|4|guide|28|pinned|B|15|1|wrong|']
r = ask(bad)
assert r[0].startswith('CHECK|guide-28-pinned|') and r[1].startswith('REFERENCE|9.2700') and r[2] == 'MISSING|guide-28-pinned', r
r = ask([x.replace('wrong', 'late') for x in bad])
assert r[2].startswith('REFERENCE|14.0000') and r[3] == 'MISSING|guide-28-pinned', r                # late: what was measured stays
assert ask([])[-1] == 'MISSING|everything' and ask([])[0].startswith('REFERENCE|9.2700')
assert ask(['PLAN|guide|28|pinned'])[-1] == 'MISSING|guide-28-pinned'


def by_hand(lines, reference):
    """The words of the rule (PIANO-97-CORE.md, section 3) one by one: verdict of each configuration, reference, what is missing"""
    middle = lambda v: sorted(v)[len(v) // 2] if len(v) % 2 else sum(sorted(v)[len(v) // 2 - 1:len(v) // 2 + 1]) / 2
    verdicts, best, missing = {}, reference, []
    for conf in [x.split('|')[1] for x in lines if x.startswith('PLAN')]:
        mine = [x.split('|') for x in lines if x.startswith('PAIR') and x.split('|')[2] == conf]
        if any(x[8] == 'wrong' for x in mine):
            missing.append(conf)
            continue
        ratios = []
        for program in 'AB':
            v = [float(x[6]) for x in mine if x[5] == program and x[8] == 'ok']
            if len(v) > 2:
                best = max(best, middle(v))
        for i in '12345':
            two = {x[5]: float(x[6]) for x in mine if x[1] == i and x[8] == 'ok'}
            if len(two) == 2:
                ratios.append(two['B'] / two['A'])
        if len(ratios) != 5:
            missing.append(conf)
            if ratios:
                verdicts[conf] = 'NO ANSWER'
        elif all(0.97 <= x <= 1.03 for x in ratios):
            verdicts[conf] = 'SAME'
        elif sum(x > 1 for x in ratios) in (0, 5) and 1 not in ratios and max(middle(ratios) - 1, 1 - middle(ratios)) > max(ratios) - min(ratios):
            verdicts[conf] = 'CHANGES'
        else:
            verdicts[conf] = 'NOT DECIDED'
    return verdicts, best, missing


def one(seed):
    r = random.Random(seed)
    lines = []
    reference = r.choice((9.27, 11, 14))
    for conf in ('full-pgo', 'guide')[r.randrange(2):]:
        effect, noise = r.choice((0.8, 0.95, 1, 1, 1.02, 1.06, 1.3)), r.choice((0, 0.005, 0.02, 0.08))
        mine = pairs(conf, *((r.uniform(1 - noise, 1 + noise) * 11, r.uniform(1 - noise, 1 + noise) * 11 * effect) for _ in range(5)))
        cut = r.choice((99, 99, 99, r.randint(1, 11)))
        mine = mine[:cut]
        if cut < 99 and len(mine) > 1:
            mine[-1] = mine[-1].replace('|ok|', r.choice(('|ok|', '|wrong|', '|late|')))
        lines += mine
    said = ask(lines, reference)
    verdicts, best, missing = by_hand(lines, reference)
    got = {x.split('|')[1][:-len('-28-pinned')]: x.split('|')[4].split(':')[0] for x in said if x.startswith('RATIO')}
    text = '\n'.join(lines + said)
    assert got == verdicts, f'{verdicts}\n{text}'
    assert f'REFERENCE|{best:.4f} kHz|' in text and said[-1] == 'MISSING|' + (' '.join(f'{x}-28-pinned' for x in missing) or 'nothing'), f'{best} {missing}\n{text}'
    return list(got.values())


with ThreadPoolExecutor(4) as pool:
    seen = [v for x in pool.map(one, range(int(sys.argv[1]) if len(sys.argv) > 1 else 400)) for v in x]
assert {'SAME', 'CHANGES', 'NOT DECIDED', 'NO ANSWER'} <= set(seen)
print('allcores: known answers right; random files read in three ways, all equal:', {v: seen.count(v) for v in sorted(set(seen))})
