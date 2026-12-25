"""Reads the saved results again and says if they close the proofs. Usage: python3 -I check_results.py RESULTS REFERENCE
RESULTS: results/ of this folder. REFERENCE: results/ of the reference bench (3x3-good.txt and 3x3-faults.txt).
It does not trust the last line of a file ("ALL THE SAME"): it looks for every run that the plan asks for, once, and compares
the values of the two sides itself, inside each file and between files. check_results_test.py gives it wrong files.
Exit 0 only if every proof is closed; one line for each proof."""
import os
import re
import sys

GOOD = {f'{n} {s}' for n in (1, 2, 4, 8) for s in (1, 2, 3)}
FAULTS = {f'{n} 1 FAULT {f} MAX CYCLES 300000' for n in (1, 2, 4, 8) for f in range(8)}
PAIR = re.compile(r'(.*?) \| t6_3_(\S+) \| messages (\d+) and (\d+) \| output (\w+) (\w+) \| engine (-?\d+) and (-?\d+) \| cycles (\d+) fingerprint (\w{16})$')
RANDOM = re.compile(r'(\w+) \| mode (\d) seed (\d) cycles (\d+) fault (\d) \| (\w{16}) (\w{16}) \| engine (\d+) and (\d+) \| outputs (\w+|-) \| mem (\d+) requests (\d+) answers, mmio (\d+) requests')
SIDE = re.compile(r'side ([AB]): (wrapper engine-program \w{16} systemverilog \w{16} c\+\+ \w{16})$')
errors, wrappers = [], {}


def rows(folder, name):
    try:
        return open(os.path.join(folder, name)).read().splitlines()
    except FileNotFoundError:
        errors.append(f'{name}: not there')
        return []


def need(ok, text):
    if not ok:
        errors.append(text)


def other(name, r, chip, end):
    """A line that is not a run: which wrapper the second side was (chip: `good` or `faults`, None if both sides are the chip in Verilator),
    or the last line. Anything else is an error."""
    if m := SIDE.match(r):
        need(chip and m.group(1) == 'B', f'{name}: side {m.group(1)} is a wrapper')
        need(m.group(2) == wrappers.get(chip), f'{name}: not the wrapper of proof 2')
        end.add('side')
    else:
        need(r.startswith('ALL THE SAME: '), f'{name}: {r[:120]}')


def engines(name, run, a, b, cycles, chip):
    need(int(a) == 0, f'{name}: {run}, the first side is not the chip in Verilator')
    need(int(b) == (cycles if chip else 0), f'{name}: {run}, the engine did {b} cycles on the second side')


def pairs(folder, name, wanted, chip=None):
    """{run: (cycles, fingerprint)} of a file of compare.py"""
    out, end = {}, set()
    for r in rows(folder, name):
        if not (m := PAIR.match(r)):
            other(name, r, chip, end)
            continue
        what, run, ma, mb, ha, hb, ea, eb, cycles, fp = m.groups()
        run = re.sub('_+', ' ', run).strip()
        need(run not in out, f'{name}: {run} twice')
        need(what == 'same' and ma == mb != '0' and ha == hb, f'{name}: {run} is not the same')
        engines(name, run, ea, eb, int(cycles), chip)
        out[run] = (int(cycles), fp)
    need(set(out) == wanted, f'{name}: {len(set(out) & wanted)} of the {len(wanted)} runs asked, {len(set(out) - wanted)} others')
    need(not chip or end, f'{name}: it does not say which wrapper')
    return out


def randoms(folder, name, wanted, chip=None, least=0):
    """{run: hash of the outputs}; least: requests to memory that every run of mode 2 must have, and one on mmio"""
    out, end = {}, set()
    for r in rows(folder, name):
        if not (m := RANDOM.match(r)):
            other(name, r, chip, end)
            continue
        what, mode, seed, cycles, fault, a, b, ea, eb, outputs, mem, _answers, mmio = m.groups()
        run = (int(mode), int(seed), int(cycles), int(fault))
        need(run not in out, f'{name}: {run} twice')
        need(what == 'same' and a == b, f'{name}: {run} is not the same')
        need(mode != '2' or fault == '5' or int(mem) >= least and int(mmio) >= 1, f'{name}: {run}, too little traffic')
        engines(name, run, ea, eb, int(cycles), chip)
        out[run] = outputs
    need(set(out) == wanted, f'{name}: {len(set(out) & wanted)} of the {len(wanted)} runs asked, {len(set(out) - wanted)} others')
    need(not chip or end, f'{name}: it does not say which wrapper')
    return out


