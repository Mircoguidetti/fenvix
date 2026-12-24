"""The wrapper carries the chip's own directives (docs/rtl-fpga/g1-g2/PIANO-direttive.md).

A bench can have another state of the preprocessor than the one the wrapper was made with: a macro defined before the
chip or with -D, a header of the chip already read, another `timescale. Until round 35 genera.py wrote the effect of the
chip's directives in the wrapper, and checks for the cases it knew. Now the chip files are read in pieces (`_read`),
`include files are put in their place, and the wrapper is written in the same order (`Skeleton`):
- a directive is copied, inside the same `ifdef branches, so what it leaves is right in any bench;
- where the chip's text uses a macro, a string with the text the macro gives there: the wrapper's module compares it with
  the text measured when it was made; the names tested by an `ifdef inside that text are checked too;
- a branch not taken stops the build, if a branch of the same `ifdef has chip text;
- the wrapper and the placeholders of the other modules stand where the chip's modules open; a package is copied from
  the files, with its macros as they are written.
The reader decides only where directives and macro uses are. What the text is, and where a module or a package begins,
comes from `verilator -E` with marks between the pieces, and `prove` compares chip and wrapper with the preprocessor in
many bench contexts before the wrapper is written: a mistake of the reader stops genera.py."""
import bisect
import os
import random
import re
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor

NAME = r'[A-Za-z_][A-Za-z0-9_$]*'
DESIGN_ELEMENTS = {'module': 'endmodule', 'macromodule': 'endmodule', 'interface': 'endinterface',
                   'program': 'endprogram', 'package': 'endpackage', 'primitive': 'endprimitive',
                   'config': 'endconfig', 'checker': 'endchecker'}
SPLIT = {*DESIGN_ELEMENTS, *DESIGN_ELEMENTS.values(), 'timeunit', 'timeprecision'}
# directives `verilator -E` leaves in its output, with their arguments (a macro can stand for an argument)
_M = rf'`(?!define\b|undef\b|ifn?def\b|elsif\b|else\b|endif\b|include\b){NAME}'
PASS = {
    'timescale': rf'\s*(?:\d+\s*[munpf]?s|{_M})(?:\s*/\s*(?:\d+\s*[munpf]?s|{_M}))?',
    'default_nettype': rf'\s+(?:{NAME}|{_M})', 'unconnected_drive': rf'\s+(?:pull[01]|{_M})',
    'begin_keywords': rf'\s*(?:"[^"\n]*"|{_M})', 'pragma': r'[^\n]*', 'resetall': '', 'celldefine': '',
    'endcelldefine': '', 'nounconnected_drive': '', 'end_keywords': ''}
TIME = ('timescale', 'resetall')
SPACE = r'(?:\s|//[^\n]*|/\*.*?\*/|\\\r?\n)*'
STRING = r'"""(?:\\.|[^\\])*?"""|"(?:\\.|[^"\\])*"'
TOKEN = re.compile(rf'(?P<string>{STRING})|(?P<comment>//[^\n]*|/\*.*?\*/)|(?P<escaped>\\[^\s]+)|`(?P<tick>{NAME})|'
                   rf'(?P<word>(?<![\w$]){NAME})|(?P<other>[^`"/\\A-Za-z_]+|.)', re.S)
CONDITION = re.compile(rf'`(?:ifdef|ifndef|elsif){SPACE}(\((?:[^()]|\([^()]*\))*\)|`?{NAME})', re.S)
MARK = re.compile(r' ?FNX([MB])_(\d+)_ ?')
STR = '`define FNX_STR(x) `"`"`" x `"`"`"'
MIXED = r'`(?:define|undef|undefineall|include|' + '|'.join(PASS) + r')(?![\w$])'


class ErroreGuscio(Exception):
    pass


class Leaf:
    """A piece of the chip files: kind 'text', 'use' (of a macro), 'dir' (a directive), 'missing' (an `include that is
    not there), 'include' (an `include named by a macro, until it is resolved), 'position' (`__LINE__, `__FILE__)."""
    def __init__(self, kind, raw, name='', where=('', 0), arg=''):
        self.kind, self.raw, self.name, self.where, self.arg, self.id = kind, raw, name, where, arg, None
        self.after = ''


class Cond:
    """An `ifdef .. `endif: branches [(its directive as written, nodes)], the last one `else (added if it is missing)."""
    def __init__(self):
        self.branches, self.first, self.header = [], None, None


def _stop(text):
    raise ErroreGuscio(f'chip directives: {text} (form not proven)')


def _closing(t, i):
    """The offset after the `)` that closes the `(` at offset i."""
    depth = 0
    for m in re.finditer(rf'{STRING}|//[^\n]*|/\*.*?\*/|.', t[i:], re.S):
        if m.group(0) in ('(', '[', '{'):
            depth += 1
        elif m.group(0) in (')', ']', '}'):
            depth -= 1
            if depth == 0:
                return i + m.end()
    _stop(f'the arguments of a macro do not end: {t[i - 20:i + 20]!r}')


def _define_end(t, i):
    """The offset of the end of line that ends a `define whose body starts at i."""
    while True:
        m = re.compile(r'"(?:\\[^\n]|[^"\\\n])*"|/\*.*?\*/|//[^\n]*|\\\r?\n|\n', re.S).search(t, i)
        if not m:
            return len(t)
        x = m.group(0)
        if x == '\n':
            return m.start()
        i = m.end()
        if x.startswith('//') and re.search(r'\\\r?\Z', x):     # a comment that ends with \ goes on (MISURATO)
            i += 1


