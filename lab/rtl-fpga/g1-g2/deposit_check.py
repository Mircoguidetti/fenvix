"""U3: the table of the names that a UVM bench reaches from outside (genera.py --backdoor), and the check that says which
registers it can write.

The names are the ones that VPI gives for the chip in Verilator, so a bench uses the same path with the chip and with the
wrapper. A register of the FNX-IR takes the name of the variable with the same path; one without a variable, or a variable
without a register, is not in the table: the wrapper stops with a message on that name.

Writing: a register can be written if
- its value does not reach the address of a memory that the compiler reads one cycle before (anticipa.py, only with more
  FPGAs): the value read in advance would stay the old one. This is decided from the FNX-IR, for every register, because
  random inputs do not find it when the memory is empty (reviewers of the plan, CRITICAL);
- it has no part in the choice of a `case` whose full_case the converter keeps (kept_cases, not_safe). genera.py asks for the
  fewest of them. If the selector can come by itself to a value without a branch, the first write of any name says it (without_a_branch), on stderr:
  it is about the chip, not about that name, so it is not a report of the bench (`whole chip: `, guscio_comune.cpp);
- deposit_check.cpp finds no difference: the chip in Verilator and the engine, run together with random inputs, with random
  values written in that register. It finds what the converter translates in another way for a state that the chip never
  reaches by itself. As every random check, it can miss a rare one.
One word of a memory can be written with the same last two rules: the reads done one cycle before are done again after the write
(early_reads.py, nomi.cpp), and no word of a memory filled from a file is written, which the engine says at the write.
A register that cannot be written can be read, and the reason is in the table and in the report."""
import json
import os
import re
import subprocess
import sys
import tempfile
from collections import Counter

QUI = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(QUI, '..')
sys.path[:0] = [os.path.join(RTL, 'fase1', 'banco'), os.path.join(RTL, 'fase2', 'compilatore'), QUI]
import anticipa  # noqa: E402
import confronto_casuale as CC  # noqa: E402
import multi_clock as MC  # noqa: E402
import verilator as V  # noqa: E402


class DepositError(Exception):
    pass


def early_addresses(f, program):
    """The registers of f whose value reaches the address of a memory read that anticipa.py can do one cycle before, if the
    program has at least one such read (the program does not say which ones of f: all of them count)."""
    if not any(n.startswith(anticipa.PREFISSO) for n in program.registri):
        return set()
    seen, todo = set(), [f.nodi[i][2][1] for i in anticipa.anticipabili(f)]
    while todo:
        x = todo.pop()
        if x not in seen:
            seen.add(x)
            if x in f.nodi:
                op, _w, arguments, _k = f.nodi[x]
                todo += arguments[1:] if op == 'memr' else arguments
    return {f.regs[x]['nome'] for x in seen if x in f.regs}


def _children(n):
    for v in n.values():
        for x in v if isinstance(v, list) else [v]:
            if isinstance(x, dict):
                yield x


def _inside(n):
    todo = [n]
    while todo:
        x = todo.pop()
        yield x
        todo += _children(x)


def _plain(name):
    """a name of VPI without what an escaped name has more: `\\a.b ` is `a.b`"""
    return name.replace('\\', '').replace(' ', '')


