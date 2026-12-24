"""Is the English exchange the same program as the Italian one? Reads only the old and the new files, never the tables of the translation.
   compare.py <old lab/rtl-fpga> <new lab/rtl-fpga> [--unchanged]      --unchanged: writes the two lists to be read by a person, unchanged.txt (names
that stay as they were) and changed_texts.txt (texts that change). Without it, whatever is not in them is a problem
Each problem is a line; the last line says how many. Also run on itself: an old name put back in one place at a time must be noticed (self_test)."""
import ast
import collections
import importlib.util
import os
import re
import sys

import lex

HERE = os.path.dirname(os.path.abspath(__file__))
OLD, NEW = (os.path.abspath(x) for x in sys.argv[1:3])
X, S = 'scambio-pcim/', 'exchange-shell/'
CODE = [(X + a, X + b) for a, b in (
    ('rtl/fnxs_scambio.sv', 'rtl/fnxs_exchange.sv'), ('rtl/fnxs_manda.sv', 'rtl/fnxs_send.sv'), ('rtl/fnxs_ricevi.sv', 'rtl/fnxs_receive.sv'), ('rtl/fnxs_crc.svh', 'rtl/fnxs_crc.svh'),
    ('host/fnxs_host.h', 'host/fnxs_host.h'), ('banco/banco.cpp', 'bench/bench.cpp'), ('banco/dirette.h', 'bench/direct.h'), ('banco/durata.h', 'bench/duration.h'),
    ('banco/memoria.h', 'bench/memory.h'), ('banco/vera.cpp', 'bench/real_cores.cpp'), ('banco/vera_top.sv', 'bench/real_cores_top.sv'))]
CODE += [(S + a, S + a) for a in ('host/exchange_platform.c', 'host/exchange_platform.h', 'rtl/exchange_shell.sv', 'rtl/exchange_ocl_tap.sv', 'rtl/exchange_skid.sv', 'tests/bench_top.sv', 'tests/cores_top.sv',
                                  'tests/cores_sdk.h', 'tests/host_test.c', 'tests/huge_pages_test.c', 'tests/ocl_driver.h', 'tests/redirect.h', 'tests/cores_redirect.h', 'tests/fake_sdk.c', 'tests/fake_sdk.h')]
PYTHON = [(X + a, X + b) for a, b in (('banco/vera.py', 'bench/real_cores.py'), ('prove.py', 'all_tests.py'), ('guasti.py', 'faults.py'), ('rtl/genera_crc.py', 'rtl/make_crc.py'))]
PYTHON += [(S + a, S + a) for a in ('run_tests.py', 'run_faults.py', 'tests/cores.py', 'tests/patches.py')]
# one old name with two new ones, or two old names with one new one, in one file: each read by hand
SPLIT, MERGE = {}, {}
exec(open(os.path.join(HERE, 'exceptions.py'), encoding='utf-8').read())
problems = []
CHANGED = set()          # 'file: old text -> new text', for each text or word of a script that is not the same: read by a person, kept in changed_texts.txt


def say(*x):
    problems.append(' '.join(str(y) for y in x))


def read(root, f):
    return open(os.path.join(root, f), encoding='utf-8').read()


def without_seed_name(text):
    """the one piece of code that is new: bench.cpp, trap 2"""
    a = text.index('// The seed of a random run also comes from the name of its family.')
    b = text.index('\n}\n', a) + 3
    body = re.sub(r'before\{.*\};', 'before{};', text[a:b])          # its table is read by trap 2, the rest must be this
    if body.split('\n')[1:] != ['static std::string seed_name(const std::string &family) {', '  static const std::map<std::string, std::string> before{};',
                                '  auto i = before.find(family); return i == before.end() ? family : i->second;', '}', '']:
        say('trap 2: seed_name is not the function that was reviewed')
    out = text[:a] + text[b:]
    assert out.count('(seed_name(family))') == 1
    return out.replace('(seed_name(family))', '(family)')


FORMAT = re.compile(r'%[-+ #0]*[\d*]*(?:\.[\d*]+)?(?:hh|h|ll|l|z|j)?[a-zA-Z%]')


