"""Closing proof 6: faults put on purpose in the new code, one at a time, each in a copy of g1-g2 and uvm-registers. The test in the
row must fail, and must say why (the text of the row); a fault that no test sees is an error of the tests.
Usage: venv/bin/python -I prova_faults.py --dev1 DIR --pico DIR --blocking DIR --errs DIR --early DIR --wide DIR --vector DIR --chip DIR --work DIR [--only REGEX]
       [--jobs N]        the DIR of genera.py --backdoor for chips/dev.v, picorv32.v, errs.v, early.v (--F 2), rules/wide.v, binds/chip.sv"""
import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.realpath(os.path.join(HERE, '..'))
C, H, N, D, B = 'g1-g2/guscio_comune.cpp', 'g1-g2/uvm_hdl_fnx.cpp', 'g1-g2/nomi.cpp', 'g1-g2/deposit_check.py', 'g1-g2/list_binds.py'
G, T = 'g1-g2/genera.py', 'g1-g2/firtool_names.py'
CHIP = {'blocking': ['--top', 'blocking', '--chip', os.path.join(HERE, 'chips', 'blocking.v')],
        'dev1': ['--top', 'dev', '--chip', os.path.join(HERE, 'chips', 'dev.v')],
        'pico': ['--top', 'picorv32', '--chip', os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'src-picorv32', 'picorv32.v')]}
