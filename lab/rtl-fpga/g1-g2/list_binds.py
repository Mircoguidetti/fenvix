"""U4 (PIANO-v4, phase 5): the assertions that a bench binds to a chip, before the chip becomes a wrapper (genera.py).
A `bind` works with the wrapper as with the chip if it is on the top module of the chip and everything it reads is a port of it.
What is inside the chip is not in the simulator any more. This program reads Verilator's tree of the chip with its bench, writes
every bind with its assertions in a list, KEPT or REMOVED with the reason, and writes a copy of the bench files without the
removed ones. A read or a write of the bench inside the chip that is not in a bind (`dut.r`) is in the list as STILL THERE: the
wrapper does not build with it, and it is not taken away. Assertions written in the chip itself: see the report of genera.py.

Usage: venv/bin/python -I list_binds.py --top TOP --chip FILE... --bench FILE... [--bench-top tb] -o DIR [-- Verilator options]
Writes DIR/binds.txt and, for each bench file with a removed bind, DIR/<the same name>. Exit 1 if a bind cannot be taken away."""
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
    """the text with comments and strings blanked, same length and lines"""
    return HIDDEN.sub(lambda m: re.sub(r'[^\n]', ' ', m.group(0)), text)


class Bench:
    """the tree of chip and bench"""
    def __init__(self, top, chip, bench, bench_top, options):
        with tempfile.TemporaryDirectory(prefix='fnx_binds_') as d:
            r = subprocess.run([V._verilator(), '--json-only', '--timing', '--assert', '-Wno-fatal', '-Wno-lint', '-Wno-style', '-Wno-MODDUP',
                                '--top-module', bench_top, '-Mdir', d, *options, *chip, *bench], capture_output=True, text=True)
            if r.returncode:
                raise BindError('Verilator does not read the chip with its bench: ' +
                                ' '.join(x for x in r.stderr.split('\n') if x.startswith('%Error'))[:600])
            with open(os.path.join(d, f'V{bench_top}.tree.json')) as fh:
                self.tree = json.load(fh)
            with open(os.path.join(d, f'V{bench_top}.tree.meta.json')) as fh:
                self.files = {k: x['realpath'] for k, x in json.load(fh)['files'].items()}
        self.chip_files = {os.path.realpath(x) for x in chip}
        self.modules = {n['addr']: n for n in inside(self.tree) if n.get('type') in ('MODULE', 'IFACE', 'PROGRAM', 'PACKAGE', 'CLASS')}
        self.tops = [n for n in self.modules.values() if n.get('origName') == top and n['type'] == 'MODULE']
        if not self.tops:
            raise BindError(f'the bench has no instance of {top}')
        # the modules of the chip: from the top one, without the instances that a bind of the bench has added
        self.chip, self.binds, todo = {}, {}, list(self.tops)
        while todo:
            m = todo.pop()
            if m['addr'] in self.chip:
                continue
            self.chip[m['addr']] = m
            for c in inside(m):
                if c.get('type') == 'CELL':
                    if self.place(c)[0] in self.chip_files:
                        if c.get('modp') in self.modules:
                            todo.append(self.modules[c['modp']])
                    else:
                        self.binds.setdefault(c['loc'], []).append((m, c))
        self.owner = {v['addr']: (m, v) for m in self.modules.values() for v in inside(m) if v.get('type') in ('VAR', 'FUNC', 'TASK', 'CELL')}

    def place(self, n):
        f, start, _end = n['loc'].split(',')
        line, column = start.split(':')
        return os.path.realpath(self.files[f]), int(line), int(column)

    def below(self, cell):
        """the modules that the instance adds"""
        got, todo = {}, [cell.get('modp')]
        while todo:
            m = self.modules.get(todo.pop())
            if m and m['addr'] not in got:
                got[m['addr']] = m
                todo += [c.get('modp') for c in inside(m) if c.get('type') == 'CELL']
        return got

    def in_chip(self, n):
        """for a hierarchical name: what it reaches, if it is in the chip and not a port of its top module"""
        x = n.get('varp') or n.get('taskp') or n.get('ftaskp')
        if x not in self.owner:
            return f'{n.get("dotted")}.{n.get("name")}, not found' if n.get('dotted') else None
        m, v = self.owner[x]
        if m['addr'] not in self.chip or m['origName'] == self.tops[0]['origName'] and v.get('varType') == 'PORT':
            return None
        # an instance that a bind has added, and what is in it, is not the chip
        return f'{n.get("dotted")}.{n.get("name")}'

    def why_removed(self, m, cell):
        reads = [x for p in cell.get('pinsp', []) for x in inside(p) if x.get('type') in ('VARREF', 'VARXREF', 'FUNCREF', 'METHODCALL')]
        got = []
        for x in reads:
            v = self.owner.get(x.get('varp'), (None, {}))[1]
            port = m['origName'] == self.tops[0]['origName'] and x['type'] == 'VARREF' and v.get('varType') == 'PORT'
            if not port:
                got.append(f'it is connected to {m["origName"]}.{x.get("name")}, inside the chip')
        for b in self.below(cell).values():
            got += [f'{b["origName"]} reads {w}, inside the chip' for x in inside(b) if x.get('type') in ('VARXREF', 'FUNCREF', 'TASKREF')
                    for w in [self.in_chip(x)] if w]
        return '; '.join(dict.fromkeys(got))

    def constants_read(self, m, cell, text):
        """the constants, types and functions of the chip module m that the text of a bind names: the tree has only their value.
        `.X` and `.*` name what the ports and the parameters of the bound module are called"""
        inner, todo = set(), list(children(m))
        while todo:
            x = todo.pop()
            t = x.get('type')
            if t in ('VAR', 'TYPEDEF', 'FUNC', 'TASK', 'ENUMITEM', 'GENBLOCK') and x.get('varType') not in ('PORT', 'GPARAM'):
                inner.add(x.get('origName') or x.get('name'))
            if t not in ('FUNC', 'TASK', 'CELL', 'GENBLOCK'):
                todo += list(children(x))
        body = plain(text)
        body = body[body.index('bind'):]
        words = {w for w in re.findall(r'(?<![\w$.:`])[A-Za-z_][\w$]*(?!\s*::)', body)} | set(re.findall(r'\.([A-Za-z_][\w$]*)(?!\s*[\w$(])', body))
        if re.search(r'\.\*', body):
            bound = self.modules.get(cell.get('modp'), {})
            words |= {x.get('origName') for x in children(bound) if x.get('type') == 'VAR'} if bound else set()
        words -= {'bind', cell['origName'], self.modules.get(cell.get('modp'), {}).get('origName')}
        return '; '.join(f'it names {m["origName"]}.{w}, a constant inside the chip' for w in sorted(words & inner))

    def still_there(self):
        """the hierarchical names of the bench into the chip that are not in what a bind adds"""
        bound = {a for x in self.binds.values() for _m, c in x for a in self.below(c)}
        got = {}
        for a, m in self.modules.items():
            if a not in self.chip and a not in bound:
                for x in inside(m):
                    if x.get('type') in ('VARXREF', 'FUNCREF', 'TASKREF'):
                        w = self.in_chip(x)
                        if w:
                            got.setdefault(self.place(x), w)
        return sorted(got.items())