def _tree(chip, top):
    """-> (Verilator's tree of the chip; {address of a variable: its path in each instance}; {path: the name that the converter
    gives to it in the FNX-IR}). A path is the one of VPI without the `\\` and the space of an escaped name. A variable of a named
    block has the name of the block in front (`pick.sel`), one of a block without a name, of a function or of a task has `(...)`,
    which is in no name of VPI: it is not the variable of the module with the same name. The converter writes `u/` for an
    instance, `g.` for a generate block, and `u_0`, `g_0` for one of an array or of a loop. In the third table there is only what
    is there once, in the two ways: two variables that would have the same path or the same name are in no table."""
    with tempfile.TemporaryDirectory(prefix='fnx_cases_') as d:
        # without `line, so that a place in the tree is a place in the file
        plain = os.path.join(d, 'chip.sv')
        with open(chip, errors='surrogateescape') as fh, open(plain, 'w', errors='surrogateescape') as to:
            to.write(re.sub(r'(?m)^[ \t]*`line\b.*$', '', fh.read()))
        r = subprocess.run([V._verilator(), '--json-only', '--timing', '-Wno-fatal', '-Wno-lint', '-Wno-style', '--top-module', top, '-Mdir', d,
                            plain], capture_output=True, text=True)
        if r.returncode:
            raise DepositError('Verilator does not read the chip: ' + r.stderr[-300:])
        with open(os.path.join(d, f'V{top}.tree.json')) as fh:
            tree = json.load(fh)
    modules = {n['addr']: n for n in _inside(tree) if n.get('type') == 'MODULE'}
    paths, names = {}, []

    def walk(n, before, engine):
        for x in _children(n):
            t = x.get('type')
            if t == 'CELL':
                if x.get('modp') in modules:
                    one = x['name'] if not x['origName'].endswith('__KET__') else re.sub(r'\[(\d+)\]$', r'_\1', x['name'])
                    walk(modules[x['modp']], f'{before}{x["name"]}.', f'{engine}{one}/')
            else:
                if t == 'VAR':
                    paths.setdefault(x['addr'], []).append(before + x['name'])
                    names.append((before + x['name'], engine + x['name']))
                block = x.get('name') or ''
                if t == 'GENBLOCK' and block:
                    walk(x, f'{before}{block}.', engine + re.sub(r'\[(\d+)\]$', r'_\1', block) + '.')
                elif t in ('BEGIN', 'FUNC', 'TASK'):        # the converter stops on a variable of these that keeps a value
                    walk(x, before + (f'{block}.' if t == 'BEGIN' and block else f'({block}).'), engine + f'({block}).')
                else:
                    walk(x, before, engine)
    walk(next(m for m in modules.values() if m['name'] == top), '', '')
    times = [Counter(x) for x in zip(*names)]
    return tree, paths, {p: e for p, e in names if times[0][p] == times[1][e] == 1}


def kept_cases(chip, top, places):
    """places: where the `case` of each full_case that the converter keeps is (programma.fewest_kept). With a value that no
    branch has, the engine takes the last branch and the simulator none. -> [(paths of the variables in the selector and in the
    labels, in every instance; the values that have a branch, or None if it is not one variable compared with constants)], from
    Verilator's tree of the chip; or None if a `case` is not found or has something else in it."""
    if not places:
        return []
    try:
        tree, paths, _names = _tree(chip, top)
    except DepositError:
        return None
    got = []
    for place in places:
        found = [n for n in _inside(tree) if n.get('type') == 'CASE' and place and
                 n['loc'].split(',')[1] == f'{place[0]}:{place[1]}']
        for n in found or [{}]:
            plain = n.get('caseType') == 'CASE'
            choice = [x for y in n.get('exprp', []) for x in _inside(y)]
            labels = [x for i in n.get('itemsp', []) for y in i.get('condsp', []) for x in _inside(y)]
            names = [p for x in choice + labels if x.get('type') == 'VARREF' for p in paths.get(x.get('varp'), [None])]
            if not names or None in names or any(x.get('type') in ('VARXREF', 'FUNCREF', 'METHODCALL') for x in choice + labels):
                return None
            # one variable, compared with constants: the values that have a branch
            values = {_constant(x) for x in labels}
            simple = plain and sum(x.get('type') != 'EXTEND' for x in choice) == 1 and None not in values
            got += [(set(names), values if simple else None)]
    return got


def blocking(tree, paths):
    """tree, paths: see _tree. The paths of the variables that the chip writes with `=` (not `<=`) in a block with an edge: right after the edge, when
    that block has run, a bench reads the new value of these ones and the old value of the others"""
    refs, got = ('VARREF', 'VARXREF'), set()
    for block in _inside(tree):
        if block.get('type') in ('ALWAYS', 'INITIAL') and any(x.get('type') == 'SENITEM' and x.get('edgeType') in ('POS', 'NEG', 'BOTH')
                                                               for x in _inside(block)):
            later = {id(x) for a in _inside(block) if a.get('type') == 'ASSIGNDLY' for y in a.get('lhsp', []) for x in _inside(y)}
            got |= {p for x in _inside(block) if x.get('type') in refs and x.get('access') in ('WR', 'RW') and id(x) not in later
                    for p in paths.get(x.get('varp'), ())}
    return got


