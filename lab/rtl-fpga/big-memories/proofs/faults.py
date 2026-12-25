"""Proof 7: one line is broken at a time, in every route that knows the pieces, and the proofs must notice, for the right reason.

    python3 -I faults.py TREE WORK [--jobs 4] [NAME ...]        after `verilog.py TREE WORK all`; WORK is only read

For every fault: a copy of TREE with the line changed, the proofs that have to fail, and the text that must be in what they say. A fault that nobody sees, or that is seen
for another reason, is an error. The same proofs without faults must pass: they run first. Exits with 1 if anything is wrong."""
import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
RULE = 'fase1/fnxir/split_memories.py'
CPP2, CPP3, OUT2, OUT3 = 'fase2/modello/motore.cpp', 'fase3/modello/motore.cpp', 'fase2/modello/esporta.py', 'fase3/modello/esporta.py'
V4, CHECK, FRONT = 'isa-v4/modello_v4.py', 'compilatore-v4/controlla4.py', 'compilatore-v4/fronte.py'
STATE, PROGRAM, DERIVED = 'runtime-host/src/state.c', 'runtime-host/src/program.c', 'runtime-host/src/derived.c'
NAMES, RUNNER, LANE = 'g1-g2/nomi.cpp', 'lr10-program/run_model.cpp', 'lane-compiler/compile_lane.py'
IR, SMALL4, SMALL2, SMALLV2, SMALLL = 'small ir 0 40', 'small v4 0 6', 'small p2 0 6', 'small v2 0 6', 'small lane 0 5'
BIG = {(r, F): f'verilog {r} {F} shell' for r, F in (('v4', 1), ('v4', 2), ('p2', 1), ('p2', 2), ('lane', 1))}
HOST, UVM, CORE = 'outside host 2 shell', 'outside uvm 2 shell', 'outside v4 shell'
NO_REREAD = RULE, '    if again != memories:\n', '    if False:\n'       # `join` reads back what it has written: put out, to see that the values are seen too
NO_CHECK = CHECK, '    memorie = split_memories.flat(doc[\'memorie\'])', '    return\n    memorie = split_memories.flat(doc[\'memorie\'])'
SWAP = RULE, "'pezzi': [{k: memories[m][k] for k in ('fpga', 'core', 'base')} for m in names]}", "'pezzi': [{k: memories[m][k] for k in ('fpga', 'core', 'base')} for m in names[1::-1] + names[2:]]}"
WRONG = r'"wrong": [1-9]'
VALUES = 'Verilator|bit accesi sopra la larghezza'                     # the models also stop by themselves on a value wider than its register