def made(folder, name):
    """The summary of a wrapper (wrapper_summary.py): made with the whole random comparison. It gives its hashes."""
    x = rows(folder, name)
    n = [re.match(r'run (\d): 1000 cycles the same, [1-9]\d* registers and [1-9]\d* memories at every edge, \d+% of the bits compared one by one, \d+ registers never$', r)
         for r in x]
    need('files of the wrapper: 3 of 3' in x, f'{name}: files missing')
    need('random comparison: 5 runs' in x and [m.group(1) for m in n if m] == list('01234'), f'{name}: not 5 runs of 1000 cycles on registers and memories')
    known = [r for r in x if re.match(r'files of the wrapper: |random comparison: |run \d: |warnings of the converter, by type: |operations dropped by the converter: \d+$|'
                                      r'converted in \d+ s$|genera\.py exit \d+, \d+ s$', r) or SIDE.match('side B: ' + r)]
    need(len(known) == len(x), f'{name}: other text, it could have names of the chip')
    h = [r for r in x if r.startswith('wrapper ')]
    need(len(h) == 1, f'{name}: {len(h)} lines with the hashes')
    return h[0] if h else None


def verdict(line):
    """The line of run.sh without what may change: seconds and memory, how many times a fault acted, the options of the default."""
    x = [y.strip() for y in line.split('|')]
    return tuple(y for y in x if not re.match(r'(walltime|allocated) |FAULT \d+ applied|$', y))


def count(line):
    m = re.search(r'FAULT (\d+) applied (\d+) times', line)
    return verdict(line), m and m.groups()


def key(line):
    x = [y.strip() for y in line.split('|')]
    return re.sub(r'[+=_\s]+', ' ', f'{x[1].split()[1]} {x[2].split()[1]} {"" if x[3] == "defaults" else x[3]}').strip()


def lines(folder, name, reference, saved, wanted):
    """Verdicts of the chip and of the wrapper, both against the ones the reference bench has saved."""
    want = {key(r): verdict(r) for r in rows(reference, saved) if r}
    want = {k: v for k, v in want.items() if k in wanted}
    need(set(want) == wanted, f'{saved}: {len(want)} of {len(wanted)} runs')
    got = {'chip': {}, 'wrapper': {}}
    for r in rows(folder, name):
        side, _, rest = r.partition(' ')
        if side not in got or rest.count('|') < 5:
            errors.append(f'{name}: {r[:120]}')
            continue
        need(key(rest) not in got[side], f'{name}: {side} {key(rest)} twice')
        got[side][key(rest)] = verdict(rest)
    for side, g in got.items():
        need(set(g) == wanted, f'{name}: {side}, {len(set(g) & wanted)} of {len(wanted)} runs')
        bad = [k for k in g if g[k] != want.get(k)]
        need(not bad, f'{name}: {side}, verdict not the one saved: {bad[:3]}')
    return want


def proof(name, *results):
    global errors
    print(f'{"PASS" if not errors else "FAIL"} {name}' + ''.join(f'\n     {e}' for e in errors[:8]))
    done, errors = bool(errors), []
    return done


