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
PAIR = re.compile(r'(.*?) \| t6_3_(\S+) \| messages (\d+) and (\d+) \| output (\w+) (\w+) \| engine (-?\d+) and (-?\d+) \| cycles (\d+) fingerprint (\w{16})')
RANDOM = re.compile(r'(\w+) \| mode (\d) seed (\d) cycles (\d+) fault (\d) \| (\w{16}) (\w{16}) \| engine (\d+) and (\d+) \| outputs (\w+|-) \| mem (\d+) requests (\d+) answers, mmio (\d+) requests \d+ answers, core 0 \d+ requests')
WRAPPER = re.compile(r'wrapper engine-program \w{16} systemverilog \w{16} c\+\+ \w{16}')
CHIP = re.compile(r'chip (orig|zero|fcount|fault) sources \w{16} program \w{16}')
errors, wrappers = [], {'good': None, 'faults': None}
chips, programs = {}, {}


def rows(folder, name):
    try:
        return open(os.path.join(folder, name)).read().splitlines()
    except FileNotFoundError:
        errors.append(f'{name}: not there')
        return []


def need(ok, text):
    if not ok:
        errors.append(text)


def is_chip(name, text, wanted):
    """The copy asked for, with the sources that it has in every other file, that no other copy has, and one program for each bench."""
    m = CHIP.fullmatch(text)
    if not m or m.group(1) != wanted:
        return False
    sources, program = text.split()[3::2]
    need(chips.setdefault(wanted, sources) == sources and list(chips.values()).count(sources) == 1, f'{name}: the sources of {wanted} are not the ones of the other files')
    bench = 'random' if 'random' in name else 'bench'
    need(programs.setdefault((wanted, bench), program) == program, f'{name}: the program of {wanted} is not the one of the other files')
    return True


def other(name, r, sides, seen):
    """A line that is not a run: what one side was, or the last line. Anything else is an error. sides: for A and B the copy of the chip
    (orig, zero, fcount, fault) or the wrapper (good, faults: it must be the one of proof 2)."""
    m = re.fullmatch(r'side ([AB]): (.*)', r)
    if m and m.group(1) not in seen:
        side, what = m.groups()
        wanted = sides['AB'.index(side)]
        need(what == wrappers[wanted] if wanted in wrappers else is_chip(name, what, wanted), f'{name}: side {side} is not {wanted}')
        seen.add(side)
    else:
        need(re.fullmatch(r'ALL THE SAME: \d+ of \d+', r) is not None, f'{name}: {r[:120]}')


def both(name, sides, seen):
    # 4c ran on other machines with a build.sh that did not write the first side: there its fingerprints must be the ones of 4b
    need(seen == {'A', 'B'} or name == '4c-wrapper.txt' and seen == {'B'}, f'{name}: it does not say what the two sides were ({" and ".join(sides)})')


def engines(name, run, a, b, cycles, chip):
    need(int(a) == 0, f'{name}: {run}, the first side is not the chip in Verilator')
    need(int(b) == (cycles if chip else 0), f'{name}: {run}, the engine did {b} cycles on the second side')


def pairs(folder, name, wanted, sides):
    """{run: (cycles, fingerprint)} of a file of compare.py"""
    chip = sides[1] in wrappers
    out, end = {}, set()
    for r in rows(folder, name):
        if not (m := PAIR.fullmatch(r)):
            other(name, r, sides, end)
            continue
        what, run, ma, mb, ha, hb, ea, eb, cycles, fp = m.groups()
        run = re.sub('_+', ' ', run).strip()
        need(run not in out, f'{name}: {run} twice')
        need(what == 'same' and ma == mb != '0' and ha == hb, f'{name}: {run} is not the same')
        engines(name, run, ea, eb, int(cycles), chip)
        out[run] = (int(cycles), fp)
    need(set(out) == wanted, f'{name}: {len(set(out) & wanted)} of the {len(wanted)} runs asked, {len(set(out) - wanted)} others')
    both(name, sides, end)
    return out