def tokens(path, text):
    """per line, so that a comment cannot swallow code"""
    line, out = 0, []
    for k, t in lex.lex(path, text):
        if k not in ('comment', 'space'):
            out.append((line, k, t))
        line += t.count('\n')
    return out


def compare(pa, a, b, note=say, tag=''):
    """two token lists. Returns old name -> set of new names"""
    names = collections.defaultdict(set)
    if len(a) != len(b):
        i = next((i for i, (x, y) in enumerate(zip(a, b)) if x[:2] != y[:2]), -1)
        note(f'{pa}{tag}: {len(a)} pieces, {len(b)} in the new file; first different {a[i]} {b[i]}')
        return names
    for (la, ka, ta), (lb, kb, tb) in zip(a, b):
        if ka != kb or la != lb:
            note(f'{pa}{tag}:{la + 1}: {ka} {ta} / line {lb + 1} {kb} {tb}')
            return names
        if ka == 'name':
            names[ta].add(tb)
        elif ka == 'text':
            if ta != tb and not tag and note is say:
                CHANGED.add(f'{pa}: {ta} -> {tb}')
            if FORMAT.findall(ta) != FORMAT.findall(tb) or ta.count('\\n') != tb.count('\\n'):
                note(f'{pa}{tag}:{la + 1}: formats {ta} / {tb}')
        elif ta != tb:
            note(f'{pa}{tag}:{la + 1}: {ta} / {tb}')
    back = collections.defaultdict(set)
    for o, n in names.items():
        if len(n) > 1 and SPLIT.get((pa, o)) != n:
            note(f'{pa}{tag}: {o} becomes {sorted(n)}')
        for x in n:
            back[x].add(o)
    for n, o in back.items():
        if len(o) > 1 and MERGE.get((pa, n)) != o:
            note(f'{pa}{tag}: {sorted(o)} all become {n}')
    return names


def load(path):
    return tokens(path, read(NEW if path in NEWSIDE else OLD, path))


def code():
    old, new, maps = {}, {}, {}
    for a, b in CODE:
        old[a] = tokens(a, read(OLD, a))
        t = read(NEW, b)
        new[a] = tokens(b, without_seed_name(t) if b.endswith('bench/bench.cpp') else t)
        maps[a] = compare(a, old[a], new[a])
    # the same name in two files must become the same name, unless it is written in exceptions.py
    where = collections.defaultdict(lambda: collections.defaultdict(list))
    for f, m in maps.items():
        for o, ns in m.items():
            for n in ns:
                where[o][n].append(f)
    for o, ns in sorted(where.items()):
        if len(ns) > 1 and ACROSS.get(o) != set(ns):
            say(f'across files: {o} -> ' + '; '.join(f'{n} in {", ".join(os.path.basename(x) for x in fs)}' for n, fs in ns.items()))
    return old, new, maps


# ---- Python: the same tree
FIELDS = {'id', 'attr', 'arg', 'name', 'asname', 'module'}


