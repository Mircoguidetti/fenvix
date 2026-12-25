"""Test of check_results.py: a made-up folder of right results must pass, and each of the wrong ones must not.
Usage: python3 -I check_results_test.py REFERENCE      (results/ of the reference bench). The folders are made in a temporary one."""
import os
import subprocess
import sys
import tempfile

HERE, REF = os.path.dirname(os.path.realpath(__file__)), sys.argv[1]


def read(name):
    return open(os.path.join(REF, name)).read().splitlines()


def pair(tag, i):
    return f'same | t6_3_{tag} | messages 7 and 7 | output {i:012x} {i:012x} | cycles {170000 + i} fingerprint {i:016x}'


def right():
    good = [pair(f'{n}_{s}', 10 * n + s) for n in (1, 2, 4, 8) for s in (1, 2, 3)]
    faults = [pair(f'{n}_1__FAULT_{f}__MAX_CYCLES_300000', 100 * n + f) for n in (1, 2, 4, 8) for f in range(8)]

    def rnd(runs):
        return [f'same | mode {m} seed {s} cycles {c} fault {f} | {m * 100 + s * 10 + f:016x} {m * 100 + s * 10 + f:016x} | mem 230 '
                f'requests 230 answers, mmio 5 requests 5 answers, core 0 9 requests' for m, s, c, f in runs]
    made = ['genera.py exit 0, 1 s', '; '.join(f'run {i}: 1000 cicli uguali, 13607 registri e 775 memorie' for i in range(5))]
    g3 = [x for x in read('3x3-good.txt') if 'seed' in x and x.split(' | ')[3] == 'defaults'
          and x.split(' | ')[1] in ('agents 1', 'agents 2', 'agents 4', 'agents 8') and x.split(' | ')[2] in ('seed 1', 'seed 2', 'seed 3')]
    end = 'ALL THE SAME: '
    grid = [(m, s) for m in (0, 1, 2) for s in (1, 2, 3)]
    return {
        '1a-copies.txt': good + [end + '12 of 12'], '3-wrapper.txt': good + [end + '12 of 12'],
        '1b-copies-random.txt': rnd([(m, s, 20000, 0) for m, s in grid]) + [end + '9 of 9'],
        '1c-z-readers.txt': ['wires at z: 6; they enter 6 modules made only of wires, with 102 connected outputs; outputs read: 0; wires read elsewhere: 0'],
        '2-wrapper-good.txt': made, '2-wrapper-faults.txt': made,
        '2b-wrapper-random.txt': rnd([(m, s, 10000, 0) for m, s in grid]) + [end + '9 of 9'],
        '2b-faults-random.txt': rnd([(2, 1, 10000, f) for f in range(8)]) + [end + '8 of 8'],
        '3-lines.txt': [f'{x} {y}' for x in ('chip', 'wrapper') for y in g3],
        '4a-reference.txt': ['ALL THE SAME: 32 of 32 lines are the ones saved in 3x3-faults.txt'],
        '4b-copies.txt': faults + [end + '32 of 32'], '4c-wrapper.txt': faults + [end + '32 of 32'],
        '4c-lines.txt': [f'{x} {y}' for x in ('chip', 'wrapper') for y in read('3x3-faults.txt')],
        '5-defects.txt': [f'{x} | FAIL | agents 8 | seed 1 | errors 3 fatal 0 warnings 0 | exit 0 | {"every cycle" if x == "late" else "DEFECT cycles 1"}'
                          for x in ('late', 'mem_address', 'mem_data', 'core_port')],
        '6-timing.txt': ['load before: 0.1'] + [f'agents {n} | chip 1, 2, 3 median 2 | wrapper 4, 5, 6 median 5 | wrapper / chip 2.5' for n in (1, 8)]}


def change(name, i, old, new):
    def f(files):
        assert old in files[name][i], (name, i, old)
        files[name][i] = files[name][i].replace(old, new, 1)
    return f


def drop(name, i):
    return lambda files: files[name].pop(i)


def add(name, text):
    return lambda files: files[name].append(text)


def twice(name):
    return lambda files: files[name].__setitem__(1, files[name][0])


