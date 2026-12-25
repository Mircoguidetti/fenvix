"""U3: the table of the names that a UVM bench reaches from outside (genera.py --backdoor), and the check that says which
registers it can write.

The names are the ones that VPI gives for the chip in Verilator, so a bench uses the same path with the chip and with the
wrapper. A register of the FNX-IR takes the name of the variable with the same path; one without a variable, or a variable
without a register, is not in the table: the wrapper stops with a message on that name.

Writing: a register can be written if
- its value does not reach the address of a memory that the compiler reads one cycle before (anticipa.py, only with more
  FPGAs): the value read in advance would stay the old one. This is decided from the FNX-IR, for every register, because
  random inputs do not find it when the memory is empty (reviewers of the plan, CRITICAL);
- its value does not arrive in the selector of a `case` whose full_case the converter keeps (kept_cases, feeding). genera.py
  asks for the fewest of them;
- deposit_check.cpp finds no difference: the chip in Verilator and the engine, run together with random inputs, with random
  values written in that register. It finds what the converter translates in another way for a state that the chip never
  reaches by itself. As every random check, it can miss a rare one.
A register that cannot be written can be read, and the reason is in the table and in the report."""
import json
import os
import re
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(QUI, '..')
sys.path[:0] = [os.path.join(RTL, 'fase1', 'banco'), os.path.join(RTL, 'fase2', 'compilatore'), QUI]
import anticipa  # noqa: E402
import confronto_casuale as CC  # noqa: E402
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


def kept_cases(chip, top, places):
    """places: where the `case` of each full_case that the converter keeps is (programma.fewest_kept). With a value that no
    branch has, the engine takes the last branch and the simulator none. -> the paths of the registers in the selectors of
    those cases, in every instance, from Verilator's tree of the chip, or None if a selector is not found or is not made of
    variables: then any register can bring the chip there."""
    if not places:
        return set()
    with tempfile.TemporaryDirectory(prefix='fnx_cases_') as d:
        # without `line, so that a place in the tree is a place in the file
        plain = os.path.join(d, 'chip.sv')
        with open(chip, errors='surrogateescape') as fh, open(plain, 'w', errors='surrogateescape') as to:
            to.write(re.sub(r'(?m)^[ \t]*`line\b.*$', '', fh.read()))
        r = subprocess.run([V._verilator(), '--json-only', '--timing', '-Wno-fatal', '-Wno-lint', '-Wno-style', '--top-module', top, '-Mdir', d,
                            plain], capture_output=True, text=True)
        if r.returncode:
            return None
        with open(os.path.join(d, f'V{top}.tree.json')) as fh:
            tree = json.load(fh)
    modules = {n['addr']: n for n in _inside(tree) if n.get('type') == 'MODULE'}
    paths = {}                  # address of a variable: its path in each instance

    def walk(n, before):
        for x in _children(n):
            t = x.get('type')
            if t == 'CELL':
                if x.get('modp') in modules:
                    walk(modules[x['modp']], f'{before}{x["origName"]}.')
            else:
                if t == 'VAR':
                    paths.setdefault(x['addr'], []).append(before + x['origName'])
                walk(x, f'{before}{x["name"]}.' if t == 'GENBLOCK' and x.get('name') else before)
    walk(next(m for m in modules.values() if m['name'] == top), '')
    got = set()
    for place in places:
        found = [n for n in _inside(tree) if n.get('type') == 'CASE' and place and
                 n['loc'].split(',')[1] == f'{place[0]}:{place[1]}']
        for n in found or [{}]:
            inside = [x for y in n.get('exprp', []) for x in _inside(y)]
            names = [p for x in inside if x.get('type') == 'VARREF' for p in paths.get(x.get('varp'), [None])]
            if not names or None in names or any(x.get('type') in ('VARXREF', 'FUNCREF', 'METHODCALL') for x in inside):
                return None
            got |= set(names)
    return got


def feeding(f, names):
    """The registers whose value can arrive in the registers `names`, at once or after some cycles: written from outside, they
    can give them a value that the chip never gives. A register that only chooses between values (the condition of a mux) gives
    no new value. After any other operation, everything that enters it counts."""
    of = {r['nome']: i for i, r in f.regs.items()}
    seen, todo = set(), [(of[n], True) for n in names if n in of]
    while todo:
        x, value = todo.pop()
        if (x, value) in seen or (x, False) in seen:
            continue
        seen.add((x, value))
        if x in f.regs:
            todo.append((f.regs[x]['next'], value))
        elif x in f.nodi:
            op, _w, arguments, _k = f.nodi[x]
            if op == 'memr':
                todo += [(y, False) for write in f.mems[arguments[0]]['scritture'] for y in write] + [(arguments[1], False)]
            elif op == 'mux' and value:
                todo += [(y, True) for y in arguments[1:]]
            else:
                todo += [(y, False) for y in arguments]
    return {f.regs[x]['nome'] for x, _v in seen if x in f.regs}