def _constant(x):
    m = re.fullmatch(r"(?:\d+)?'s?([bodh])([0-9a-fA-F_]+)", x.get('name') or '') if x.get('type') == 'CONST' else None
    return int(m.group(2).replace('_', ''), {'b': 2, 'o': 8, 'd': 10, 'h': 16}[m.group(1)]) if m else None


def not_safe(f, cases, engine, memories=False):
    """The registers of f (with memories, its memories too) that a bench must not write because of the cases of kept_cases: all the ones that can have a part, at
    once or after any number of cycles, in the choice of a branch. One exception, with a proof: if the only values that ever
    enter the selector (first value, and every arm of the muxes in front of it) are the selector itself, constants with a branch, or constant
    bits put together with bits that can be anything (_possible) where every value that comes out has a branch, no other register can give it a value without a branch, and only the selector is in the list. The rule was wider
    three times and every time a chip was found that broke it: what has no proof is not written.
    engine: {path: name in f}. A variable that is not a register: every register."""
    every, of = {r['nome'] for r in [*f.regs.values(), *(f.mems.values() if memories else ())]}, {r['nome']: i for i, r in f.regs.items()}
    if cases is None or any(n not in engine for names, _v in cases for n in names):
        return every
    got = set()
    for names, values in cases:
        for sel in (of[engine[n]] for n in names):
            constant = _always_a_branch(f, sel, values)
            got |= {f.regs[sel]['nome']} if constant else _behind(f, sel)
    return got if memories else got & {r['nome'] for r in f.regs.values()}


def without_a_branch(f, cases, engine):
    """True if there is no proof that the selector of every one of kept_cases always has a value with a branch, whatever a bench writes in what not_safe
    leaves open. With such a value the variables that the branches give keep their old value in the chip, and in the engine they go on having the one of the last branch: a write
    in anything that this branch reads can be seen in the engine alone."""
    of = {r['nome']: i for i, r in f.regs.items()}
    return cases is None or any(engine.get(n) not in of or not _always_a_branch(f, of[engine[n]], values) for names, values in cases for n in names)


def _always_a_branch(f, sel, values):
    """the proof of not_safe: only values with a branch (`values`, None if they are not known) enter the register sel"""
    seen, todo, constant = set(), [f.regs[sel]['next']], values is not None and f.regs[sel]['init'] in values
    while todo and constant:
        x = todo.pop()
        if x in seen or x == sel:
            continue
        seen.add(x)
        op, _w, arguments, numbers = f.nodi.get(x, ('', 0, (), ()))
        if op == 'mux':
            todo += arguments[1:]
        else:
            constant = _possible(f, x) <= values if op == 'concat' else op == 'const' and numbers[0] in values
    return constant


def _possible(f, x):
    """the values that node x can have if the ones that are not constants can have any, or more than those; for a wide one {None}"""
    op, w, arguments, numbers = f.nodi.get(x, ('', f.larghezze[x], (), ()))
    if op == 'const':
        return {numbers[0]}
    if w > 6:
        return {None}
    if op != 'concat':
        return set(range(1 << w))
    got = {0}
    for a in arguments:         # the first one has the high bits
        got = {v << f.larghezze[a] | y for v in got for y in _possible(f, a)}
    return got


def _behind(f, x):
    """every register and every memory from which something arrives in x, after any number of cycles"""
    seen, todo, read = set(), [x], set()
    while todo:
        x = todo.pop()
        if x in seen:
            continue
        seen.add(x)
        if x in f.regs:
            todo.append(f.regs[x]['next'])
        elif x in f.nodi:
            op, _w, arguments, _k = f.nodi[x]
            read |= {f.mems[arguments[0]]['nome']} if op == 'memr' else set()
            todo += [y for w in f.mems[arguments[0]]['scritture'] for y in w] + [arguments[1]] if op == 'memr' else arguments
    return {f.regs[x]['nome'] for x in seen if x in f.regs} | read


