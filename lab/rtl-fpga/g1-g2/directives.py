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
SPACE = r'(?:\s|//[^\n]*|/\*.*?\*/|\\\r?\n)*'
STRING = r'"""(?:\\.|[^\\])*?"""|"(?:\\.|[^"\\])*"'
TOKEN = re.compile(rf'(?P<string>{STRING})|(?P<comment>//[^\n]*|/\*.*?\*/)|(?P<escaped>\\[^\s]+)|`(?P<tick>{NAME})|'
                   rf'(?P<word>(?<![\w$]){NAME})|(?P<other>[^`"/\\A-Za-z_]+|.)', re.S)
CONDITION = re.compile(rf'`(?:ifdef|ifndef|elsif){SPACE}(\((?:[^()]|\([^()]*\))*\)|`?{NAME})', re.S)
MARK = re.compile(r' ?FNX([MB])_(\d+)_ ?')
# a macro's text as a string in three quotes, written so that Verilator 5.054 lexes it in one piece: strings, \ and // inside
# stay as they are (MISURATO; with `"`"`" a \ or // in a string breaks it, with """ in the macro Verilator does not end it)
STR = '`define FNX_QUOTES ""\n`define FNX_STR(x) `"`FNX_QUOTES x `FNX_QUOTES`"'
MIXED = r'`(?:define|undef|undefineall|include|' + '|'.join(PASS) + r')(?![\w$])'


class ErroreGuscio(Exception):
    pass


class Leaf:
    """A piece of the chip files: kind 'text', 'use' (of a macro), 'dir' (a directive), 'missing' (an `include that is
    not there), 'include' (an `include named by a macro, or a guarded header read again, until it is resolved),
    'position' (`__LINE__, `__FILE__). `again` is the nodes of a guarded header where it was read first."""
    def __init__(self, kind, raw, name='', where=('', 0), arg=''):
        self.kind, self.raw, self.name, self.where, self.arg, self.id = kind, raw, name, where, arg, None
        self.after, self.again = '', None


class Cond:
    """An `ifdef .. `endif: branches [(its directive as written, nodes)], the last one `else (added if it is missing)."""
    def __init__(self):
        self.branches, self.header = [], None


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
        self.shown = {}         # the name Verilator gives to a file: it is found through the folders, like a header
        self.files = [self.find(f) or os.path.abspath(f) for f in files]
        self.texts, self.guarded = {}, {}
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
            q = os.path.join(c, name)
            if os.path.isfile(q):
                self.shown.setdefault(os.path.abspath(q), re.sub(r'\A(?:\./+)+', '', q))
                return os.path.abspath(q)

    def path(self, f):
        """A file name inside the quotes of a `line directive or of a string."""
        return self.shown.get(f, f).replace('\\', '\\\\').replace('"', '\\"')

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
        nodes, m = top, None

        def flush():
            if ''.join(buf).strip():
                line = t.count('\n', 0, m.start() if m else len(t)) + 1 - ''.join(buf).count('\n')
                nodes.append(self.leaf('text', ''.join(buf), '', (f, line)))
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
                # the comments Verilator reads (V3PreProc.cpp, `comment`), with their lines, for `__LINE__
                keep = re.match(r'/[/*]\s*(?:[vV]erilator|synopsys|cadence|pragma|ambit synthesis)', m.group(0))
                buf.append((m.group(0) if keep else ' ' + '\n' * m.group(0).count('\n')) + ('' if at < len(t) else '\n'))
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
                nodes.append(self.leaf('position', str(line) if name == '__LINE__' else f'"{self.path(f)}"', '', (f, line)))
            else:
                flush()
                raw = m.group(0)
                if self.with_arguments(name) and re.match(rf'{SPACE}\(', t[at:], re.S):
                    end = _closing(t, at + re.match(SPACE, t[at:], re.S).end())
                    raw, at = raw + t[at:end], end
                nodes.append(self.leaf('use', raw, name, (f, line)))
        m = None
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

    def include(self, name, f, chain, again=False):
        """The nodes of an `include. A header with a guard that was read before is not read again here: its text would
        count only where the guard is not defined, and headers that include each other would make the pieces grow without
        end (round 36, MEDIUM). `again`: Verilator does read it again, see Skeleton.measure."""
        g = self.find(name)
        if g is None or (f, *chain).count(g) > 1:
            return [self.leaf('missing', name)]
        if g not in self.headers:
            self.headers.append(g)
        if g in self.guarded and not again:
            guard, nodes = self.guarded[g]
            c = Cond()
            c.id = len(self.conds)
            self.conds.append(c)
            x = self.leaf('include', f'"{g}"', guard, (f, 0))
            x.chain, x.nodes, x.again = (f, *chain), [], nodes
            c.branches, c.header = [(f'`ifndef {guard}', [x]), ('`else', [])], guard
            return [c]
        nodes = self.read(g, (f, *chain))
        if len(nodes) == 1 and isinstance(nodes[0], Cond) and nodes[0].header:
            self.guarded.setdefault(g, (nodes[0].header, nodes[0].branches[0][1]))
        return nodes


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
    """A macro's text, as `verilator -E` gives it, in the same kind of string as STR."""
    return f'""" {s} """'