class Reader:
    """The chip files as nodes. `defines`: {name: [(arguments or None, body)]} for every `define written in them."""
    def __init__(self, files, folders):
        self.folders, self.defines, self.leaves, self.conds, self.headers = folders, {}, [], [], []
        self.files = [os.path.abspath(f) for f in files]
        self.texts = {}
        todo = list(self.files)
        while todo:         # every `define first: whether `NAME (...) has arguments depends on them
            f = todo.pop()
            if f in self.texts:
                continue
            self.texts[f] = t = open(f, errors='surrogateescape').read()
            for m in re.finditer(rf'`define{SPACE}({NAME})(\()?', t, re.S):
                end = _define_end(t, m.end())
                args, start = None, m.end()
                if m.group(2):
                    start = _closing(t, m.end() - 1)
                    args = [x.split('=')[0].strip() for x in t[m.end():start - 1].split(',')]
                self.defines.setdefault(m.group(1), []).append((args, t[start:end]))
            todo += [g for m in re.finditer(r'`include\s*["<]([^">\n]+)[">]', t) if (g := self.find(m.group(1)))]
        reserved = sorted(n for n in self.defines if n.startswith(('FNX_', 'fnx_')))
        if reserved:
            _stop(f'macro {reserved[0]}: the wrapper uses names that start with FNX_')
        self.trees = [self.read(f, ()) for f in self.files]

    def find(self, name):
        for c in self.folders:
            q = os.path.abspath(os.path.join(c, name))
            if os.path.isfile(q):
                return q

    def closure(self, text):
        """Every macro name a text can use, through the bodies of the macros it uses."""
        out, todo = set(), [text]
        while todo:
            for n in re.findall(rf'`({NAME})', todo.pop()):
                if n not in out:
                    out.add(n)
                    todo += [b for _a, b in self.defines.get(n, [])]
        return out

    def with_arguments(self, name):
        return any(a is not None for n in self.closure('`' + name) for a, _b in self.defines.get(n, []))

    def bodies(self, text):
        return text + '\n' + '\n'.join(b for n in sorted(self.closure(text)) for _a, b in self.defines.get(n, []))

    def leaf(self, *a, **k):
        x = Leaf(*a, **k)
        x.id = len(self.leaves)
        self.leaves.append(x)
        if x.id > 200000:
            _stop('too many pieces')
        return x

    def read(self, f, chain):
        """The nodes of one file, its `include files inside."""
        if f not in self.texts:
            self.texts[f] = open(f, errors='surrogateescape').read()
        t, top, stack, buf, at = self.texts[f], [], [], [], 0
        nodes = top

        def flush():
            if ''.join(buf).strip():
                nodes.append(self.leaf('text', ''.join(buf)))
            elif buf and nodes and isinstance(nodes[-1], Leaf) and nodes[-1].kind in ('text', 'use', 'position'):
                nodes[-1].after = ' '        # a space between two uses
            buf.clear()

        def take(pattern):
            nonlocal at
            m = re.compile(pattern, re.S).match(t, at)
            if m:
                at = m.end()
            return m
        while at < len(t):
            m = TOKEN.match(t, at)
            at = m.end()
            name = m.group('tick')
            if m.group('comment'):
                buf.append(m.group(0) + '\n' if re.match(r'/[/*]\s*verilator\b', m.group(0)) else ' ')
                continue
            if m.group('word') and m.group(0) in SPLIT:
                flush()
            if name is None:
                if m.group(0) == '`':
                    _stop(f'a ` that begins no name in {f}')
                buf.append(m.group(0))
                continue
            line = t.count('\n', 0, m.start()) + 1
            if name in ('ifdef', 'ifndef', 'elsif', 'else', 'endif'):
                flush()
                if name in ('ifdef', 'ifndef', 'elsif'):
                    x = take(rf'{SPACE}(\((?:[^()]|\([^()]*\))*\)|{NAME}|`{NAME})')
                    if not x:
                        _stop(f'a `{name} without a name that can be read ({f}, line {line})')
                    tested = x.group(1)
                    if tested[0] == '`' and self.with_arguments(tested[1:]) and re.match(r'\s*\(', t[at:]):
                        end = _closing(t, t.index('(', at))
                        tested, at = tested + t[at:end], end
                    header = f'`{name} {tested}'
                if name in ('ifdef', 'ifndef'):
                    c = Cond()
                    c.id = len(self.conds)
                    self.conds.append(c)
                    stack.append((c, nodes))
                    nodes.append(c)
                    nodes = []
                    c.branches.append((header, nodes))
                elif not stack:
                    _stop(f'a `{name} without its `ifdef in the same file ({f}, line {line})')
                elif name == 'endif':
                    c, nodes = stack.pop()
                    if c.branches[-1][0] != '`else':
                        c.branches.append(('`else', []))
                else:
                    nodes = []
                    stack[-1][0].branches.append((header if name == 'elsif' else '`else', nodes))
                continue
            if name == 'define':
                flush()
                end = _define_end(t, at)
                n = re.match(rf'{SPACE}({NAME})', t[at:end], re.S)
                if not n:
                    _stop(f'a `define without a name ({f}, line {line})')
                nodes.append(self.leaf('dir', t[m.start():end], 'define', (f, line), n.group(1)))
                at = end
            elif name == 'undef':
                flush()
                n = take(rf'{SPACE}({NAME})')
                if not n:
                    _stop(f'an `undef without a name ({f}, line {line})')
                nodes.append(self.leaf('dir', f'`undef {n.group(1)}', 'undef', (f, line), n.group(1)))
            elif name == 'undefineall' or name in PASS:
                flush()
                x = take(PASS.get(name, ''))
                if not x or re.match(r'[\w$]', t[at:at + 1]):
                    _stop(f'`{name} written in a way that is not read ({f}, line {line})')
                nodes.append(self.leaf('dir', f'`{name}{x.group(0)}', name, (f, line)))
            elif name == 'error':       # a Verilator directive: the chip does not build if it is reached
                flush()
                x = take(rf'{SPACE}(?:{STRING})')
                if not x:
                    _stop(f'an `error without its text ({f}, line {line})')
                nodes.append(self.leaf('dir', '`error' + x.group(0), name, (f, line)))
            elif name == 'line':
                flush()
                take(r'[^\n]*')
            elif name == 'include':
                flush()
                x = take(rf'{SPACE}(?:"([^"\n]+)"|<([^>\n]+)>)')
                if x:
                    nodes += self.include(x.group(1) or x.group(2), f, chain)
                    continue
                x = take(rf'{SPACE}`({NAME})')
                if not x:
                    _stop(f'an `include without a file name ({f}, line {line})')
                raw = '`' + x.group(1)
                if self.with_arguments(x.group(1)) and re.match(r'\s*\(', t[at:]):
                    end = _closing(t, t.index('(', at))
                    raw, at = raw + t[at:end], end
                leaf = self.leaf('include', raw, x.group(1), (f, line))
                leaf.chain, leaf.nodes = (f, *chain), []
                nodes.append(leaf)
            elif name in ('__FILE__', '__LINE__'):
                flush()
                nodes.append(self.leaf('position', str(line) if name == '__LINE__' else '"' + f.replace('\\', '\\\\') + '"'))
            else:
                flush()
                raw = m.group(0)
                if self.with_arguments(name) and re.match(rf'{SPACE}\(', t[at:], re.S):
                    end = _closing(t, at + re.match(SPACE, t[at:], re.S).end())
                    raw, at = raw + t[at:end], end
                nodes.append(self.leaf('use', raw, name, (f, line)))
        flush()
        if stack:
            _stop(f'an `ifdef without its `endif in {f}')
        for c in [x for x in top if isinstance(x, Cond)][:1]:
            # the guard of a header: `ifndef X `define X ... `endif around the whole file
            h = re.fullmatch(rf'`ifndef ({NAME})', c.branches[0][0])
            first = c.branches[0][1][0] if c.branches[0][1] else None
            if h and len(top) == 1 and len(c.branches) == 2 and not c.branches[1][1] and isinstance(first, Leaf) and \
                    first.name == 'define' and first.arg == h.group(1):
                c.header = h.group(1)
        return top

    def include(self, name, f, chain):
        g = self.find(name)
        if g is None or (f, *chain).count(g) > 1:
            return [self.leaf('missing', name)]
        if g not in self.headers:
            self.headers.append(g)
        return self.read(g, (f, *chain))


