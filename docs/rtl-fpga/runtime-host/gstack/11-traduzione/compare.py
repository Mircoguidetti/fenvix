"""Checks that the English version of lab/rtl-fpga/runtime-host does the same things as the Italian one.

  git worktree add /tmp/before 86e3ac6a      # the last commit with the Italian version
  python3 compare.py /tmp/before/lab/rtl-fpga/runtime-host lab/rtl-fpga/runtime-host [--faults]

It reads only the two folders: it does not know the tables used to translate. It checks that
- with every text replaced by its number, every C file compiles, with -O0 and -O2, to the same machine code and the same read-only data, byte by
  byte (the texts must go because gcc copies the short ones with instructions that contain them);
- the C and Python files have the same tokens apart from names, texts and comments, on the same lines in C, and a name always becomes the same
  name inside a function and two names never become one;
- the texts (in Python those under 200 characters) keep their % formats, their numbers and the names in quotes;
- every line gives the same list of faults, change by change, the ones written by hand included, and in round 0 the fault picked is the same one; with --faults it compiles them all, before and after
  (about a minute), and compares the first one that compiles; without it, another first choice is only printed.
- the keys of the JSON file and the signature of the snapshot file are where they were; and the two libraries, on the same program files, give the same
  names, places and sizes, and write and read the same snapshot files, byte by byte;
- the tests named in faults.py exist and are the ones of before, in the same order;
- the texts that run_tests.py looks for in a message, where they are written as an argument of a function of the tests or before an `in`, are in no more
  messages than before: a wider one would hide a wrong message. For all the other texts of the tests it only checks that they have not become much
  shorter: whether they are right must be read by a person.
Then it prints the texts that changed and look like names (first those that became two different ones), to be read by a person.
Both folders must have been built with `make`. Exits with 1 if something differs."""
import argparse
import ast
import collections
import concurrent.futures as cf
import importlib.util
import io
import json
import os
import re
import subprocess
import sys
import tempfile
import tokenize

C_FILES = {'include/fnx_rt.h': 'include/fnx_rt.h', 'include/fnx_strada.h': 'include/fnx_backend.h', 'src/interno.h': 'src/internal.h', 'src/json.h': 'src/json.h',
           'src/sha256.h': 'src/sha256.h', 'src/sha256.c': 'src/sha256.c', 'src/json.c': 'src/json.c', 'src/derivati.c': 'src/derived.c', 'src/corsa.c': 'src/run.c',
           'src/stato.c': 'src/state.c', 'src/programma.c': 'src/program.c', 'prove/memoria.c': 'tests/memory.c'}
PY_FILES = {'prove/lib.py': 'tests/lib.py', 'prove/finta.py': 'tests/fake.py', 'prove/sequenze.py': 'tests/sequences.py', 'prove/prove.py': 'tests/run_tests.py',
            'prove/guasti.py': 'tests/faults.py'}
TOKEN = re.compile(r'(?P<comment>/\*.*?\*/)|(?P<text>"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])+\')|(?P<name>[A-Za-z_]\w*)|(?P<other>\d[\w.]*|\S)', re.S)
FORMAT = re.compile(r'%[-+ #0]*[\d*]*(?:\.[\d*]+)?(?:hh|h|ll|l|z|j|t)?[a-zA-Z%]|%"\s*(?=$)')
# ISA v4 §8
KEYS = ('isa voli F NX NY R Rn Rnd W P L Cp X Q vcpl core registri uscite ingressi memorie pacchi derivati condizioni lotti fpga Rd init cassetta tabella inizio lunghezza w padrone copie '
        'parole registro bit base parole_per_voce profondita memoria nodi indirizzo bin_sha256').split()
problems = []
messages = {}


def problem(*a):
    problems.append(a)
    print('DIFFERS:', *a)


def read(folder, name):
    with open(os.path.join(folder, name), encoding='utf-8') as f:
        return f.read()


