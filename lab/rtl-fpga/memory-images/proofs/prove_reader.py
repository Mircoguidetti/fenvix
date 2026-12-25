"""Proof A: `images.read_file` against the reader of Verilator 5.054 (the function of its own library, compiled here).

    python3 -I prove_reader.py TREE [--files 4000] [--seed 1]

TREE: the work tree with the changes (build_tree.py). Every file is read by both, with every bit of the memory at 0 and then at 1 before, so
a word not written shows. They must agree on every word, on where they stop and on the warning for a short file. Two answers are ours on
purpose: a missing file and the digits x and z stop here and go on in Verilator; those cases are counted apart, and only they may differ.
Then the faults: the reader changed in one place at a time, each one must be seen."""
import argparse
import collections
import importlib.util
import os
import random
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
NONE = (1 << 64) - 1


def reader(path, change=None):
    text = open(path, encoding='utf-8').read()
    if change:
        old, new = change
        assert text.count(old) == 1, (text.count(old), old)
        text = text.replace(old, new)
    spec = importlib.util.spec_from_loader('images_under_test', loader=None)
    m = importlib.util.module_from_spec(spec)
    exec(compile(text, path, 'exec'), m.__dict__)
    return m


def random_file(r, hexa, bits, depth, lsb, wild):
    """the text of a file. `wild`: how likely each oddity is"""
    digits = '0123456789abcdefABCDEF' if hexa else '01'
    natural = -(-bits // 4) if hexa else bits
    out, n = [], r.choice([0, 1, depth // 2, depth - 1, depth, depth, depth + 1, r.randint(0, 2 * depth)])
    space = lambda: r.choice([' ', '\n', '\n', '\n', '\t', '\r\n', '  ', '\f', ' \n\n'])
    for _ in range(n):
        if r.random() < wild:
            a = r.choice([r.randint(lsb, lsb + depth - 1)] * 8 + [lsb + depth, max(0, lsb - 1), r.getrandbits(66)])
            out.append('@' + r.choice(['', '0', '00']) + r.choice(['%x', '%X', '%x_'][:3]) % a + space())
        if r.random() < wild:
            out.append(r.choice(['// note @1f zz\n', '/* a * b\n 12 / */', '# 77 \n', '/**/', '/*/ 5 */', '//\n', '_', '/* // */ ', '/_/ 3\n', '/*_*_/']))
        k = r.choice([natural] * 6 + [1, max(1, natural - 1), natural + 1, natural + r.randint(1, 40)])
        w = ''.join(r.choice(digits) for _ in range(k))
        if r.random() < wild:
            j = r.randint(0, len(w))
            w = w[:j] + r.choice(['_', '_', '__', '_', 'x', 'Z', 'g', '/', '@', '.', '-', '2', 'f', '/**/'] if r.random() < 0.4 else ['_']) + w[j:]
        out.append(w + space())
    text = ''.join(out)
    if text and r.random() < 0.3:
        text = text.rstrip()                    # the last word without a newline
    if r.random() < wild / 4:
        j = r.randint(0, len(text))
        text = text[:j] + r.choice(['x', 'z', '@', '@x', '@@', '/', '*', '/*', ';', 'é', '\0', '\v']) + text[j:]
    return text.encode('utf-8')


def cases(r, n, folder):
    out = []
    for i in range(n):
        hexa = r.random() < 0.6
        bits = r.choice([1, 2, 3, 7, 8, 9, 15, 16, 17, 31, 32, 33, 40, 63, 64, 65, 95, 96, 97, 127, 128, 129, 200, r.randint(1, 300)])
        depth, lsb = r.choice([1, 2, 5, 16, 17, 60]), r.choice([0, 0, 0, 1, 3, 16])
        top = lsb + depth - 1
        start, end = r.choice([(lsb, NONE)] * 4 + [(r.randint(lsb, top), NONE), (lsb, top), (top, lsb), tuple(r.randint(lsb, top) for _ in range(2)),
                                                   (r.randint(0, top + 2), r.randint(0, top + 2)), (top + 1, NONE)])
        name = os.path.join(folder, f'{i}.mem')
        with open(name, 'wb') as f:
            f.write(random_file(r, hexa, bits, depth, lsb, r.choice([0, 0.05, 0.05, 0.3])))
        out.append((name, hexa, bits, depth, lsb, start, end))
    return out


# the odd cases, one by one: (text, form, bits, depth, lsb, start, end, what must happen: the words, or 'stop', or 'ours' where only we stop)
ODD = [
    (b'123\n45\n', 'hex', 8, 4, 0, 0, NONE, [0x23, 0x45, 0, 0]), (b'1\n2\n3\n', 'hex', 8, 2, 0, 0, NONE, 'stop'),
    (b'1\n2', 'hex', 8, 4, 0, 0, NONE, [1, 2, 0, 0]), (b'@2 7\n8\n', 'hex', 8, 4, 0, 0, NONE, [0, 0, 7, 8]),
    (b'@4 7\n', 'hex', 8, 4, 0, 0, NONE, 'stop'), (b'1 2 3 4', 'hex', 8, 4, 0, 3, 0, [4, 3, 2, 1]), (b'1 2 3', 'hex', 8, 4, 0, 1, 2, [0, 1, 2, 3]),
    (b'1 2 3 4', 'hex', 8, 4, 0, 1, 2, 'stop'), (b'x1\n', 'hex', 8, 4, 0, 0, NONE, 'ours'), (b'1z\n', 'bin', 8, 4, 0, 0, NONE, 'ours'),
    (b'12\n', 'bin', 8, 4, 0, 0, NONE, 'stop'), (b'@1x 3\n', 'hex', 8, 32, 0, 0, NONE, 'stop'), (b'1_0 // 5\n/* 6\n7 */ 8 # 9\n', 'hex', 8, 4, 0, 0, NONE, [16, 8, 0, 0]),
    (b'5;\n', 'hex', 8, 4, 0, 0, NONE, 'stop'), (b'', 'hex', 8, 2, 0, 0, NONE, [0, 0]), (None, 'hex', 8, 2, 0, 0, NONE, 'ours'),
    (b'@1 5 6 @0 7', 'hex', 8, 3, 0, 0, NONE, [7, 5, 6]), (b'1 2 3', 'hex', 8, 4, 4, 4, NONE, [1, 2, 3, 0]), (b'@4 9', 'hex', 8, 4, 4, 4, NONE, [9, 0, 0, 0]),
    (b'1 2 3', 'hex', 8, 4, 4, 0, NONE, [1, 2, 3, 0]), (b'@0 9', 'hex', 8, 4, 4, 4, NONE, 'stop'),
    (b'1' + b'0' * 40 + b'5', 'hex', 100, 1, 0, 0, NONE, [5]), (b'@10000000000000001 5', 'hex', 8, 2, 0, 0, NONE, [0, 5]),
]

FAULTS = [
    ('words too wide kept whole', "words[address - lsb] = v & (1 << width) - 1", "words[address - lsb] = v"),
    ('`#` is not a comment', "            elif c == 35:\n                to_eol = True\n", ''),
    ('addresses in decimal', "((address << 4) + int(chr(c), 16))", "(address * 10 + int(chr(c), 16))"),
    ('never downwards', "(-1 if down else 1)", "1"),
    ('address from 0, not from the lowest', "words[address - lsb]", "words[address]"),
    ('start below the memory kept', "else max(start, lsb)", "else start"),
    ('one address too many', "address < lsb + depth", "address <= lsb + depth"),
    ('hex digits accepted in a binary file', "if form == 'bin' and c not in STATE4:", "if False:"),
    ('short file without a warning', "if before and not any_address:", "if False:"),
    ('`@` does not stop the warning', "if before and not any_address:", "if before:"),
    ('`_` ends the word', "if c == 95: ", "if c == 95 and not word: "),
    ('last word without newline lost', "    if word:\n        yield address, word, line\n", ''),
    ('x read as 0', "if set(word) & set('xXzZ'):", "word = word.translate({120: 48, 88: 48, 122: 48, 90: 48})\n        if False:"),
    ('comment of two lines cut at the first', "line, to_eol, reading = line + 1, False, False", "line, to_eol, reading, to_comment = line + 1, False, False, False"),
    ('missing file read as empty', "        raise ImageError(f'{path}: {e.strerror}') from None", "        data = b''"),
]


def build(folder):
    root = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'inst', 'share', 'verilator', 'include')
    exe = os.path.join(folder, 'readmem_verilator')
    subprocess.run(['g++', '-std=c++17', '-O1', '-w', f'-I{root}', f'-I{root}/vltstd', '-DVM_COVERAGE=0', '-DVM_SC=0', '-DVM_TRACE=0', '-DVM_TIMING=0',
                    os.path.join(HERE, 'readmem_verilator.cpp'), f'{root}/verilated.cpp', f'{root}/verilated_threads.cpp', '-o', exe, '-pthread', '-latomic'], check=True)
    return exe


def verilator(exe, todo):
    text = ''.join(f'{n} {int(h)} {b} {d} {lo} {s} {e} {fill}\n' for n, h, b, d, lo, s, e in todo for fill in (0, 1))
    parts = subprocess.run([exe], input=text, capture_output=True, text=True, check=True).stdout.splitlines()
    assert len(parts) == 2 * len(todo), (len(parts), len(todo))
    out = []
    for a, b in zip(parts[::2], parts[1::2]):
        a, b = a.split(), b.split()
        assert a[:2] == b[:2]
        out.append((a[0], a[1] == '1', [int(x, 16) for x in a[2:]], [int(x, 16) for x in b[2:]]))
    return out


def ours(m, case):
    name, hexa, bits, depth, lsb, start, end = case
    said = []
    try:
        words, _sha = m.read_file(name, 'hex' if hexa else 'bin', bits, depth, lsb, start, None if end == NONE else end, said.append)
    except m.ImageError as e:
        return 'stop', False, str(e), None
    fill = (1 << bits) - 1
    return 'ok', any('ends before' in x for x in said), [words.get(i, 0) for i in range(depth)], [words.get(i, fill) for i in range(depth)]


def differences(m, todo, theirs, counts=None):
    out = []
    for case, v in zip(todo, theirs):
        o = ours(m, case)
        by_choice = o[0] == 'stop' and ('digits x or z' in o[2] or 'No such file' in o[2])
        if by_choice:
            kind = 'we stop: x, z or missing file'
            data = open(case[0], 'rb').read().lower() if os.path.exists(case[0]) else b'x'
            if not set(b'xz') & set(data):
                out.append((case, v, o))
        elif v[0] == 'stop':
            kind = 'both stop'
            if o[0] != 'stop':
                out.append((case, v, o))
        else:
            kind = 'both read' + (', short file said by both' if v[1] else '')
            if v != o:
                out.append((case, v, o))
        if counts is not None:
            counts[kind] += 1
    return out


def odd_wrong(m, todo, theirs):
    """the odd cases must also give what is written next to them: where only we stop, Verilator cannot say it"""
    out = []
    for case, v, (text, form, *_r, want) in zip(todo[-len(ODD):], theirs[-len(ODD):], ODD):
        o = ours(m, case)
        if not ((v[0] == o[0] == 'ok' and v[2] == o[2] == want) if type(want) is list else o[0] == 'stop' and (v[0] == 'stop') == (want == 'stop')):
            out.append((text, form, want, v, o))
    return out


def seen(m, todo, theirs):
    """does the changed reader show on at least one file? A crash is not a message: it shows"""
    for one, v in zip(todo, theirs):
        try:
            if differences(m, [one], [v]):
                return True
        except Exception:                       # noqa: BLE001
            return True
    return bool(odd_wrong(m, todo, theirs))


def main():
    a = argparse.ArgumentParser()
    a.add_argument('tree')
    a.add_argument('--files', type=int, default=4000)
    a.add_argument('--seed', type=int, default=1)
    x = a.parse_args()
    path = os.path.join(x.tree, 'lab', 'rtl-fpga', 'fase1', 'fnxir', 'images.py')
    good, bad = reader(path), 0
    folder = tempfile.mkdtemp(prefix='readmem-')
    try:
        exe = build(folder)
        todo = cases(random.Random(x.seed), x.files, folder)
        for i, (text, form, bits, depth, lsb, start, end, _w) in enumerate(ODD):
            name = os.path.join(folder, f'odd{i}.mem')
            if text is not None:
                with open(name, 'wb') as f:
                    f.write(text)
            todo.append((name, form == 'hex', bits, depth, lsb, start, end))
        theirs, counts = verilator(exe, todo), collections.Counter()
        d = differences(good, todo, theirs, counts)
        for case, v, o in d[:5]:
            print('DIFFERENT', case, open(case[0], 'rb').read()[:200], '\n  Verilator', v, '\n  ours', o)
        bad += len(d)
        print(f'{x.files} random files (seed {x.seed}) and {len(ODD)} odd ones: {len(d)} different')
        for k, n in sorted(counts.items()):
            print(f'  {n:5} {k}')
        odd = odd_wrong(good, todo, theirs)
        bad += len(odd)
        for one in odd:
            print('ODD CASE WRONG', *one)
        missed = [name for name, *change in FAULTS if not seen(reader(path, change), todo, theirs)]
        bad += len(missed)
        print(f'{len(FAULTS)} faults in the reader: {len(FAULTS) - len(missed)} seen' + (f', MISSED {missed}' if missed else ''))
    finally:
        shutil.rmtree(folder)
    print('PASSED' if not bad else 'FAILED')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