def _walk(nodes):
    for x in nodes:
        if isinstance(x, Cond):
            for _h, ns in x.branches:
                yield from _walk(ns)
        else:
            yield x
            if x.kind == 'include':
                yield from _walk(x.nodes)


def _quoted(s):
    """s as a string literal (the texts compared have no \\ inside, see Skeleton.by_owner)."""
    return '"' + s.replace('"', '\\"').replace('\n', '\\n').replace('\r', '\\r').replace('\t', '\\t') + '"'


PASSED = re.compile(rf'({STRING})|/\*verilator.*?\*/|\s+|' + '|'.join(rf'`{k}{v}(?![\w$])' for k, v in PASS.items()), re.S)


def _squeeze(text):
    """A text after `verilator -E`, without spaces, `verilator` comments and directives (see Skeleton.order_of)."""
    return PASSED.sub(lambda m: re.sub(r'\s+', '', m.group(1) or ''), text)


class Skeleton:
    """The wrapper file without the modules genera.py writes: `items` are texts and ('element', index) in the chip's order.
    `run(*args)` -> the output of `verilator -E -P` with the chip's -I folders, or ErroreGuscio; `unit_items(text,
    elements)` -> the declarations outside the design elements, and the elements (genera.py)."""
    def __init__(self, files, top, folders, run, unit_items):
        self.top, self.run, self.unit_items, self.reader = top, run, unit_items, Reader(files, folders)
        self.files, self.dir = self.reader.files, tempfile.TemporaryDirectory(prefix='fnx_dir_')
        self.base = run(*self.files)
        self.measure()
        self.elements = []
        self.unit = unit_items(self.text, self.elements)
        self.elements = [(k, n, a, b or len(self.text)) for k, n, a, b in self.elements]

    def path(self, name):
        return os.path.join(self.dir.name, name)

    def write(self, name, text):
        with open(self.path(name), 'w', errors='surrogateescape') as fh:
            fh.write(text)
        return self.path(name)

    # --- where each piece is in the text of the chip

    def measure(self):
        """The chip with a mark before each piece: which branches are taken, where the text of each piece is."""
        while True:
            out = self.run(self.write('marks.v', ''.join(self.marked(t) for t in self.reader.trees)))
            clean, last, self.at, self.taken = [], 0, {}, set()
            size, order = 0, []
            for m in MARK.finditer(out):
                clean.append(out[last:m.start()])
                size, last = size + m.start() - last, m.end()
                if m.group(1) == 'B':
                    self.taken.add(int(m.group(2)))
                else:
                    self.at[int(m.group(2))] = size
                    order.append(int(m.group(2)))
            self.text = ''.join(clean) + out[last:]
            self.order, self.offsets = order, [self.at[k] for k in order]
            self.next = {k: self.offsets[i + 1] if i + 1 < len(order) else len(self.text) for i, k in enumerate(order)}
            todo = [x for x in self.reader.leaves if x.kind == 'include' and not x.nodes and x.id in self.at]
            for x in todo:
                m = re.fullmatch(r'\s*(?:"([^"]+)"|<([^>]+)>)\s*', self.region(x))
                if not m:
                    _stop(f'an `include whose file name is not one string: {x.raw}')
                x.nodes = self.reader.include(m.group(1) or m.group(2), x.where[0], x.chain[1:]) or \
                    [self.reader.leaf('text', ' ')]
            if not todo:
                break
        if _squeeze(self.text) != _squeeze(self.base):
            a, b = _squeeze(self.text), _squeeze(self.base)
            k = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
            _stop(f'the text read here is not the one Verilator reads: "{a[max(k - 30, 0):k + 30]}" and '
                  f'"{b[max(k - 30, 0):k + 30]}"')
        for x in self.reader.leaves:
            if x.kind == 'missing' and x.id in self.at:
                _stop(f'`include "{x.raw}" not found')

    def region(self, x):
        return self.text[self.at[x.id]:self.next[x.id]]

    def marked(self, nodes):
        r = []
        for x in nodes:
            if isinstance(x, Cond):
                for i, (h, ns) in enumerate(x.branches):
                    r.append(f'\n{h}\n FNXB_{x.id * 1000 + i}_ {self.marked(ns)}')
                r.append('\n`endif\n')
                continue
            r.append(f' FNXM_{x.id}_ ')
            if x.kind == 'dir':
                r.append(f'\n{x.raw}\n')
            elif x.kind in ('use', 'include') and not (x.kind == 'include' and x.nodes):
                if self.reader.closure(x.raw) & {'__LINE__', '__FILE__'}:
                    r.append(f'\n`line {x.where[1]} "{x.where[0]}" 0\n')
                r.append(x.raw + (x.after or ' ' if x.kind == 'include' else x.after))
            elif x.kind == 'include':
                r.append(self.marked(x.nodes))
            elif x.kind != 'missing':
                r.append(x.raw + x.after)
        return ''.join(r)

    # --- what each macro use needs

    def effect(self, x):
        """A macro with directives in its body: copied for its effect; it must not give chip text too."""
        if not re.search(MIXED, self.reader.bodies(x.raw)):
            return False
        if x.id in self.at and re.sub('|'.join(rf'`{k}{v}' for k, v in PASS.items()), '', self.region(x)).strip():
            _stop(f'macro {x.name} gives directives and text together')
        return True

    def only_directives(self, x):
        """True if no branch of the macros a use reaches has chip text: then the copy is right in any state."""
        patterns = '|'.join([
            CONDITION.pattern, r'`(?:else|endif|undefineall)\b', rf'`undef{SPACE}{NAME}', rf'`define{SPACE}{NAME}[^`\n]*',
            *(rf'`{k}{v}' for k, v in PASS.items()), r'\\\r?\n', r'//[^\n]*|/\*.*?\*/'])
        todo, seen = [x.raw], set()
        while todo:
            rest = re.sub(patterns, '', todo.pop(), flags=re.S)
            names = set(re.findall(rf'`({NAME})', rest))
            if re.sub(rf'`{NAME}', '', rest).strip() or not names <= set(self.reader.defines):
                return False
            todo += [b for n in names - seen for _a, b in self.reader.defines[n]]
            seen |= names
        return True

    def by_owner(self, x):
        """A text that cannot be written in a string (Verilator 5.054, MISURATO: a \\, // or /* inside a string, a string
        with three quotes): the wrapper checks who defined the macro, not its text."""
        t = re.sub(rf'({STRING})|\\\r?\n|//[^\n]*|/\*.*?\*/', lambda m: m.group(1) or ' ', self.reader.bodies(x.raw), flags=re.S)
        return '\\' in t or '"""' in t or any(re.search(r'//|/\*', s) for s in re.findall(r'"[^"]*"', t))

    def code(self, node):
        """True if a piece, or a branch of an `ifdef, has chip text."""
        if isinstance(node, Cond):
            return any(self.code(x) for _h, ns in node.branches for x in ns)
        if node.kind == 'text':
            return bool(re.sub(r'//[^\n]*|/\*.*?\*/', '', node.raw, flags=re.S).strip())
        if node.kind == 'use' and node.id in self.at:
            return not self.effect(node)
        return node.kind != 'dir'

    def touched(self, x):
        """The macro names a directive can change; None = all."""
        if x.kind == 'dir' and x.name in ('define', 'undef'):
            return {x.arg}
        return None if (x.kind == 'dir' and x.name == 'undefineall') or (x.kind == 'use' and self.effect(x)) else set()

    # --- the wrapper's text

    def build(self):
        """-> items, after measuring the texts and the states the checks compare with."""
        leaves = self.reader.leaves
        self.uses = [x for x in leaves if x.kind in ('use', 'include') and x.id in self.at]
        self.owned = set()      # macros whose owner is checked
        for x in self.uses:
            if not (x.kind == 'use' and self.effect(x)) and self.by_owner(x):
                self.owned |= self.reader.closure(x.raw) & set(self.reader.defines)
        for x in self.uses:
            if x.kind == 'use' and self.effect(x):
                bad = {n for n in self.owned if re.search(rf'`define{SPACE}{re.escape(n)}\b', self.reader.bodies(x.raw), re.S)}
                if bad:
                    _stop(f'macro {min(bad)} defined by another macro, with a text that cannot be compared')
        self.starts, self.package_of = {}, {}
        for i, (k, n, a, b) in enumerate(self.elements):
            first = self.order[bisect.bisect_right(self.offsets, a) - 1]
            last = self.order[bisect.bisect_left(self.offsets, b) - 1]
            self.starts.setdefault(first, []).append(i)
            if k == 'package':
                p = self.order.index(first), self.order.index(last)
                whole = self.text[self.at[first]:self.next[last]]
                end = next((j for j in self.order[p[0]:p[1] + 1] if self.region(leaves[j]).lstrip().startswith('endpackage')), None)
                if whole.strip() != self.text[a:b].strip() or end is None:
                    _stop(f'package {n}: it does not begin and end with its own pieces')
                for j in self.order[p[0]:p[1] + 1]:
                    self.package_of[j] = i, end, last
        self.unit_time = set()      # `timeunit and `timeprecision outside the elements
        spans = [(a, b) for _k, _n, a, b in self.elements]
        for m in re.finditer(rf'{STRING}|\btime(?:unit|precision)\b[^;]*;', self.text):
            if m.group(0)[0] == 't' and not any(a <= m.start() < b for a, b in spans):
                i, j = bisect.bisect_right(self.offsets, m.start()) - 1, bisect.bisect_left(self.offsets, m.end()) - 1
                self.unit_time |= set(self.order[i:j + 1])
        self.expected, self.names, self.state = {}, {}, {}
        for _pass in range(2):      # first the texts, then the state of the names they test
            text = self.render(self.emit())
            out = self.run(self.write('probe.sv', text))
            self.expected = {int(k): s for k, s in self.strings(out).items()}
            for k, s in self.expected.items():
                self.names[k] = self.tested(s)
            self.state |= {(int(k), n): v == '1' for k, v, n in re.findall(rf'FNXD_(\d+)_([01])_({NAME})', out)}
        self.items = self.emit()
        return self.items

    @staticmethod
    def tested(text):
        """The names tested by the `ifdef written in a text."""
        out = set()
        for m in CONDITION.finditer(text):
            if m.group(1)[0] == '`':
                _stop(f'an `ifdef on a macro that is not defined: {m.group(0)}')
            out |= set(re.findall(NAME, m.group(1)))
        return out

    @staticmethod
    def strings(out):
        """{number: text} of the strings of the checks in an output of `verilator -E`."""
        return dict(re.findall(r'localparam string FNX_GUSCIO_FERMO_[\w$]*?_text_(\d+) = "(?:"")? (.*?) "(?:"")?;', out, re.S))

    def put(self, text):
        self.out.append(text)

    def line(self, text):
        if self.out and isinstance(self.out[-1], str) and not self.out[-1].endswith('\n'):
            self.out.append('\n')
        self.out.append(text + '\n')

    def emit(self):
        self.out, self.checks, self.done, trials = [], [], set(), []
        self.trials = trials
        self.keywords = any(x.name == 'begin_keywords' for x in self.reader.leaves)
        open_keywords = 0
        for i, t in enumerate(self.reader.trees):
            if i:       # another file: these start again, `timescale and `unconnected_drive do not (MISURATO)
                for _ in range(open_keywords):
                    self.line('`end_keywords')
                self.line('`default_nettype wire')
            taken = [x for x in _walk(t) if x.id in self.at]
            open_keywords = sum((x.name == 'begin_keywords') - (x.name == 'end_keywords') for x in taken)
            self.walk(t)
        for n in sorted(self.owned):
            self.line(f'`undef FNX_SET_{n}')
        for k, name in trials:      # a trial in a header that the bench has read before
            self.new_keywords(f"`ifndef FNX_TRIED_{k}\nlocalparam string {self.string_name(k, name)} = "
                              f"{_quoted(' FNX_OWN ')};\n`endif", True)
            self.line(f'`undef FNX_TRIED_{k}')
        return self.out

    def walk(self, nodes):
        for x in nodes:
            if isinstance(x, Cond):
                code = self.code(x)
                taken = next((i for i in range(len(x.branches)) if x.id * 1000 + i in self.taken), None)
                for i, (h, ns) in enumerate(x.branches):
                    self.line(h)
                    if code and i != taken:
                        if not (i and taken == 0 and self.only_packages(x)):
                            self.line(self.other_branch(x, i, taken))
                    else:
                        self.walk(ns)
                    if x.header and i:
                        # the bench read this header before the wrapper: its macros that cannot be compared are
                        # taken as the header's own (a limit, RISULTATI.md)
                        for n in sorted({y.arg for y in _walk(x.branches[0][1]) if y.name == 'define'} & self.owned - {x.header}):
                            self.line(f'`ifdef {n}\n`define FNX_SET_{n}\n`endif')
                self.line('`endif')
            else:
                self.piece(x)

    def only_packages(self, c):
        """A guarded header with packages and no other chip text, and no macro to compare in them: if it was read before
        the wrapper, by another wrapper of a chip with the same header, the package is the same if its mark is (the
        wrapper's module reads it); a package of the bench has no mark and stops the build."""
        return c.header and all(x.kind == 'dir' or x.id in self.package_of and x.kind != 'use' for x in _walk(c.branches[0][1])
                                if self.code(x))

    @staticmethod
    def other_branch(c, i, taken):
        """The line that stops the build in a branch the chip did not take."""
        def one(h):
            return re.fullmatch(rf'`(\w+) ({NAME})', h)
        m, positive = one(c.branches[i][0]), True
        if not m and c.branches[i][0] == '`else':
            m, positive = one(c.branches[taken][0]), False
        if m:
            defined = positive == (m.group(1) != 'ifndef')
            return f'`FNX_GUSCIO_FERMO_la_macro_{m.group(2)}_{"e" if defined else "non_e"}_definita_nel_banco_e_cambia_il_chip'
        names = '_'.join(dict.fromkeys(n for h, _ns in c.branches for n in re.findall(NAME, h.partition(' ')[2])))
        return f'`FNX_GUSCIO_FERMO_la_macro_{names}_ha_un_altro_stato_nel_banco_e_cambia_il_chip'

    def piece(self, x):
        package = self.package_of.get(x.id)
        for i in self.starts.get(x.id, []):
            self.line('')
            if self.elements[i][0] != 'package':
                self.put(('element', i))
            else:
                self.package_checks(i, 'before')
        if package and x.id == package[1]:
            self.put(('mark', package[0]))
        copy = package or x.id in self.unit_time
        if x.kind == 'dir':
            self.directive(x, package)
        elif x.kind == 'use' and self.effect(x):
            if not self.only_directives(x):
                for n in sorted(self.tested_in_bodies(x)):
                    self.name_check(x, n)
            self.line(x.raw)
            self.done.clear()
        elif x.kind == 'include':
            if x.id in self.at:
                if package:
                    _stop('an `include named by a macro inside a package')
                self.check(x)
                self.walk(x.nodes)
        elif copy and x.kind != 'missing':
            self.put(x.raw + x.after)
        if x.kind == 'use' and x.id in self.at and not self.effect(x) and not package:
            self.check(x)
        if package and x.id == package[2]:
            self.line('')
            self.package_checks(package[0], 'after')

    def directive(self, x, package):
        owned = x.name == 'define' and x.arg in self.owned
        if owned:
            if package:
                _stop(f'macro {x.arg} defined inside a package, with a text that cannot be compared')
            # does a command-line define win over this one? A trial value, then the real one
            # (through FNX_TRIAL: in a branch not taken Verilator still wants the arguments of a macro that has them)
            self.line(f'`define {x.arg} FNX_OWN\n`define FNX_TRIAL `{x.arg}')
            self.string(x, '`FNX_TRIAL', x.arg)
            self.line(f'`undef FNX_TRIAL\n`define FNX_TRIED_{x.id}')
            self.trials.append((x.id, x.arg))
            self.line(f'`undef {x.arg}')
        self.line(x.raw)
        if owned:
            self.line(f'`define FNX_SET_{x.arg}')
        elif x.name == 'undef' and x.arg in self.owned:
            self.line(f'`undef FNX_SET_{x.arg}')
        names = self.touched(x)
        self.done = set() if names is None else {k for k in self.done if not k[2] & names}

    def tested_in_bodies(self, x):
        """The names tested in the bodies of the macros a use can reach (for a text that is not measured)."""
        out = set()
        for n in self.reader.closure(x.raw):
            for args, body in self.reader.defines.get(n, []):
                for m in CONDITION.finditer(body):
                    names = set(re.findall(NAME, m.group(1)))
                    if names & set(args or []) or '`' in m.group(1) or body[m.end():m.end() + 2] == '``':
                        _stop(f'macro {n}: an `ifdef on a name made when the macro is used')
                    out |= names
        return out

    def check(self, x):
        """At a macro use: the text it gives, and the state of the names it tests, are the ones of the chip."""
        key = ('use', x.raw, frozenset(self.reader.closure(x.raw) | self.names.get(x.id, set())))
        if key in self.done:
            return
        self.done.add(key)
        if self.by_owner(x):
            for n in sorted(self.reader.closure(x.raw) - {'__LINE__', '__FILE__'}):
                if n in self.owned:
                    self.line(f'`ifndef FNX_SET_{n}\n`FNX_GUSCIO_FERMO_macro_{n}_not_the_one_of_the_chip\n`endif')
                else:
                    self.name_check(x, n)
            for n in sorted(self.tested_in_bodies(x)):
                self.name_check(x, n)
            return
        self.string(x, x.raw, x.name, bool(self.reader.closure(x.raw) & {'__LINE__', '__FILE__'}))
        for n in sorted(self.names.get(x.id, ())):
            self.name_check(x, n)

    def string(self, x, raw, name, position=False):
        if self.keywords:
            self.line('`begin_keywords "1800-2017"')
        self.line(STR)
        if position:        # `__LINE__ and `__FILE__ in the text: always the same ones
            self.line('`line 1 "chip" 0')
        self.line(f'localparam string {self.string_name(x.id, name)} = `FNX_STR({raw});')
        if position:
            self.put(('line',))
        self.line('`undef FNX_STR')
        if self.keywords:
            self.line('`end_keywords')
        self.checks.append((x.id, name))

    def string_name(self, k, name):
        return f'FNX_GUSCIO_FERMO_macro_{name}_{self.top}_text_{k}'

    def name_check(self, x, n):
        key = ('name', n, frozenset([n]))
        if key in self.done:
            return
        self.done.add(key)
        if (x.id, n) not in self.state:
            self.line(f'`ifdef {n}\nFNXD_{x.id}_1_{n}\n`else\nFNXD_{x.id}_0_{n}\n`endif')
            return
        defined = self.state[x.id, n]
        self.line(f'`{"ifndef" if defined else "ifdef"} {n}\n`FNX_GUSCIO_FERMO_la_macro_{n}_{"non_e" if defined else "e"}'
                  f'_definita_nel_banco_e_cambia_il_chip\n`endif')

    def package_checks(self, i, side):
        """The checks of the macros a package uses, before or after it: where no directive of the package can change
        them between the use and the check."""
        ids = [j for j in self.order if self.package_of.get(j, (None,))[0] == i]
        leaves = [self.reader.leaves[j] for j in ids]
        for p, x in enumerate(leaves):
            if x.kind != 'use' or self.effect(x):
                continue
            names = self.reader.closure(x.raw) | self.names.get(x.id, set())

            def free(xs):
                return all((t := self.touched(y)) is not None and not t & names for y in xs)
            where = 'after' if free(leaves[p + 1:]) else 'before' if free(leaves[:p]) else _stop(
                f'package {self.elements[i][1]}: macro {x.name} is defined again around its use')
            if where == side:
                if self.by_owner(x):
                    _stop(f'package {self.elements[i][1]}: the text of macro {x.name} cannot be compared')
                self.check(x)

    def render(self, items, element=None, mark=None, name='wrapper.sv', above=0):
        """The file: `element(i)` -> the text of a module, `mark(i)` -> the mark inside a package; `above` lines come before."""
        out = []
        for x in items:
            if isinstance(x, str):
                out.append(x)
            elif x[0] == 'element':
                k, n, *_x = self.elements[x[1]]
                body = element(x[1]) if element else f'{"interface" if k == "interface" else "module"} {n} ; end' \
                    f'{"interface" if k == "interface" else "module"}'
                out.append(self.new_keywords(body))
            elif x[0] == 'mark':
                out.append(f' {mark(x[1])} ' if mark else '')
            else:
                out.append(f'`line {"".join(out).count(chr(10)) + above + 2} "{name}" 0\n')
        return ''.join(out)

    def new_keywords(self, text, put=False):
        text = f'`begin_keywords "1800-2017"\n{text}\n`end_keywords\n' if self.keywords else text + '\n'
        return self.line(text.rstrip('\n')) if put else text

    def compared(self):
        """The lines of the wrapper's module that compare the macro texts. The strings are after it in the file, outside
        the modules (a module there would add its time precision to the simulation's): Verilator 5.054 takes them
        (MISURATO; `controlla_costruzione` builds the wrapper)."""
        r = []
        for k, name in self.checks:
            r += [f'  if ({self.string_name(k, name)} != {_quoted(f" {self.expected.get(k, str())} ")}) begin : fnx_stop_{k}',
                  f'    FNX_GUSCIO_FERMO_macro_{name}_not_the_one_of_the_chip fnx_stop();', '  end']
        return r

    # --- the proof

    def order_of(self, text):
        """The design elements of the chip and the directives that count for them, in the order of a text."""
        names = '|'.join(rf'(?<!virtual ){k}\s+(?:static\s+|automatic\s+)?{re.escape(n)}(?![\w$])' for k, n, *_x in self.elements)
        kept = [k for k in PASS if k not in ('default_nettype', 'begin_keywords', 'end_keywords', 'pragma')]
        return [re.sub(r'\s+', '', m.group(0)).replace('static', '').replace('automatic', '') for m in re.finditer(
            rf'{STRING}|/\*.*?\*/|\b(?:{names})|`(?:' + '|'.join(rf'{k}(?![\w$]){PASS[k]}' for k in kept) + ')', text, re.S)
            if m.group(0)[0] not in '"/']

    def contexts(self, words, builtin):
        """What a bench can do to the preprocessor before the chip: [(label, text before, arguments)]."""
        reader = self.reader
        bodies = [b for ds in reader.defines.values() for _a, b in ds]
        used = set().union(*(re.findall(rf'`({NAME})', t) for t in reader.texts.values()))
        tested = set().union(*(re.findall(NAME, m.group(1)) for t in [*reader.texts.values(), *bodies, *self.expected.values()]
                               for m in CONDITION.finditer(t)), *self.names.values())
        known = {'define', 'undef', 'undefineall', 'ifdef', 'ifndef', 'elsif', 'else', 'endif', 'include', 'line', '__FILE__',
                 '__LINE__', *PASS}
        names = sorted((used | tested | set(reader.defines)) - known)
        def define(n, v=' 8\'d77'):
            return f'`define {n}{v}\n'
        out = [('nothing', '', [])]
        for n in names:
            out += [(f'{n} defined', define(n), []), (f'-D{n}', '', [f"-D{n}=8'd77"]), (f'{n} defined empty', define(n, ''), [])]
        for n in sorted(set(names) & builtin):
            out.append((f'-U{n}', '', [f'-U{n}']))
        out.append(('--no-timing', '', ['--no-timing']))
        guards = {c.header for c in reader.conds if c.header}

        def some(xs):
            """With the guard of a header, not the macros of its own that cannot be compared (the limit in `walk`)."""
            return [x for x in xs if x not in self.owned or not guards & set(xs)]
        free = [n for n in names if n not in guards]
        out += [('all defined', ''.join(map(define, some(names))), []), ('all -D', '', [f'-D{n}' for n in some(names)]),
                ('all but the guards', ''.join(map(define, free)), []), ('all but the guards -D', '', [f'-D{n}' for n in free])]
        out += [(f'all but {n}', ''.join(define(x) for x in some(names) if x != n), []) for n in names]
        r = random.Random(1)
        for _ in range(min(len(names), 30)):
            two = some(r.sample(names, min(r.choice((2, 2, 3)), len(names))))
            out.append((f'{" ".join(two)} defined', ''.join(map(define, two)), []))
        # words that are no macro of the chip: if one changes it, the reader has missed a name
        others = sorted(words - set(names) - known)
        out += [('other words', ''.join(map(define, others)), [])]
        headers = [f'`include "{h}"\n' for h in reader.headers]
        both = ''.join(headers)
        out += [(f'{h.strip()} before', h, []) for h in headers]
        if headers:
            out += [('all headers before', both, []), ('all headers and a time scale before', both + '`timescale 1us/10ns\n', [])]
            for n in sorted(set(reader.defines) - self.owned):
                out += [(f'all headers before, then {n} changed', both + f'`undef {n}\n' + define(n), []),
                        (f'all headers before, then {n} removed', both + f'`undef {n}\n', [])]
        out.append(('a time scale before', '`timescale 1us/10ns\n', []))
        return out

    def prove(self, words, builtin, last_list):
        """Chip and wrapper through the preprocessor in every context: the wrapper stops, or the chip's text is the one
        it was made with and the two leave the same macros and the same directives around the same modules.
        `last_list(output of --dump-defines)` -> the lines of the macros at the end. -> what was measured, for the report."""
        wrapper = self.write('wrapper.sv', self.render(self.items, mark=lambda i: f'FNX_MARK_{i}'))
        packages = [i for i, x in enumerate(self.elements) if x[0] == 'package']
        empty = self.write('empty.v', '\n')
        base = _squeeze(self.text)
        folders = [f'-I{c}' for c in self.reader.folders]

        def one(numbered):
            i, (label, before, args) = numbered
            pre = self.write(f'before_{i}.v', before + '\nFNXP_END\n')

            def text(files):
                return self.run(*args, *folders, pre, *files).split('FNXP_END', 1)[1]
            try:
                chip = text(self.files)
            except ErroreGuscio:
                return 'no chip', label
            same = _squeeze(chip) == base
            try:
                got = text([wrapper])
            except ErroreGuscio as e:
                return ('false stop' if same else 'stop'), f'{label}: {e}'
            strings = self.strings(got)
            outside = re.sub(r'localparam string FNX_GUSCIO_FERMO_[\w$]+ = "(?:"")? .*? "(?:"")?;', '', got, flags=re.S)
            if '`FNX_GUSCIO_FERMO_' in got or self.unit_items(outside) or \
                    any(got.count(f' FNX_MARK_{i} ') != 1 for i in packages) or any(strings.get(str(k)) != self.expected[k] for k, _n in self.checks):
                return ('false stop' if same else 'stop'), label
            if not same:
                return 'wrong', f'{label}: the chip has another text and the wrapper does not stop'
            if self.order_of(chip) != self.order_of(got):
                return 'wrong', f'{label}: other directives around the modules: {self.order_of(chip)} {self.order_of(got)}'
            ends = [[x for x in last_list(self.run(*args, *folders, '--dump-defines', pre, *files, empty))
                     if not x.startswith('`define FNX_')] for files in (self.files, [wrapper])]
            if ends[0] != ends[1]:
                x = sorted(set(ends[0]) ^ set(ends[1]) or ends[0])
                return 'wrong', f'{label}: other macros at the end: {x[:2]}'
            return 'same', label
        with ThreadPoolExecutor(max_workers=min(4, os.cpu_count() or 1)) as pool:
            results = list(pool.map(one, enumerate(self.contexts(words, builtin))))
        wrong = [t for k, t in results if k == 'wrong']
        if wrong or results[0][0] != 'same':
            _stop(f'chip and wrapper differ with {(wrong or [results[0][1]])[0]}')
        self.count = {k: sum(r[0] == k for r in results) for k in ('same', 'stop', 'false stop', 'no chip')}
        self.false_stops = [t for k, t in results if k == 'false stop']
        return self.count
