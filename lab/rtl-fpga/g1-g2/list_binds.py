"""U4 (PIANO-v4, phase 5): the assertions that a bench binds to a chip, before the chip becomes a wrapper (genera.py).
A `bind` works with the wrapper as with the chip if it is on the top module of the chip and everything it reads is a port of it.
What is inside the chip is not in the simulator any more. This program reads Verilator's tree of the chip with its bench, writes
every bind with its assertions in a list, KEPT or REMOVED with the reason, and writes a copy of the bench files without the
removed ones. A read or a write of the bench inside the chip that is not in a bind (`dut.r`) is in the list as STILL THERE: the
wrapper does not build with it, and it is not taken away. Assertions written in the chip itself: see the report of genera.py.

Usage: venv/bin/python -I list_binds.py --top TOP --chip FILE... --bench FILE... [--bench-top tb] [--wrapper guscio_TOP.sv] -o DIR
       [-- Verilator options]
Writes DIR/binds.txt and, for each bench file with a removed bind, DIR/<the same name>. Exit 1 if a bind cannot be taken away, or if the copy
does not build with the wrapper."""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, '..', 'fase1', 'banco')]
import verilator as V  # noqa: E402

HIDDEN = re.compile(r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\\n])*"', re.S)
ASSERTION = re.compile(r'(?:\b([A-Za-z_][\w$]*)\s*:\s*)?\b(assert|assume|cover|restrict)\b(\s+(?:property|sequence|final))?')

KEYWORDS = set('signed unsigned logic bit reg wire byte int integer shortint longint real type if else posedge negedge edge or and not iff inside '
               'default null void'.split())


class BindError(Exception):
    pass


def children(n):
    for v in n.values():
        for x in v if isinstance(v, list) else [v]:
            if isinstance(x, dict):
                yield x


def inside(n):
    todo = [n]
    while todo:
        x = todo.pop()
        yield x
        todo += list(children(x))


def plain(text):
    """the text with comments and strings blanked, same length and lines. The files are read as latin-1: one character for each byte,
    as Verilator counts the columns"""
    return HIDDEN.sub(lambda m: re.sub(r'[^\n]', ' ', m.group(0)), text)


def expand(files, options):
    """-> (the text after the macros, without comments and strings; for each line of it, the file and the line in the source)"""
    r = subprocess.run([V._verilator(), '-E', '--timing', '--assert', '-Wno-fatal', *options, *files], capture_output=True, text=True, errors='surrogateescape')
    if r.returncode:
        raise BindError('Verilator does not read the bench: ' + ' '.join(r.stderr.split('\n')[:3])[:400])
    places, clean, f, line = [], [], '', 0
    for x in r.stdout.split('\n'):
        m = re.match(r'\s*`line\s+(\d+)\s+"(.*?)"', x)
        if m:
            f, line, x = os.path.realpath(m.group(2)), int(m.group(1)) - 1, ''
        else:
            line += 1
        places.append((f, line))
        clean.append(x)
    return plain('\n'.join(clean)), places