def tree(pa, a, b):
    names, texts = collections.defaultdict(set), collections.defaultdict(set)

    def strip(n):
        if isinstance(n, (ast.Module, ast.FunctionDef, ast.ClassDef)) and n.body and isinstance(n.body[0], ast.Expr) and isinstance(n.body[0].value, ast.Constant):
            n.body = n.body[1:]
        for x in ast.iter_child_nodes(n):
            strip(x)

    def walk(x, y):
        if type(x) is not type(y):
            say(f'{pa}: {type(x).__name__} / {type(y).__name__} at line {getattr(x, "lineno", "?")}')
            return
        if isinstance(x, ast.Constant):
            if isinstance(x.value, str) and isinstance(y.value, str):
                texts[x.value].add(y.value)
                if x.value != y.value:
                    CHANGED.add(f'{pa}: {x.value!r} -> {y.value!r}')
            elif x.value != y.value:
                say(f'{pa}:{x.lineno}: {x.value} / {y.value}')
            return
        for f in x._fields:
            u, v = getattr(x, f), getattr(y, f)
            if isinstance(u, list):
                if len(u) != len(v):
                    say(f'{pa}: {f} of {type(x).__name__}, line {getattr(x, "lineno", "?")}: {len(u)} / {len(v)}')
                    continue
                for p, q in zip(u, v):
                    walk(p, q) if isinstance(p, ast.AST) else names[p].add(q)
            elif isinstance(u, ast.AST):
                walk(u, v)
            elif f in FIELDS and isinstance(u, str) and isinstance(v, str):
                names[u].add(v)
            elif u != v:
                say(f'{pa}: {f} {u} / {v}')
    x, y = ast.parse(a), ast.parse(b)
    strip(x), strip(y)
    walk(x, y)
    back = collections.defaultdict(set)
    for o, n in names.items():
        if len(n) > 1 and SPLIT.get((pa, o)) != n:
            say(f'{pa}: {o} becomes {sorted(n)}')
        for z in n:
            back[z].add(o)
    for n, o in back.items():
        if len(o) > 1 and MERGE.get((pa, n)) != o:
            say(f'{pa}: {sorted(o)} all become {n}')
    for o, n in texts.items():
        if len(n) > 1 and TEXT_SPLIT.get((pa, o)) != n:
            say(f'{pa}: the text {o!r} becomes {sorted(n)}')
    return names, texts


def scripts():
    """build.sh and yosys_area.sh: same words and same signs in the same order; a word that changes is in changed_texts.txt"""
    for a, b in ((X + 'costruisci.sh', X + 'build.sh'), (X + 'stima_yosys.sh', X + 'yosys_area.sh')):
        x, y = ([re.findall(r'\w+|[^\w\s]', '' if z.startswith('#') else z) for z in read(r, f).split('\n')] for r, f in ((OLD, a), (NEW, b)))
        if len(x) != len(y):
            say(f'{a}: not the same lines')
        for p, q in zip(x, y):
            if len(p) != len(q):
                CHANGED.add(f'{a}: the line {" ".join(p)} -> {" ".join(q)}')
                continue
            for s, t in zip(p, q):
                if s != t:
                    CHANGED.add(f'{a}: {s} -> {t}')


def module(root, f, **env):
    """the values of a Python file, without running its main"""
    ns = {'__file__': os.path.join(root, f), '__name__': 'values'}
    text = read(root, f)
    if f.endswith('patches.py') or f.endswith('guasti.py') or f.endswith('faults.py'):
        exec(compile(text, f, 'exec'), ns)
    return ns


def once(path, text, pairs):
    for o, n in pairs:
        if text.count(o) != 1:
            say(f'{path}: {text.count(o)} times: {o!r}')
        text = text.replace(o, n)
    return text


def table_without_code(text, name):
    """guasti.py and faults.py: the table is compared by value, the rest as a tree"""
    a = text.index(f'{name} = [')
    return text[:a] + f'{name} = []' + text[text.index('\n]\n', a) + 2:]


def python(keep):
    maps = {}
    for a, b in PYTHON:
        x, y = read(OLD, a), read(NEW, b)
        if a.endswith(('guasti.py', 'run_faults.py')):
            n = 'G' if a.startswith(X) else 'FAULTS'
            x, y = table_without_code(x, n), table_without_code(y, n)
        elif a.endswith('patches.py'):
            x, y = (re.sub(r'(?ms)^[A-Z_]+ = \[\n.*?^\]\n', '', z) for z in (x, y))
        maps[a] = tree(a, x, y)
        keep[a] = x, y
    return maps