# name: (changes, [(proof, text that it must say)])
FAULTS = {
    # the circuit
    'read: the high bits of the address are lost': ([(RULE, '        if bank is not None and g.larghezze[bank] > choices:', '        if False:')], [(IR, WRONG + '.*cut circuit: cycle .* (output|register)'), (SMALL4, WRONG), (SMALLL, WRONG)]),
    'write: the high bits of the address are lost': ([(RULE, "g.op('eq', 1, [bank, constant(g.larghezze[bank], b)])", "g.op('eq', 1, [g.op('extract', 1, [bank], [0]), constant(1, b & 1)])")], [(IR, WRONG), (SMALL2, WRONG), (BIG['v4', 1], 'shell.mem')]),
    'write: the bank is not in the enable': ([(RULE, "enable = g.op('and', 1, [new[en], g.op('eq', 1, [bank, constant(g.larghezze[bank], b)])])", 'enable = new[en]')], [(IR, WRONG + '.*memory'), (SMALL2, WRONG), (BIG['lane', 1], 'Verilator')]),
    'read: the slices are swapped': ([(RULE, "g.op('concat', w, out[::-1])", "g.op('concat', w, out)")], [(IR, WRONG), (BIG['v4', 1], 'Verilator')]),
    'write: a slice takes the word of the one next to it': ([(RULE, '[new[data]], [16 * s]) for s in', '[new[data]], [16 * s and 16 * s - 1]) for s in')], [(IR, WRONG + '.*memory'), (BIG['p2', 1], 'shell.mem')]),
    'the boundary between the banks is moved by one': ([(RULE, "g.op('extract', w - low, [new[a]], [low]) if", "g.op('extract', w - low, [g.op('add', w, [new[a], constant(w, 1)])], [low]) if")], [(IR, WRONG), (BIG['v4', 2], r'shell.mem\[(32767|65535|98303)\]|Verilator')]),
    'read: two banks swapped': ([(RULE, 'values = [g.op(\'memr\', ws, [row[s], inside]) for row in rows]', 'values = [g.op(\'memr\', ws, [row[s], inside]) for row in rows[1::-1] + rows[2:]]')], [(IR, WRONG), (BIG['v4', 1], 'Verilator')]),
    # the document
    'the document: two pieces swapped': ([SWAP], [(BIG['v4', 1], 'the pieces are not those of the circuit'), (BIG['p2', 1], 'the pieces are not those of the circuit'), (BIG['lane', 1], 'the pieces are not those of the circuit'), (SMALLV2, 'the pieces are not')]),
    'the document: two pieces swapped, `join` does not read back': ([SWAP, NO_REREAD], [(BIG['v4', 1], '(?i)check|controll|memori'), (BIG['p2', 1], VALUES), (BIG['lane', 1], VALUES), (SMALLV2, WRONG)]),
    'the lane compiler does not put the pieces together': ([(LANE, '        if cut:\n', '        if False:\n')], [(BIG['lane', 1], 'still in pieces|not cut')]),
    # Python models
    'Python: the image goes in the piece next to it': ([(RULE, "x = d['pezzi'][i // d['banco'] * d['parole_per_voce'] + j]", "x = d['pezzi'][i // d['banco'] * d['parole_per_voce'] + (j + 1) % d['parole_per_voce']]")],
                                                       [(BIG['v4', 1], 'A, python.*Verilator|modello_rif.ErroreModello: .*bit accesi'), (BIG['p2', 1], 'A, python.*Verilator|modello_rif.ErroreModello: .*bit accesi'), (BIG['lane', 1], VALUES), (CORE, 'Error|errors": .".|expected')]),
    'Python: the boundary is moved by one': ([(RULE, "x = d['pezzi'][i // d['banco'] *", "x = d['pezzi'][(i // d['banco'] - (i > 0 and i % d['banco'] == 0)) *")], [(BIG['v4', 1], 'A, python'), (BIG['p2', 1], 'A, python'), (CORE, r'shell.mem\[(32768|65536|98304)\]')]),
    'Python: the state gives the slices the wrong way round': ([(RULE, "for x in d['pezzi'][b:b + n]]", "for x in d['pezzi'][b:b + n][::-1]]")], [(SMALL4, WRONG + '|bit accesi'), (SMALL2, WRONG), (CORE, 'bit accesi|expected')]),
    'v4: the deposit writes in the bank before': ([(V4, 'split_memories.place(x, prima + q, i)', "split_memories.place(x, (prima + q) % x['banco'], i)")], [(CORE, 'not in its place')]),
    'v4: the image fills the first bank only': ([(V4, 'pezzo, b = split_memories.place(d, i, q)', "pezzo, b = split_memories.place(d, i % d.get('banco', 1 << 40), q)")], [(BIG['lane', 1], 'A, isa 104')]),
    # C++ models
    **{f'C++ of phase {n}: {what}': ([(cpp, *change)], [(BIG[r, 1], text)]) for n, cpp, r in ((2, CPP2, 'p2'), (3, CPP3, 'v4')) for what, change, text in (
        ('the image goes in the piece next to it', ('m.contenuto.push_back({m.dove(p.W, e, k),', 'm.contenuto.push_back({m.dove(p.W, e, (k + 1) % m.ppv),'), r'A, C\+\+|RuntimeError: .*bit accesi'),
        ('the boundary is moved by one', ('auto &x = pezzi[voce / banco * ppv + parola];', 'auto &x = pezzi[(voce / banco - (voce && voce % banco == 0)) * ppv + parola];'), r'A, C\+\+'),
        ('the high bit of the entry is lost', ('+ x.second + voce % banco;', '+ x.second + voce % (banco / 2);'), r'A, C\+\+'))},
    'the file of the C++ model of phase 2 has the pieces the wrong way round': ([(OUT2, "for x in d['pezzi']))", "for x in d['pezzi'][::-1]))")], [(BIG['p2', 1], r'C\+\+|memoria'), (UVM, 'memoria|names')]),
    'the file of the C++ model of phase 3 has the pieces the wrong way round': ([(OUT3, "for x in d['pezzi']))", "for x in d['pezzi'][::-1]))")], [(BIG['v4', 1], r'C\+\+|memoria')]),
    'the runner of lr10 looks at the first piece only': ([(RUNNER, 'some = f->word_changed[x.dove(p.W, e, k)]', 'some = f->word_changed[x.dove(p.W, e % 32768, 0)]')], [('runner', 'memories changed 1 of 3')]),
    # UVM
    'names: a piece is not skipped': ([(NAMES, 'for (long j = 0; j < pezzi; j++) { core', 'for (long j = 1; j < pezzi; j++) { core')], [(UVM, 'fnxn_carica|died')]),
    # host
    'host: the word of the piece next to it': ([(STATE, 'p = m->pieces[entry / m->bank * m->wpe + k];', 'p = m->pieces[entry / m->bank * m->wpe + (k + 1) % m->wpe];')], [(HOST, 'load: .*it is not in its place')]),
    'host: the boundary is moved by one': ([(STATE, 'p = m->pieces[entry / m->bank * m->wpe + k];', 'p = m->pieces[(entry / m->bank - (entry && entry % m->bank == 0)) * m->wpe + k];')], [(HOST, r'load: shell.mem\[0\] .*, expected')]),
    'host: the high bit of the entry is lost': ([(STATE, 'p.a += entry % m->bank;', 'p.a += entry % (m->bank / 2);')], [(HOST, r'deposit: shell.mem|it is not in its place')]),
    'host: a derived register is read in the first bank': ([(DERIVED, 'fnx_word(m, addr[0], q)', 'fnx_word(m, m->pieces ? addr[0] % m->bank : addr[0], q)')], [(HOST, 'derived anticipa.*it is not')]),
    'host: the long reads do not stop at the end of a bank': ([(STATE, 'if (many > n) many = n;', 'many = n < 32768 ? n : 32768;')], [(HOST, 'deposit|died|not in its place')]),
    'host: pieces on top of each other are accepted': ([(PROGRAM, '  return overlap(rt);', '  return 0 * overlap(rt);')], [('outside documents host', 'two pieces in the same place: accepted')]),
    'host: a piece past the end of its core is accepted': ([(PROGRAM, '    if (base + piece_entries(x, n) > m->W)', '    if (0)')], [('outside documents host', 'a piece past the end of its core: accepted')]),
    'host: a wrong number of pieces is accepted': ([(PROGRAM, '  if (X(list).n < 2 || X(list).n !=', '  if (0 && X(list).n !=')], [('outside documents host', 'a piece missing: accepted')]),
    'the number of the pieces is not looked at': ([(RULE, "len(d['pezzi']) == slices(d['w']) * banks(d['profondita'], d['banco']) > 1", 'True')], [(f'outside documents {x}', 'accepted') for x in ('phase2', 'phase3', 'v4')]),
    'the front end cuts and does not say it': ([(FRONT, 'r.big = split_memories.big(f) if split else {}', 'r.big = {}')], [(BIG['v4', 1], 'still in pieces')]),
}