class Names:
    """the pairs (name before, name after) of a scope"""

    def __init__(self):
        self.d = collections.defaultdict(lambda: (collections.defaultdict(set), collections.defaultdict(set)))

    def add(self, scope, a, b):
        self.d[scope][0][a].add(b)
        self.d[scope][1][b].add(a)

    def check(self):
        for scope, (ab, ba) in self.d.items():
            for way, m in ('one name, two names after', ab), ('two names became one', ba):
                for k, v in m.items():
                    if len(v) > 1:
                        problem(f'{scope}: {way}: {k} / {sorted(v)}')


# ---------------------------------------------------------------------------------------------- C
def c_tokens(text):
    """(kind, text, line, name of the function) without comments"""
    function, depth, last = '', 0, ''
    for m in TOKEN.finditer(text):
        if m.lastgroup == 'comment':
            continue
        t = m[0]
        if m.lastgroup == 'name' and depth == 0 and text[m.end():m.end() + 1] == '(':
            last = str(text.count('\n', 0, m.start()))
        depth += (t == '{') - (t == '}')
        function = last if depth else ''
        yield m.lastgroup, t, text.count('\n', 0, m.start()) + 1, function


def compare_c(before, after):
    outside, n, changed = Names(), 0, collections.defaultdict(set)
    for a, b in C_FILES.items():
        x, y = list(c_tokens(read(before, a))), list(c_tokens(read(after, b)))
        names = Names()
        if len(x) != len(y):
            problem(f'{a}: {len(x)} tokens, now {len(y)}')
        for (ka, ta, la, fa), (kb, tb, lb, _f) in zip(x, y):
            n += 1
            if ka != kb or ka == 'other' and ta != tb or la != lb:
                problem(f'{a}:{la}: {ta!r}, now {b}:{lb}: {tb!r}')
                break
            if ka == 'name':
                names.add(f'{a} function at line {fa}' if fa else a, ta, tb)
                if re.match('fnx|FNX|J_', ta):
                    outside.add('all the files', ta, tb)
            if ka == 'text' and ta != tb:
                changed[ta.strip('"')].add(tb.strip('"'))
                messages[ta] = tb
                if ta.strip('"') in KEYS or 'FNXFOTO' in ta:
                    problem(f'{a}:{la}: {ta}, now {tb}: it is part of a file format')
                compare_text(f'{a}:{la}', ta, tb)
        names.check()
    outside.check()
    print(f'C: {n} tokens')
    return changed


def compare_text(where, a, b):
    if FORMAT.findall(a) != FORMAT.findall(b):
        problem(f'{where}: formats: {a} / {b}')
    if re.findall(r'\d+', a) != re.findall(r'\d+', b):
        problem(f'{where}: numbers: {a} / {b}')
    if re.findall(r'\\"\w+\\"', a) != re.findall(r'\\"\w+\\"', b):
        problem(f'{where}: names in quotes: {a} / {b}')