# (name, file, text, the text in its place, test, what the test must print)
FAULTS = [
    ('outputs and copies not computed again', C, 'if (in_scope(g, g->refresh))', 'if (false)', 'random dev1', 'DIFFERENT'),
    ('copies not computed again', 'dev1/guscio_dev.sv', r'(function int fnxg_dev_refresh.*?)    fnx_r_\w+ = fnx_t_fnx_r_\w+;', r'\1', 'random dev1', 'DIFFERENT'),
    ('outputs not computed again', 'dev1/guscio_dev.sv', r'(function int fnxg_dev_refresh.*?)    q <?= fnx_t_q;|(function int fnxg_dev_refresh.*?)    \w+ = fnx_t_q;',
     r'\1\2', 'random dev1', 'DIFFERENT'),
    ('the copies in the engine not written', N, 'for (auto &c : v.copie) {', 'for (auto &c : v.copie) if (false) {', 'random pico', 'DIFFERENT'),      # 53 registers of PicoRV32 have copies
    ('the new value read right after the edge', C, 'if (moment == 2 && !d.blocking) {', 'if (false) {', 'errors', 'full edge_read_after: WRONG'),
    ('a write right after the edge done', C, '    if (moment)\n        return', '    if (false)\n        return', 'errors', 'full edge_after_always: WRONG'),
    ('the edge not seen before the always', 'errs/guscio_errs.sv', r"clk === 1'b1 && !fnx_high \? 1 : 0", '0', 'errors', 'full edge_before_always: WRONG'),
    ('no stop in the same instant', 'errs/guscio_errs.sv', r'if \(fnx_was_written && fnx_written == \$realtime\)', 'if (0)', 'errors', 'full edge_same_instant: WRONG'),
    ('what the bench wrote lost in the state before the edge', C, '    for (auto &w : g->written)\n        memcpy', '    for (auto &w : decltype(g->written)())\n        memcpy',
     'random dev1', 'DIFFERENT'),
    ('the words of a memory the other way round', C, 'entry = d.reversed ? d.last - i', 'entry = !d.reversed ? d.last - i', 'random dev1', 'DIFFERENT'),
    ('the bits the other way round', C, 'low = down ? b - d.right : d.right - b', 'low = down ? b - d.right : a - d.left', 'random dev1', 'DIFFERENT'),
    ('a wrong range of the words', C, 'i > std::max(d.first, d.last))', 'i > std::max(d.first, d.last) + 1)', 'errors', 'full memory_index: WRONG'),
    ('no limit of the width', C, 'if (width > limit)', 'if (false)', 'errors', 'full wide_1025: WRONG'),
    ('X written as 0', C, 'if (value[i / 32].bval & bit) return', 'if (false) return', 'errors', 'full value_x: WRONG'),
    ('a long message cut', H, '": " + why).c_str()', '": " + why).substr(0, 2047).c_str()', 'errors', 'full index_note_many: WRONG'),
    ('no message', H, 'report(2, name, why);', '(void)name;', 'errors', 'full unknown: WRONG'),
    ('a read-only register written', C, 'if (d.no_write) return', 'if (false) return', 'errors', 'full early: WRONG'),
    ('force does not stop', C, 'in_scope(g, [&] { g->stop(t.c_str()); return 0; });', '', 'errors', 'full force: WRONG'),
    ('no warning for an index', C, 'if (g->noted.insert(x).second)', 'if (false)', 'errors', 'full index_note: WRONG'),
    ('the warning every time', C, 'if (g->noted.insert(x).second)', 'if (true)', 'errors', 'full index_note_once: WRONG'),
    ('one warning for all the memories', C, 'g->noted.insert(x).second', 'g->noted.insert("").second', 'errors', 'full index_note_other: WRONG'),
    ('the old value of a register written with =', C, 'if (moment == 2 && !d.blocking) {', 'if (moment == 2) {', 'random blocking', 'DIFFERENT'),
    ('rule (a) removed', D, 'def early_addresses(f, program):\n', 'def early_addresses(f, program):\n    return set()\n', 'rules', 'WRONG: early, 2 FPGA'),
    ('rule (b) removed', D, '    if cases is None or any(', '    return set()\n    if cases is None or any(', 'rules', 'WRONG: key32: cannot'),
    ('rule (b): only the selector', D, 'got |= {f.regs[sel][\'nome\']} if constant else _behind(f, sel)', "got |= {f.regs[sel]['nome']}", 'rules', 'WRONG: key32: cannot'),
    ('rule (b): a condition does not count', D, "for y in w] + [arguments[1]] if op == 'memr' else arguments", "for y in w] + [arguments[1]] if op == 'memr' else arguments[1:] if op == 'mux' else arguments", 'rules',
     'WRONG: condition: cannot'),
    ('rule (b): the labels not looked at', D, 'for x in choice + labels if x.get(\'type\') == \'VARREF\'', "for x in choice if x.get('type') == 'VARREF'", 'rules', 'WRONG: labels: cannot'),
    ('rule (b): the first value not looked at', D, "values is not None and f.regs[sel]['init'] in values", 'values is not None', 'rules', 'WRONG: first_value: cannot'),
    ('rule (b): a variable that is not a register', D, '        return every\n    got = set()', '        return set()\n    got = set()', 'rules', 'WRONG: below: cannot'),
    ('the random check says nothing', D, "why = never.get(e) or (f'the chip", "why = never.get(e) or (None and f'the chip", 'rules', 'WRONG: constants, without'),
    ('indexes not looked at', D, '    for x in warnings:\n', '    for x in ():\n', 'rules', 'WRONG: wide: a warning'),
    ('indexes of vectors and arrays not looked at', D, '            others.append(x)', '            pass', 'rules', 'WRONG: vector: a warning'),
    ('registers written with = not found', D, "('POS', 'NEG', 'BOTH')", '()', 'rules', 'WRONG: blocking.v'),
    ('an instance taken for a generate block', D, "f'{engine}{one}/'", "f'{engine}{one}.'", 'rules', 'WRONG: blocking.v: names'),
    ('two variables with one name kept', D, ' if times[0][p] == times[1][e] == 1}', '}', 'rules', 'WRONG: twice'),
    ('a variable of a block taken for the one of the module', D, "before + (f'{block}.' if t == 'BEGIN' and block else f'({block}).')", 'before', 'rules', 'WRONG: shadow: cannot'),
    ('the second instance of a bind not known', B, 'words -= {*instances, name}', "words -= {cell['origName'], name}", 'binds', 'WRONG: 25 binds'),
    ('the ; of a bind taken away too', B, 'see binds.txt */;', 'see binds.txt */', 'binds', 'BindError: the copy of the bench is not the same'),
    ('files of another run left in the folder', B, 'if os.listdir(out):', 'if False:', 'binds', 'WRONG: a folder with files'),
    ('a module of a library not read', B, '    if others:          #', '    if False:   #', 'binds', 'WRONG: the assertions of rare'),
    ('a bind that reads what is taken away kept', B, "r[5] = bench.reads_added(cells, gone, {x[4]['origName'] for x in rows if x[5]} - {cell['origName']}, words)", "r[5] = ''", 'binds', 'WRONG: a bind that reads'),
    ('only the first round of the ones taken away', B, 'more |= bool(r[5])', 'pass', 'binds', 'BindError: the copy of the bench has not the binds'),
    ('only the first size of a module', B, "[c for _m, c in bench.binds[loc]]", '[cell]', 'binds', 'WRONG: the assertions of rare'),
    ('a virtual interface taken for its text', B, "r'\\bvirtual\\s+interface\\b'", "r'\\bvirtual never\\b'", 'binds', 'WRONG: the assertions of rare'),
    ('the assertions lost with a function not said', B, 'bench.assertions(bench.tree) - left - gone', 'set()', 'binds', 'WRONG: an assertion of a function'),
    ('the dummy interface of Verilator not known', B, "startswith('__VdummyInstOf')", "startswith('never')", 'binds', 'BindError: the copy of the bench is not the same'),
    ('a bind on an inner module kept', B, "[] if m['origName'] == self.tops[0]['origName'] else", '[] if True else', 'binds', 'WRONG: a bind on an inner'),
    ('a parameter of a bind taken away not seen', B, 'if x.group(1) in names:', 'if False:', 'binds', 'WRONG: a bind that reads'),
    ('.* without the port that the bind connects', B, "if len(instances) == 1 else ports", 'if False else ports', 'binds', 'WRONG: a bind for each size'),
    ('the folder of a file in the names', B, "for f in self.paths if '/' in x else ():", 'for f in ():', 'binds', 'BindError: the copy of the bench is not the same'),
    ('the numbers of Verilator in the names', B, "(?:__\\d+)+(?=__|", "(?:__never)+(?=__|", 'binds', 'BindError: the copy of the bench is not the same'),
    ('the random variables of the bind taken away', B, "('set_randmode', 'write_var')", "('never',)", 'binds', 'BindError: the copy of the bench is not the same'),
    ('the files of the chip that Verilator finds', B, ' or not self.in_bind(m, c)', '', 'binds', 'BindError: line'),
    ('the text after the macros not looked at', B, "for x in self.expansion.get((f, line), ()))", 'for x in ())', 'binds', 'BindError: line'),
    ('a macro still in the text taken for the instance', B, "left = left or '`' in x", 'pass', 'binds', 'WRONG: a bind in a macro of a library'),
    ('the files of a library not read', B, 'if more:\n            try:', 'if False:\n            try:', 'binds', 'BindError: line'),
    ('in doubt an instance of the chip', B, '            return False\n        return True', '            return False\n        return False', 'binds', 'WRONG: binds in files that'),
    ('the end of a name before :: taken away', B, '(?![\\w$])(?!\\s*::)', '(?!\\s*::)', 'binds', 'WRONG: 25 binds'),
    ('.* takes the parameters too', B, "if x.get('varType') == 'PORT'} if bound", "if x.get('varType') in ('PORT', 'GPARAM')} if bound", 'binds', 'WRONG: 25 binds'),
    ('the names of firtool not used', D, ' if given is None else {e: p for e, p in given.items() if p in names}', '', 'firtool', 'WRONG: genera.py'),
    ('a register with an asynchronous reset has a name', T, 'for x in DC._inside(block)) > 1:', 'for x in DC._inside(block)) > 9:', 'rules', 'WRONG: arst'),
    ('--fnx taken as from FIRRTL', G, 'if not a.firtool_names or not a.rapporto:', 'if False:', 'rules', 'WRONG: --fnx'),
    ('--fnx with a full_case that was kept', G, "        if report.get('attributi_case_tenuti'):", '        if False:', 'rules', 'WRONG: --fnx'),
    ('a name right after : not seen', B, "(?<![\\w$.`'])(?<!::)", "(?<![\\w$.:`'])", 'binds', 'WRONG: 25 binds'),
    ('a bind on a register kept', B, "            if not port:\n", '            if False:\n', 'binds', 'WRONG: the reason'),
    ('a path inside a bound module not seen', B, 'if x.get(\'type\') in (\'VARXREF\', \'FUNCREF\', \'TASKREF\')\n                    for w', "if x.get('type') in ('FUNCREF',)\n                    for w",
     'binds', 'WRONG: 25 binds'),
    ('a label of an enum not seen', B, 'inner, todo = self.labels(m), list(children(m))', 'inner, todo = set(), list(children(m))', 'binds', 'WRONG: the reason'),
    ('the assertions of a macro not seen', B, "[V._verilator(), '-E', '--timing', '--assert', '-Wno-fatal', *options, *files]", "['cat', *files]", 'binds', 'WRONG: their'),
    ('a macro in a bind that stays stops the list', B, "text, names = bench.after_macros(f, line, cell['origName']), {cell['origName']}", "text, names = '', set()", 'binds', 'the bind of from_macro comes from a macro'),
    ('two instances in a bind with a macro taken for one', B, "'`' in x or any(has(n, x) for n in others)", "'`' in x", 'binds', 'WRONG'),
    ('the constants of a bind with a macro not looked at', B, "why = bench.constants_read(m, cell, text, names)", "why = '' if text not in texts[f] else bench.constants_read(m, cell, text, names)", 'binds', 'WRONG'),
    ('more binds of a macro over more lines taken for one', B, "setdefault((c['loc'], c['origName']), [])", "setdefault((c['loc'], ''), [])", 'binds', 'WRONG'),
    ('the copy not read with the wrapper', B, '    if wrapper:\n', '    if False:\n', 'binds', 'WRONG'),
]