def faults(base):
    """each fault put in the old file and in the new one: still the same program, with the same names as the files without the fault"""
    n = 0
    pair = dict(CODE)
    old, new = module(OLD, X + 'guasti.py')['G'], module(NEW, X + 'faults.py')['G']
    jobs = [(X, o[0], [o[1:3]] + [o[4:6]] * (len(o) > 4), w[0], [w[1:3]] + [w[4:6]] * (len(w) > 4), w[3]) for o, w in zip(old, new)]
    assert len(old) == len(new) == 137
    fo, fn = module(OLD, S + 'run_faults.py'), module(NEW, S + 'run_faults.py')
    if not fo.get('FAULTS'):
        for r, m, f in ((OLD, fo, S + 'run_faults.py'), (NEW, fn, S + 'run_faults.py')):
            exec(compile(read(r, f), f, 'exec'), m)
    assert len(fo['FAULTS']) == len(fn['FAULTS']) == 91
    jobs += [(S, o[0], [o[2:4]], w[0], [w[2:4]], w[4]) for o, w in zip(fo['FAULTS'], fn['FAULTS'])]
    for i, (side, po, co, pn, cn, name) in enumerate(jobs):
        if pair[side + po] != side + pn:
            say(f'fault {i}: file {po} / {pn}')
        a, b = once(po, read(OLD, side + po), co), once(pn, read(NEW, side + pn), cn)
        if a == read(OLD, side + po) or b == read(NEW, side + pn):
            say(f'fault {i}: changes nothing')
        m = compare(side + po, tokens(po, a), tokens(pn, b), tag=f' with fault {i}')
        for o, w in m.items():
            if not w <= base[side + po].get(o, w):
                say(f'fault {i}: {o} -> {w}, in the file {base[side + po].get(o)}')
        if 'caught' in name or 'build of' in name:
            say(f'fault {i}: its description contains a word the program looks for')
        n += 1
    for k in range(91):
        if fo['FAULTS'][k][1] != fn['FAULTS'][k][1] or fo['FAULTS'][k][4] != fn['FAULTS'][k][4]:
            say(f'fault {k} of run_faults.py: group or description changed')
    return n


def patched():
    """what patches.py builds from the old benches and from the new ones: the same programs"""
    o, w = module(OLD, S + 'tests/patches.py'), module(NEW, S + 'tests/patches.py')
    for lst, files in (('BENCH', 0), ('MEMORY', 1), ('DIRECT', 2), ('CORES_HR', 3), ('CORES_TOP_HR', 4), ('CORES_HR+CORES_SHELL', 3)):
        a, b = [(X + x, X + y) for x, y in (('banco/banco.cpp', 'bench/bench.cpp'), ('banco/memoria.h', 'bench/memory.h'), ('banco/dirette.h', 'bench/direct.h'),
                                           ('banco/vera.cpp', 'bench/real_cores.cpp'), ('banco/vera_top.sv', 'bench/real_cores_top.sv'))][files]
        p, q = [x for k in lst.split('+') for x in o[k]], [x for k in lst.split('+') for x in w[k]]
        x, y = once(a, read(OLD, a), p), once(b, read(NEW, b), q)
        compare(a, tokens(a, x), tokens(b, without_seed_name(y) if files == 0 else y), tag=' after ' + lst)


# ---- the traps of the plan
def strings(root, f):
    return [t[1:-1] for k, t in lex.lex(f, read(root, f)) if k == 'text']


def constants(root, f):
    return [x.value for x in ast.walk(ast.parse(read(root, f))) if isinstance(x, ast.Constant) and isinstance(x.value, str)]


def value(root, f, name):
    for x in ast.parse(read(root, f)).body:
        if isinstance(x, ast.Assign) and getattr(x.targets[0], 'id', '') == name:
            return ast.literal_eval(x.value)
    raise KeyError(name)


def methods(root, f, cls):
    c = next(x for x in ast.walk(ast.parse(read(root, f))) if isinstance(x, ast.ClassDef) and x.name == cls)
    return {x.name: [y.arg for y in x.args.args] for x in c.body if isinstance(x, ast.FunctionDef)}