def tree_with(changes, tree, folder):
    """a copy of the tree: links to the same files, but for the changed ones and for what the programs write"""
    leave = shutil.ignore_patterns('__pycache__', 'casi', 'costruito', 'luce-giro5-ia', 'n4-memoria')
    shutil.copytree(os.path.join(tree, 'docs'), os.path.join(folder, 'docs'), copy_function=os.link)
    shutil.copytree(os.path.join(tree, 'lab'), os.path.join(folder, 'lab'), copy_function=os.link, ignore=leave)
    host = os.path.join(folder, 'lab', 'rtl-fpga', 'runtime-host')
    for path, old, new in changes:
        full = os.path.join(folder, 'lab', 'rtl-fpga', path)
        with open(full, encoding='utf-8') as h:
            text = h.read()
        if text.count(old) != 1:
            raise SystemExit(f'{path}: {text.count(old)} times {old!r}')
        os.remove(full)
        with open(full, 'w', encoding='utf-8') as h:
            h.write(text.replace(old, new))
    if any(p.startswith('runtime-host') for p, _o, _n in changes):
        shutil.rmtree(os.path.join(host, 'build'))
        subprocess.run(['make', '-s', '-C', host], check=True, capture_output=True)


def proof(what, tree, work, folder):
    """what a proof says"""
    kind, *a = what.split()
    mine = os.path.join(folder, re.sub(r'\W', '_', what))
    os.makedirs(mine)
    if kind in ('verilog', 'outside'):                              # its own copy of what the good tree has made
        for c in [a[-1]] if a[0] != 'documents' else ['opening']:
            keep = lambda d, ns: [n for n in ns if d.endswith(os.sep + c) and (n == 'model' or n.startswith(('uvm', 'host')))]       # noqa: B023
            shutil.copytree(os.path.join(work, c), os.path.join(mine, c), ignore=keep)
        command = [kind + '.py', tree, mine, *a]
    else:
        command = ['small.py', tree, *a, mine] if kind == 'small' else ['runner.py', tree, mine]
    r = subprocess.run([sys.executable, '-I', os.path.join(HERE, command[0]), *command[1:]], capture_output=True, text=True, env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
    shutil.rmtree(mine)
    return r.returncode, r.stdout + (('died: ' + r.stderr[-1500:]) if r.returncode and not r.stdout.strip() else '')


def one(name, a):
    changes, wanted = FAULTS.get(name) or ((), [(name, None)])     # a proof on the tree without faults: it must pass
    began, wrong = time.time(), []
    with tempfile.TemporaryDirectory(dir=a.scratch) as folder:
        tree = os.path.join(folder, 'tree')
        if changes:
            tree_with(changes, a.tree, tree)
        else:
            tree = a.tree
        for what, text in wanted:
            code, said = proof(what, tree, a.work, folder)
            if text is None and code or text is not None and (not code or not re.search(text, said)):
                wrong.append(f'{what}: expected {text or "that it passes"!r}, code {code}, it says:\n{said[-1500:]}')
    return wrong, len(wanted), time.time() - began


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for x in 'tree', 'work':
        p.add_argument(x, type=os.path.abspath)
    p.add_argument('names', nargs='*')
    p.add_argument('--jobs', type=int, default=4)
    a = p.parse_args()
    a.scratch = os.path.dirname(a.tree)                # on the same disk as the tree: hard links
    bad, proofs = 0, 0
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as pool:
        todo = a.names or [*sorted({p for _c, w in FAULTS.values() for p, _t in w}), *FAULTS]
        for name, (wrong, n, seconds) in zip(todo, pool.map(lambda x: one(x, a), todo)):
            bad, proofs = bad + bool(wrong), proofs + n
            print('OK ' if not wrong else 'BAD', ('' if name in FAULTS else 'without faults: ') + name, f'({n} proofs, {seconds:.0f} s)', *wrong, flush=True)
    print(f'{sum(x in FAULTS for x in todo)} faults, {proofs} proofs, {bad} wrong')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
