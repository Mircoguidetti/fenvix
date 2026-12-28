"""Closing proof 8: faults put on purpose in the new code, one at a time, each in a copy of the folders it is in. The test in the row must fail and say why
(the text of the row); a fault that no test sees is an error of the tests. The faults of the two reset forms are in ../multi-clock-wrapper/prova_faults.py.
Usage: venv/bin/python -I prova_faults.py NEW_FOLDER [--only REGEX] [--jobs N]"""
import argparse
import concurrent.futures as cf
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.realpath(os.path.join(HERE, '..'))
M, N, C = 'fase2/modello/motore.cpp', 'g1-g2/nomi.cpp', 'g1-g2/guscio_comune.cpp'
E, K, D, T = 'g1-g2/early_reads.py', 'g1-g2/cone.py', 'g1-g2/deposit_check.py', 'g1-g2/deposit_check.cpp'
PICO = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'src-picorv32', 'picorv32.v')
CHIPS = {'chain': 'chain.v', 'words': 'words.sv', 'picorv32': PICO}
# (name, file, text, the text in its place, test, what it must print). `random chain 2`: a wrapper for 2 FPGAs made with the copy, then random_memory.py
FAULTS = [
    ('the word next to it written', M, 'x.dove(m->p.W, entry, k)] = words[k]', 'x.dove(m->p.W, entry ^ 1, k)] = words[k]', 'random words 1', 'DIFFERENT|then give different'),
    ('only the first part of a word written', M, 'for (int k = 0; k < x.ppv; k++) m->M', 'for (int k = 0; k < 1; k++) m->M', 'random words 1', 'DIFFERENT|then give different'),
    ('bits above the width taken', M, 'if (high < 16 && words[x.ppv - 1] >> high)', 'if (false)', 'refused', 'WRONG: written'),
    ('an entry out of the memory taken', M, 'if (entry < 0 || entry >= x.prof)', 'if (false)', 'refused', 'WRONG|exit -'),
    ('the early reads not done again', N, "        if (n->early.empty()) return 0;\n        memcpy", "        return 0;\n        memcpy", 'random chain 2', 'DIFFERENT|then give different'),
    ('the copies of an early read not written', N, 'for (const auto &copy : r.copie) to(', 'for (const auto &copy : decltype(r.copie)()) to(', 'random chain 2', 'DIFFERENT|then give different'),
    ('the early reads not compared before', N, 'if (compare(was[k], n->now(m, n->early[k].reg)))', 'if (false)', 'refused', 'WRONG: written'),
    ('an early read in the address of another: the old word', E, "f'e {place[a[1]]}' if a[1] in place else ", '', 'random chain 2', 'DIFFERENT|then give different'),
    ('an address of another circuit not seen', E, 'if got != reads or again.testo()', 'if False and again.testo()', 'refused', 'WRONG|Error'),
    ('the addresses not given', N, 'else if (n->early.size() != n->early_registers.size())', 'else if (false)', 'refused', 'WRONG: written'),
    ('a memory filled from a file written', N, 'if (v.image) n->errore', 'if (false) n->errore', 'refused', 'WRONG: 1 FPGA'),
    ('early reads in a program with images not seen', N, 'else if (n->anticipate > 0) n->errore', 'else if (false) n->errore', 'refused', 'WRONG: a: '),
    ('the copy of the wrapper not written', C, 'return g->copy(c->second, (int)entry, k, (int)part);', 'return 0;', 'random words 1', 'DIFFERENT'),
    ('the parts of a wide word in the same place', K, '[fnx_part * 32 +: 32]', '[0 +: 32]', 'random words 1', 'DIFFERENT'),
    ('the last picture of the state still used', C, 'memcpy(g->now.data() + fnxn_offset(g->n, x.entry) + entry * x.words, v.data()', 'if (false) memcpy(g->now.data() + fnxn_offset(g->n, x.entry) + entry * x.words, v.data()',
     'random words 1', 'DIFFERENT'),
    ('the outputs not computed again', C, 'if (in_scope(g, g->refresh))', 'if (false)', 'random words 1', 'DIFFERENT'),
    ('a write at the edge accepted', C, '    if (moment)\n        return', '    if (false)\n        return', 'moments', 'WRONG'),
    ('a memory in the choice of a full_case written', D, 'return got if memories else ', 'return ', 'refused', 'WRONG: kept'),
    ('every memory: not seen', D, '*(f.mems.values() if memories else ())', '', 'refused', 'WRONG: every'),
    ('the bits of the selector in the other order', D, 'got = {v << f.larghezze[a] | y for v in got', 'got = {y << 1 | v for v in got', 'refused', 'WRONG: part'),
    ('bits beside a constant taken as all equal', D, 'return set(range(1 << w))', 'return {0, (1 << w) - 1}', 'refused', 'WRONG: part'),
    ('a selector without a branch not said', D, '        if open_case:', '        if False:', 'refused', 'WRONG: .*without the warning'),
    ('the warning of the whole chip not printed', C, 'else fprintf(stderr, "guscio %s: WARNING', 'else if (false) fprintf(stderr, "guscio %s: WARNING', 'warning', 'WRONG: timeout: the values of the chip; warnings 0,'),
    ('that warning at every write', C, 'if (g->noted.insert(x).second) {', 'if (g->noted.insert(x).second || !x.rfind("whole chip: ", 0)) {', 'warning', r'WRONG: timeout: the values of the chip; warnings (?!0,|1,)\d+'),
    ('the random check does not write the memories', T, 'if (m.bad || fnxn_no_word(', 'if (true || fnxn_no_word(', 'refused', 'WRONG: kept.v, without'),
    ('the random check says nothing', T, 'printf("BADMEM', 'if (false) printf("BADMEM', 'refused', 'WRONG: kept.v, without'),
    ('an index behind a memory not said', D, "indexes(f, warnings, True)", "indexes(f, warnings)", 'refused', 'WRONG: words.sv'),
]


