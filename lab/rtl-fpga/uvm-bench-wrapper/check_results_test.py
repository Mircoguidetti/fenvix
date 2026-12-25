"""Test of check_results.py: a made-up folder of right results must pass, and each of the wrong ones must not.
Usage: python3 -I check_results_test.py REFERENCE      (results/ of the reference bench). The folders are made in a temporary one."""
import os
import re
import subprocess
import sys
import tempfile

HERE, REF = os.path.dirname(os.path.realpath(__file__)), sys.argv[1]


def read(name):
    return open(os.path.join(REF, name)).read().splitlines()


def pair(tag, i, wrapper):
    n = 170000 + i
    return f'same | t6_3_{tag} | messages 7 and 7 | output {i:012x} {i:012x} | engine 0 and {n if wrapper else 0} | cycles {n} fingerprint {i:016x}'


HASH = {x: f'wrapper engine-program {k:016x} systemverilog {k:016x} c++ {k:016x}' for k, x in enumerate(('good', 'faults'))}


def right():
    def good(w):
        return [pair(f'{n}_{s}', 10 * n + s, w) for n in (1, 2, 4, 8) for s in (1, 2, 3)]

    def faults(w):
        return [pair(f'{n}_1__FAULT_{f}__MAX_CYCLES_300000', 100 * n + f, w) for n in (1, 2, 4, 8) for f in range(8)]

    def rnd(runs, w):
        return [f'same | mode {m} seed {s} cycles {c} fault {f} | {m * 100 + s * 10 + f:016x} {m * 100 + s * 10 + f:016x} | engine 0 and {c if w else 0} | '
                f'outputs {f + 1:016x} | mem 230 requests 230 answers, mmio 5 requests 5 answers, core 0 9 requests' for m, s, c, f in runs]

    def made(x):
        return ['converted in 70 s', 'genera.py exit 0, 1 s', 'files of the wrapper: 3 of 3', 'random comparison: 5 runs'] + [
            f'run {i}: 1000 cycles the same, 13607 registers and 775 memories at every edge, 98% of the bits compared one by one, 12 registers never'
            for i in range(5)] + ['warnings of the converter, by type: H6 313', 'operations dropped by the converter: 0', HASH[x]]
    g3 = [x for x in read('3x3-good.txt') if 'seed' in x and x.split(' | ')[3] == 'defaults'
          and x.split(' | ')[1] in ('agents 1', 'agents 2', 'agents 4', 'agents 8') and x.split(' | ')[2] in ('seed 1', 'seed 2', 'seed 3')]
    end, side = 'ALL THE SAME: ', {x: f'side B: {y}' for x, y in HASH.items()}
    grid = [(m, s) for m in (0, 1, 2) for s in (1, 2, 3)]
    return {
        '1a-copies.txt': good(0) + [end + '12 of 12'], '3-wrapper.txt': good(1) + [side['good'], end + '12 of 12'],
        '1b-copies-random.txt': rnd([(m, s, 40000 if m == 2 else 20000, 0) for m, s in grid], 0) + [end + '9 of 9'],
        '1c-z-readers.txt': ['wires at z: 6; they enter 6 modules made only of wires, with 102 connected outputs; outputs read: 0; wires read elsewhere: 0'],
        '2-wrapper-good.txt': made('good'), '2-wrapper-faults.txt': made('faults'),
        '2b-wrapper-random.txt': rnd([(m, s, 20000 if m == 2 else 10000, 0) for m, s in grid], 1) + [side['good'], end + '9 of 9'],
        '2b-faults-random.txt': rnd([(2, 2, 50000, f) for f in range(8)], 1) + [side['faults'], end + '8 of 8'],
        '3-lines.txt': [f'{x} {y}' for x in ('chip', 'wrapper') for y in g3],
        '4a-reference.txt': read('3x3-faults.txt'),
        '4b-copies.txt': faults(0) + [end + '32 of 32'], '4c-wrapper.txt': faults(1) + [side['faults'], end + '32 of 32'],
        '4c-lines.txt': [f'{x} {y}' for x in ('chip', 'wrapper') for y in read('3x3-faults.txt')],
        '5-defects.txt': [f'{x} | FAIL | agents 8 | seed 1 | errors 3 fatal 0 warnings 0 | exit 0 | {"every cycle" if x == "late" else "DEFECT cycles 1"}'
                          for x in ('late', 'mem_address', 'mem_data', 'core_port')] + [side['good']],
        '6-timing.txt': ['load before: 0.10; cycles 2000 and 12000; microseconds of processor per cycle'] + [
            f'agents {n} | chip 1, 2, 3 median 2 | wrapper 4, 5, 6 median 5 | wrapper / chip 2.5' for n in (1, 8)]}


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
    'a random fault that never acts': change('2b-faults-random.txt', 3, f'outputs {F0}004', f'outputs {F0}001'),
    'random runs of the wrapper with no traffic': change('2b-wrapper-random.txt', 7, 'mem 230', 'mem 3'),
    'somebody reads a wire at z': change('1c-z-readers.txt', 0, 'read: 0', 'read: 1'),
    'a wrapper compared on the outputs only': change('2-wrapper-faults.txt', 5, '13607 registers and 775 memories at every edge', 'OUTPUTS ONLY'),
    'a wrapper with no register compared': change('2-wrapper-good.txt', 4, '13607 registers', '0 registers'),
    'a wrapper with fewer cycles': change('2-wrapper-good.txt', 4, '1000 cycles', '100 cycles'),
    'a wrapper made without the comparison': lambda f: f.__setitem__('2-wrapper-faults.txt', ['files of the wrapper: 3 of 3', 'random comparison: NOT DONE', HASH['faults']]),
    'a wrapper that was not made': change('2-wrapper-good.txt', 2, '3 of 3', '2 of 3'),
    'the same wrapper twice': lambda f: f.__setitem__('2-wrapper-faults.txt', f['2-wrapper-good.txt']),
    'names of the chip in the summary': add('2-wrapper-good.txt', 'mai stretti (X in Verilator): 2 nomi: a/b/c, d'),
    'two chips and no wrapper with the bench': lambda f: f.__setitem__('3-wrapper.txt', f['1a-copies.txt']),
    'two chips and no wrapper with the faults': lambda f: f.__setitem__('4c-wrapper.txt', f['4b-copies.txt']),
    'two chips and no wrapper with random inputs': lambda f: f.__setitem__('2b-wrapper-random.txt', [
        re.sub(r'engine 0 and \d+', 'engine 0 and 0', x) for x in f['2b-wrapper-random.txt'] if not x.startswith('side')]),
    'two wrappers and no chip': lambda f: f.__setitem__('3-wrapper.txt', [re.sub(r'engine 0 and (\d+)', r'engine \1 and \1', x) for x in f['3-wrapper.txt']]),
    'an engine that stopped before the end': change('3-wrapper.txt', 3, 'and 170021', 'and 160021'),
    'another wrapper than the one of proof 2': lambda f: change('4c-wrapper.txt', 32, HASH['faults'], HASH['good'])(f),
    'defects put in another wrapper': lambda f: change('5-defects.txt', 4, HASH['good'], HASH['faults'])(f),
    'the wrapper passes where the chip fails': change('4c-lines.txt', 32 + 6, 'errors 2', 'errors 0'),
    'both pass where the saved table fails': lambda f: [change('4c-lines.txt', i, 'FAIL', 'PASS')(f) for i in (6, 38)],
    'another end cycle': change('3-lines.txt', 14, 'at cycle ', 'at cycle 1'),
    'the lines of the wrapper are the ones of nobody': lambda f: f.__setitem__('4c-lines.txt', f['4c-lines.txt'][:32]),
    'the faults rewritten act another number of times': change('4a-reference.txt', 8, 'applied 5491', 'applied 5490'),
    'a defect that the bench does not see': change('5-defects.txt', 2, 'errors 3', 'errors 0'),
    'a defect that never acted': change('5-defects.txt', 1, 'cycles 1', 'cycles 0'),
    'a defect not tried': drop('5-defects.txt', 3),
    'a time not there': drop('6-timing.txt', 2),
    'times on a busy machine': change('6-timing.txt', 0, '0.10', '3.50'),
    'times at zero': change('6-timing.txt', 1, 'chip 1, 2, 3 median 2', 'chip 0, 0, 0 median 0'),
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
