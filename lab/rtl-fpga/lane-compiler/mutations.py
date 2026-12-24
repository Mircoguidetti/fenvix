"""Proof P4: the proofs see every fault put in the new code (docs/rtl-fpga/lane-compiler/PIANO.md §4).

One change at a time in a copy of this folder: every comparison, number, arithmetic or bit operator, condition, call whose result nobody uses
and early exit, in Python and in C++, plus one hand-made fault for each rule of the plan (RULES). Texts, names and the choice of a variable are
not changed. The copy without changes always goes first, and results kept in a file
count only for the same version of the whole folder. Each copy
runs `quick()`: the tests of the rules and a few circuits of every proof. A change that nothing sees must be in `equal_changes.txt`, with the
reason why it gives the same answers.

    python mutations.py [--part k/n] [--processes 4] [--files graph.py ...] [--results FILE]     exit code 1 when a change escapes
"""
import argparse
import ast
import hashlib
import json
import multiprocessing
import os
import re
import resource
import shutil
import signal
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
FILES = ('graph.py', 'schedule.cpp', 'schedule.py', 'search.py', 'lane_registers.py', 'emit_v5.py', 'compile_lane.py', 'verify_program.py', 'fast_run.py')
LIMIT = 240                             # seconds for one change; without changes it takes about 30
MEMORY = 3 << 30                        # bytes for one change: a loop that never stops must not take the memory of the other copies
NEVER_ENDS, NOT_BUILT = 'never ends', 'does not compile'      # seen too, but counted apart: they say less about the proofs
FLIP = {ast.Lt: ('<', '<='), ast.LtE: ('<=', '<'), ast.Eq: ('==', '!='), ast.NotEq: ('!=', '=='), ast.In: ('in', 'not in'), ast.NotIn: ('not in', 'in'),
        ast.Is: ('is', 'is not'), ast.IsNot: ('is not', 'is'), ast.Gt: ('>', '>='), ast.GtE: ('>=', '>')}
SWAP = {ast.Add: '-', ast.Sub: '+', ast.Mult: '+', ast.FloorDiv: '*', ast.Mod: '+', ast.LShift: '>>', ast.RShift: '<<', ast.BitAnd: '|', ast.BitOr: '&', ast.BitXor: '&'}
EQUAL = os.path.join(HERE, 'equal_changes.txt')


def equal_changes():
    """{(file, line after the change): why the answers are the same}. In the file: a reason after '# ', then its changes, 'FILE: LINE'"""
    out, why = {}, None
    with open(EQUAL, encoding='utf-8') as f:
        for x in f.read().splitlines():
            if x.startswith('# '):
                why = x[2:]
            elif x:
                out[tuple(x.split(': ', 1))] = why
    return out


def python_changes(text):
    """[(first byte, last byte, new text)]"""
    data, lines, out = text.encode(), [0], []
    for x in data.split(b'\n'):
        lines.append(lines[-1] + len(x) + 1)
    where = lambda n: (lines[n.lineno - 1] + n.col_offset, lines[n.end_lineno - 1] + n.end_col_offset)
    source = lambda n: data[slice(*where(n))].decode()
    for n in ast.walk(ast.parse(text)):
        new = []
        if isinstance(n, ast.Compare):
            for i in range(len(n.ops)):
                new.append(source(n.left) + ''.join(f' {FLIP[type(o)][i == j]} {source(c)}' for j, (o, c) in enumerate(zip(n.ops, n.comparators))))
        elif isinstance(n, ast.BoolOp):
            word = ' and ' if isinstance(n.op, ast.And) else ' or '
            new += ['(' + word.join(f'({source(v)})' for j, v in enumerate(n.values) if j != i) + ')' for i in range(len(n.values))]
        elif isinstance(n, ast.BinOp) and type(n.op) in SWAP:
            new.append(f'(({source(n.left)}) {SWAP[type(n.op)]} ({source(n.right)}))')
        elif isinstance(n, ast.Constant) and type(n.value) is int:
            new.append(str(n.value + 1))
        elif isinstance(n, ast.Constant) and type(n.value) is bool:
            new.append(str(not n.value))
        elif isinstance(n, ast.Expr) and isinstance(n.value, ast.Call):
            new.append('pass')
        elif isinstance(n, ast.AugAssign):
            new.append('pass')
        elif isinstance(n, (ast.If, ast.IfExp)) and not isinstance(n.test, (ast.Compare, ast.BoolOp)):
            out.append((*where(n.test), f'(not ({source(n.test)}))'))
        elif isinstance(n, (ast.Continue, ast.Break)):
            new.append('pass')
        elif isinstance(n, ast.UnaryOp) and isinstance(n.op, ast.Not):
            new.append(f'({source(n.operand)})')
        if isinstance(n, ast.IfExp):
            new += [f'({source(n.body)})', f'({source(n.orelse)})']
        out += [(*where(n), x) for x in new]
    return sorted(set(out))


