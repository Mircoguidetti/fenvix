"""Closing proof 7: what genera.py makes now and what the genera.py of another folder made (the one before this work, a git worktree).
1. every chip of ../multi-clock-wrapper/prova_same.py without --backdoor: the same files, byte for byte (prova_same.py's `plain` takes away the command and the versions);
2. the same chips with --backdoor: every line that is not the same is counted by its kind; a line that is not in KNOWN is an error;
3. the chips with an asynchronous reset of ../multi-clock-wrapper/chips, and SEEDS chips of fuzz_multi.py, without --backdoor: the program of the engine is the same,
   or the chip has an active-high reset with a register whose first value is not the reset value (known); the steps of a cycle before and after are printed,
   and the lines of the wrapper that change where the program is the same: one that is not in KNOWN is an error. With another program all the tables and the
   register numbers of the wrapper change too: those chips are for the tests that run them (prova_forms.py, prova_orders.py, fuzz_multi.py);
Usage: venv/bin/python -I prova_before.py NEW_FOLDER BASE/lab/rtl-fpga/g1-g2/genera.py [seeds, 1:20]"""
import concurrent.futures as cf
import difflib
import glob
import os
import random
import re
import sys
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'multi-clock-wrapper'))
import common as K  # noqa: E402
import fuzz_multi as FM  # noqa: E402
import prova_same as PS  # noqa: E402

NOW = os.path.join(K.G12, 'genera.py')


# the lines that can change, in the files where they are
KNOWN = {'.sv': [r'if \(fnx_was_written && fnx_written == \$realtime\) \$fatal\(1, "guscio \w+: a register (or a memory )?written by the bench at the same instant as .*',
                 r'import "DPI-C" function int fnxg_\w+_reset\(input chandle fnx_g, input int fnx_i\);', r'if \(fnx_a_\d+\) \$fatal\(1, ".*"\);',
                 r"if \(fnx_a_\d+ && \w+ !== 1'b[01]\) \$fatal\(1, \".*\"\);", r'if \(fnx_a_\d+ && fnxg_\w+_reset\(fnx_g, \d+\) != 0\) \$fatal\(1, ".*", fnxg_\w+_errore\(fnx_g\)\);'],
         '.cpp': [r'\{"[^"]*", "[^"]*"(, -?\d+){8}, (nullptr|"(this register|a |the ).*"), (nullptr|".*")\},?(\};)?', r'static const uint16_t RESET_\d+\[\] = \{[\d, ]*\};', r'static const FnxgReset RESETS\[\] = \{',
                  r'\{\d+, "[^"]*", \d+, RESET_\d+\},', r'\{-1, nullptr, 0, nullptr\}\};', r'int fnxg_\w+_reset\(void \*g, int k\) \{ return fnxg_reset\(g, k\); \}',
                  r'(void \*g =|return) fnxg_apri\(file, "\w+", SHA, N_IN, NOMI_IN, W_IN, N_OUT, NOMI_OUT, W_OUT, TIPO_OUT\);', r'if \(g && fnxg_resets\(g, RESETS, nullptr\)\) return nullptr;',
                  r'return g;', ''],
         '.json': [r'"note": (null|".*")'], '.txt': [r'registers and memories by name \(uvm_hdl_\*\): .*']}


def strange(lines):
    """the changed lines that are not in KNOWN"""
    return [x for x in lines if not any(re.fullmatch(k, x[2].strip()) for k in KNOWN.get(os.path.splitext(x[0])[1], ()))]


def two(folder, base, top, files, clocks, more):
    """-> [(exit, message, {file: lines})] of the two genera.py"""
    got = []
    for k, genera in enumerate((base, NOW)):
        d = os.path.join(folder, 'ab'[k])
        os.makedirs(folder, exist_ok=True)
        rc, out = K.generate(d, top, files, clocks, ['--senza-confronto', '--accetta-rapporto', *more], genera)
        names = (d, *(y for x in (base, NOW) for y in (os.path.dirname(os.path.realpath(x)), os.path.dirname(x))))
        made = {os.path.relpath(x, d): PS.plain(open(x, errors='replace').read(), names)
                for x in sorted(glob.glob(os.path.join(d, '**'), recursive=True)) if os.path.isfile(x)} if not rc else {}
        got.append((rc, PS.plain(out, names) if rc else [], made))
    return got


def changed(a, b):
    """[(file, '-' or '+', line)]"""
    out = []
    for n in sorted(set(a) | set(b)):
        out += [(n, x[0], x[1:]) for x in difflib.unified_diff(a.get(n, []), b.get(n, []), lineterm='', n=0) if x[0] in '+-' and not x.startswith(('---', '+++'))]
    return out


def steps(made):
    """the steps of a cycle, the last number of the line P of the .fnxm"""
    text = next((v for n, v in made.items() if n.endswith('.fnxm')), [''])
    return next((x.split()[-1] for x in text if x.startswith('P ')), '?')