class Bench:
    """the tree of chip and bench"""
    def __init__(self, top, chip, bench, bench_top, options):
        with tempfile.TemporaryDirectory(prefix='fnx_binds_') as d:
            r = subprocess.run([V._verilator(), '--json-only', '--timing', '--assert', '-Wno-fatal', '-Wno-lint', '-Wno-style', '-Wno-MODDUP',
                                '--top-module', bench_top, '-Mdir', d, *options, *chip, *bench], capture_output=True, text=True)
            if r.returncode:
                raise BindError('Verilator does not read it: ' +
                                ' '.join(x for x in r.stderr.split('\n') if x.startswith('%Error'))[:600])
            with open(os.path.join(d, f'V{bench_top}.tree.json')) as fh:
                self.tree = json.load(fh)
            with open(os.path.join(d, f'V{bench_top}.tree.meta.json')) as fh:
                files = json.load(fh)['files']
            self.files = {k: x['realpath'] for k, x in files.items()}
            # what `__FILE__ can be in the tree, the longest first
            self.paths = sorted({x[k] for x in files.values() for k in ('filename', 'realpath') if '/' in x[k]}, key=len, reverse=True)
        # the names as the text has them: in the tree `a__b` is `a___05Fb`, and each instance of `a [1:0]` is `a__BRA__0__KET__`
        for x in inside(self.tree):
            for k in {'origName', 'modName'} & x.keys():
                one = re.sub(r'__BRA__-?\d+__KET__$', '', x[k]) if x.get('type') == 'CELL' else x[k]
                x[k] = re.sub(r'__0([0-9a-fA-F]{2})', lambda m: chr(int(m.group(1), 16)), one) if one else one
        self.chip_files = {os.path.realpath(x) for x in chip}
        self.modules = {n['addr']: n for n in inside(self.tree) if n.get('type') in ('MODULE', 'IFACE', 'PROGRAM', 'PACKAGE', 'CLASS')}
        self.tops = [n for n in self.modules.values() if n.get('origName') == top and n['type'] == 'MODULE']
        if not self.tops:
            raise BindError(f'the bench has no instance of {top}')
        # the modules of the chip: from the top one, without the instances that a bind of the bench has added
        text, places = expand([*chip, *bench], options)
        # Verilator finds some files by itself (-y): after the others, with their macros
        more = {f for f in map(os.path.realpath, self.files.values()) if os.path.isfile(f) and not os.path.basename(f).startswith('verilated_std')}
        more -= {f for f, _n in places}
        if more:
            try:
                text, places = expand([*chip, *bench, *sorted(more)], options)
            except BindError:
                pass            # `in_bind` looks at their text without the macros
        self.sources, self.expansion = {}, {}
        left = False        # a macro that is still in the text, up to the `;` after it: its lines say nothing
        for x, at in zip(text.split('\n'), places):
            left = left or '`' in x
            if at[0] not in self.chip_files and not left:
                self.expansion.setdefault(at, []).append(x)
            if ';' in x:
                left = '`' in x[x.rfind(';'):]
        self.statements = {}        # the `bind` statements after the macros, by the lines of the source where they are
        for x in re.finditer(r'\bbind\b[^;]*;', text):
            first = text.count('\n', 0, x.start())
            for n in range(first, first + x.group(0).count('\n') + 1):
                self.statements.setdefault(places[n], []).append(x.group(0))
        self.chip, self.binds, todo = {}, {}, list(self.tops)
        while todo:
            m = todo.pop()
            if m['addr'] in self.chip:
                continue
            self.chip[m['addr']] = m
            for c in inside(m):
                if c.get('type') == 'CELL':
                    if self.place(c)[0] in self.chip_files or not self.in_bind(m, c):
                        if c.get('modp') in self.modules:
                            todo.append(self.modules[c['modp']])
                    else:
                        self.binds.setdefault(c['loc'], []).append((m, c))
        # the names of the packages and of the text outside the modules: the bench has them with the wrapper too
        self.outside = set()
        for f in {os.path.realpath(x) for x in self.files.values() if os.path.isfile(x)}:
            t = plain(open(f, encoding='latin-1').read())
            for x in re.finditer(r'\bpackage\b.*?\bendpackage\b', t, re.S):
                self.outside |= set(re.findall(r'[A-Za-z_][\w$]*', x.group(0)))
            for kind in ('package', 'module', 'interface', 'program', 'class'):
                t = re.sub(rf'\b{kind}\b.*?\bend{kind}\b', ' ', t, flags=re.S)
            t = re.sub(r'\bbind\b[^;]*;', ' ', t)
            self.outside |= set(re.findall(r'[A-Za-z_][\w$]*', t))
        self.owner = {v['addr']: (m, v) for m in self.modules.values() for v in inside(m) if v.get('type') in ('VAR', 'FUNC', 'TASK', 'CELL')}

    def place(self, n):
        f, start, _end = n['loc'].split(',')
        line, column = start.split(':')
        return os.path.realpath(self.files[f]), int(line), int(column)

    def source(self, f):
        """-> (the lines of the file without comments and strings, the lines where a module ends)"""
        if f not in self.sources:
            text = plain(open(f, encoding='latin-1').read())
            ends = [text.count('\n', 0, x.start()) + 1 for x in re.finditer(r'\bend(?:module|interface|program)\b', text)]
            self.sources[f] = text.split('\n'), ends
        return self.sources[f]

    def in_bind(self, m, cell):
        """the instance in the module m is of a `bind`. The text after the macros says it, if the instance is there. If not (a file that is
        read in another order has other macros) it is of the chip only between the start and the end of m. In doubt it is a bind, and
        `statement` looks for it in the file, and stops if it is not there"""
        f, line, _column = self.place(cell)
        if any(cell['origName'] in x for x in self.statements.get((f, line), ())):
            return True
        word = re.compile(rf'(?<![\w$]){re.escape(cell["origName"])}(?![\w$])')
        if any(word.search(x) for x in self.expansion.get((f, line), ())):
            return False
        lines, ends = self.source(f)
        g, first, _c = self.place(m)
        end = next((x for x in ends if x >= first), 0) if g == f else 0
        if first <= line < end or line == end and not re.search(r'\bbind\b', lines[line - 1]):
            return False
        return True

    def after_macros(self, f, line, name):
        """the text after the macros of the `bind` statement of that line that adds the instance `name` and no other, '' if it is not clear"""
        def has(n, text):
            return re.search(rf'(?<![\w$]){re.escape(n)}\s*[\[(]', text)
        got = {x for x in self.statements.get((f, line), ()) if has(name, x)}
        x = got.pop() if len(got) == 1 else '`'
        others = {c['origName'] for y in self.binds.values() for _m, c in y} - {name}
        return '' if '`' in x or any(has(n, x) for n in others) else x

    def name(self, cell):
        """the name of its module in the text: `sized`, not `sized__W8`"""
        return (self.modules.get(cell.get('modp')) or {}).get('origName') or cell.get('modName')

    def below(self, cells):
        """the modules that the instances add: a bind in a module with more sizes adds one for each size"""
        got, todo = {}, [c.get('modp') for c in cells]
        while todo:
            m = self.modules.get(todo.pop())
            if m and m['addr'] not in got:
                got[m['addr']] = m
                todo += [c.get('modp') for c in inside(m) if c.get('type') == 'CELL']
        return got

    def assertions(self, n):
        """{(file, line)} of the assertions in the tree under n. A `cover` is not in the tree"""
        return {self.place(x)[:2] for x in inside(n) if x.get('type') == 'TEXT' and 'ASSERT_CTL_ON' in x.get('text', '')}

    def asserted(self, m, text):
        """[(kind, label, file, line)] of the module m: the ones of its text (`expanded`), and the ones that only the tree has"""
        got = list(text.get(m['origName'], ()))
        lines = {x[2:] for x in got}
        got += [('assertion', '(only in the tree of Verilator)', *x) for x in sorted(self.assertions(m) - lines)]
        if m['origName'] not in text:
            got.append(('NOT FOUND:', f'the text of {m["origName"]}, its `cover` are not in this list,', *self.place(m)[:2]))
        return got

    def reads_added(self, cells, gone, names, texts):
        """what the instances read in the modules `gone`, that binds taken away have added: without them the name can reach something else.
        names: of the instances taken away; of `k.LIMIT`, a parameter, the tree has only the value.
        texts: of the modules, after the macros"""
        mine = self.below(cells)
        for b in mine.values():
            if b['type'] not in ('PACKAGE', 'CLASS'):
                for x in re.finditer(r'(?<![\w$])([A-Za-z_][\w$]*)\s*\.\s*(?=([A-Za-z_][\w$]*))', texts.get(b['origName'], '')):
                    if x.group(1) in names:
                        return f'{b["origName"]} reads {x.group(1)}.{x.group(2)}, which a bind taken away may have added'
            for x in inside(b):
                if x.get('type') in ('VARXREF', 'FUNCREF', 'TASKREF'):
                    m = self.owner.get(x.get('varp') or x.get('taskp') or x.get('ftaskp'), (None, None))[0]
                    if m and m['addr'] in gone and m['addr'] not in mine:
                        return f'{b["origName"]} reads {x.get("dotted")}.{x.get("name")}, which a bind taken away may have added'
        return ''

    def in_chip(self, n):
        """for a hierarchical name: what it reaches, if it is in the chip and not a port of its top module"""
        x = n.get('varp') or n.get('taskp') or n.get('ftaskp')
        if x not in self.owner:
            return f'{n.get("dotted")}.{n.get("name")}, not found' if n.get('dotted') else None
        m, v = self.owner[x]
        if m['addr'] not in self.chip or m['origName'] == self.tops[0]['origName'] and v.get('varType') == 'PORT':
            return None
        # an instance that a bind has added, and what is in it, is not the chip (`vif = dut.i`: the variable of the interface is in the chip)
        if v.get('varType') == 'IFACEREF' and any(b is m and c['name'] == v.get('name') for x in self.binds.values() for b, c in x):
            return None
        return f'{n.get("dotted")}.{n.get("name")}'

    def why_removed(self, m, cell):
        reads = [x for p in cell.get('pinsp', []) for x in inside(p) if x.get('type') in ('VARREF', 'VARXREF', 'FUNCREF', 'METHODCALL')]
        # with the wrapper that module is not there, and Verilator says nothing
        got = [] if m['origName'] == self.tops[0]['origName'] else [f'it is on {m["origName"]}, inside the chip']
        for x in reads:
            v = self.owner.get(x.get('varp'), (None, {}))[1]
            port = m['origName'] == self.tops[0]['origName'] and x['type'] == 'VARREF' and v.get('varType') == 'PORT'
            if not port:
                got.append(f'it is connected to {x["dotted"]}.{x.get("name")}, which is not a port of the chip' if
                           x.get('dotted') and self.owner.get(x.get('varp'), ({'addr': ''},))[0]['addr'] not in self.chip else
                           f'it is connected to {m["origName"]}.{x.get("name")}, inside the chip')
        for b in self.below([cell]).values():
            got += [f'{b["origName"]} reads {w}, inside the chip' for x in inside(b) if x.get('type') in ('VARXREF', 'FUNCREF', 'TASKREF')
                    for w in [self.in_chip(x)] if w]
        return '; '.join(dict.fromkeys(got))

    def constants_read(self, m, cell, text, instances):
        """the constants, types and functions of the chip module m that the text of a bind names: the tree has only their value.
        `.X` names what a port or a parameter of the bound module is called, `.*` what its ports are.
        instances: the names of all the ones that this statement adds"""
        inner, todo = self.labels(m), list(children(m))
        while todo:
            x = todo.pop()
            t = x.get('type')
            if t in ('VAR', 'TYPEDEF', 'FUNC', 'TASK', 'ENUMITEM', 'GENBLOCK') and x.get('varType') not in ('PORT', 'GPARAM'):
                inner.add(x.get('origName') or x.get('name'))
            if t not in ('FUNC', 'TASK', 'CELL', 'GENBLOCK'):
                todo += list(children(x))
        body = plain(text)
        name = (self.modules.get(cell.get('modp')) or {}).get('origName') or cell['origName']
        body = body[re.compile(rf'\b{re.escape(name)}\b').search(body, body.index('bind') + 4).start():]     # after what the bind is on
        words, body = set(re.findall(r'\\(\S+)', body)), re.sub(r'\\\S+', '', body)       # the escaped names
        words |= {w for w in re.findall(r"(?<![\w$.`'])(?<!::)[A-Za-z_][\w$]*(?![\w$])(?!\s*::)", body)} | set(re.findall(r'\.([A-Za-z_][\w$]*)(?!\s*[\w$(])', body))
        if re.search(r'\.\*', body):
            bound = self.modules.get(cell.get('modp'), {})
            ports = {x.get('origName') for x in children(bound) if x.get('varType') == 'PORT'} if bound else set()
            words |= ports - set(re.findall(r'\.([A-Za-z_][\w$]*)\s*\(', body)) if len(instances) == 1 else ports      # (.*, .x(q))
        words -= {*instances, name}
        got = [f'it names {m["origName"]}.{w}, a constant inside the chip' for w in sorted(words & inner)]
        # what is left must be a port, a parameter, or a name of a package or of the bench outside the modules
        known = {x.get('origName') or x.get('name') for x in children(m) if x.get('varType') in ('PORT', 'GPARAM')} | self.outside | KEYWORDS
        got += [f'it names {w}, which is not a port of {m["origName"]}' for w in sorted(words - inner - known)]
        return '; '.join(got)

    def labels(self, m):
        """the names of the enums declared in the text of the module m: in the tree they are not under the module"""
        f, line, column = self.place(m)
        text = plain(open(f, encoding='latin-1').read())
        at = sum(len(x) + 1 for x in text.split('\n')[:line - 1]) + column - 1
        end = re.compile(r'\bend(?:module|interface|program)\b').search(text, at)
        last = text.count('\n', 0, end.start()) + 1 if end else 1 << 30
        return {x.get('origName') or x.get('name') for x in inside(self.tree) if x.get('type') == 'ENUMITEM'
                for g, n, _c in [self.place(x)] if g == f and line <= n <= last}

    def own(self):
        """-> (what the bench is made of, instance by instance, without the chip, the places in the text and what is empty;
        its packages, functions, tasks and classes, one by one: Verilator drops the ones that nobody uses)"""
        apart, used = ('FUNC', 'TASK', 'CLASS'), set()

        def name(x):        # without the folder of `__FILE__ (every `uvm_info has it) and the numbers of the names of Verilator
            x = re.sub(r'\b(__V\w*?)(?:_h[0-9a-f]+)?(?:__\d+)+(?=__|\b)', r'\1', x or '')
            for f in self.paths if '/' in x else ():
                x = x.replace(f, os.path.basename(f))
            return x

        def shape(n, path):
            got, todo = [], [n]             # an opening with what the node is, its nodes, and a closing (None)
            while todo:
                x = todo.pop()
                if x is None:
                    if got[-1] and got[-1][0] in ('GENBLOCK', 'BEGIN'):
                        got.pop()
                    else:
                        got.append(None)
                elif x.get('type') == 'CELL' and x['name'].startswith('__VdummyInstOf'):
                    pass        # of Verilator, for an interface with no instance
                elif x.get('type') == 'STMTEXPR' and any(y.get('name') in ('set_randmode', 'write_var') for y in children(x)) or \
                        x.get('name') == '__Vconstraint_init':
                    pass        # of Verilator, in the classes: it depends on what the whole bench does with random variables
                elif x is not n and x.get('type') in apart:
                    later.append((x, f'{path}.{name(x.get("name"))}'))
                else:
                    got.append((x.get('type'), name(x.get('name')), x.get('edgeType')))
                    below = self.modules.get(x.get('modp')) if x.get('type') == 'CELL' else None
                    todo += [None, *children(x), *([below] if below and below['addr'] not in self.chip else [])]
            return path, tuple(got)
        later, roots = [], []
        for m in self.modules.values():
            if m['type'] in ('CLASS', 'PACKAGE') and m['origName'] != '__Vconstpool':
                later.append((m, m['name']))
            elif m.get('level') == 1:
                roots.append(shape(m, m['name']))
        while later:
            used.add(shape(*later.pop()))
        return roots, used

    def still_there(self):
        """the hierarchical names of the bench into the chip that are not in what a bind adds"""
        bound = {a for x in self.binds.values() for _m, c in x for a in self.below([c])}
        got = {}
        for a, m in self.modules.items():
            if a not in self.chip and a not in bound:
                for x in inside(m):
                    if x.get('type') in ('VARXREF', 'FUNCREF', 'TASKREF'):
                        w = self.in_chip(x)
                        if w:
                            got.setdefault(self.place(x), w)
        return sorted(got.items())