def compare_code(before, after):
    """machine code and read-only data, with every text replaced by its number"""
    def blank(folder, table, out):
        for a, b in C_FILES.items():
            name = (a, b)[table]
            x, y = ([m for m in TOKEN.finditer(read(f, z)) if m.lastgroup == 'text' and m[0][0] == '"'] for f, z in ((before, a), (after, b)))
            text, p, new = read(folder, name), 0, []
            for i, (s, o) in enumerate(zip(x, y)):
                m, head = (s, o)[table], text.rfind('\n', 0, (s, o)[table].start())
                new.append(text[p:m.start()])
                new.append(m[0] if s[0] == o[0] or '#include' in text[head:m.start()] else f'"{i:06}"')
                p = m.end()
            os.makedirs(os.path.dirname(os.path.join(out, name)), exist_ok=True)
            with open(os.path.join(out, name), 'w', encoding='utf-8') as f:
                f.write(''.join(new) + text[p:])

    def sections(folder, name, level):
        with tempfile.TemporaryDirectory() as t:
            o = os.path.join(t, 'x.o')
            subprocess.run(['gcc', '-std=c11', level, '-w', '-fPIC', '-c', '-o', o, os.path.join(folder, name)], check=True)
            r = {}
            listed = subprocess.run(['objdump', '-h', o], capture_output=True, text=True, check=True).stdout
            for s in re.findall(r'^\s+\d+ (\S+)', listed, re.M):
                if s.startswith(('.text', '.rodata', '.data')):
                    subprocess.run(['objcopy', '-O', 'binary', '-j', s, '--set-section-flags', f'{s}=alloc', o, o + s], check=True)
                    with open(o + s, 'rb') as f:
                        r[s] = f.read()
            return r
    total = 0
    with tempfile.TemporaryDirectory() as t:
        folders = os.path.join(t, 'a'), os.path.join(t, 'b')
        blank(before, 0, folders[0])
        blank(after, 1, folders[1])
        for a, b in C_FILES.items():
            if a.endswith('.c'):
                for level in '-O0', '-O2':
                    p, q = sections(folders[0], a, level), sections(folders[1], b, level)
                    total += sum(map(len, p.values()))
                    if p != q or not p.get('.text'):
                        problem(f'{a} {level}: different machine code: {[s for s in p if p[s] != q.get(s)]}')
    print(f'C: {total} bytes of machine code and read-only data compared')


# ---------------------------------------------------------------------------------------------- Python
texts = collections.defaultdict(set)  # every text and keyword of before -> the ones that took its place, also if unchanged


def compare_python(before, after):
    changed, n = collections.defaultdict(set), 0
    for a, b in PY_FILES.items():
        names, scope = Names(), []

        def text(x, y, line):
            texts[x].add(y)
            if x != y:
                changed[x].add(y)
                if len(x) > 3 and len(y) < len(x) * .4:
                    problem(f'{a}:{line}: a text became much shorter: {x!r} / {y!r}')
                if len(x) < 200 and any(re.findall(r, str(x)) != re.findall(r, str(y)) for r in (r'\d+', r'%\S')):
                    problem(f'{a}:{line}: numbers or formats: {x!r} / {y!r}')

        def walk(x, y, line):
            nonlocal n
            n += 1
            if type(x) is not type(y):
                return problem(f'{a}:{line}: {type(x).__name__}, now {type(y).__name__}')
            if isinstance(x, list):
                if len(x) != len(y):
                    return problem(f'{a}:{line}: {len(x)} items, now {len(y)}')
                for p, q in zip(x, y):
                    walk(p, q, line)
            elif isinstance(x, ast.AST):
                line = getattr(x, 'lineno', line)
                inner = isinstance(x, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)) and not scope
                if inner:
                    names.add(a, x.name, y.name)
                    scope.append(f'{a} {x.name}')
                for f in x._fields:
                    p, q = getattr(x, f), getattr(y, f)
                    if f in ('id', 'attr', 'arg', 'name') and isinstance(p, str):
                        kind = 'attribute' if f == 'attr' else 'keyword' if isinstance(x, ast.keyword) else 'variable'
                        owner = ast.unparse(x.value) if kind == 'attribute' else ''
                        if kind == 'keyword':
                            texts[p].add(q)
                        if kind != 'keyword':
                            names.add(f'{scope[0] if scope else a} {kind} {owner}', p, q)
                        elif p != q:
                            changed[p].add(q)
                    elif f == 'names' and isinstance(x, ast.Nonlocal):
                        for u, v in zip(p, q):
                            names.add(f'{scope[0]} variable ', u, v)
                    elif isinstance(x, ast.Constant) and isinstance(p, (str, bytes)) and type(p) is type(q):
                        text(p, q, line)
                    else:
                        walk(p, q, line)
                if inner:
                    scope.pop()
            elif x != y:
                problem(f'{a}:{line}: {x!r}, now {y!r}')
        x, y = ast.parse(read(before, a)), ast.parse(read(after, b))
        if a == 'prove/guasti.py':
            y = without_choices(y)
        walk(x, y, 0)
        names.check()
    print(f'Python: {n} nodes')
    return changed