def patched(f, tree, dirs):
    name, file, old, new, _test, _say = f
    p = os.path.join(tree, file)
    s = open(p, errors='surrogateescape').read()
    if file.endswith('.sv'):
        s, n = re.subn(old, lambda m: re.sub(r'\\(\d)', lambda k: m.group(int(k.group(1))) or '', new), s, count=1, flags=re.S)
    else:
        n, s = s.count(old), s.replace(old, new)
    if n != 1:
        return f'the text is there {n} times'
    with open(p, 'w', errors='surrogateescape') as fh:
        fh.write(s)
    return ''


def try_one(k, f, a, dirs):
    name, file, _old, _new, test, say = f
    tree = os.path.join(a.work, f'{k:02d}')
    shutil.rmtree(tree, ignore_errors=True)
    os.makedirs(tree)
    for x in os.listdir(RTL):
        if x in ('g1-g2', 'uvm-registers'):
            shutil.copytree(os.path.join(RTL, x), os.path.join(tree, x), symlinks=True, ignore=shutil.ignore_patterns('__pycache__', 'risultati', 'cases', 'gstack'))
        elif os.path.isdir(os.path.join(RTL, x)):
            os.symlink(os.path.join(RTL, x), os.path.join(tree, x))
    for n in dirs:
        shutil.copytree(dirs[n], os.path.join(tree, n), ignore=shutil.ignore_patterns('*.fnxp*', '*.e.v'))
    if file:
        why = patched(f, tree, dirs)
        if why:
            return name, False, why
    here, work = os.path.join(tree, 'uvm-registers'), os.path.join(tree, 'work')
    kind, *more = test.split()
    args = {'random': lambda: ['random_backdoor.py', *CHIP[more[0]], '--gen', os.path.join(tree, more[0]), '--chip-from', os.path.join(a.work, f'chip_{more[0]}')],
            'errors': lambda: ['prova_errors.py', '--errs', f'{tree}/errs', '--early', f'{tree}/early', '--wide', f'{tree}/wide', '--vector', f'{tree}/vector'],
            'firtool': lambda: ['prova_firtool.py'],
            'rules': lambda: ['prova_rules.py', work],
            'binds': lambda: ['prova_binds.py', '--quick', '--gen', f'{tree}/chip']}[kind]()
    r = subprocess.run([sys.executable, '-I', os.path.join(here, args[0]), *args[1:], *([] if kind == 'rules' else ['--work', work])], capture_output=True, text=True)
    out = r.stdout + r.stderr
    with open(os.path.join(a.work, f'{k:02d}.txt'), 'w') as fh:
        fh.write(f'{f}\n{out}')
    line = next((x for x in out.split('\n') if say in x), '')
    if not file:
        return name, r.returncode == 0, out.strip().split('\n')[-1]
    shutil.rmtree(tree)
    return name, r.returncode != 0 and bool(line), line or f'exit {r.returncode}, "{say}" not in the output'