def expanded(files, options):
    """-> ({module: [(kind, label, file, line)]}, {module: text}): the assertions of every module, in the text after the macros, with the
    place in the source, and that text"""
    t, places = expand(files, options)
    t, got = re.sub(r'\bvirtual\s+interface\b', lambda x: re.sub(r'\S', ' ', x.group(0)), t), {}
    texts = {}
    for m in re.finditer(r'\b(?:macro)?(module|interface|program|checker)\s+(?:automatic\s+|static\s+)?(\\\S+|[A-Za-z_][\w$]*)', t):
        end = re.compile(rf'\bend{m.group(1)}\b').search(t, m.end())
        name = m.group(2).removeprefix('\\')
        if name == 'class':         # interface class
            continue
        got.setdefault(name, [])
        texts[name] = texts.get(name, '') + t[m.end():end.start() if end else len(t)]
        for x in ASSERTION.finditer(t, m.end(), end.start() if end else len(t)):
            got[name].append((x.group(2) + (' property' if (x.group(3) or '').strip() == 'property' else ''), x.group(1) or '(no name)',
                                                   *places[t.count('\n', 0, x.start(2))]))
    return got, texts


OR = '. If it is an instance of the chip, give the file of the module that contains it to --chip'


def statement(text, line, column, name):
    """-> (start, end) of the `bind ... ;` with the instance `name` at that place"""
    t = plain(text)
    at = sum(len(x) + 1 for x in t.split('\n')[:line - 1]) + column - 1
    if not t.startswith((name, '\\' + name), at):
        raise BindError(f'line {line}: the bind of {name} comes from a macro (or its line starts with a comment or has letters with accents), take it away by hand' + OR)
    start = max((m.start() for m in re.finditer(r'(?<![\w$`])bind\b', t[:at])), default=-1)
    end = t.find(';', at)
    if start < 0 or ';' in t[start:at] or end < 0 or '`' in t[start:end]:
        raise BindError(f'line {line}: the bind of {name} is not a plain `bind ... ;`, take it away by hand' + OR)
    return start, end + 1


