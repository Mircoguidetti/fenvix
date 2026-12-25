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
PAIR = re.compile(r'(.*?) \| t6_3_(\S+) \| messages (\d+) and (\d+) \| output (\w+) (\w+) \| cycles (\d+) fingerprint (\w{16})$')
RANDOM = re.compile(r'(\w+) \| mode (\d) seed (\d) cycles (\d+) fault (\d) \| (\w{16}) (\w{16}) \| mem (\d+) requests (\d+) answers, mmio (\d+) requests')
errors = []


def rows(folder, name):
    try:
        return open(os.path.join(folder, name)).read().splitlines()
    except FileNotFoundError:
        errors.append(f'{name}: not there')
        return []


def need(ok, text):
    if not ok:
        errors.append(text)


def pairs(folder, name, wanted):
    """{run: (cycles, fingerprint)} of a file of compare.py"""
    out = {}
    for r in rows(folder, name):
        if not (m := PAIR.match(r)):
            need(r.startswith('ALL THE SAME: '), f'{name}: {r[:120]}')
            continue
        what, run, ma, mb, ha, hb, cycles, fp = m.groups()
        run = re.sub('_+', ' ', run).strip()
        need(run not in out, f'{name}: {run} twice')
        need(what == 'same' and ma == mb != '0' and ha == hb, f'{name}: {run} is not the same')
        out[run] = (int(cycles), fp)
    need(set(out) == wanted, f'{name}: {len(set(out) & wanted)} of the {len(wanted)} runs asked, {len(set(out) - wanted)} others')
    return out


def randoms(folder, name, wanted):
    out = {}
    for r in rows(folder, name):
        if not (m := RANDOM.match(r)):
            need(r.startswith('ALL THE SAME: '), f'{name}: {r[:120]}')
            continue
        what, mode, seed, cycles, fault, a, b, mem, _answers, mmio = m.groups()
        run = (int(mode), int(seed), int(cycles), int(fault))
        need(run not in out, f'{name}: {run} twice')
        need(what == 'same' and a == b, f'{name}: {run} is not the same')
        out[run] = (a, int(mem), int(mmio))
    need(set(out) == wanted, f'{name}: {len(set(out) & wanted)} of the {len(wanted)} runs asked, {len(set(out) - wanted)} others')
    return out


def verdict(line):
    """The line of run.sh without what may change: seconds and memory, how many times a fault acted, the options of the default."""
    x = [y.strip() for y in line.split('|')]
    return tuple(y for y in x if not re.match(r'(walltime|allocated) |FAULT \d+ applied', y))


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
    r = randoms(folder, '1b-copies-random.txt', {(m, s, 20000, 0) for m, s in grid})
    need(all(v[1] >= 100 and v[2] >= 1 for k, v in r.items() if k[0] == 2), '1b: too little traffic in mode 2')
    bad |= proof('1b the same with random inputs')
    z = '\n'.join(rows(folder, '1c-z-readers.txt'))
    need(re.search(r'wires at z: 6;.* outputs read: 0; wires read elsewhere: 0$', z, re.M) is not None, '1c: somebody reads them')
    bad |= proof('1c nobody reads the 6 wires')
    for name in ('2-wrapper-good.txt', '2-wrapper-faults.txt'):
        t = '\n'.join(rows(folder, name))
        need('genera.py exit 0' in t and 'SOLO SULLE USCITE' not in t, f'{name}: not made with the whole comparison')
        n = re.findall(r'1000 cicli uguali, ([1-9]\d*) registri e ([1-9]\d*) memorie', t)
        need(len(n) == 5, f'{name}: {len(n)} of 5 runs with 1000 cycles, registers and memories')
    bad |= proof('2 both wrappers are made with the random comparison')
    randoms(folder, '2b-wrapper-random.txt', {(m, s, 10000, 0) for m, s in grid})
    f = randoms(folder, '2b-faults-random.txt', {(2, 1, 10000, k) for k in range(8)})
    need(len({v[0] for v in f.values()}) > 1, '2b: no fault changes anything')
    bad |= proof('2b the wrappers with random inputs, longer')
    good = pairs(folder, '3-wrapper.txt', GOOD)
    need(good == copies, '3: the chip has not the fingerprints of 1a')
    lines(folder, '3-lines.txt', reference, '3x3-good.txt', GOOD)
    bad |= proof('3 bench on the chip and on the wrapper, 4 numbers of agents and 3 seeds')
    a = rows(folder, '4a-reference.txt')
    need(a == ['ALL THE SAME: 32 of 32 lines are the ones saved in 3x3-faults.txt'], '4a: not the saved lines')
    b = pairs(folder, '4b-copies.txt', FAULTS)
    bad |= proof('4a 4b the faults rewritten are the ones of the bench, and the copy without the counter is the same')
    c = pairs(folder, '4c-wrapper.txt', FAULTS)
    need(c == b, '4c: the chip on the other machine has not the fingerprints of 4b')
    want = lines(folder, '4c-lines.txt', reference, '3x3-faults.txt', FAULTS)
    for k in range(1, 8):
        need(any(v[0] == 'FAIL' for x, v in want.items() if f'FAULT {k} ' in x), f'4c: the bench never sees fault {k}')
    bad |= proof('4c the 7 faults are seen on the wrapper where they are seen on the chip')
    d = [x.split(' | ') for x in rows(folder, '5-defects.txt')]
    need(sorted(x[0] for x in d) == ['core_port', 'late', 'mem_address', 'mem_data'], '5: not the defects of the plan')
    for x in d:
        m = re.search(r'errors (\d+) fatal (\d+)', ' | '.join(x))
        need(bool(m) and int(m.group(1)) + int(m.group(2)) > 0, f'5: {x[0]}: the bench does not see it')
        need(x[-1] == ('every cycle' if x[0] == 'late' else 'DEFECT cycles 1'), f'5: {x[0]}: not wrong in the cycles of the plan')
    bad |= proof('5 a fault put in the wrapper is seen by the bench')
    t = [re.match(r'agents (\d) \| chip (.*) median (\d+) \| wrapper (.*) median (\d+) \|', x) for x in rows(folder, '6-timing.txt')]
    t = [x for x in t if x]
    need([x.group(1) for x in t] == ['1', '8'] and all(len(x.group(i).split(',')) == 3 for x in t for i in (2, 4)), '6: times not there')
    bad |= proof('6 time per cycle of both')
    print('ALL CLOSED' if not bad else 'NOT CLOSED')
    return bad


if __name__ == '__main__':
    sys.exit(bool(main(*sys.argv[1:3])))