def assertions(texts, bench, cell):
    """[(kind, label, file, line)] in the source of the modules that the instance adds"""
    got = []
    for m in bench.below(cell).values():
        f, line, column = bench.place(m)
        if f not in texts:
            texts[f] = open(f, errors='surrogateescape').read()
        t = plain(texts[f])
        at = sum(len(x) + 1 for x in t.split('\n')[:line - 1]) + column - 1
        end = re.compile(r'\bend(?:module|interface|program|checker)\b').search(t, at)
        for x in ASSERTION.finditer(t, at, end.start() if end else len(t)):
            got.append((x.group(2) + (' property' if (x.group(3) or '').strip() == 'property' else ''), x.group(1) or '(no name)', f,
                        t.count('\n', 0, x.start(2)) + 1))
    return got


def statement(text, line, column, name):
    """-> (start, end) of the `bind ... ;` with the instance `name` at that place"""
    t = plain(text)
    at = sum(len(x) + 1 for x in t.split('\n')[:line - 1]) + column - 1
    if t[at:at + len(name)] != name:
        raise BindError(f'line {line}: the bind of {name} comes from a macro, take it away by hand')
    start = max((m.start() for m in re.finditer(r'(?<![\w$`])bind\b', t[:at])), default=-1)
    end = t.find(';', at)
    if start < 0 or ';' in t[start:at] or end < 0 or '`' in t[start:end]:
        raise BindError(f'line {line}: the bind of {name} is not a plain `bind ... ;`, take it away by hand')
    return start, end + 1