def _plain(s):
    """The same string in one quote where it can be: other tools refuse three quotes even in a part of an `ifdef that they
    skip (slang 9.1.0, g4/prova_slang.py)."""
    m = re.fullmatch(r'"""([^"\\\n`]*)"""', s)
    return f'"{m.group(1)}"' if m else s


VALUE = re.compile(rf'localparam FNX_GUSCIO_FERMO_[\w$]*?_(?:value|bits)_\d+ = (?:{STRING}|[^;"])*;', re.S)
NUMBER = r"\d+'[sS]?[bodhBODH][0-9a-fA-F_xXzZ?]+"
CHECK = re.compile(rf'localparam string FNX_GUSCIO_FERMO_[\w$]*?_text_(\d+) =\s*(""" .*? """|"(?:\\.|[^"\\])*")\s*;', re.S)


PASSED = re.compile(rf'({STRING})|/\*verilator.*?\*/|\s+|' + '|'.join(rf'`{k}{v}(?![\w$])' for k, v in PASS.items()), re.S)


def _squeeze(text):
    """A text after `verilator -E`, without spaces (strings keep theirs: round 36, MEDIUM), `verilator` comments and
    directives (see Skeleton.order_of)."""
    return PASSED.sub(lambda m: m.group(1) or '', text)


# what changes nothing in the chip, once the times are not in its text (TIME); all the rest counts (round 39, MEDIUM)
HARMLESS = re.compile(rf'({STRING})|/\*verilator\s+(?:lint_|tracing_|coverage_|public|(?:no_)?inline_|split_var|isolate_|hier_|unroll_|forceable|tag|fargs)[^*]*\*/|/\*\s*\*/|' +
                      '|'.join(rf'`{k}{v}(?![\w$])' for k, v in PASS.items() if k not in ('default_nettype', 'unconnected_drive', 'nounconnected_drive')) +
                      r'|`default_nettype\s+(?:none|wire)(?![\w$])', re.S)
def _counts(comment):
    """True if Verilator reads a comment of the chip files and it can change the chip."""
    if comment[:2] == '/*':
        comment = comment[:-2]
    m = re.match(r'/[/*]\s*[vV]erilator\s+(.*)$', comment, re.S)
    if m:       # as `verilator -E` writes it: without a comment inside it; what follows
                # `public_flat_rw` is written outside the comment (rounds 41 and 42)
        if re.match('public', m.group(1)):
            return re.fullmatch(r'public\w*', m.group(1).strip()) is None
        text = re.sub(r'/\*.*?\*/', '', m.group(1), flags=re.S).strip()
        return not HARMLESS.fullmatch(f'/*verilator {text}*/')
    return re.match(r'/[/*]\s*(?:synopsys|cadence|pragma|ambit synthesis)\b.*?_case', comment, re.S) is not None


# a number with a unit, whose value depends on the time scale; after a # it is a delay
TIME = re.compile(rf"""({STRING}|/\*.*?\*/|\\\S+|#\s*\d[\d_.]*(?:[munpf]?s)?(?![\w$])|\btime(?:unit|precision)\b[^;]*;)|(?<![\w.$'#])\d[\d_]*(?:\.[\d_]+)?[munpf]?s(?![\w$])|\$time(?:unit|precision)\b""", re.S)


def _chip_text(text):
    """A text after `verilator -E` without the directives and the comments that change nothing in the chip, a space in
    their place: see Skeleton.prove."""
    return _tokens(HARMLESS.sub(lambda m: m.group(1) or ' ', text))


def _constant(text):
    """True if a text is one constant with a string: a string, or `{ }` and `( )` around strings and numbers with a width (round 38,
    MEDIUM: a list of arguments is not an expression)."""
    text = re.sub(rf'{STRING}|{NUMBER}', '""', text) if '"' in text else ''
    while text != '""':
        text, n = re.subn(r'\{\s*""(?:\s*,\s*"")*\s*\}|\(\s*""\s*\)', '""', text)
        if not n:
            return False
    return True


def _joins(a, b):
    """True if two characters written one after the other can be parts of one word or of one operator."""
    def kind(c):
        return 'word' if re.match(r"[\w$'`\\]", c) else '' if c.isspace() or c in '()[]{},;"' else 'operator'
    return bool(a and b and kind(a) and (kind(a) == kind(b) or "'" in a + b or '.' in a + b))