def cpp_changes(text):
    clean = re.sub(r'//[^\n]*|"[^"\n]*"|#[^\n]*', lambda m: ' ' * len(m.group()), text)
    out = []
    pairs = {'<': '<=', '<=': '<', '>': '>=', '>=': '>', '==': '!=', '!=': '==', '&&': '||', '||': '&&', '++': '--', '--': '++', '+=': '=', '|=': '=', '+': '-', '-': '+',
             '<<': '>>', '>>': '<<', '%': '+', '/': '*', '|': '&', '!': '', '~': ''}
    for m in re.finditer(r'<<|>>|->|<=|>=|==|!=|&&|\|\||\+\+|--|\+=|\|=|&=|[<>+%/|!~-]|\b\d+\b|\bcontinue\b|\bbreak\b|\btrue\b|\bfalse\b', clean):
        x = m.group()
        if x in ('<', '>', '>>') and re.search(r'(vector|pair|tuple|greater|priority_queue|get|typedef)[^;(){]*$', clean[clean.rfind('\n', 0, m.start()) + 1:m.end()]):
            continue                                         # a template, not a comparison
        if x in pairs:
            out.append((m.start(), m.end(), pairs[x]))
        elif x.isdigit():
            out.append((m.start(), m.end(), str(int(x) + 1)))
        elif x in ('true', 'false'):
            out.append((m.start(), m.end(), 'false' if x == 'true' else 'true'))
        elif x in ('continue', 'break'):
            out.append((m.start(), m.end(), ''))
    for m in re.finditer(r' ([*&]) ', clean):                # with a blank on both sides it is never a pointer or a reference
        out.append((m.start(1), m.end(1), '+' if m.group(1) == '*' else '|'))
    for m in re.finditer(r'(?:if \(|&& |[=(,] ?|< \()(\w+)(?=\) | && | \? )', clean):
        if not m.group(1).isdigit() and m.group(1) != 'size_t' and m.group(1) != 'int':
            out.append((m.start(1), m.end(1), f'!{m.group(1)}'))        # a condition that is only a name
    for m in re.finditer(r'(?:^|[;{}]|\belse|\)) *((?!for|if|while|return|switch)[a-z_][\w.]*(?:\[[^][]*(?:\[[^][]*\])?[^][]*\])*(?:\.\w+)*\([^;{}]*\));', clean, re.M):
        out.append((m.start(1), m.end(1), ''))
    return sorted((len(text[:a].encode()), len(text[:b].encode()), n) for a, b, n in set(out))


def changes(files):
    out = []
    for name in files:
        with open(os.path.join(HERE, name), encoding='utf-8') as f:
            text = f.read()
        data = text.encode()
        for a, b, new in (cpp_changes if name.endswith('.cpp') else python_changes)(text):
            first = data.rfind(b'\n', 0, a) + 1
            line = data[first:data.find(b'\n', a)].decode().strip()
            changed = ' '.join((data[first:a].decode() + new + data[b:data.find(b'\n', b)].decode()).split())
            out.append(dict(file=name, line=data[:a].count(b'\n') + 1, text=line, changed=changed, first=a, last=b, before=data[a:b].decode(), after=new))
    return rule_changes(files) + out


