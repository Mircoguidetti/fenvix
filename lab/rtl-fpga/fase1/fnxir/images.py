"""Memory images: the first contents of a memory, from a $readmemh/$readmemb file or from the circuit itself.

This module is the only place that knows
- how a file is read (`read_file`): the same as Verilator 5.054 (`VL_READMEM_N` in verilated.cpp), except that a missing file and the digits
  x and z are an error here: there Verilator goes on with values that depend on its options;
- the lines of the FNX-IR text (`lines`, `Reader`): contract FNX-IR.md, versions 100 and 102;
- the fields of the compiled program (`to_document`, `from_document`): contract ISA.md, `isa` 101, 102, 104, 105.
"""
import hashlib
import os
import re
import sys
import urllib.parse

PER_LINE = 16
NO_END = (1 << 64) - 1                  # what Verilator passes when the call has no end address


class ImageError(Exception):
    pass


def tell(text):
    """what happens to a warning when whoever loads an image does not ask for it: it is not lost"""
    print(f'image: {text}', file=sys.stderr)


class Image:
    """`words`: {index from 0: value other than 0}. `form`: 'hex', 'bin' or None (no file in the circuit: whoever gives one says it).
    `lsb`: lowest address of the array in the source. `start`, `end`: those of the call, None if there are none.
    `loadable`: every value computed from the contents can be computed again (the plan, 1.3); if not the image cannot be replaced."""

    def __init__(self, words, loadable, form=None, lsb=0, start=None, end=None, sha256=None, path=None):
        self.words = {i: v for i, v in sorted(words.items()) if v}
        self.loadable, self.form, self.lsb, self.start, self.end, self.sha256, self.path = loadable, form, lsb, start, end, sha256, path

    def check(self, name, width, depth):
        def want(ok, what):
            if not ok:
                raise ImageError(f'image of {name}: {what}')
        want(type(self.loadable) is bool, 'loadable or fixed')
        want(self.form in (None, 'hex', 'bin'), f'format {self.form!r}')
        want(type(self.lsb) is int and self.lsb >= 0, f'lowest address {self.lsb!r}')
        for x in (self.start, self.end):
            want(x is None or type(x) is int and x >= 0, f'address {x!r}')
        want((self.form is None) == (self.start is None), 'a format without a start address, or the contrary')
        want(self.end is None or self.start is not None, 'an end address without a start')
        want((self.path is None) == (self.sha256 is None), 'a path without its sha256, or the contrary')
        want(self.path is None or self.path != '' and self.form is not None, 'a file without a format')
        want(self.sha256 is None or re.fullmatch('[0-9a-f]{64}', self.sha256), 'sha256 malformed')
        for i, v in self.words.items():
            want(type(i) is int and 0 <= i < depth, f'word {i!r} out of the {depth} of the memory')
            want(type(v) is int and 0 < v < 1 << width, f'word {i}: value out of {width} bits')
        return self

    def contents(self, depth):
        out = [0] * depth
        for i, v in self.words.items():
            out[i] = v
        return out

    def fixed(self):
        """the same image, for a circuit in which something has already been computed from it"""
        return Image(self.words, False, self.form, self.lsb, self.start, self.end, self.sha256, self.path)

    def replaced(self, name, width, depth, path, form=None, warn=tell):
        """the image of another file, read as the call in the source would read it. All the contents are the new ones: 0 where the file says
        nothing."""
        if not self.loadable:
            raise ImageError(f'memory {name}: its image is fixed, a value computed from the contents is already in the circuit')
        if self.form is None:
            if form is None:
                raise ImageError(f'memory {name}: no file in the circuit, so the format must be given (hex or bin)')
            start, end = self.lsb, None
        else:
            if form is not None and form != self.form:
                raise ImageError(f'memory {name}: the circuit reads a {self.form} file, not {form}')
            form, start, end = self.form, self.start, self.end
        words, sha = read_file(path, form, width, depth, self.lsb, start, end, warn)
        return Image(words, True, form, self.lsb, start, end, sha, os.path.abspath(path))


# ---- the file

HEX = frozenset(b'0123456789abcdefABCDEF')
STATE4 = frozenset(b'01xXzZ')
SPACE = frozenset(b'\t \r\f')