def indexes(f, warnings, memories=False):
    """-> ({register (with memories, memory too): [memories]}, [other warnings]). The registers from which something arrives in an index of a memory for which
    the converter warns that the index can go out of the memory (H6); and the warnings on an index of a vector or of an array
    (genera.controlla_albero, H6-ter), which do not say the register: they count for all of them. In the chip alone it may never
    happen; with a write from outside it can, and then Verilator takes or writes another bit or word than the engine. It cannot be
    stopped without stopping almost every register of a processor, and it needs --accetta-rapporto, so the first write says it."""
    names = {m['nome']: i for i, m in f.mems.items()}
    wanted, got, others = {r['nome'] for r in f.regs.values()} | (set(names) if memories else set()), {}, []
    for x in warnings:
        m = re.match(r'memoria (.+?): .*\(H6\)', x)
        if m and m.group(1) in names:
            mem = names[m.group(1)]
            for i in [n[2][1] for n in f.nodi.values() if n[0] == 'memr' and n[2][0] == mem] + [w[1] for w in f.mems[mem]['scritture']]:
                for r in _behind(f, i):
                    got.setdefault(r, set()).add(m.group(1))
        elif re.search(r'indice|può differire', x):         # a form that this program does not know counts for all, too
            others.append(x)
    return {r: sorted(x) for r, x in got.items() if r in wanted}, list(dict.fromkeys(others))


def table(chip, top, f, program, fnxm, given, kept=(), rounds=4, writes=8, seed=11, warnings=(), early=''):
    """early: early_reads.text. -> ([(path, engine name, memory, width, left, right, first, last, reversed, written with `=`,
    reason not to write or None, warnings at the first write or None)], report). warnings: the ones of the converter's report.
    kept: see kept_cases; given: None if the FNX-IR comes from the converter's Verilog way, which turns over the order of the
    words of a memory declared [0:N]."""
    with tempfile.TemporaryDirectory(prefix='fnx_deposit_') as d:
        return _table(chip, top, f, program, fnxm, given, kept, rounds, writes, seed, warnings, early, d)