# (rule of PIANO.md §3, file, text, text with the fault)
RULES = [
    ('0. files of an earlier run go away', 'compile_lane.py', "('.fnxp.json', '.fnxp.bin', '.fnxc.bin', '.report.json')", "('.fnxp.json', '.fnxp.bin', '.report.json')"),
    ('1. one placement for each seed', 'compile_lane.py', 'NX, NY, every, seed, passes)', 'NX, NY, every, 1, passes)'),
    ('2. one XRCV for each input word and core', 'graph.py', 'if core == home[x]:', 'if False:'),
    ('2. an input word stays in a core that reads it', 'graph.py', 'if not sent[x] else ()', 'if False else ()'),
    ('2. no second copy of a word while others have no place', 'graph.py', 'room[core] -= 1', 'pass'),
    ('2. a word with no room in a core comes through another one', 'graph.py', "arrival = node('invio', home[x],", "arrival = node('invio', (home[x] + 1) % self.lane,"),
    ('8. the output batch in the order in which the words leave', 'emit_v5.py', 'sorted((z.t, z.core, z.dest) for z in graph.nodes', 'sorted((z.dest, z.core, z.dest) for z in graph.nodes'),
    ('2. an XSEND where the value is born', 'graph.py', "node('xinvio', P.posto_uscita[x], [x]", "node('xinvio', 0, [x]"),
    ('3. LLD and LST never in the lane', 'graph.py', "MEMORY = ('LLD', 'LST')", "MEMORY = ('LLD',)"),
    ('3. a carry chain goes whole', 'graph.py', 'out.update(self.group.get(k, ()))', 'out.update(self.group.get(k, ())[:2])'),
    ('3. a full lane keeps the best found', 'search.py', "self.steps.append(str(e))\n                break", 'raise'),
    ('4. one XSEND per cycle in the lane', 'schedule.cpp', 'if (kind == XSEND && xsend_done) return false;', ''),
    ('4. an XSEND of the lane is done after L', 'graph.py', "if z.tipo == 'xinvio':", 'if False:'),
    ('5. outputs keep their register', 'lane_registers.py', 'None if output_at.get(x) == lane else ', ''),
    ('5. the state keeps its register', 'lane_registers.py', 'place = {x: i for i, x in enumerate(held[bank])}', 'place = {x: 0 for i, x in enumerate(held[bank])}'),
    ('6. the lane is not judged as a normal core', 'compile_lane.py', ' if c != graph.lane]', ']'),
    ('6. the next schedule when the registers are not enough', 'compile_lane.py', 'found = shortest_that_fit(s.from_best(fast) if lane else [plain]', 'found = shortest_that_fit([fast] if lane else [plain]'),
    ('7. the shortest program, then the lowest seed', 'compile_lane.py', 'min(made, key=lambda x: x[:2])', 'made[0]'),
    ('8. constants in `init` also when they are 0', 'emit_v5.py', 'for x, v in constants.items():', 'for x, v in ((x, v) for x, v in constants.items() if v):'),
    ('8. the inputs are needed at the first XRCV', 'emit_v5.py', 'min(z.t for z in graph.nodes if graph.is_xrcv(z))', '0'),
    ('9. a bench that answers must not block', 'compile_lane.py', 'if not p.reattivo:', 'if False:'),
    ('9. the values are followed by name', 'compile_lane.py', '    if errors:\n', '    if False:\n'),
    ('8. a program waits for the collector', 'compile_lane.py', "if len(graph.slots) > doc['vcpl']:", 'if False:'),
    ('9. who reads in the cycle of a rewrite sees the old value', 'fast_run.py', "self.program[i][0] == t:", "self.program[i][0] == t and not reads:"),
    ('8. without lane, the same corrections of the priorities', 'search.py', 'return self.attempt((), self.o.rounds)', 'return self.attempt((), self.o.step_rounds)'),
]


def rule_changes(files):
    out = []
    for rule, name, old, new in RULES:
        if name in files:
            with open(os.path.join(HERE, name), 'rb') as f:
                data = f.read()
            if data.count(old.encode()) != 1:
                raise ValueError(f'the text of rule {rule!r} is not in {name} exactly once')
            a = data.index(old.encode())
            out.append(dict(file=name, line=data[:a].count(b'\n') + 1, text=f'rule {rule}', changed=f'rule {rule}', first=a, last=a + len(old.encode()), before=old, after=new))
    return out


def quick():
    """tests and a few circuits of each proof; stops at the first thing that does not pass"""
    import compile_lane
    import proofs
    import tests
    tests.test_small_lanes_against_the_reference()           # the fastest ones first
    for seed in (0, 1, 2, 3, 5, 9, 13):
        proofs.CASES['p2'](seed)
    for name, f in vars(tests).items():
        if name.startswith('test_'):
            f()
    proofs.p6_by_hand()
    seen = proofs.collections.Counter()
    for proof, seeds in (('p1', [*range(16), 47]), ('p5', range(8)), ('p2', (6, 7, 10, 11, 14, 15, *range(17, 40))), ('p6', range(4)), ('p3', (1, 2, 3, 4, 5, 6, 9, 10, 11, 13))):
        for seed in seeds:
            seen.update(proofs.CASES[proof](seed))
    kinds = {k for k in seen if k.startswith('error: ')}
    assert len(kinds) >= 24 and seen['faults seen'] and compile_lane, dict(seen)


def tree(root):
    """a copy of this folder where every other folder of the repository is a link to the real one"""
    lab, real = os.path.join(root, 'lab', 'rtl-fpga'), os.path.join(HERE, '..')
    os.makedirs(lab)
    os.symlink(os.path.abspath(os.path.join(real, '..', '..', 'docs')), os.path.join(root, 'docs'))
    for x in os.listdir(real):
        if x != os.path.basename(HERE):
            os.symlink(os.path.abspath(os.path.join(real, x)), os.path.join(lab, x))
    shutil.copytree(HERE, os.path.join(lab, 'lane-compiler'), ignore=shutil.ignore_patterns('__pycache__'))
    return os.path.join(lab, 'lane-compiler')