def tokens(data, form, start, end):
    """the (address, digits, line) of a file, in order: one character at a time, like `VlReadMem::get`. At the end `(None, last address, had an
    `@`)`."""
    if form not in ('hex', 'bin'):
        raise ImageError(f'format {form!r}: hex or bin')
    address, down, line, any_address = start, start > (NO_END if end is None else end), 1, False
    word, reading, to_eol, to_comment, last, i = '', False, False, False, 32, 0
    n = len(data)
    while i < n:
        c = data[i]
        if c == 95:                                             # `_` counts nowhere, not even as the last character seen
            i += 1
            continue
        digit = c in HEX or c in STATE4
        if word and not digit:                                  # the word is over; this character is read again
            yield address, word, line
            address, word, last = (address + (-1 if down else 1)) & NO_END, '', 32
            continue
        i += 1
        if c == 10:
            line, to_eol, reading = line + 1, False, False
        elif c in SPACE:
            reading = False
        elif to_comment and last == 42 and c == 47:
            to_comment = reading = False
        elif not to_eol and not to_comment:
            if last == 47 and c == 42:
                to_comment = True
            elif last == 47 and c == 47:
                to_eol = True
            elif c == 47:
                pass
            elif c == 35:
                to_eol = True
            elif c == 64:
                reading, any_address, address = True, True, 0
            elif reading and c in HEX:
                address = ((address << 4) + int(chr(c), 16)) & NO_END
            elif reading and digit:
                raise ImageError(f'line {line}: x or z in an address')
            elif digit:
                word += chr(c)
                if form == 'bin' and c not in STATE4:
                    raise ImageError(f'line {line}: digit {chr(c)!r} in a binary file')
            else:
                raise ImageError(f'line {line}: character {chr(c)!r} out of place')
        last = c
    if word:
        yield address, word, line
    yield None, address, any_address


def read_data(data, form, width, depth, lsb=0, start=None, end=None, warn=tell):
    """the words of an image file, {index from 0: value}: also the 0 that the file writes"""
    start = lsb if start is None else max(start, lsb)
    shift, words, cut = 4 if form == 'hex' else 1, {}, 0
    for address, word, line in tokens(data, form, start, end):
        if address is None:
            last, any_address = word, line
            before = last >= end if end is not None and start > end else end is not None and last <= end
            if before and not any_address:
                warn('the file ends before the last address asked for: the words after it stay as they were')
            break
        if not lsb <= address < lsb + depth:
            raise ImageError(f'line {line}: address {address:#x} out of the memory ({lsb:#x} to {lsb + depth - 1:#x})')
        if set(word) & set('xXzZ'):
            raise ImageError(f'line {line}: digits x or z, whose value is not defined')
        v = int(word, 1 << shift)
        cut += v >> width != 0
        words[address - lsb] = v & (1 << width) - 1
    if cut:
        warn(f'{cut} words wider than {width} bits: the high digits are lost, as in Verilator')
    return words


def read_file(path, form, width, depth, lsb=0, start=None, end=None, warn=tell):
    """-> (words, sha256 of the file)"""
    try:
        with open(path, 'rb') as f:
            data = f.read()
    except OSError as e:
        raise ImageError(f'{path}: {e.strerror}') from None
    try:
        return read_data(data, form, width, depth, lsb, start, end, lambda t: warn(f'{path}: {t}')), hashlib.sha256(data).hexdigest()
    except ImageError as e:
        raise ImageError(f'{path}: {e}') from None


# ---- the FNX-IR text