def traps():
    rc, vp = X + 'bench/real_cores.py', X + 'banco/vera.py'
    text = read(NEW, rc)
    for s in ("random.Random(f'vera {seed}')", "random.Random(f'scambio {seed}')", "random.Random(f'F {seed}')"):                                                  # 1
        if text.count(s) != 1:
            say('trap 1:', s)
    runs_o, runs_n = value(OLD, X + 'prove.py', 'CASO') + value(OLD, X + 'guasti.py', 'PROVE'), value(NEW, X + 'all_tests.py', 'RANDOM') + value(NEW, X + 'faults.py', 'TESTS')     # 2
    before = dict(re.findall(r'\{"(\w+)", "(\w+)"\}', re.search(r'before\{(.*)\};', read(NEW, X + 'bench/bench.cpp'))[1]))
    fam = {}
    if len(runs_o) != len(runs_n):
        say('trap 2: different lists of runs')
    for a, b in zip(runs_o, runs_n):
        if (a[0], *a[2:]) != (b[0], *b[2:]) or fam.setdefault(b[1], a[1]) != a[1]:
            say('trap 2:', a, b)
        if b[1] != 'direct' and before.get(b[1]) != a[1]:
            say('trap 2: the seed of', b, 'is not that of', a)
    if set(before) != set(fam) - {'direct'}:
        say('trap 2: families', before, fam)
    known = set(strings(NEW, X + 'bench/bench.cpp'))                                                                                                      # 5
    for b in set(fam) - {'random'}:
        if sum(s == b for s in strings(NEW, X + 'bench/bench.cpp')) < 2 and b != 'direct':       # once in seed_name, once where it is recognised
            say('trap 5: bench.cpp does not know the family', b)
    if 'direct' not in known or 'duration' not in known:
        say('trap 5: direct, duration')
    real_o, real_n = value(OLD, X + 'prove.py', 'VERE'), value(NEW, X + 'all_tests.py', 'REAL')
    group = {b[0]: a[0] for a, b in zip(real_o, real_n)}
    if [x[1] for x in real_o] != [x[1] for x in real_n]:
        say('trap 5: REAL')

    def cases(root, f, fn):
        d = next(x for x in ast.parse(read(root, f)).body if isinstance(x, ast.FunctionDef) and x.name == fn)
        return [(x.test.comparators[0].value, re.search(r'caso_\w+', ast.unparse(x.body[0]))[0]) for x in d.body if isinstance(x, ast.If)]
    co, cn = cases(OLD, vp, 'caso'), cases(NEW, rc, 'run_case')
    if [(group.get(a), b) for a, b in cn] != co or len(co) != 5 or set(group) != {a for a, _b in cn} | {'inputs', 'no rst'}:
        say('trap 5:', co, cn, group)
    asked = {x.args[0].value for x in ast.walk(ast.parse(read(NEW, S + 'tests/cores.py'))) if isinstance(x, ast.Call) and getattr(x.func, 'attr', '') == 'run_case' and isinstance(x.args[0], ast.Constant)}
    asked |= {x.comparators[0].value for f in (S + 'tests/cores.py', X + 'all_tests.py') for x in ast.walk(ast.parse(read(NEW, f)))
              if isinstance(x, ast.Compare) and isinstance(x.comparators[0], ast.Constant) and getattr(x.left, 'id', '') in ('group', 'q')}
    if asked != {'crashes', 'no rst'}:
        say('trap 5: groups named by cores.py and all_tests.py', asked)
    cores = read(NEW, S + 'tests/cores.py')                                                                                                               # 4
    top = {t.id for x in ast.parse(text).body if isinstance(x, ast.Assign) for y in x.targets for t in ast.walk(y) if isinstance(t, ast.Name)}
    top |= {x.name for x in ast.parse(text).body if isinstance(x, (ast.FunctionDef, ast.ClassDef))} | {(y.asname or y.name) for x in ast.parse(text).body if isinstance(x, (ast.Import, ast.ImportFrom)) for y in x.names}
    for who, src in (('cores.py', cores), ('all_tests.py', read(NEW, X + 'all_tests.py'))):
        for n in set(re.findall(r'\breal_cores\.(\w+)', src)) - {'py', 'cpp'}:
            if n not in top:
                say(f'trap 4: {who} uses real_cores.{n}, that is not there')
    tests = read(NEW, S + 'run_tests.py')
    top = set(re.findall(r'(?m)^(\w+) = ', read(NEW, X + 'all_tests.py')))
    for n in set(re.findall(r'\ball_tests\.(\w+)', tests)) - {'py'}:
        if n not in top:
            say(f'trap 4: run_tests.py uses all_tests.{n}, that is not there')
    if 'real_cores.library = library' not in cores or 'prove4.macchina = machine' not in text:                                                              # 4, 9
        say('trap 4, 9')
    names = ast.literal_eval(re.search(r'names = (\{.*?\})', tests)[1])
    if set(names) != set(group) - {'no rst'}:
        say('trap 5: names of run_tests.py')
    printed = [x for x in strings(NEW, X + 'bench/bench.cpp') + strings(NEW, X + 'bench/duration.h') if '%' in x]                                       # 6
    fill = lambda s: re.sub(r'%-?\d*(?:\.\d)?(?:ll|l)?[a-z]', lambda m: 'duration of 8 FPGAs' if m[0].endswith('s') else '7', s).replace('\\n', '')
    for f in (tests, read(NEW, X + 'all_tests.py')):
        rx = re.search(r"re\.search\(r'(.*?rereads)'", f)[1]
        if not any(re.search(rx, fill(x)) for x in printed):
            say('trap 6: nobody prints', rx)
    rx = re.search(r"re\.match\(r'(.*?)', y\)", tests)[1]
    if not any(re.match(rx, fill(x)) for x in printed):
        say('trap 6: nobody prints', rx)
    for f in ('bench/bench.cpp', 'bench/real_cores.cpp', 'bench/memory.h', 'bench/real_cores.py', 'bench/direct.h', 'bench/duration.h'):
        for s in strings(NEW, X + f) if not f.endswith('.py') else constants(NEW, X + f):
            for w in ('xs_', 'OCL', 'bus master', 'config', 'in flight', 'build of', 'caught') + (('link',) if ':' not in s else ()):                          # 6, 7, 13
                if w in s and len(s) < 200 and not re.search(r'fnxs_\w+\.(svh?|h)$', s):
                    say(f'trap 6, 7, 13: {f} says {w!r}: {s}')
    fpga = [[s for s in strings(r, X + f) if 'FPGA' in s] for r, f in ((OLD, 'banco/durata.h'), (NEW, 'bench/duration.h'))]
    if len(fpga[0]) != len(fpga[1]):
        say('trap 13: the lines of duration with FPGA', fpga)
    if 'MALE' in tests + cores or not any(s.startswith('FAIL') for s in strings(NEW, X + 'bench/bench.cpp')):
        say('trap 13: FAIL')
    if any('FAIL' in s for s in strings(OLD, X + 'banco/banco.cpp')):
        say('trap 13: FAIL was already there')
    a, b = methods(OLD, vp, 'Macchina'), methods(NEW, rc, 'Machine')                                                                                      # 8
    if list(a) != [x if x != '_prepare' else '_parte' for x in b]:
        say('trap 8:', list(a), list(b))
    for m in a:
        if m not in ('_parte', '__init__') and a[m] != b[m]:
            say('trap 8:', m, a[m], b[m])
    for k in ('programmi', 'saltati', 'cicli', 'lotti'):                                                                                                  # 10
        for f in (tests, read(NEW, X + 'all_tests.py')):
            if f"c.get('{k}', 0)" not in f:
                say('trap 10:', k)
    if 'dict(cicli=' not in text or ', lotti=' not in text or ', rereads=' not in text or ', pause=0)' not in text or 'riletture' in text + tests:
        say('trap 10: conti')
    for f in (tests, read(NEW, X + 'all_tests.py')):
        if "x.startswith('coppie_da_')" not in f:                                                                                                         # 11
            say('trap 11')
    api = re.findall(r'\b(v_\w+)\(', read(NEW, X + 'bench/real_cores.cpp').split('extern "C"')[1])                                                        # the names Python looks for
    if set(api) != set(re.findall(r"'(v_\w+)':", text)) or len(set(api)) != 15:
        say('the functions of real_cores.cpp and FUNCTIONS', api)
    for f in (cores, text, tests):
        for x in re.findall(r"'(fnxs_\w+\.svh?)'", f):
            if not os.path.exists(os.path.join(NEW, X, 'rtl', x)):
                say('no file', x)
    mine = {os.path.basename(b)[:-3] for _a, b in PYTHON if b.startswith(X)} & {os.path.basename(b)[:-3] for _a, b in PYTHON if b.startswith(S)}          # 14
    if mine:
        say('trap 14:', mine)
    for f in [b for _a, b in CODE + PYTHON] + [X + 'build.sh', X + 'yosys_area.sh']:                                                                      # the environment
        if 'FNXS_CARTELLA' in read(NEW, f):
            say(f, 'FNXS_CARTELLA')