def without_choices(tree):
    """faults.py without what reads fault-choices.txt, the only code that is new"""
    lines = 0
    for node in ast.walk(tree):
        body = getattr(node, 'body', None)
        if isinstance(body, list):
            keep = [s for s in body if not (isinstance(s, ast.Import) and s.names[0].name == 'zlib' or isinstance(s, ast.FunctionDef) and s.name == 'recorded'
                                            or isinstance(s, ast.Assign) and ast.unparse(s.targets[0]) in ('CHOICES', 'picks', 'k') and 'CHOICES' in ast.unparse(s) + 'CHOICES' * ('pick' in ast.unparse(s))
                                            or isinstance(s, ast.If) and ast.unparse(s.test) == 'k is not None')]
            lines += len(body) - len(keep)
            node.body = keep
    if lines != 6:
        problem(f'faults.py: {lines} new statements instead of 6')
    return tree


MESSAGES_SCRIPT = """
import json, sys
sys.dont_write_bytecode = True
sys.path.insert(0, sys.argv[1])
import lib
error, texts = getattr(lib, sys.argv[2]), []
init = error.__init__
def record(self, code, text):
    texts.append(text)
    init(self, code, text)
error.__init__ = record
tests = __import__(sys.argv[3])
for name in sys.argv[4:]:
    getattr(tests, name)()
json.dump(texts, sys.stdout)
"""


def compare_messages(before, after):
    """The texts the tests look for in the messages, on the messages of the sources and on those that the library really gives in the tests: a text
    must not be in a message that did not contain it before"""
    a, b = 'prove/prove.py', 'tests/run_tests.py'
    given = [json.loads(subprocess.run([sys.executable, '-c', MESSAGES_SCRIPT, os.path.join(f, d), *names], capture_output=True, text=True, check=True).stdout) for f, d, *names in (
        (before, 'prove', 'Errore', 'prove', 'prova_programmi', 'prova_condizioni', 'prova_sporco'), (after, 'tests', 'LibError', 'run_tests', 'check_programs', 'check_conditions', 'check_dirty'))]
    if len(given[0]) != len(given[1]):
        return problem(f'{len(given[0])} errors in the tests, now {len(given[1])}')
    old, new = [*messages, *given[0]], [*messages.values(), *given[1]]
    x, y = ([n for n in ast.walk(ast.parse(read(f, name)))] for f, name in ((before, a), (after, b)))
    count, alone = 0, set()
    for p, q in zip(x, y):
        if isinstance(p, ast.Call) and getattr(p.func, 'id', getattr(p.func, 'attr', '')) in ('cambia', 'nodo', 'prova', 'caso', 'deve', 'male'):
            texts = [(u, v) for u, v in zip(p.args, q.args) if isinstance(u, (ast.Constant, ast.JoinedStr))]
        elif isinstance(p, ast.Compare) and isinstance(p.ops[0], ast.In) and isinstance(p.left, (ast.Constant, ast.JoinedStr)):
            texts = [(p.left, q.left)]
        else:
            continue
        for u, v in texts:
            for m, n in zip(ast.walk(u), ast.walk(v)):
                # the pieces of an f-string made only of signs mean nothing by themselves, and neither does 'f' in a dictionary
                if isinstance(m, ast.Constant) and isinstance(m.value, str) and (m.value and m is u and isinstance(p, ast.Call) or re.search(r'\w{3}', m.value)):
                    was, now = ({i for i, s in enumerate(side) if text in s} for side, text in ((old, m.value), (new, n.value)))
                    count += 1
                    if not was:
                        alone.add(m.value)
                    elif now - was or not now:
                        problem(f'{b}:{q.lineno}: {m.value!r} -> {n.value!r}: it is now also in {[new[i] for i in sorted(now - was)][:3]}')
    print(f'tests: {count} texts looked for in {len(messages)} messages of the sources and {len(given[0])} given by the library; not judged, because in none of them: {sorted(alone)}')