def version():
    """one fingerprint for the whole folder: a result is good only for the code and the tests it was made with"""
    h = hashlib.sha256()
    for name in sorted(x for x in os.listdir(HERE) if x.endswith(('.py', '.cpp'))):
        with open(os.path.join(HERE, name), 'rb') as f:
            data = f.read()
        h.update(name.encode() + b'\0' + hashlib.sha256(data).digest())
    return h.hexdigest()


def limits():
    """in the copy: it ends by itself also when nobody is left to stop it"""
    resource.setrlimit(resource.RLIMIT_AS, (MEMORY, MEMORY))
    resource.setrlimit(resource.RLIMIT_CPU, (2 * LIMIT, 2 * LIMIT))


def attempt(change, again=True):
    """-> (change, how it was seen or None). Killed from outside says nothing about the change: once more, then it counts as not seen"""
    with tempfile.TemporaryDirectory() as root:
        folder = tree(root)
        if change:
            path = os.path.join(folder, change['file'])
            with open(path, 'rb') as f:
                data = f.read()
            with open(path, 'wb') as f:
                f.write(data[:change['first']] + change['after'].encode() + data[change['last']:])
        env = dict(os.environ, FNX_COSTRUITI=os.path.join(root, 'built')) if change and change['file'] == 'schedule.cpp' else None
        run = subprocess.Popen([sys.executable, '-B', '-c', 'import sys; sys.path.insert(0, "."); import mutations; mutations.quick()'], cwd=folder, env=env,
                               preexec_fn=limits,
                               stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, start_new_session=True, text=True)
        try:
            _out, err = run.communicate(timeout=LIMIT)
        except subprocess.TimeoutExpired:
            os.killpg(run.pid, signal.SIGKILL)               # our own process group: the copy and what it started
            run.communicate()
            return change, NEVER_ENDS
        if run.returncode == -signal.SIGKILL:
            return attempt(change, False) if again else (change, None)
        if 'CalledProcessError' in err and "'-shared'" in err:
            return change, NOT_BUILT
        return change, (err.strip().split('\n')[-1][:160] or f'exit code {run.returncode}') if run.returncode else None


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--part', default='0/1')
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--files', nargs='+', default=FILES)
    a.add_argument('--results', help='one JSON line for each change, added at the end: changes already there are not run again')
    x = a.parse_args()
    k, n = map(int, x.part.split('/'))
    key = lambda c: (c['file'], c['text'], c['before'], c['after'], c['first'])
    done, now = {}, version()
    if x.results and os.path.exists(x.results):
        with open(x.results, encoding='utf-8') as f:
            done = {key(r['change']): r['seen'] for r in map(json.loads, f) if r['version'] == now}
    todo, chosen = changes(x.files)[k::n], set(x.files)
    _none, wrong = attempt(None)
    if wrong:
        sys.exit(f'the copy without changes does not pass: {wrong}')
    equal, used = equal_changes(), set()
    count = {'seen': 0, NEVER_ENDS: 0, NOT_BUILT: 0, 'equal': 0, 'ESCAPED': 0}
    with multiprocessing.get_context('fork').Pool(x.processes) as pool:
        new = pool.imap_unordered(attempt, [c for c in todo if key(c) not in done])
        for c, seen in _both(todo, done, key, new, x.results, now):
            why = None if seen else equal.get((c['file'], c['changed']))
            count[seen if seen in (NEVER_ENDS, NOT_BUILT) else 'seen' if seen else 'equal' if why else 'ESCAPED'] += 1
            if why:
                used.add((c['file'], c['changed']))
            if not seen:
                print('equal  ' if why else 'ESCAPED', f'{c["file"]}:{c["line"]}: {c["before"]!r} -> {c["after"]!r} in: {c["text"][:140]}', why or '', flush=True)
    if n == 1:
        for file, line in sorted(x for x in equal.keys() - used if x[0] in chosen):
            print(f'in equal_changes.txt but seen, or not there any more: {file}: {line}')
    print(f'{len(todo)} changes: {count}')
    return int(bool(count['ESCAPED']))


def _both(todo, done, key, new, results, now):
    for c in todo:
        if key(c) in done:
            yield c, done[key(c)]
    for c, seen in new:
        if results:
            with open(results, 'a', encoding='utf-8') as f:
                f.write(json.dumps(dict(change=c, seen=seen, version=now)) + '\n')
        yield c, seen


if __name__ == '__main__':
    sys.exit(main())