def main(folder, reference):
    bad = 0
    copies = pairs(folder, '1a-copies.txt', GOOD)
    bad |= proof('1a the copy with the 6 wires at 0 is the chip, with the bench')
    grid = {(m, s) for m in (0, 1, 2) for s in (1, 2, 3)}
    randoms(folder, '1b-copies-random.txt', {(m, s, 40000 if m == 2 else 20000, 0) for m, s in grid}, least=100)
    bad |= proof('1b the same with random inputs')
    z = '\n'.join(rows(folder, '1c-z-readers.txt'))
    need(re.search(r'wires at z: 6;.* outputs read: 0; wires read elsewhere: 0$', z, re.M) is not None, '1c: somebody reads them')
    bad |= proof('1c nobody reads the 6 wires')
    wrappers.update(good=made(folder, '2-wrapper-good.txt'), faults=made(folder, '2-wrapper-faults.txt'))
    need(wrappers['good'] != wrappers['faults'], '2: the two wrappers are the same one')
    bad |= proof('2 both wrappers are made with the random comparison')
    randoms(folder, '2b-wrapper-random.txt', {(m, s, 20000 if m == 2 else 10000, 0) for m, s in grid}, 'good', 50)
    f = randoms(folder, '2b-faults-random.txt', {(2, 2, 50000, k) for k in range(8)}, 'faults', 50)
    idle = [k[3] for k, v in f.items() if k[3] and v == f.get((2, 2, 50000, 0))]
    need(not idle, f'2b: the faults {idle} never change an output')
    bad |= proof('2b the wrappers with random inputs, longer')
    good = pairs(folder, '3-wrapper.txt', GOOD, 'good')
    need(good == copies, '3: the chip has not the fingerprints of 1a')
    lines(folder, '3-lines.txt', reference, '3x3-good.txt', GOOD)
    bad |= proof('3 bench on the chip and on the wrapper, 4 numbers of agents and 3 seeds')
    a, saved = ({key(r): count(r) for r in rows(x, y)} for x, y in ((folder, '4a-reference.txt'), (reference, '3x3-faults.txt')))
    need(set(a) == FAULTS and a == saved, '4a: not the saved lines')
    b = pairs(folder, '4b-copies.txt', FAULTS)
    bad |= proof('4a 4b the faults rewritten are the ones of the bench, and the copy without the counter is the same')
    c = pairs(folder, '4c-wrapper.txt', FAULTS, 'faults')
    need(c == b, '4c: the chip on the other machine has not the fingerprints of 4b')
    want = lines(folder, '4c-lines.txt', reference, '3x3-faults.txt', FAULTS)
    for k in range(1, 8):
        need(any(v[0] == 'FAIL' for x, v in want.items() if f'FAULT {k} ' in x), f'4c: the bench never sees fault {k}')
    bad |= proof('4c the 7 faults are seen on the wrapper where they are seen on the chip')
    d, end = [], set()
    for r in rows(folder, '5-defects.txt'):
        d.append(r.split(' | ')) if ' | ' in r else other('5-defects.txt', r, 'good', end)
    need(end, '5: it does not say which wrapper')
    need(sorted(x[0] for x in d) == ['core_port', 'late', 'mem_address', 'mem_data'], '5: not the defects of the plan')
    for x in d:
        m = re.search(r'errors (\d+) fatal (\d+)', ' | '.join(x))
        need(bool(m) and int(m.group(1)) + int(m.group(2)) > 0, f'5: {x[0]}: the bench does not see it')
        need(x[-1] == ('every cycle' if x[0] == 'late' else 'DEFECT cycles 1'), f'5: {x[0]}: not wrong in the cycles of the plan')
    bad |= proof('5 a fault put in the wrapper is seen by the bench')
    x = rows(folder, '6-timing.txt')
    m = re.match(r'load before: (\d+\.\d+); cycles 2000 and 12000;', x[0] if x else '')
    need(m is not None and float(m.group(1)) < 0.5, '6: the machine was not idle, or other cycles')
    t = [re.match(r'agents (\d) \| chip ([\d, ]+) median (\d+) \| wrapper ([\d, ]+) median (\d+) \|', y) for y in x[1:]]
    need([y and y.group(1) for y in t] == ['1', '8'], '6: not 1 and 8 agents')
    for y in filter(None, t):
        for i in (2, 4):
            v = sorted(map(int, y.group(i).split(',')))
            need(len(v) == 3 and v[0] > 0 and v[1] == int(y.group(i + 1)), '6: times that make no sense')
    bad |= proof('6 time per cycle of both')
    print('ALL CLOSED' if not bad else 'NOT CLOSED')
    return bad


if __name__ == '__main__':
    sys.exit(bool(main(*sys.argv[1:3])))