def _table(chip, top, f, program, fnxm, given, kept, rounds, writes, seed, warnings, early_text, d):
    tree, paths, names = _tree(chip, top)
    path_of = {e: p for p, e in names.items()} if given is None else {e: p for e, p in given.items() if p in names}
    inputs = [(n, w) for _i, n, w in f.ingressi]
    outputs = [(n, f.larghezza(v)) for n, v in f.uscite]
    try:
        # --no-assert: with random inputs and registers an assertion of the chip fails, and it would stop the program
        multi = getattr(f, 'multi', None)
        clocks = {n: multi.clocks.get(n, (2, 0)) for n in multi.ports} if multi else None
        sos = [MC.B2.compila2(['--no-assert', chip], top, os.path.join(d, f'v{x}'), inputs, outputs, clocks, x_assign=x, x_initial=i) if multi else
               V.compila(['--no-assert', chip], top, os.path.join(d, f'v{x}'), inputs, outputs, f.clock, x_assign=x, x_initial=i)
               for x, i in (('0', '0'), ('1', 'unique'))]
        # another copy only to read the names: each library that is loaded has its own state
        model = MC.B2.ModelloVerilator2(sos[0], top, inputs, outputs, clocks) if multi else V.ModelloVerilator(sos[0], top, inputs, outputs, f.clock)
        rows = [x for x in model.lib.vl_stato().decode().split('\n') if x]
        # the list of VPI has not the variables of a generate block and of an array of instances, but VPI finds them by name
        hidden = {}
        for r in f.regs.values():
            n = path_of.get(r['nome'])
            v = n and model.lib.vl_leggi(f'TOP.{top}.{n}'.encode())
            if v:
                hidden[n] = len(v)
        model.chiudi()
    except V.ErroreVerilator as e:
        raise DepositError(f'Verilator does not build the chip: {str(e)[-600:]}')
    pre, regs, mems = f'TOP.{top}.', {}, {}
    for x in rows:
        m = re.fullmatch(r'R (.+) ([0-9a-fA-F]+)|M (.+) (-?\d+) (-?\d+)((?: -?\d+:[0-9a-fA-F]+)*)', x)
        if not m:
            raise DepositError(f'state of the chip in Verilator: line not understood: {x[:200]}')
        n = m.group(1) or m.group(3)
        if not n.startswith(pre):
            continue
        if m.group(1):
            regs[n[len(pre):]] = len(m.group(2))
        else:
            mems[n[len(pre):]] = int(m.group(4)), int(m.group(5)), {len(y.split(':')[1]) for y in m.group(6).split()}
    # the names of VPI by path; a path that two of them have is of none
    vpi, twice = {}, Counter(_plain(n) for n in [*regs, *mems])
    for n in [*regs, *mems]:
        vpi[_plain(n)] = n if twice[_plain(n)] == 1 else None
    for n, digits in hidden.items():
        if n not in vpi:
            vpi[n], regs[n] = n, digits
    engine = Counter([r['nome'] for r in f.regs.values()] + [m['nome'] for m in f.mems.values()])
    known, words, lost = [], [], []
    for r in f.regs.values():
        e = r['nome']
        n = vpi.get(path_of.get(e))
        if r['interno'] or n not in regs or regs[n] != -(-r['larghezza'] // 4) or e not in program.registri or engine[e] != 1:
            lost.append(e)
        else:
            known.append((n, e, r['larghezza']))
    for m in f.mems.values():
        e = m['nome']
        n = vpi.get(path_of.get(e))
        if n not in mems or abs(mems[n][0] - mems[n][1]) + 1 != m['profondita'] or mems[n][2] != {-(-m['larghezza'] // 4)} or \
                e not in program.memorie or engine[e] != 1:
            lost.append(e)
        else:
            words.append((n, e, m['larghezza'], mems[n][0], mems[n][1], int(given is None and mems[n][0] <= mems[n][1])))
    twice = [n for n, k in Counter(x[0] for x in known + words).items() if k > 1]
    if twice:
        raise DepositError(f'two registers of the engine for {", ".join(twice)}')
    early = early_addresses(f, program)
    which, by_path = kept_cases(chip, top, kept), {_plain(n): e for n, e, _w in known}
    cases, open_case = not_safe(f, which, by_path, True), without_a_branch(f, which, by_path)
    never = {e: 'a memory is read one cycle before with an address that depends on it' if e in early else
             'a `full_case` that the converter needs depends on it: a value without a branch goes to the last one'
             for _n, e, *_w in [*known, *words] if e in early or e in cases}
    (wide, others), now = indexes(f, warnings, True), blocking(tree, paths)
    resets = set(CC.ingressi_reset(inputs))
    spec = [('SO', *sos), ('FNXM', fnxm), ('SEED', seed), ('ROUNDS', rounds, writes, 300)]
    if multi:       # every clock port with its calendar (0: the chip does not use it) and the edges that are ticks
        places = {n: k for k, n in enumerate([multi.ports[0], *(n for n, _w in inputs), *multi.ports[1:]])}
        spec += [('CLOCK', places[n], *multi.clocks.get(n, (0, 0)), int(n in multi.used), int(n + '~' in multi.used)) for n in multi.ports]
    known_way = {}
    for x in multi.resets if multi else ():
        known_way.setdefault(x.port, set()).add(int(not x.low))
    resets |= set(known_way)
    ways = {n: min(x) for n, x in known_way.items() if len(x) == 1}      # the active value, where there is one
    # with its active-high reset active, the engine's next step covers a write: the wrapper stops, and it is not tried here
    high = {f.regs[q]['nome']: x.port for x in multi.resets if not x.low for q, _v in x.registers} if multi else {}
    at = {n: k for k, (n, _w) in enumerate(inputs)}
    spec += [('IN', n, w, int(n in resets), *([ways[n]] if n in ways else [])) for n, w in inputs] + [('OUT', n, w) for n, w in outputs]
    spec += [('REG', pre + n, e, w, int(e in never), *([at[high[e]]] if e in high else [])) for n, e, w in known]
    spec += [('MEM', pre + n, e, w, abs(a - b) + 1, x, int(e in never)) for n, e, w, a, b, x in words]
    if early_text:
        spec.append(('EARLY', os.path.join(d, 'early')))
        with open(spec[-1][1], 'w') as fh:
            fh.write(early_text)
    with open(os.path.join(d, 'spec'), 'w') as fh:
        fh.write('\n'.join('\t'.join(map(str, x)) for x in spec) + '\n')
    exe, include = os.path.join(d, 'check'), subprocess.run([V._verilator(), '--getenv', 'VERILATOR_ROOT'], capture_output=True,
                                                            text=True).stdout.strip() + '/include/vltstd'
    r = subprocess.run(['g++', '-std=c++17', '-O2', f'-I{include}', f'-I{QUI}', os.path.join(QUI, 'deposit_check.cpp'),
                        os.path.join(QUI, 'nomi.cpp'), os.path.join(RTL, 'fase2', 'modello', 'motore.cpp'), '-ldl', '-o', exe],
                       capture_output=True, text=True)
    if r.returncode:
        raise DepositError(f'deposit_check.cpp does not build: {r.stderr[:600]}')
    r = subprocess.run([exe, os.path.join(d, 'spec')], capture_output=True, text=True)
    lines = [x.split('\t') for x in r.stdout.splitlines()]
    done = [x[1] for x in lines if x[0] == 'DONE']
    if r.returncode or not done:
        raise DepositError(f'the chip and the engine written from outside: exit {r.returncode}, '
                           f'{" ".join((r.stdout + r.stderr).splitlines()[-1:])[:500]}')
    def bits(kind, k, w):       # the declared range, for the bits and slices in a path
        left, right = next((int(x[2]), int(x[3])) for x in lines if x[0] == kind and int(x[1]) == k)
        return (left, right) if abs(left - right) + 1 == w and min(left, right) >= 0 else (-1, -1)
    bad = {int(x[1]): x[2] for x in lines if x[0] == 'BAD'}
    bad_words = {int(x[1]): x[2] for x in lines if x[0] == 'BADMEM'}
    got = []

    def rest(e, k, bad, what):
        """the reason not to write, and the warnings"""
        why = never.get(e) or (f'the chip and the engine then give different values ({bad[k][:200]})' if k in bad else None)
        notes = [f'the index of the memory {m} depends on this {what} and can go out of the memory (H6, accepted with --accetta-rapporto): '
                 f'there the chip in Verilator can use another word than the engine. Said once for each memory' for m in wide.get(e, ())]
        notes += [f'after a write from outside an index of the chip can go out of its vector or array, and there the chip in Verilator can give '
                  f'another value than the engine (accepted with --accetta-rapporto): {x}. Said once' for x in others]
        if open_case:
            notes.append('whole chip: the converter keeps a `full_case` of the chip, and its selector can come to a value without a branch: while it has one, the chip in Verilator keeps '
                         'the old value of what the case gives and the engine follows the last branch, with what is written from outside too (accepted with --accetta-rapporto). Said once')
        return why, None if why else '\n'.join(notes) or None
    got += [(n, e, 0, w, *bits('NAME', k, w), 0, 0, 0, int(_plain(n) in now), *rest(e, k, bad, 'register')) for k, (n, e, w) in enumerate(known)]
    got += [(n, e, 1, w, *bits('WORD', k, w), a, b, x, int(_plain(n) in now), *rest(e, k, bad_words, 'memory')) for k, (n, e, w, a, b, x) in enumerate(words)]
    stops = [(n, why) for n, _e, m, *_x, why, _note in got if why]
    return got, (f'{len(known)} registers and {len(words)} memories by name; {done[0]}; only to read: '
                 f'{"; ".join(f"{n} ({why})" for n, why in stops) or "none"}; with a warning at the first write, an index can go out: '
                 f'{sum(bool(x[-1]) for x in got)}; written with `=` at the edge, right after it the new value is read: {sum(x[-3] for x in got)}; of the engine without a name in the chip: '
                 f'{", ".join(sorted(lost)) or "none"}')