def same_statement(bench, f, text, where):
    """the names of the instances of the `bind` at that place: `bind chip check a(...), b(...);` adds two"""
    got = set()
    for x in bench.binds.values():
        file, line, column = bench.place(x[0][1])
        try:
            if file == f and statement(text, line, column, x[0][1]['origName']) == where:
                got.add(x[0][1]['origName'])
        except BindError:       # another one, in a macro
            pass
    return got


def run(top, chip, files, bench_top, options, out, wrapper=()):
    """-> the lines of the list. wrapper: the files of genera.py; the copy of the bench is then read with them, and each error is in
    the list: what this program does not know (`$bits(dut.r)`: the tree has only a number) cannot be lost"""
    try:
        bench = Bench(top, chip, files, bench_top, options)
    except BindError as e:
        raise BindError(f'the chip with its bench: {e}') from None
    texts, rows, cut = {}, [], {}
    for loc in bench.binds:
        m, cell = bench.binds[loc][0]
        f, line, column = bench.place(cell)
        why = '; '.join(dict.fromkeys(w for w in (bench.why_removed(*x) for x in bench.binds[loc]) if w))
        if not why and m['addr'] in {x['addr'] for x in bench.tops}:
            if f not in texts:
                texts[f] = open(f, encoding='latin-1').read()
            try:
                start, end = statement(texts[f], line, column, cell['origName'])
                text, names = texts[f][start:end], same_statement(bench, f, texts[f], (start, end))
            except BindError:           # there is a macro in it: a bind that stays needs only its text, not its place in the file
                text, names = bench.after_macros(f, line, cell['origName']), {cell['origName']}
                if not text or {c['origName'] for _m, c in bench.binds[loc]} != names:      # a file included twice, with other macros
                    raise
            why = bench.constants_read(m, cell, text, names)
        rows.append([f, line, column, m['origName'], cell, why, [c for _m, c in bench.binds[loc]]])
    for r in rows:
        if r[0] not in texts:
            texts[r[0]] = open(r[0], encoding='latin-1').read()
    written, words = expanded([*chip, *files], options)
    others = {bench.place(x)[0] for r in rows for x in bench.below(r[6]).values() if x['type'] not in ('PACKAGE', 'CLASS') and x['origName'] not in written}
    if others:          # after the others, as Verilator reads them: with their macros
        try:
            written, words = expanded([*chip, *files, *sorted(others)], options)
        except BindError:
            pass        # the assertions come from the tree, with a message (`asserted`)
    more = True
    while more:         # taking one away can take others with it
        more, gone = False, {a for r in rows if r[5] for a in bench.below(r[6]) if bench.modules[a]['type'] not in ('PACKAGE', 'CLASS')}
        for f, line, column, _m, cell, why, _cells in rows:
            if why:
                cut.setdefault(f, set()).add(statement(texts[f], line, column, cell['origName']))
        for r in rows:
            f, line, column, _m, cell, why, cells = r
            if why:
                continue
            r[5] = bench.reads_added(cells, gone, {x[4]['origName'] for x in rows if x[5]} - {cell['origName']}, words)
            if not r[5] and f in cut:       # one statement can add more instances: they go away together
                try:
                    same = statement(texts[f], line, column, cell['origName']) in cut[f]
                except BindError:
                    same = False
                r[5] = 'it is in the same statement as a bind that reads inside the chip' if same else ''
            more |= bool(r[5])
    os.makedirs(out, exist_ok=True)
    if os.listdir(out):     # a file of another run would be found by the `include of this one
        raise BindError(f'-o {out}: give a new folder, or an empty one')
    new = {}
    for f, places in cut.items():
        t = texts[f]
        for a, b in sorted(places, reverse=True):
            # the `;` stays: `if (X) bind ...;` would take the statement after it
            t = t[:a] + '/* bind taken away, see binds.txt */;' + '\n' * t.count('\n', a, b) + t[b:]
        new[f] = os.path.join(out, os.path.basename(f))
        if new[f] in list(new.values())[:-1] or os.path.realpath(new[f]) == f:
            raise BindError(f'{new[f]}: two files of the bench with this name, or the bench itself')
        with open(new[f], 'w', encoding='latin-1') as fh:
            fh.write(t)
    # Verilator finds some modules by itself (-y): their files are only in the tree
    lines = []
    gone = set()
    for f, line, _c, m, cell, why, cells in sorted(rows, key=lambda x: x[:3]):
        lines.append(f'{"REMOVED" if why else "KEPT"} {f}:{line} bind {m} {bench.name(cell)} {cell["origName"]}' + (f': {why}' if why else ''))
        got = dict.fromkeys(y for x in bench.below(cells).values() if x['type'] not in ('PACKAGE', 'CLASS') for y in bench.asserted(x, written))
        lines += [f'    {kind} {label} {g}:{n}' for kind, label, g, n in got]
        gone |= {(g, n) for _kind, _label, g, n in got if why}
    lines += [f'STILL THERE {f}:{line} {w}: the bench reads or writes inside the chip, the wrapper does not build with it'
              for (f, line, _c), w in bench.still_there()]
    lines += [f'USE {b} in the place of {a}' for a, b in new.items()]
    if new:             # the copy, read again: the binds that were kept and no other
        includes = [f'-I{os.path.dirname(f)}' for f in new]
        try:
            again = Bench(top, chip, [new.get(os.path.realpath(f), f) for f in files], bench_top, [f'-I{out}', *options, *includes])
        except BindError as e:
            again, wrapper = None, ()
            lines.append(f'DOES NOT BUILD without the removed ones, the bench uses something that they add: {e}')
    if new and again:
        kept = sorted((r[3], r[4]['origName']) for r in rows if not r[5])
        if sorted((x[0][0]['origName'], x[0][1]['origName']) for x in again.binds.values()) != kept or \
                any(again.why_removed(*y) for x in again.binds.values() for y in x):
            raise BindError('the copy of the bench has not the binds of the list: is one in a file that an `include names with its folder, or that only the '
                            'options name (-f, -y)? Give the file to --bench, or take them away by hand')
        (mine, used), (whole, all_of_them) = again.own(), bench.own()
        if mine != whole or not used <= all_of_them:
            raise BindError('the copy of the bench is not the same bench without those binds: take them away by hand')
        # what the list has not said: an assertion of a function that only those binds call
        source = {os.path.realpath(y): x for x, y in new.items()}       # the copy has the same lines
        left = {(source.get(g, g), n) for g, n in again.assertions(again.tree)}
        lines += [f'GONE TOO with the removed ones: assertion {g}:{n}' for g, n in sorted(bench.assertions(bench.tree) - left - gone)]
    if wrapper:
        r = subprocess.run([V._verilator(), '--lint-only', '--timing', '--assert', '-Wno-fatal', '-Wno-lint', '-Wno-style', '-Wno-MODDUP', '--top-module',
                            bench_top, f'-I{out}', *options, *(f'-I{os.path.dirname(f)}' for f in new), *wrapper,
                            *(new.get(os.path.realpath(f), f) for f in files)], capture_output=True, text=True)
        errors = [x for x in r.stderr.split('\n') if x.startswith('%Error') and not x.startswith('%Error: Exiting')]
        lines += [f'DOES NOT BUILD with the wrapper: {x}' for x in errors] or (['DOES NOT BUILD with the wrapper'] if r.returncode else [])
    elif not new or again:
        lines.append('NOT CHECKED with the wrapper: give its files with --wrapper')
    with open(os.path.join(out, 'binds.txt'), 'w') as fh:
        fh.write('\n'.join(lines) + '\n')
    return lines


def main():
    argv, options = sys.argv[1:], []
    if '--' in argv:
        k = argv.index('--')
        argv, options = argv[:k], argv[k + 1:]
    ap = argparse.ArgumentParser()
    ap.add_argument('--top', required=True)
    ap.add_argument('--chip', nargs='+', required=True)
    ap.add_argument('--bench', nargs='+', required=True)
    ap.add_argument('--bench-top', default='tb')
    ap.add_argument('--wrapper', nargs='+', default=[], help='guscio_TOP.sv: the copy of the bench is read with it, and what does not build is in the list')
    ap.add_argument('-o', required=True)
    a = ap.parse_args(argv)
    try:
        lines = run(a.top, a.chip, a.bench, a.bench_top, options, os.path.abspath(a.o), a.wrapper)
        print('\n'.join(lines))
        sys.exit(any(x.startswith(('DOES NOT', 'STILL THERE')) for x in lines))
    except BindError as e:
        raise SystemExit(f'list_binds.py: {e}')


if __name__ == '__main__':
    main()