def randoms(folder, name, wanted, sides, least):
    """{run: hash of the outputs}; least: requests to memory that every run of mode 2 must have, and one on mmio"""
    chip = sides[1] in wrappers
    out, end = {}, set()
    for r in rows(folder, name):
        if not (m := RANDOM.fullmatch(r)):
            other(name, r, sides, end)
            continue
        what, mode, seed, cycles, fault, a, b, ea, eb, outputs, mem, _answers, mmio = m.groups()
        run = (int(mode), int(seed), int(cycles), int(fault))
        need(run not in out, f'{name}: {run} twice')
        need(what == 'same' and a == b, f'{name}: {run} is not the same')
        need(mode != '2' or int(mem) >= least and int(mmio) >= 1, f'{name}: {run}, too little traffic')
        engines(name, run, ea, eb, int(cycles), chip)
        out[run] = outputs
    need(set(out) == wanted, f'{name}: {len(set(out) & wanted)} of the {len(wanted)} runs asked, {len(set(out) - wanted)} others')
    both(name, sides, end)
    return out


def made(folder, name):
    """The summary of a wrapper (wrapper_summary.py), line by line: made with the whole random comparison. It gives its hashes."""
    x = rows(folder, name)
    form = ['files of the wrapper: 3 of 3', "genera.py reached its end: yes", 'random comparison: 5 runs'] + [
        rf'run {i}: 1000 cycles the same, (\d+) registers and (\d+) memories at every edge, (\d+)% of the bits compared one by one, (\d+) names never' for i in range(5)] + [
        r'warnings of the converter, by type: (?:none|(?:H\d+|other) \d+(?:, (?:H\d+|other) \d+)*)', 'operations dropped by the converter: 0', WRAPPER.pattern]
    need(len(x) == len(form), f'{name}: {len(x)} lines, not {len(form)}')
    for r, f in zip(x, form):
        m = re.fullmatch(f, r)
        need(m is not None, f'{name}: not as asked: {r[:80]}')
        if m and r.startswith('run '):
            regs, mems, bits, never = map(int, m.groups())
            need(regs > 0 and mems > 0 and bits > 0 and never < regs, f'{name}: nothing compared bit by bit: {r[:80]}')
    return x[-1] if x else None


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
    copies = pairs(folder, '1a-copies.txt', GOOD, ('orig', 'zero'))
    bad |= proof('1a the copy with the 6 wires at 0 is the chip, with the bench (that this chip gives the saved lines is in 3)')
    grid = {(m, s) for m in (0, 1, 2) for s in (1, 2, 3)}
    randoms(folder, '1b-copies-random.txt', {(m, s, 40000 if m == 2 else 20000, 0) for m, s in grid}, ('orig', 'zero'), 100)
    bad |= proof('1b the same with random inputs')
    need(rows(folder, '1c-z-readers.txt') == ['wires at z: 6; they enter 6 modules made only of wires, with 102 connected outputs; outputs read: 0; '
                                              'wires read elsewhere: 0'], '1c: somebody reads them')
    bad |= proof('1c nobody reads the 6 wires')
    wrappers.update(good=made(folder, '2-wrapper-good.txt'), faults=made(folder, '2-wrapper-faults.txt'))
    need(wrappers['good'] != wrappers['faults'], '2: the two wrappers are the same one')
    bad |= proof('2 both wrappers are made with the random comparison')
    randoms(folder, '2b-wrapper-random.txt', {(m, s, 20000 if m == 2 else 10000, 0) for m, s in grid}, ('orig', 'good'), 50)
    f = randoms(folder, '2b-faults-random.txt', {(2, 2, 50000, k) for k in range(8)}, ('fault', 'faults'), 50)
    idle = [k[3] for k, v in f.items() if k[3] and v == f.get((2, 2, 50000, 0))]
    need(not idle, f'2b: the faults {idle} never change an output')
    bad |= proof('2b the wrappers with random inputs, longer')
    good = pairs(folder, '3-wrapper.txt', GOOD, ('orig', 'good'))
    need(good == copies, '3: the chip has not the fingerprints of 1a')
    lines(folder, '3-lines.txt', reference, '3x3-good.txt', GOOD)
    bad |= proof('3 bench on the chip and on the wrapper, 4 numbers of agents and 3 seeds')
    a, saved = ({key(r): count(r) for r in rows(x, y)} for x, y in ((folder, '4a-reference.txt'), (reference, '3x3-faults.txt')))
    need(set(a) == FAULTS and a == saved and len(rows(folder, '4a-reference.txt')) == 32, '4a: not the saved lines')
    b = pairs(folder, '4b-copies.txt', FAULTS, ('fcount', 'fault'))
    bad |= proof('4a 4b the faults rewritten are the ones of the bench, and the copy without the counter is the same')
    c = pairs(folder, '4c-wrapper.txt', FAULTS, ('fault', 'faults'))
    need(c == b, '4c: the chip on the other machine has not the fingerprints of 4b')
    want = lines(folder, '4c-lines.txt', reference, '3x3-faults.txt', FAULTS)
    for k in range(1, 8):
        need(any(v[0] == 'FAIL' for x, v in want.items() if f'FAULT {k} ' in x), f'4c: the bench never sees fault {k}')
    bad |= proof('4c the 7 faults are seen on the wrapper where they are seen on the chip')
    x = rows(folder, '5-defects.txt')
    need(x[-1:] == [f'side B: {wrappers["good"]}'], '5: it does not say which wrapper, or it is not the one of proof 2')
    d = [r.split(' | ') for r in x[:-1]]
    need([r[0] for r in d] == ['late', 'mem_address', 'mem_data', 'core_port'], '5: not the defects of the plan')
    for r in d:
        m = re.fullmatch(r'(\w+) \| FAIL \| agents 8 \| seed 1 \| \+MAX_CYCLES=200000 \| .* \| errors ([\d ]+) fatal ([\d ]+) warnings [\d ]+ \| .*\| exit 0 \| engine (\d+) of (\d+) cycles \| (.*)', ' | '.join(r))
        need(m is not None, f'5: {r[0]}: not as asked')
        if m:
            need(max(map(int, (m.group(2) + ' ' + m.group(3)).split())) > 0, f'5: {r[0]}: the bench does not see it')
            need(m.group(4) == m.group(5) != '0', f'5: {r[0]}: not all the cycles were of the engine')
            need(m.group(6) == ('every cycle' if r[0] == 'late' else 'DEFECT cycles 1'), f'5: {r[0]}: not wrong in the cycles of the plan')
    bad |= proof('5 a fault put in the wrapper is seen by the bench')
    x = rows(folder, '6-timing.txt')
    m = re.match(r'load before: (\d+\.\d+); cycles 2000 and 12000;', x[0] if x else '')
    need(m is not None and float(m.group(1)) < 0.5, '6: the machine was not idle, or other cycles')
    need(len(x) == 6 and is_chip('6-timing.txt', x[1], 'orig') and x[2] == wrappers['good'], '6: not the chip and the wrapper of the other proofs')
    t = [re.fullmatch(r'agents (\d) \| chip ([\d., ]+) median (\d+\.\d) \| wrapper ([\d., ]+) median (\d+\.\d) \| wrapper / chip (\d+\.\d)', y) for y in x[3:5]]
    need([y and y.group(1) for y in t] == ['1', '8'], '6: not 1 and 8 agents')
    for y in filter(None, t):
        for i in (2, 4):
            v = sorted(map(float, y.group(i).split(',')))
            need(len(v) == 3 and v[0] > 0 and v[1] == float(y.group(i + 1)), '6: times that make no sense')
        need(abs(float(y.group(5)) / max(float(y.group(3)), 1) - float(y.group(6))) < 0.15, '6: the ratio is not the one of the medians')
    m = re.fullmatch(r'used by others meanwhile: (\d+\.\d\d) processors', x[-1] if x else '')
    need(m is not None and float(m.group(1)) < 0.5, '6: somebody else used the machine meanwhile')
    bad |= proof('6 time per cycle of both')
    print('ALL CLOSED' if not bad else 'NOT CLOSED')
    return bad


if __name__ == '__main__':
    sys.exit(bool(main(*sys.argv[1:3])))