def shape(line):
    """a line without its numbers and names, to count the ones of the same kind"""
    return re.sub(r'"[^"]*"', '"…"', re.sub(r'\b\d+\b', '#', line.strip()))[:150]


def known(text):
    """True if a chip of fuzz_multi.py has an active-high reset with a register whose first value is not the one of the reset"""
    first = {n: int(v or 0) for n, v in re.findall(r'reg \[\d+:0\] (\w+)(?: = (\d+))?;', text)}
    return any(int(v) != first[n] for n, v in re.findall(r"posedge r\d\) if \(r\d\) (\w+) <= \d+'d(\d+);", text))


def main(folder, base, seeds='1:20'):
    base, bad, stops = os.path.abspath(base), 0, 0
    with cf.ThreadPoolExecutor(4) as pool:
        chips = PS.chips()
        for (top, f), (a, b) in zip(chips, pool.map(lambda x: two(os.path.join(folder, 'plain', os.path.basename(x[1])), base, x[0], [os.path.abspath(x[1])], (), []), chips)):
            stops += bool(a[0] and b[0])
            if a != b:
                bad += 1
                print(f'WRONG {top}: not the same without --backdoor: {changed(a[2], b[2])[:3]} {a[1][-1:]} {b[1][-1:]}'[:600], flush=True)
        print(f'1. without --backdoor: {len(chips)} chips, {bad} not the same, {stops} that both stop', flush=True)
        kinds, stops, same = Counter(), 0, 0
        for (top, f), (a, b) in zip(chips, pool.map(lambda x: two(os.path.join(folder, 'names', os.path.basename(x[1])), base, x[0], [os.path.abspath(x[1])], (), ['--backdoor']), chips)):
            if a[:2] != b[:2]:
                bad += 1
                print(f'WRONG {top}: --backdoor: exit {a[0]} and {b[0]}: {a[1][-2:]} {b[1][-2:]}'[:600], flush=True)
            stops += bool(a[0])
            lines = changed(a[2], b[2])
            same += not lines and not a[0]
            if strange(lines):
                bad += 1
                print(f'WRONG {top}: --backdoor: a line that is not known: {strange(lines)[0]}'[:600], flush=True)
            if any(n.endswith('.fnxm') for n, _s, _x in lines):
                bad += 1
                print(f'WRONG {top}: another program of the engine with --backdoor', flush=True)
            kinds.update({(re.sub(r'^.*?(\.\w+)$|^names_.*', lambda m: m.group(1) or 'names', n), s, shape(x)) for n, s, x in lines})
        print(f'2. with --backdoor: {len(chips)} chips, {same} the same, {stops} that both stop; the lines that change, and in how many chips:', flush=True)
        for (n, s, x), k in sorted(kinds.items()):
            print(f'   {k:4} {n} {s} {x}', flush=True)
        jobs = [(top, top, os.path.join(K.HERE, 'chips', f'{top}.v'), ['clk=2'], top == 'mix') for top in ('both', 'mix', 'sel')]
        for seed in range(*map(int, seeds.split(':'))):
            text, clocks, *_ = FM.chip(random.Random(seed))
            jobs.append((f'seed {seed}', 'fz', os.path.join(folder, f'fz{seed}.v'), [f'{c}={p}@{f}' for c, p, f in clocks], known(text)))
            with open(jobs[-1][2], 'w') as fh:
                fh.write(text)
        kinds = Counter()
        for (name, _t, _f, _c, may), (a, b) in zip(jobs, pool.map(lambda x: two(os.path.join(folder, 'reset', x[0].replace(' ', '')), base, x[1], [x[2]], x[3], []), jobs)):
            lines = changed(a[2], b[2])
            other = any(n.endswith('.fnxm') for n, _s, _x in lines)
            wrong = a[:2] != b[:2] or (not may if other else bool(strange(lines)))
            bad += wrong
            print(f'   {"WRONG " if wrong else ""}{name}: ' + ('both stop' if a[0] and b[0] else f'steps of a cycle {steps(a[2])} -> {steps(b[2])}, the program of the engine {"changes" if other else "is the same"}, '
                                                               f'{len(lines)} lines{", not known: " + str(strange(lines)[0])[:300] if strange(lines) and not other else ""}'), flush=True)
            if not other:       # with another program every table of the wrapper changes: they say nothing
                kinds.update({(n.split('.')[-1], s, shape(x)) for n, s, x in lines})
        print(f'3. asynchronous resets: {len(jobs)} chips; the lines that change where the program is the same, and in how many chips:', flush=True)
        for (n, s, x), k in sorted(kinds.items()):
            print(f'   {k:4} {n} {s} {x}', flush=True)
    print(f'{bad} wrong')
    return bad or stops > 20


if __name__ == '__main__':
    K.main(main)