def _tokens(text):
    """A text after `verilator -E` with one space where it separates two parts of a word or of an operator (`| |` is not
    `||`: round 37, MEDIUM) and no other; the comments Verilator reads stay."""
    parts = []
    for i, x in enumerate(re.split(rf'({STRING})', text)):
        parts.append(x if i % 2 else re.sub(r'\s+', ' ', x))
    t = ''.join(parts)
    return re.sub(rf'({STRING})| ', lambda m: m.group(1) or (' ' if _joins(t[m.start() - 1:m.start()], t[m.end():m.end() + 1]) else ''), t)


class Skeleton:
    """The wrapper file without the modules genera.py writes: `items` are texts and ('element', index) in the chip's order.
    `run(*args)` -> the output of `verilator -E -P` with the chip's -I folders, or ErroreGuscio; `unit_items(text,
    elements)` -> the declarations outside the design elements, and the elements (genera.py)."""
    def __init__(self, files, top, folders, run, unit_items):
        self.top, self.run, self.unit_items, self.reader = top, run, unit_items, Reader(files, folders)
        self.files, self.dir = list(files), tempfile.TemporaryDirectory(prefix='fnx_dir_')
        self.base = run(*self.files)
        time = next((m.group(0) for m in TIME.finditer(HARMLESS.sub(lambda m: m.group(1) or ' ', self.base)) if not m.group(1)), None)
        if re.search(r'\$exit(?![\w$])', re.sub(STRING, '', self.base)):     # the converter forgets it (round 40, MEDIUM)
            _stop('$exit in the chip: the wrapper cannot end the program')
        if time:        # the engine has its value with one time scale, a bench can leave another (round 39, MEDIUM)
            _stop(f'{time}: a time used as a value changes with the `timescale, and the wrapper cannot follow it')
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
        self.coded = {}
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
                x.nodes = self.reader.include(m.group(1) or m.group(2), x.where[0], x.chain[1:], x.again is not None) or \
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

    def line_of(self, x):
        return f'\n`line {x.where[1]} "{self.reader.path(x.where[0])}" 0\n'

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
                    r.append(self.line_of(x))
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
        """A text that cannot be in a string (Verilator 5.054, MISURATO: a \\ that begins no escape, as in most escaped
        names, three quotes, or `" ): the wrapper checks which `define of the chip gave it, not the text."""
        if self.literal(x):
            return False
        bodies = self.reader.bodies(x.raw)
        if re.search(r'"""|`"', bodies) or any(m.group(0)[0] == '/' and '"' in m.group(0) for m in re.finditer(
                rf'{STRING}|//[^\n]*|/\*.*?\*/', bodies, re.S)):
            return True
        t = re.sub(rf'({STRING})|\\\r?\n|//[^\n]*|/\*.*?\*/', lambda m: m.group(1) or ' ', bodies, flags=re.S)
        return re.search(r'\\(?![nrtvfa\\"0-7\n]|x[0-9A-Fa-f])', re.sub(r'\\\\', '', t)) is not None

    def literal(self, x):
        """A macro made with `" .. `" whose text is one string: it is compared as it is, not inside another string."""
        return '`"' in self.reader.bodies(x.raw) and re.fullmatch(r'"(?:\\.|[^"\\])*"', self.region(x).strip(), re.S) \
            and '""' not in x.raw

    def code(self, node):
        """True if a piece, or a branch of an `ifdef, has chip text."""
        if isinstance(node, Cond):
            return any(self.code(x) for _h, ns in node.branches for x in ns)
        if node.kind == 'text':
            return bool(re.sub(r'//[^\n]*|/\*.*?\*/', lambda m: '_' if _counts(m.group(0)) else '', node.raw, flags=re.S).strip())
        if node.kind == 'use' and node.id in self.at:
            return not self.effect(node)
        if node.again is not None and not node.nodes:
            if id(node.again) not in self.coded:     # once: headers can include each other (round 37, MEDIUM)
                self.coded[id(node.again)] = any(self.code(x) for x in node.again)
            return self.coded[id(node.again)]
        return node.kind != 'dir' or node.name in ('unconnected_drive', 'nounconnected_drive') or \
            node.name == 'default_nettype' and not re.search(r'\s(?:none|wire)$', node.raw.strip())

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
        self.uses = [x for x in self.uses if x.again is None]
        for x in self.uses:
            if not (x.kind == 'use' and self.effect(x)) and self.by_owner(x):
                self.owned |= self.reader.closure(x.raw) & set(self.reader.defines)
        for x in self.uses:
            if x.kind == 'use' and self.effect(x):
                bad = {n for n in self.owned if re.search(rf'`define{SPACE}{re.escape(n)}\b', self.reader.bodies(x.raw), re.S)}
                if bad:
                    _stop(f'macro {min(bad)} defined by another macro, with a text that cannot be compared')
        self.flags = {}         # {such a macro: the different `define of it in the chip}
        for x in leaves:
            if x.name == 'define' and x.arg in self.owned and x.raw not in self.flags.setdefault(x.arg, []):
                self.flags[x.arg].append(x.raw)
        # `timing_off` ends with its file or header, with a lint_restore, or with `timing_on`: the copied packages would have to follow
        # all of them (rounds 41 to 43, MEDIUM), so a chip that needs it stops
        plain = lambda text, more='': re.sub(rf'\\\S+|{STRING}{more}', ' ', text, flags=re.S)
        if re.search(r'/\*verilator\s+timing_off\b', plain(self.text)):
            for k, n, a, b in self.elements:
                if k == 'package' and re.search(r'[#@]|\b(wait|fork)\b', plain(self.text[a:b], r'|/\*.*?\*/')):
                    _stop(f'package {n} has delays, waits or a fork and the chip has a `timing_off` comment')
        self.starts, self.package_of = {}, {}
        for i, (k, n, a, b) in enumerate(self.elements):
            first = self.order[bisect.bisect_right(self.offsets, a) - 1]
            last = self.order[bisect.bisect_left(self.offsets, b) - 1]
            self.starts.setdefault(first, []).append(i)
            if k == 'package':
                p = self.order.index(first), self.order.index(last)
                whole = self.text[self.at[first]:self.next[last]]
                end = next((j for j in self.order[p[0]:p[1] + 1] if self.region(leaves[j]).lstrip().startswith('endpackage')), None)
                if re.sub(r'/\*verilator.*?\*/|\s+', '', whole) != re.sub(r'/\*verilator.*?\*/|\s+', '', self.text[a:b]) or end is None:
                    _stop(f'package {n}: it does not begin and end with its own pieces')
                for j in self.order[p[0]:p[1] + 1]:
                    self.package_of[j] = i, end, last
        self.places = self.package_checks()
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
        """{number: string} of the strings of the checks in an output of `verilator -E`."""
        return dict(CHECK.findall(out))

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
            self.file_start = min((self.at[x.id] for x in taken), default=0)
            open_keywords = sum((x.name == 'begin_keywords') - (x.name == 'end_keywords') for x in taken)
            self.walk(t)
        for n in sorted(self.flags):
            self.set_flag(n, None)
        for k, name in trials:      # a trial in a header that the bench has read before
            self.new_keywords(f"`ifndef FNX_TRIED_{k}\nlocalparam string {self.string_name(k, name)} = "
                              f"{_quoted('FNX_OWN')};\n`endif", True)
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
                self.line('`endif')
            else:
                self.piece(x)

    def only_packages(self, c):
        """A guarded header with packages and no other chip text, and no macro to compare in them: if it was read before
        the wrapper, by another wrapper of a chip with the same header, the package is the same if its mark is (the
        wrapper's module reads it); a package of the bench has no mark and stops the build."""
        return c.header and all(x.id in self.package_of and x.kind != 'use' for x in _walk(c.branches[0][1])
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
                for y in self.places.get(('before', i), ()):
                    self.check(y)
        for y in self.places.get(x.id, ()):
            self.check(y, x)
        if package and x.id == next(iter(j for j in self.order if self.package_of.get(j, (None,))[0] == package[0])):
            # the package gives the warnings it gives in the chip, and its comments do not touch the wrapper's own (round 39, MEDIUM)
            self.line('/* verilator lint_save */' + self.lint_off(x))
        if package and x.id == package[1]:
            self.put(('mark', package[0]))
        copy = package or x.id in self.unit_time
        if x.kind == 'dir':
            self.directive(x, package)
        elif x.kind == 'use' and self.effect(x):
            if not self.only_directives(x):
                for n in sorted(self.tested_in_bodies(x)):
                    self.name_check(x, n)
            if self.trials and '`undefineall' in self.reader.bodies(x.raw):
                _stop(f'an `undefineall after macro {self.trials[0][1]}, whose text cannot be compared')
            self.line(x.raw)
            self.done.clear()
        elif x.kind == 'include':
            if x.id in self.at:
                if x.again is None:
                    if package:
                        _stop('an `include named by a macro inside a package')
                    self.check(x)
                self.walk(x.nodes)
            elif x.again is not None:       # the guard of a header read before is not defined: not as in the chip
                self.line(f'`FNX_GUSCIO_FERMO_la_macro_{x.name}_non_e_definita_nel_banco_e_cambia_il_chip')
        elif copy and x.kind != 'missing':
            if package and x.kind == 'use' and self.by_owner(x):
                self.check(x)
            # the first character that comes, also after a macro without text (round 38, LOW)
            before = self.text[max(self.at[x.id] - 9, 0):self.at[x.id]]
            glued = package and (_joins(before[-1:], self.text[self.at[x.id]:][:1]) or re.search(r'\d[eE][+-]$', before))
            if package and not glued:       # `__LINE__ and `__FILE__ in a macro, and the messages of $error, are the chip's
                self.put(self.line_of(x))
            elif package and x.kind == 'use' and self.reader.closure(x.raw) & {'__LINE__', '__FILE__'}:
                _stop(f'macro {x.name}, with `__LINE__ or `__FILE__, written after a name or an operator without a space')
            raw = x.raw
            if package and 'endpackage' in raw:     # a lint comment after it is not for the wrapper (round 40, MEDIUM)
                a, b, c = raw.partition('endpackage')
                raw = a + b + re.sub(r'//\s*[vV]erilator\s+lint_[^\n]*|/\*\s*[vV]erilator\s+lint_.*?\*/', ' ', c, flags=re.S)
            self.put(raw + x.after)
        if x.kind == 'use' and x.id in self.at and not self.effect(x) and not package:
            self.check(x)
        if package and x.id == package[2]:
            self.line('\n/* verilator lint_restore */')
            self.put(('line',))
            for y in self.places.get(('after', package[0]), ()):
                self.check(y)

    def lint_off(self, x):
        """The comments that switch off, where a piece begins, the warnings the chip's comments have switched off there (each
        file starts again). Only warnings, never a value: what a header switches off or on counts here after its end too."""
        off, saved = set(), []
        for m in re.finditer(rf'{STRING}|/\*verilator\s+lint_(off|on|save|restore)\b([^*]*)\*/', self.text[self.file_start:self.at[x.id]], re.S):
            names = set(re.findall(r'\w+', m.group(2) or ''))
            if m.group(1) == 'save':
                saved.append(off)
            elif m.group(1) == 'restore' and saved:
                off = saved.pop()
            elif m.group(1) in ('off', 'on'):
                off = off | names if m.group(1) == 'off' else off - names
        return ''.join(f' /* verilator lint_off {n} */' for n in sorted(off))

    def directive(self, x, package):
        owned = x.name == 'define' and x.arg in self.owned
        if owned:
            # does a command-line define win over this one? A trial value, then the real one
            # (through FNX_TRIAL: in a branch not taken Verilator still wants the arguments of a macro that has them)
            self.line(f'`define {x.arg} FNX_OWN\n`define FNX_TRIAL `{x.arg}')
            self.string(x, '`FNX_TRIAL', x.arg, inside=x if package else None)
            self.line('`undef FNX_TRIAL')
            if not package:
                self.line(f'`define FNX_TRIED_{x.id}')
                self.trials.append((x.id, x.arg))
            self.line(f'`undef {x.arg}')
        if self.trials and x.name == 'undefineall':     # FNX_TRIED_ would be lost (found by fuzz_env.py, round 38)
            _stop(f'an `undefineall after macro {self.trials[0][1]}, whose text cannot be compared')
        self.line(x.raw)
        if x.arg in self.flags and x.name in ('define', 'undef'):
            self.set_flag(x.arg, x.raw if owned else None)
        names = self.touched(x)
        if names is None:
            self.done.clear()
        elif names:     # a macro of the bench can use any name (round 36, HIGH): each text is compared again
            self.done = {k for k in self.done if k[0] != 'use' and k[2] not in names}

    def set_flag(self, n, raw):
        """FNX_SET_NAME_K is defined where the last `define of NAME is the K-th one of the chip (round 36, MEDIUM: one flag
        for all of them did not see which one)."""
        for k, y in enumerate(self.flags[n]):
            self.line(f'`{"define" if y == raw else "undef"} FNX_SET_{n}_{k}')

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

    def check(self, x, inside=None):
        """At a macro use: the text it gives, and the state of the names it tests, are the ones of the chip. `inside`: the
        piece of a package before which the check stands."""
        key = ('use', x.raw)
        if key in self.done:
            return
        self.done.add(key)
        if self.by_owner(x):
            for n in sorted(self.reader.closure(x.raw) - {'__LINE__', '__FILE__'}):
                for k in range(len(self.flags.get(n, ()))):
                    self.name_check(x, f'FNX_SET_{n}_{k}', f'macro_{n}_not_the_one_of_the_chip', n)
                self.name_check(x, n)
            for n in sorted(self.tested_in_bodies(x)):
                self.name_check(x, n)
            return
        self.string(x, x.raw, x.name, bool(self.reader.closure(x.raw) & {'__LINE__', '__FILE__'}), inside)
        for n in sorted(self.names.get(x.id, ())):
            self.name_check(x, n)

    def string(self, x, raw, name, position=False, inside=None):
        if inside:
            i = self.package_of[inside.id][0]
            if self.keywords or not self.between_items(i, inside):
                _stop(f'package {self.elements[i][1]}: macro {name} is used between directives that can change it, and '
                      f'cannot be compared there')
        if self.keywords:
            self.line('`begin_keywords "1800-2017"')
        self.line(STR)
        if position:        # `__LINE__ and `__FILE__ in the text: always the same ones
            self.line('`line 1 "chip" 0')
        self.line(f'localparam string {self.string_name(x.id, name)} = {raw if x.name != "define" and self.literal(x) else f"`FNX_STR({raw})"};')
        text = self.region(x).strip() if x.kind == 'use' else ''
        bits = '"' in text and '"""' not in text and not self.literal(x)
        if bits:        # a `string` loses \000: the bits of the text are compared too (rounds 37 and 38, MEDIUM)
            if position:
                self.line('`line 1 "chip" 0')
            self.line(f'localparam {self.string_name(x.id, name, "bits")} = {{"", `FNX_STR({raw})}};')
        if position:
            self.put(('line',))
        self.line('`undef FNX_STR\n`undef FNX_QUOTES')
        value = not position and '"""' not in text and _constant(text)
        if value:       # \" is " in the text: a constant is compared as bits too (round 37, MEDIUM)
            self.line(f'`line 1 "FNX_GUSCIO_FERMO_macro_{name}_not_the_one_of_the_chip" 0')
            self.line(f'localparam {self.string_name(x.id, name, "value")} = {{"", {raw}}};')
            self.put(('line',))
        if self.keywords:
            self.line('`end_keywords')
        self.checks.append((x.id, name, self.package_of[inside.id][0] if inside else None, text if value else None, bits))

    def string_name(self, k, name, kind='text'):
        return f'FNX_GUSCIO_FERMO_macro_{name}_{self.top}_{kind}_{k}'

    def name_check(self, x, n, message=None, macro=None):
        key = ('name', n, macro or n)
        if key in self.done:
            return
        self.done.add(key)
        if (x.id, n) not in self.state:
            self.line(f'`ifdef {n}\nFNXD_{x.id}_1_{n}\n`else\nFNXD_{x.id}_0_{n}\n`endif')
            return
        defined = self.state[x.id, n]
        message = message or f'la_macro_{n}_{"non_e" if defined else "e"}_definita_nel_banco_e_cambia_il_chip'
        self.line(f'`{"ifndef" if defined else "ifdef"} {n}\n`FNX_GUSCIO_FERMO_{message}\n`endif')

    def package_checks(self):
        """Where the text of each macro a package uses is compared -> {place: uses}: after the package or before it, if no
        directive of the package stands between; else inside it, before the next directive (its id). Any directive on
        any macro counts, because a macro of the bench can use any name."""
        places = {}
        for i in {p[0] for p in self.package_of.values()}:
            leaves = [self.reader.leaves[j] for j in self.order if self.package_of.get(j, (None,))[0] == i]
            changes = [p for p, x in enumerate(leaves) if self.touched(x) != set()]
            for p, x in enumerate(leaves):
                if x.kind == 'use' and not self.effect(x) and not self.by_owner(x):     # else where it is used
                    place = ('after', i) if all(q < p for q in changes) else ('before', i) if all(q > p for q in changes) \
                        else leaves[next(q for q in changes if q > p)].id
                    places.setdefault(place, []).append(x)
        return places

    def between_items(self, i, x):
        """True if a piece of package i begins between two of its items (if this is wrong the wrapper does not build)."""
        text = re.sub(rf'{STRING}|/\*.*?\*/|{MIXED}[^\n]*', ' ', self.text[self.elements[i][2]:self.at[x.id]], flags=re.S)
        text = re.sub(rf'\b(end\w*)\s*:\s*{NAME}', r'\1', text)
        # one line without a body: a prototype, a forward declaration
        text = re.sub(r'\b(?:typedef\s+class|import|export|extern|pure\s+virtual)\b[^;]*;', ';', text)
        opened = len(re.findall(r'[(\[{]|\b(?:function|task|class|begin|(?:rand)?case[xz]?|covergroup|property|sequence)\b', text))
        closed = len(re.findall(r'[)\]}]|\bend(?:function|task|class|case|group|property|sequence)?\b', text))
        return opened == closed and re.search(r'(?:;|\}|\bend\w*)\s*\Z', text) is not None

    def render(self, items, element=None, mark=None, name='wrapper.sv', above=0):
        """The file: `element(i)` -> the text of a module, `mark(i)` -> the mark inside a package; `above` lines come before."""
        out, lines, counted = [], above + 2, 0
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
                lines, counted = lines + sum(y.count('\n') for y in out[counted:]), len(out)
                out.append(f'`line {lines} "{name}" 0\n')
        return ''.join(out)

    def new_keywords(self, text, put=False):
        text = f'`begin_keywords "1800-2017"\n{text}\n`end_keywords\n' if self.keywords else text + '\n'
        return self.line(text.rstrip('\n')) if put else text

    def compared(self):
        """The lines of the wrapper's module that compare the macro texts. The strings are after it in the file, outside
        the modules (a module there would add its time precision to the simulation's): Verilator 5.054 takes them
        (MISURATO; `controlla_costruzione` builds the wrapper)."""
        r = []
        for k, name, i, value, bits in self.checks:
            scope = '' if i is None else f'{self.elements[i][1]}::'
            other = f'{scope}{self.string_name(k, name)} != {_plain(self.expected.get(k, _quoted(str())))}'
            for kind, chip in (('bits', self.expected.get(k) if bits else None), ('value', value)):
                if chip is not None:
                    mine, chip = scope + self.string_name(k, name, kind), f'{{"", {chip}}}'
                    other = f'$bits({mine}) != $bits({chip}) || {mine} !== {chip} || {other}'
            r += [f'  if ({other}) begin : fnx_stop_{k}',
                  f'    FNX_GUSCIO_FERMO_macro_{name}_not_the_one_of_the_chip fnx_stop();', '  end']
        return r

    # --- the proof

    def package_text(self, text, i):
        m = re.search(rf'(?<![\w$])package\s+(?:static\s+|automatic\s+)?{re.escape(self.elements[i][1])}(?![\w$]).*?\bendpackage\b',
                      text, re.S)
        return m.group(0) if m else ''

    def order_of(self, text):
        """The design elements of the chip and the directives that count for them, in the order of a text."""
        names = '|'.join(rf'(?<!virtual ){k}\s+(?:static\s+|automatic\s+)?{re.escape(n)}(?![\w$])' for k, n, *_x in self.elements)
        kept = [k for k in PASS if k not in ('default_nettype', 'begin_keywords', 'end_keywords', 'pragma')]
        return [re.sub(r'\s+', '', m.group(0)).replace('static', '').replace('automatic', '') for m in re.finditer(
            rf'{STRING}|/\*.*?\*/|\b(?:{names})|`(?:' + '|'.join(rf'{k}(?![\w$]){PASS[k]}' for k in kept) + ')', text, re.S)
            if m.group(0)[0] not in '"/']

    def paths(self, nodes, need=()):
        """The names that must be defined to reach each branch of each `ifdef, inside the ones around it."""
        for x in nodes:
            if isinstance(x, Leaf):
                yield from self.paths(x.nodes, need) if x.kind == 'include' else ()
                continue
            for h, ns in x.branches:
                m = re.fullmatch(rf'`(\w+) ({NAME})', x.branches[0][0] if h == '`else' else h)
                wanted = m and (m.group(1) == 'ifndef' if h == '`else' else m.group(1) != 'ifndef')
                path = tuple(dict.fromkeys([*need, m.group(2)])) if wanted else need
                yield path
                yield from self.paths(ns, path)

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
        # the names the chip's text or an `ifdef depends on, one by one; the others (a header with thousands of constants)
        # only change the macros at the end, 16 at a time (round 37, LOW: minutes)
        needed = tested.union(*(reader.closure(x.raw) for x in reader.leaves if x.kind in ('use', 'include') and x.id in self.at))
        alone = [n for n in names if n in needed]
        rest = [n for n in names if n not in needed]
        groups = [rest[i:i + 16] for i in range(0, len(rest), 16)]
        for g in groups:
            out += [(f'{" ".join(g)} defined', ''.join(map(define, g)), []), (f'-D {" ".join(g)}', '', [f"-D{n}=8'd77" for n in g]),
                    (f'{" ".join(g)} defined empty', ''.join(define(n, '') for n in g), []),
                    (f'all but {" ".join(g)}', ''.join(define(n) for n in names if n not in g), [])]
        for n in alone:
            out += [(f'{n} defined', define(n), []), (f'-D{n}', '', [f"-D{n}=8'd77"]), (f'{n} defined empty', define(n, ''), [])]
        for n in sorted(set(names) & builtin):
            out.append((f'-U{n}', '', [f'-U{n}']))
        out.append(('--no-timing', '', ['--no-timing']))
        guards = {c.header for c in reader.conds if c.header}
        free = [n for n in names if n not in guards]
        out += [('all defined', ''.join(map(define, names)), []), ('all -D', '', [f'-D{n}' for n in names]),
                ('all but the guards', ''.join(map(define, free)), []), ('all but the guards -D', '', [f'-D{n}' for n in free])]
        out += [(f'all but {n}', ''.join(define(x) for x in names if x != n), []) for n in alone]
        r = random.Random(1)
        for _ in range(min(len(names), 30)):
            two = r.sample(names, min(r.choice((2, 2, 3)), len(names)))
            out.append((f'{" ".join(two)} defined', ''.join(map(define, two)), []))
        pairs = [(x, y) for x in sorted(tested - known) for y in sorted(tested - known) if x < y]
        for x, y in r.sample(pairs, min(len(pairs), 40)):       # from the files as they are, not from what was read
            out.append((f'{x} {y} defined', define(x) + define(y), []))
        for path in sorted({p for t in reader.trees for p in self.paths(t) if len(p) > 1}):
            out += [(f'{" ".join(path)} defined together', ''.join(map(define, path)), []),
                    (f'-D {" ".join(path)}', '', [f'-D{n}' for n in path])]
        # a macro of the bench made with another macro that the chip changes later: right at its first use
        plain = {n: re.sub(r'//[^\n]*|/\*.*?\*/|\\\r?\n', ' ', ds[0][1], flags=re.S).strip() for n, ds in sorted(reader.defines.items())
                 if ds[0][0] is None and n not in guards}
        pairs = [(n, m) for n in plain if plain[n] and n in used for m in plain if m != n]
        for n, m in r.sample(pairs, min(len(pairs), 40)):
            out.append((f'{n} made with {m}', define(m, ' ' + plain[n]) + define(n, f' `{m}'), []))
        # words that are no macro of the chip: if one changes it, the reader has missed a name
        others = sorted(words - set(names) - known)
        out += [('other words', ''.join(map(define, others)), [])]
        headers = [f'`include "{h}"\n' for h in reader.headers]
        both = ''.join(headers)
        out += [(f'{h.strip()} before', h, []) for h in headers]
        if headers:
            out += [('all headers before', both, []), ('all headers and a time scale before', both + '`timescale 1us/10ns\n', [])]
            for g in [[n] for n in alone if n in reader.defines] + groups:
                gone = both + ''.join(f'`undef {n}\n' for n in g if n in reader.defines)
                out += [(f'all headers before, then {" ".join(g)} changed', gone + ''.join(map(define, g)), []),
                        (f'all headers before, then {" ".join(g)} removed', gone, [])]
        out.append(('a time scale before', '`timescale 1us/10ns\n', []))
        return out

    def prove(self, words, builtin, last_list):
        """Chip and wrapper through the preprocessor in every context: the wrapper stops, or the chip's text is the one
        it was made with and the two leave the same macros and the same directives around the same modules.
        `last_list(output of --dump-defines)` -> the lines of the macros at the end. -> what was measured, for the report."""
        wrapper = self.write('wrapper.sv', self.render(self.items, mark=lambda i: f'FNX_MARK_{i}'))
        packages = [i for i, x in enumerate(self.elements) if x[0] == 'package']
        empty = self.write('empty.v', '\n')
        base = _chip_text(self.base)
        folders = [f'-I{c}' for c in self.reader.folders]

        def one(numbered):
            i_context, (label, before, args) = numbered
            pre = self.write(f'before_{i_context}.v', before + '\nFNXP_END\n')

            def text(files):
                return self.run(*args, *folders, pre, *files).split('FNXP_END', 1)[1]
            try:
                chip = text(self.files)
            except ErroreGuscio:
                return 'no chip', label
            if '`timescale' in re.sub(STRING, '', _chip_text(chip)):        # a time scale Verilator does not take (it can come from a -D)
                return 'no chip', label
            same = _chip_text(chip) == base
            try:
                got = text([wrapper])
            except ErroreGuscio as e:
                return ('false stop' if same else 'stop'), f'{label}: {e}'
            strings = self.strings(got)
            outside = VALUE.sub('', CHECK.sub('', got))
            if '`FNX_GUSCIO_FERMO_' in got or self.unit_items(outside) or \
                    any(got.count(f' FNX_MARK_{i} ') != 1 for i in packages) or any(strings.get(str(k)) != self.expected[k] for k, *_x in self.checks):
                return ('false stop' if same else 'stop'), label
            if not same:
                return 'wrong', f'{label}: the chip has another text and the wrapper does not stop'
            if self.order_of(chip) != self.order_of(got):
                return 'wrong', f'{label}: other directives around the modules: {self.order_of(chip)} {self.order_of(got)}'
            for i in packages:
                # with nothing around it the package has the chip's comments for Verilator too
                a, b = ((_chip_text if i_context else _tokens)(self.package_text(t, i).replace(f' FNX_MARK_{i} ', '')) for t in (chip, outside))
                if a != b:
                    return 'wrong', f'{label}: other text in package {self.elements[i][1]}'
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