FORMAT_SCRIPT = """
import ctypes, hashlib, json, os, random, sys
tests, before, folder = sys.argv[1], sys.argv[2] == 'before', sys.argv[3]
sys.dont_write_bytecode = True
sys.path.insert(0, tests)
import lib
if before:
    import finta
    Rt, open_error, fake = lib.Rt, lib.Errore, lambda c, r: finta.Finta(c, r).strada
    Chip, save, snap, load, put, read, deposit = finta.Chip, 'salva', 'fotografa', 'carica', 'ripristina', 'foto_da', 'deposita'
    L, run = lib.L, 'corri'
    chip_g, conditions, free = lambda c: c.scrivi, lambda c: c.condizioni, lib.L.fnxrt_foto_libera
    find = lib.L.fnxrt_condizione
else:
    import fake as finta
    Rt, open_error, fake = lib.Rt, lib.LibError, lambda c, r: finta.FakeMachine(c, r).backend
    Chip, save, snap, load, put, read, deposit = finta.Chip, 'save', 'snapshot', 'load', 'restore', 'snap_from', 'deposit'
    L, run = lib.L, 'run'
    chip_g, conditions, free = lambda c: c.write, lambda c: c.conditions, lib.L.fnxrt_snap_free
    find = lib.L.fnxrt_condition
new_names = lambda d: json.dumps(d).replace('pacco', 'pack').replace('nota', 'note')
for seed in range(40):
    c = Chip(random.Random(seed), seed % 2 == 1)
    own = os.path.join(folder, f'{sys.argv[2]}{seed}')
    chip_g(c)(own)
    with open(own + '.fnxp.json') as f:
        doc = json.load(f)
    # the program of the old version, for both; the names of the packs and the key `nota`, which nobody reads, are chosen by the tests
    name = os.path.join(folder, f'before{seed}')
    with open(name + '.fnxp.json') as f:
        old = json.load(f)
    print(seed, new_names(doc) == new_names(old))
    f = fake(c, random.Random(seed)) if before else None
    if not before:
        # the fake machine of the new version, on the old names
        for d in (c.registers, ):
            for k in [k for k in d if k.startswith('pack')]:
                d[k.replace('pack', 'pacco')] = d.pop(k)
        for x in c.packs.values():
            x['registro'] = x['registro'].replace('pack', 'pacco')
        order = list(old['registri'])
        c.registers = {k: c.registers[k] for k in order}
        c.outside_copy = {(n.replace('pack', 'pacco'), q): v for (n, q), v in c.outside_copy.items()}
        f = fake(c, random.Random(seed))
    rt = Rt(name, f)
    print([tuple(x.values()) for x in rt.info], [find(rt.r, n.encode()) for n in [*conditions(c), 'nobody']])
    getattr(rt, load)()
    r = random.Random(seed)
    for (scope, n), h in rt.h.items():
        if scope == 0 and not rt.info[h][list(rt.info[h])[-1]] and rt.info[h][list(rt.info[h])[2]] == 0 and n not in {x['registro'] for x in old['pacchi'].values()}:
            getattr(rt, deposit)([(n, 0, [r.getrandbits(rt.info[h]['w'])])])
    s = getattr(rt, snap)()
    path = os.path.join(folder, f'{sys.argv[2]}{seed}.snap')
    getattr(rt, save)(s, path)
    with open(path, 'rb') as o:
        data = o.read()
    print(data[:8], len(data), hashlib.sha256(data).hexdigest())
    # each one reads what the old one wrote
    z = getattr(rt, read)(os.path.join(folder, f'before{seed}.snap'))
    getattr(rt, put)(z)
    getattr(rt, save)(z, path + '2')
    with open(path + '2', 'rb') as o:
        assert o.read() == data
"""