def _by_path(names, path):
    """{path as genera.py writes it: name}, without the ones that two names share"""
    got, twice = {}, set()
    for n in names:
        k = path(n)
        twice |= {k} & got.keys()
        got[k] = n
    return {k: n for k, n in got.items() if k not in twice}


def table(chip, top, f, program, fnxm, path, from_verilog, kept=(), rounds=4, writes=8, seed=11):
    """-> ([(path, engine name, memory, width, left, right, first, last, reversed, reason not to write or None)], report).
    kept: see kept_cases; path: genera._path; from_verilog: the FNX-IR comes from the converter's Verilog way, which turns over the order of the
    words of a memory declared [0:N]."""
    with tempfile.TemporaryDirectory(prefix='fnx_deposit_') as d:
        return _table(chip, top, f, program, fnxm, path, from_verilog, kept, rounds, writes, seed, d)


def _table(chip, top, f, program, fnxm, path, from_verilog, kept, rounds, writes, seed, d):
    inputs = [(n, w) for _i, n, w in f.ingressi]
    outputs = [(n, f.larghezza(v)) for n, v in f.uscite]
    try:
        sos = [V.compila([chip], top, os.path.join(d, f'v{x}'), inputs, outputs, f.clock, x_assign=x, x_initial=i)
               for x, i in (('0', '0'), ('1', 'unique'))]
        # another copy only to read the names: each library that is loaded has its own state
        model = V.ModelloVerilator(sos[0], top, inputs, outputs, f.clock)
        rows = [x for x in model.lib.vl_stato().decode().split('\n') if x]
        # the list of VPI has not the variables of a generate block, but VPI finds them by name. The converter writes the
        # block `g[0]` as `g_0`; the check compares the values of the two
        hidden = {}
        for r in f.regs.values():
            n = re.sub(r'_(\d+)(?=\.)', r'[\1]', r['nome']).replace('/', '.')
            v = model.lib.vl_leggi(f'TOP.{top}.{n}'.encode()) if '.' in r['nome'] and not r['interno'] else None
            if v:
                hidden[r['nome']] = n, len(v)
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
    reg_of, mem_of = _by_path(regs, path), _by_path(mems, path)
    known, words, lost = [], [], []
    for r in f.regs.values():
        n = reg_of.get(path(r['nome']))
        if n is None and r['nome'] in hidden:
            n, regs[n] = hidden[r['nome']][0], hidden[r['nome']][1]
        if r['interno'] or n is None or regs[n] != -(-r['larghezza'] // 4) or r['nome'] not in program.registri:
            lost.append(r['nome'])
        else:
            known.append((n, r['nome'], r['larghezza']))
    for m in f.mems.values():
        # firtool puts a memory in a module of its own, NAME_ext, with the variable Memory
        n = next((mem_of[k] for k in (path(m['vnome']), path(m['nome']), path(m['nome'] + '_ext/Memory')) if k in mem_of), None)
        if n is None or abs(mems[n][0] - mems[n][1]) + 1 != m['profondita'] or mems[n][2] != {-(-m['larghezza'] // 4)} or \
                m['nome'] not in program.memorie:
            lost.append(m['nome'])
        else:
            words.append((n, m['nome'], m['larghezza'], mems[n][0], mems[n][1], int(from_verilog and mems[n][0] <= mems[n][1])))
    early = early_addresses(f, program)
    cases, engine = kept_cases(chip, top, kept), {n: e for n, e, _w in known}
    cases = feeding(f, {engine[n] for n in cases}) if cases is not None and cases <= engine.keys() else {e for _n, e, _w in known}
    never = {e: 'a memory is read one cycle before with an address that depends on it' if e in early else
             'a `full_case` that the converter needs depends on it: a value without a branch goes to the last one'
             for _n, e, _w in known if e in early or e in cases}
    resets = set(CC.ingressi_reset(inputs))
    spec = [('SO', *sos), ('FNXM', fnxm), ('SEED', seed), ('ROUNDS', rounds, writes, 300)]
    spec += [('IN', n, w, int(n in resets)) for n, w in inputs] + [('OUT', n, w) for n, w in outputs]
    spec += [('REG', pre + n, e, w, int(e in never)) for n, e, w in known]
    spec += [('MEM', pre + n, e, w, abs(a - b) + 1, x) for n, e, w, a, b, x in words]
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
    got = []
    for k, (n, e, w) in enumerate(known):
        why = never.get(e) or (f'the chip and the engine then give different values ({bad[k][:200]})' if k in bad else None)
        got.append((n, e, 0, w, *bits('NAME', k, w), 0, 0, 0, why))
    got += [(n, e, 1, w, *bits('WORD', k, w), a, b, x, None) for k, (n, e, w, a, b, x) in enumerate(words)]
    stops = [(n, why) for n, _e, m, *_x, why in got if why]
    return got, (f'{len(known)} registers and {len(words)} memories by name; {done[0]}; only to read: '
                 f'{"; ".join(f"{n} ({why})" for n, why in stops) or "none"}; of the engine without a name in the chip: '
                 f'{", ".join(sorted(lost)) or "none"}')