def self_test(old, new):
    """an old name put back, one name at a time, one place at a time"""
    done, missed, left = 0, 0, []
    for f in old:
        at = collections.defaultdict(list)
        for i, (x, y) in enumerate(zip(old[f], new[f])):
            if x[1] == 'name' and x[2] != y[2]:
                at[x[2]].append(i)
        for name, places in at.items():
            if name in SPLIT.get((f, name), ()):       # one of the few names that also stay as they are in this file: only the compiler sees them
                left.append(f'{name} in {os.path.basename(f)}')
                continue
            i = places[len(places) // 2]
            t = list(new[f])
            t[i] = (*t[i][:2], name)
            seen = []
            m = compare(f, old[f], t, seen.append)
            seen += [o for o, n in m.items() if o in n and f'{f} {o}' not in UNCHANGED]
            done += 1
            if not seen:
                missed += 1
                say(f'self-test: {name} put back in {f} is not seen')
    return done, missed, left


def self_test_python(texts, maps):
    """the same on the Python files: the tree is compared again each time"""
    done, missed, left = 0, 0, []
    for f, (x, y) in texts.items():
        pieces, names = lex.lex('x.py', y), maps[f][0]
        for o, ns in names.items():
            for n in ns - {o}:
                at = [i for i, (k, t) in enumerate(pieces) if k == 'name' and t == n]
                if o in ns or (f, n) in MERGE or not at:       # the same name is also something else in this file: an old name put back is not defined there, and Python says so
                    left.append(f'{o} in {os.path.basename(f)}')
                    continue
                i = at[len(at) // 2]
                before, texts_before = len(problems), set(CHANGED)
                got = tree(f, x, ''.join(t for _k, t in pieces[:i]) + o + ''.join(t for _k, t in pieces[i + 1:]))[0]
                seen = len(problems) > before or any(a in b and f'{f} {a}' not in UNCHANGED for a, b in got.items())
                del problems[before:]
                CHANGED.clear(), CHANGED.update(texts_before)
                done += 1
                if not seen:
                    missed += 1
                    say(f'self-test: {o} put back in {f} is not seen')
    return done, missed, left


def main():
    global UNCHANGED
    p = os.path.join(HERE, 'unchanged.txt')
    old, new, maps = code()
    texts = {}
    pm = python(texts)
    same = sorted(f'{f} {o}' for f, m in [*maps.items(), *((f, x[0]) for f, x in pm.items())] for o, n in m.items() if o in n)
    if '--unchanged' in sys.argv:
        open(p, 'w').write('\n'.join(same) + '\n')
    UNCHANGED = set(open(p).read().split('\n'))
    for o in same:
        if o not in UNCHANGED:
            say('a name that stays and is not in unchanged.txt:', o)
    scripts()
    p = os.path.join(HERE, 'changed_texts.txt')
    if '--unchanged' in sys.argv:
        open(p, 'w', encoding='utf-8').write('\n'.join(sorted(repr(x) for x in CHANGED)) + '\n')
    known = {ast.literal_eval(x) for x in open(p, encoding='utf-8').read().splitlines()}
    for x in sorted(CHANGED ^ known):
        say('a text that is not in changed_texts.txt:' if x in CHANGED else 'a text of changed_texts.txt that is no longer there:', x)
    n = faults({f: m for f, m in maps.items()})
    patched()
    traps()
    done, missed, left = (a + b for a, b in zip(self_test(old, new), self_test_python(texts, pm)))
    print('\n'.join(problems))
    print(f'{len(CODE)} source files, {sum(map(len, old.values()))} pieces, {len({o for m in maps.values() for o in m})} names; {len(PYTHON)} Python files; {n} faults; 6 patched benches; '
          f'{done} old names put back, {missed} not seen, {len(left)} not tried ({", ".join(left)}); {len(problems)} problems')
    return bool(problems)


if __name__ == '__main__':
    raise SystemExit(main())