def compare_formats(before, after):
    with tempfile.TemporaryDirectory() as t:
        out = [subprocess.run([sys.executable, '-c', FORMAT_SCRIPT, os.path.join(f, d), side, t], capture_output=True, text=True) for f, d, side in ((before, 'prove', 'before'), (after, 'tests', 'after'))]
    if any(o.returncode for o in out):
        return problem('files written and read:', *(o.stderr[-1500:] for o in out))
    x, y = (o.stdout.split('\n') for o in out)
    if x != y or any(' False' in r[:9] for r in x):
        problem('program or snapshot files:', *[(p[:300], q[:300]) for p, q in zip(x, y) if p != q][:3])
    print(f'files: {len(x) // 3} programs and snapshots')


def compare_test_names(old, new, before, after):
    lists = []
    for m, folder, file, jobs, targeted, order, sequences in ((old, before, 'prove/prove.py', 'lavori', 'MIRATE', 'ORDINE', 'sequenze'), (new, after, 'tests/run_tests.py', 'jobs', 'TARGETED_TESTS', 'ORDER', 'sequences')):
        names = [n for n, _f, _a in getattr(module(os.path.join(folder, file), 'tests_of_' + jobs), jobs)(4000)]
        used = [getattr(m, targeted), *getattr(m, order).values(), [sequences]]
        if missing := {n for u in used for n in u} - set(names):
            problem(f'{file}: tests that do not exist: {missing}')
        lists.append([len(names), [[names.index(n) if n in names else -1 for n in u] for u in used]])
    if lists[0] != lists[1]:
        problem('faults.py does not name the tests of before')


# ---------------------------------------------------------------------------------------------- faults
def module(path, name):
    s = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(s)
    s.loader.exec_module(m)
    return m


def names_of(before, after):
    """for every C file: name before -> names after"""
    r = {}
    for a, b in C_FILES.items():
        d = r[os.path.basename(a)] = collections.defaultdict(set)
        for (_k, x, _l, _f), (_k, y, _m, _g) in zip(c_tokens(read(before, a)), c_tokens(read(after, b))):
            d[x].add(y)
    return r


def same_line(names, a, b):
    """b is the translation of a: same tokens, apart from texts and comments; the names as in the rest of the file"""
    x, y = ([(m.lastgroup, m[0]) for m in TOKEN.finditer(s) if m.lastgroup != 'comment'] for s in (a, b))
    return len(x) == len(y) and all(k == m and (k == 'text' or q in names.get(p, {p}) if k != 'other' else p == q) for (k, p), (m, q) in zip(x, y))