def copy(d):
    """a copy of the folders with the code and the tests, and the others as they are"""
    rtl = os.path.join(d, 'lab', 'rtl-fpga')
    os.makedirs(os.path.join(rtl, 'fase2'))
    os.symlink(os.path.realpath(os.path.join(RTL, '..', '..', 'docs')), os.path.join(d, 'docs'))
    away = shutil.ignore_patterns('__pycache__', 'chip', 'risultati', 'cases')
    for x in os.listdir(RTL):
        if x in ('g1-g2', 'uvm-registers', 'uvm-memory-write'):
            shutil.copytree(os.path.join(RTL, x), os.path.join(rtl, x), ignore=away)
        elif x != 'fase2':
            os.symlink(os.path.join(RTL, x), os.path.join(rtl, x))
    for x in os.listdir(os.path.join(RTL, 'fase2')):
        if x == 'modello':
            shutil.copytree(os.path.join(RTL, 'fase2', x), os.path.join(rtl, 'fase2', x), ignore=away)
        else:
            os.symlink(os.path.join(RTL, 'fase2', x), os.path.join(rtl, 'fase2', x))
    return rtl


def one(folder, k, name, file, old, new, test, says):
    d = os.path.join(folder, str(k))
    rtl = copy(d)
    if file:
        p = os.path.join(rtl, file)
        text = open(p).read()
        if text.count(old) != 1:
            return False, f'{name}: its text is {text.count(old)} times in {file}'
        with open(p, 'w') as fh:
            fh.write(text.replace(old, new))
    here, work, commands = os.path.join(rtl, 'uvm-memory-write'), os.path.join(d, 'work'), []
    if test.startswith('random'):
        _r, top, fpga = test.split()
        chip = os.path.join(here, 'chips', CHIPS[top])
        commands = [[os.path.join(rtl, 'g1-g2', 'genera.py'), '--top', top, '--verilog', chip, '--F', fpga, '--backdoor', '--accetta-rapporto', '--senza-confronto', '-o', f'{d}/gen'],
                    [os.path.join(here, 'random_memory.py'), '--top', top, '--chip', chip, '--gen', f'{d}/gen', '--work', work, '--cycles', '600',
                     *(['--fix', 'load=0'] if top == 'words' else []), *(['--early'] if fpga == '2' else [])]]
    else:
        commands = [[os.path.join(here, f'prova_{test}.py'), work]]
    out = ''
    for c in commands:
        r = subprocess.run([sys.executable, '-I', *c], capture_output=True, text=True)
        out += r.stdout + r.stderr + (f'\nexit {r.returncode}\n' if r.returncode else '')
        # a memory that genera.py closes by itself is seen too: its reason is in the names
        table = os.path.join(d, 'gen', f'names_{test.split()[1]}.json') if test.startswith('random') else ''
        if os.path.exists(table):
            out += open(table).read()
        if r.returncode:
            break
    row = next((x for x in out.split('\n') if re.search(says, x)), None) if says else None
    if not file:        # the copy without a fault: everything must be right
        # prova_refused.py has `then give different` in its right lines: there it takes the rule away on purpose
        good = not r.returncode and not re.search('WRONG|DIFFERENT' + ('' if test == 'refused' else '|then give different'), out)
        return good, f'no fault, {test}: {"right" if good else out[-500:]}'
    return row is not None, f'{name}: {"seen by" if row else "NOT SEEN by"} {test}: {(row or out[-300:])[:200]}'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('folder', type=os.path.abspath)
    ap.add_argument('--only', default='')
    ap.add_argument('--jobs', type=int, default=3)
    a = ap.parse_args()
    if os.path.exists(a.folder):
        sys.exit('give a new folder')
    rows = [('', None, '', '', t, '') for t in sorted({x[4] for x in FAULTS})] + FAULTS
    rows = [x for x in rows if re.search(a.only, x[0] or 'no fault')]
    bad = 0
    with cf.ThreadPoolExecutor(a.jobs) as pool:
        for ok, text in pool.map(lambda x: one(a.folder, x[0], *x[1]), enumerate(rows)):
            bad += not ok
            print(('ok: ' if ok else 'WRONG: ') + text, flush=True)
    faults = sum(x[1] is not None for x in rows)
    print(f'{faults} faults and {len(rows) - faults} copies without a fault, {bad} wrong')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