def main():
    ap = argparse.ArgumentParser()
    names = ('dev1', 'pico', 'blocking', 'errs', 'early', 'wide', 'vector', 'chip')
    for x in (*names, 'work'):
        ap.add_argument(f'--{x}', required=True, type=os.path.abspath)
    ap.add_argument('--only', default='.')
    ap.add_argument('--jobs', type=int, default=4)
    a = ap.parse_args()
    dirs = {n: getattr(a, n) for n in names}
    os.makedirs(a.work, exist_ok=True)
    chosen = [(k, f) for k, f in enumerate(FAULTS) if re.search(a.only, f[0])]
    # without a fault the tests must pass; the runs of the chip are used again
    good = [('no fault, ' + t, '', '', '', t, '') for t in dict.fromkeys(f[4] for _k, f in chosen) if t != 'rules' and not t.startswith('random')]
    ok = 0
    for n in {f[4].split()[1] for _k, f in chosen if f[4].startswith('random')}:
        r = subprocess.run([sys.executable, '-I', os.path.join(HERE, 'random_backdoor.py'), *CHIP[n], '--gen', dirs[n], '--work', os.path.join(a.work, f'chip_{n}')], capture_output=True, text=True)
        if r.returncode:
            sys.exit(f'{n} without a fault: {r.stdout[-300:]}{r.stderr[-300:]}')
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as pool:
        todo = [(90 + k, f) for k, f in enumerate(good)] + chosen
        for name, seen, line in pool.map(lambda x: try_one(*x, a, dirs), todo):
            ok += seen
            print(f'{"seen" if seen else "NOT SEEN"}: {name}: {line[:220]}', flush=True)
    print(f'{ok} of {len(todo)} as expected ({len(FAULTS)} faults in the list)')
    sys.exit(ok != len(todo))


if __name__ == '__main__':
    main()