def compare_faults(before, after, compile_all):
    old, new = module(os.path.join(before, 'prove/guasti.py'), 'old'), module(os.path.join(after, 'tests/faults.py'), 'new')
    compare_test_names(old, new, before, after)
    unique = lambda c: list(dict.fromkeys(c))
    jobs, names, count = [], names_of(before, after), 0
    for a, b in C_FILES.items():
        if not a.startswith('src/') or not a.endswith('.c'):
            continue
        a, b = os.path.basename(a), os.path.basename(b)
        x = [*(t for t in old.mirati() if t[0] == a), *old.scegli(a, 0)]
        y = [*(t for t in new.targeted() if t[0] == b), *new.choose(b, 0)]
        if len(x) != len(y):
            problem(f'{a}: {len(x)} faults, now {len(y)}')
        for p, q in zip(x, y):
            if p[1] != q[1] or len(p[3]) != len(q[3]):
                problem(f'{a}:{p[1] + 1}: another line, or another number of changes')
            jobs.append((p, q, unique(old.cambi(p[2])), unique(new.changes(q[2]))))
            for u, v in [*zip(*jobs[-1][2:]), *(zip(p[3], q[3]) if len(p[3]) == 1 else ())]:
                count += 1
                if not same_line(names[a], u, v):
                    problem(f'{a}:{p[1] + 1}: another change:\n    {u}\n    {v}')

    def effective(m, folder, name, i, lines, tries):
        """the first change that compiles"""
        internal = ('#include "interno.h"', 'interno.h') if m is old else ('#include "internal.h"', 'internal.h')
        with tempfile.TemporaryDirectory() as t:
            for broken in tries:
                text = '\n'.join(lines[:i] + [broken] + lines[i + 1:]).replace('"../include/', f'"{folder}/include/').replace(internal[0], f'#include "{folder}/src/{internal[1]}"')
                with open(os.path.join(t, name), 'w', encoding='utf-8') as f:
                    f.write(text)
                if not subprocess.run(['gcc', '-std=c11', '-O0', '-w', '-fsyntax-only', '-I', os.path.join(folder, 'src'), os.path.join(t, name)], capture_output=True).returncode:
                    return broken
        return None

    def one(job):
        p, q, x, y = job
        if compile_all:
            u, v = effective(old, before, p[0], p[1], p[4], p[3]), effective(new, after, q[0], q[1], q[4], q[3])
        else:
            u, v = p[3][0], q[3][0]
        return u, v
    never = moved = 0
    with cf.ThreadPoolExecutor(os.cpu_count()) as e:
        for (p, q, x, y), (u, v) in zip(jobs, e.map(one, jobs)):
            if u is None or v is None:
                never += 1
                same = u is v
            elif u in x and v in y and len(p[3]) > 1:
                same = x.index(u) == y.index(v)
            else:
                same = True             # a targeted fault, or the only change: compared above
            if not same:
                moved += 1
                (problem if compile_all else print)(f'{p[0]}:{p[1] + 1}: another change is picked:\n    {u}\n    {v}')
    print(f'faults: {count} possible changes compared; {len(jobs)} picked, {never} never compile, {moved} picked differently' + (' (compiled)' if compile_all else ' (not compiled: 4 lines whose first change does not compile are expected here)'))
    known = [[r.split('\t') for r in read(f, n).split('\n') if '\t' in r] for f, n in ((before, 'prove/guasti-noti.txt'), (after, 'tests/known-faults.txt'))]
    found = []
    for m, rows, side in (old, known[0], 0), (new, known[1], 1):
        which = m.quale if side == 0 else m.which
        lines = {(j[side][0], which(j[side][4], j[side][1]), j[side][2].strip(), c.strip()): (k, i) for k, j in enumerate(jobs) for i, c in enumerate(j[2 + side] if len(j[side][3]) > 1 else j[side][3])}
        found.append([lines.get(tuple(r[:4])) for r in rows])
    if found[0] != found[1] or None in found[0]:
        problem('the known faults are not the same ones, or one does not exist')
    print(f'known faults: {len(found[1])}')


def main():
    p = argparse.ArgumentParser()
    p.add_argument('before')
    p.add_argument('after')
    p.add_argument('--faults', action='store_true')
    a = p.parse_args()
    sys.dont_write_bytecode = True
    before, after = os.path.abspath(a.before), os.path.abspath(a.after)
    changed = compare_c(before, after)
    compare_code(before, after)
    compare_formats(before, after)
    python = compare_python(before, after)
    compare_messages(before, after)
    for k, v in python.items():
        changed[k.decode() if isinstance(k, bytes) else k] |= {x.decode() if isinstance(x, bytes) else x for x in v}
    compare_faults(before, after, a.faults)
    short = {k: v for k, v in changed.items() if re.fullmatch(r'[\w.+-]+', k)}
    for title, two in ('texts that became two different ones:', True), ('texts that changed and look like a name:', False):
        print(title + '\n  ' + ', '.join(f'{k} -> {" / ".join(sorted(v))}' for k, v in sorted(short.items()) if (len(v) > 1) == two))
    print(f'{len(problems)} differences')
    sys.exit(bool(problems))


if __name__ == '__main__':
    main()