def lines(i, image):
    """the lines of the image of memory %i"""
    dash = lambda x: '-' if x is None else str(x)
    path = '-' if image.path is None else urllib.parse.quote(image.path, safe='/', errors='surrogateescape').replace('//', '/%2F')    # `//` starts a comment
    out = [f'image %{i} {"loadable" if image.loadable else "fixed"} {dash(image.form)} {image.lsb} {dash(image.start)} {dash(image.end)} '
           f'{dash(image.sha256)} {path}']
    for row in sorted({k // PER_LINE for k in image.words}):
        out.append(f'words %{i} {row * PER_LINE} ' + ' '.join(f'{image.words.get(k, 0):x}' for k in range(row * PER_LINE, (row + 1) * PER_LINE)))
    return out


class Reader:
    """reads those lines back, strictly: what `lines` would not write is an error. `memories`: {id: (name, width, depth)}"""

    def __init__(self, memories):
        self.memories, self.images, self.last = memories, {}, {}

    @staticmethod
    def _number(t):
        if not re.fullmatch('0|[1-9][0-9]*', t):
            raise ImageError(f'number expected, found {t!r}')
        return int(t)

    def _memory(self, t):
        if not re.fullmatch('%[0-9]+', t) or int(t[1:]) not in self.memories:
            raise ImageError(f'{t} is not a memory')
        return int(t[1:])

    def image(self, p):
        if len(p) != 9:
            raise ImageError(f'{len(p)} fields, 9 expected')
        i = self._memory(p[1])
        if i in self.images:
            raise ImageError(f'{p[1]}: a second image')
        if p[2] not in ('loadable', 'fixed'):
            raise ImageError(f'{p[2]!r}: loadable or fixed expected')
        number = lambda t: None if t == '-' else self._number(t)
        path = None if p[8] == '-' else urllib.parse.unquote(p[8], errors='surrogateescape')
        self.images[i] = Image({}, p[2] == 'loadable', None if p[3] == '-' else p[3], self._number(p[4]), number(p[5]), number(p[6]),
                               None if p[7] == '-' else p[7], path)
        self.last[i] = -PER_LINE
        if lines(i, self.images[i])[0].split() != p:
            raise ImageError('not written in the only way allowed')

    def words(self, p):
        i = self._memory(p[1]) if len(p) > 1 else None
        if i not in self.images:
            raise ImageError('words without their image')
        name, width, depth = self.memories[i]
        if len(p) != 3 + PER_LINE:
            raise ImageError(f'{len(p) - 3} words, {PER_LINE} expected')
        k = self._number(p[2])
        if k % PER_LINE or k <= self.last[i]:
            raise ImageError(f'words from {k}: not a multiple of {PER_LINE}, or not in order')
        self.last[i] = k
        if any(not re.fullmatch('0|[1-9a-f][0-9a-f]*', x) for x in p[3:]):
            raise ImageError('a word that is not a hexadecimal number')
        row = {k + j: int(x, 16) for j, x in enumerate(p[3:]) if x != '0'}
        if not row:
            raise ImageError('a line of zeros')
        if max(row) >= depth or max(row.values()) >> width:
            raise ImageError(f'word out of the memory {name}, or wider than its {width} bits')
        self.images[i].words.update(row)

    def end(self):
        for i, image in self.images.items():
            image.check(*self.memories[i])
        return self.images


# ---- the compiled program

FIELDS = ('format', 'lsb', 'start', 'end', 'sha256', 'path', 'words')


def to_document(image):
    return {'format': image.form, 'lsb': image.lsb, 'start': image.start, 'end': image.end, 'sha256': image.sha256, 'path': image.path,
            'words': [[i, f'{v:x}'] for i, v in image.words.items()]}


def from_document(name, x, width, depth, loadable):
    if type(x) is not dict or set(x) != set(FIELDS) or type(x['words']) is not list:
        raise ImageError(f'image of {name}: fields missing or unknown')
    words, last = {}, -1
    for w in x['words']:
        if type(w) not in (list, tuple) or len(w) != 2 or type(w[0]) is not int or w[0] <= last or type(w[1]) is not str or \
                not re.fullmatch('[1-9a-f][0-9a-f]*', w[1]):
            raise ImageError(f'image of {name}: word {w!r}')
        last = w[0]
        words[last] = int(w[1], 16)
    return Image(words, loadable, x['format'], x['lsb'], x['start'], x['end'], x['sha256'], x['path']).check(name, width, depth)


class ProgramImages:
    """The part of a compiled program that is about images, read and checked: `images` {memory: Image}, `loadable` [memory], `derived` (derived.py).
    `memories`: {name: (width, depth)}; `registers`: {name: width}. A program without images may only have `loadable` if its version allows deposits
    (`deposits`: ISA v4 and v5), and there it says which memories may be written from outside."""

    KEYS = ('immagini', 'loadable', 'derivati')

    def __init__(self, doc, memories, registers, deposits=False):
        import derived                                          # here: a program without images does not need the operations
        self.images, self.derived = {}, []
        with_images = doc['isa'] >= 100
        missing, extra = [k for k in self.KEYS if k not in doc], [k for k in self.KEYS if k in doc and not (deposits and k != 'immagini')]
        if with_images and missing or not with_images and extra:
            raise ImageError(f'isa {doc["isa"]}: ' + (f'{missing} missing' if with_images else f'{extra} only from 100 on'))
        self.loadable = doc.get('loadable', [])
        if type(self.loadable) is not list or any(type(n) is not str or n not in memories for n in self.loadable) or len(set(self.loadable)) != len(self.loadable):
            raise ImageError('loadable: a list of names of memories, each of them once')
        if not with_images:
            return
        if type(doc['immagini']) is not dict or not doc['immagini'] or not set(doc['immagini']) <= set(memories):
            raise ImageError('immagini: at least one, each with the name of a memory')
        self.images = {n: from_document(n, x, *memories[n], n in self.loadable) for n, x in doc['immagini'].items()}
        try:                                                    # ISA v4 §8: an address may also read a part of a register that has a name of its own
            derived.check(doc['derivati'], registers, memories, doc.get('pacchi') or {})
        except derived.DerivedError as e:
            raise ImageError(str(e)) from None
        self.derived = doc['derivati']


def replace_in_document(doc, name, path, form=None, warn=tell):
    """The same program with the file `path` in the memory `name` (the plan, 1.4), before cycle 0: the contents and every register of `derivati`, in all
    its places. `doc`: a document that a model has accepted, of any version from 100 on; it is not changed."""
    import derived
    memories = {n: (d['w'], d['profondita']) for n, d in doc['memorie'].items()}
    widths = {n: d['w'] for n, d in doc['registri'].items()}
    p = ProgramImages(doc, memories, widths)
    if name not in memories:
        raise ImageError(f'memory {name}: not in the program (wrong name, or no output needs it and the compiler has taken it away)')
    if name not in p.loadable or name not in p.images:
        raise ImageError(f'memory {name}: the program does not say that its contents can be changed')
    shared = [n for n, x in p.images.items() if n != name and x.path is not None and x.path == p.images[name].path]
    if shared:
        warn(f'{p.images[name].path} also fills {", ".join(shared)}: there the contents stay as they were')
    p.images[name] = p.images[name].replaced(name, *memories[name], path, form, warn)
    lane = doc['NX'] * doc['NY']                                 # ISA v5: the lane is the core with this number, and it has a list of its own
    start = {(c['fpga'], c['core']): dict(c['init']) for c in doc['core']}
    start.update({(c['fpga'], lane): dict(c['init']) for c in doc.get('corsie') or ()})
    boxes = {(c['fpga'], c['core']): dict(c['cassetta']) for c in doc['core'] if 'cassetta' in c}
    parts = doc.get('pacchi') or {}

    def now(n):
        if n in parts:
            return now(parts[n]['registro']) >> parts[n]['bit'] & (1 << parts[n]['w']) - 1
        return sum(start[f, c].get(r, 0) << 16 * j for j, (f, c, r) in enumerate(doc['registri'][n]['padrone']))
    late = {d['registro'] for d in p.derived}
    widths.update({n: x['w'] for n, x in parts.items()})
    new = derived.values(p.derived, {n: now(n) for n in widths if n not in late and not (n in parts and parts[n]['registro'] in late)}, widths,
                         lambda m, a: p.images[m].words.get(a, 0) if m in p.images else 0, parts)

    def put(at, r, v):                                          # a value that was written stays written, also when it becomes 0
        if v or r in at:
            at[r] = v
    for n, v in new.items():
        for places in [doc['registri'][n]['padrone'], *doc['registri'][n].get('copie', [])]:
            for j, (f, c, r) in enumerate(places):
                put(start[f, c], r, v >> 16 * j & 0xFFFF)
    for x in doc.get('lotti') or ():                             # ISA v4 §8: the box of another FPGA that receives the register starts from its value
        for z in x['voci'] if x['tipo'] == 'stato' else ():
            n, j = z['stato']
            for c, place in z['posti'] if n in new else ():
                put(boxes.setdefault((x['a'], c), {}), place, new[n] >> 16 * j & 0xFFFF)
    pairs = lambda x: sorted([r, v] for r, v in x.items())
    out = dict(doc, immagini=dict(doc['immagini'], **{name: to_document(p.images[name])}))
    out['core'] = [dict(c, init=pairs(start[c['fpga'], c['core']]), **({'cassetta': pairs(boxes[c['fpga'], c['core']])} if boxes.get((c['fpga'], c['core'])) else {})) for c in doc['core']]
    if doc.get('corsie'):
        out['corsie'] = [dict(c, init=pairs(start[c['fpga'], lane])) for c in doc['corsie']]
    return out