F0 = '0' * 13
WRONG = {
    'a file is not there': lambda f: f.pop('4c-wrapper.txt'),
    'an empty file': lambda f: f.__setitem__('3-wrapper.txt', []),
    'one run less': drop('3-wrapper.txt', 4),
    'one fault run less': drop('4c-wrapper.txt', 31),
    'a run twice in place of another': twice('3-wrapper.txt'),
    'two outputs that differ under the word same': change('3-wrapper.txt', 2, 'output 00000000000d', 'output 00000000000e'),
    'different numbers of messages': change('3-wrapper.txt', 2, '7 and 7', '7 and 8'),
    'no messages at all': change('3-wrapper.txt', 2, '7 and 7', '0 and 0'),
    'another fingerprint than 1a': change('3-wrapper.txt', 2, f'fingerprint {F0}00d', f'fingerprint {F0}00e'),
    'a DIFFERENT line': change('4c-wrapper.txt', 5, 'same', 'DIFFERENT at line 3 of 7 and 7, first fingerprint that differs: 3000'),
    'NOT THE SAME at the end': change('1a-copies.txt', 12, 'ALL THE SAME', 'NOT THE SAME'),
    'random values that differ': change('2b-wrapper-random.txt', 4, f'{F0}078', f'{F0}079'),
    'shorter random runs': lambda f: f.__setitem__('1b-copies-random.txt', [x.replace('20000', '2000') for x in f['1b-copies-random.txt']]),
    'random runs with no traffic': lambda f: f.__setitem__('1b-copies-random.txt', [x.replace('mmio 5', 'mmio 0') for x in f['1b-copies-random.txt']]),
    'random faults that change nothing': lambda f: f.__setitem__('2b-faults-random.txt', [
        f['2b-faults-random.txt'][0].replace('fault 0', f'fault {k}') for k in range(8)]),
    'somebody reads a wire at z': change('1c-z-readers.txt', 0, 'read: 0', 'read: 1'),
    'a wrapper compared on the outputs only': change('2-wrapper-faults.txt', 1, '1000 cicli uguali, 13607', '1000 cicli uguali SOLO SULLE USCITE 13607'),
    'a wrapper with no register compared': change('2-wrapper-good.txt', 1, '13607 registri', '0 registri'),
    'a wrapper that was not made': change('2-wrapper-good.txt', 0, 'exit 0', 'exit 1'),
    'the wrapper passes where the chip fails': change('4c-lines.txt', 32 + 6, 'errors 2', 'errors 0'),
    'both pass where the saved table fails': lambda f: [change('4c-lines.txt', i, 'FAIL', 'PASS')(f) for i in (6, 38)],
    'another end cycle': change('3-lines.txt', 14, 'at cycle ', 'at cycle 1'),
    'the lines of the wrapper are the ones of nobody': lambda f: f.__setitem__('4c-lines.txt', f['4c-lines.txt'][:32]),
    'the faults rewritten are others': change('4a-reference.txt', 0, 'ALL THE SAME: 32', 'NOT THE SAME: 31'),
    'a defect that the bench does not see': change('5-defects.txt', 2, 'errors 3', 'errors 0'),
    'a defect that never acted': change('5-defects.txt', 1, 'cycles 1', 'cycles 0'),
    'a defect not tried': drop('5-defects.txt', 3),
    'a time not there': drop('6-timing.txt', 2),
    'text nobody expects': add('2b-wrapper-random.txt', 'Segmentation fault'),
}


def run(files):
    with tempfile.TemporaryDirectory() as d:
        for name, r in files.items():
            open(os.path.join(d, name), 'w').write('\n'.join(r) + '\n' if r else '')
        return subprocess.run([sys.executable, '-I', os.path.join(HERE, 'check_results.py'), d, REF], capture_output=True, text=True)


r = run(right())
bad = r.returncode != 0 or not r.stdout.endswith('ALL CLOSED\n')
print(f'{"FAIL" if bad else "ok"} right results' + (f'\n{r.stdout}{r.stderr}' if bad else ''))
for name, f in WRONG.items():
    files = {k: list(v) for k, v in right().items()}
    f(files)
    r = run(files)
    ok = r.returncode == 1 and 'NOT CLOSED' in r.stdout and not r.stderr
    bad |= not ok
    print(f'{"ok" if ok else "FAIL, not found"} {name}' + ('' if ok else f'\n{r.stdout}{r.stderr}'))
print(f'{"FAIL" if bad else "PASS"}: 1 right and {len(WRONG)} wrong')
sys.exit(bool(bad))