def run(top, chip, files, bench_top, options, out):
    bench = Bench(top, chip, files, bench_top, options)
    texts, rows, cut = {}, [], {}
    for loc in bench.binds:
        m, cell = bench.binds[loc][0]
        f, line, column = bench.place(cell)
        why = '; '.join(dict.fromkeys(w for w in (bench.why_removed(*x) for x in bench.binds[loc]) if w))
        if not why and m['addr'] in {x['addr'] for x in bench.tops}:
            if f not in texts:
                texts[f] = open(f, errors='surrogateescape').read()
            start, end = statement(texts[f], line, column, cell['origName'])
            why = bench.constants_read(m, cell, texts[f][start:end])
        rows.append([f, line, column, m['origName'], cell, why])
    for f, line, column, _m, cell, why in rows:
        if f not in texts:
            texts[f] = open(f, errors='surrogateescape').read()
        if why:
            cut.setdefault(f, set()).add(statement(texts[f], line, column, cell['origName']))
    for r in rows:      # one statement can add more instances: they go away together
        f, line, column, _m, cell, why = r
        if not why and f in cut:
            try:
                same = statement(texts[f], line, column, cell['origName']) in cut[f]
            except BindError:
                same = False
            if same:
                r[5] = 'it is in the same statement as a bind that reads inside the chip'
    os.makedirs(out, exist_ok=True)
    new = {}
    for f, places in cut.items():
        t = texts[f]
        for a, b in sorted(places, reverse=True):
            t = t[:a] + '/* bind taken away, see binds.txt */' + '\n' * t.count('\n', a, b) + t[b:]
        new[f] = os.path.join(out, os.path.basename(f))
        if new[f] in list(new.values())[:-1] or os.path.realpath(new[f]) == f:
            raise BindError(f'{new[f]}: two files of the bench with this name, or the bench itself')
        with open(new[f], 'w', errors='surrogateescape') as fh:
            fh.write(t)
    lines = []
    for f, line, _c, m, cell, why in sorted(rows, key=lambda x: x[:3]):
        lines.append(f'{"REMOVED" if why else "KEPT"} {f}:{line} bind {m} {cell.get("modName")} {cell["origName"]}' + (f': {why}' if why else ''))
        lines += [f'    {kind} {label} {g}:{n}' for kind, label, g, n in assertions(texts, bench, cell)]
    lines += [f'STILL THERE {f}:{line} {w}: the bench reads or writes inside the chip, the wrapper does not build with it'
              for (f, line, _c), w in bench.still_there()]
    lines += [f'USE {b} in the place of {a}' for a, b in new.items()]
    if new:             # the copy, read again: the binds that were kept and no other
        includes = [f'-I{os.path.dirname(f)}' for f in new]
        again = Bench(top, chip, [new.get(os.path.realpath(f), f) for f in files], bench_top, [f'-I{out}', *options, *includes])
        kept = sorted((r[3], r[4]['origName']) for r in rows if not r[5])
        if sorted((x[0][0]['origName'], x[0][1]['origName']) for x in again.binds.values()) != kept or \
                any(again.why_removed(*y) for x in again.binds.values() for y in x):
            raise BindError('the copy of the bench has not the binds of the list')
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
    ap.add_argument('-o', required=True)
    a = ap.parse_args(argv)
    try:
        print('\n'.join(run(a.top, a.chip, a.bench, a.bench_top, options, os.path.abspath(a.o))))
    except BindError as e:
        raise SystemExit(f'list_binds.py: {e}')


if __name__ == '__main__':
    main()
