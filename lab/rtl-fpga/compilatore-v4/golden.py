"""Fixed fingerprints of everything the compiler produces today, on hundreds of small chips: programs, documents, candidates, reports, files, messages
and refusals. Any change that can be seen from outside, even one that still gives right programs, makes this test fail.

It does not say who is right: the other tests of `prove.py` do. It says that the compiler no longer does what it did when it was reviewed.
After a change made on purpose: run `--write`, look at which cases changed, and say in the commit why only those.

The fingerprints hold for the tools of `strumenti/ambiente.sh` (KaHyPar 1.3.7): another version may partition in another way.

`--against FILE` compares with the fingerprints of before the batches (the `golden.txt` of the commit that closes the first part), leaving out only what
is in `ADDED`: this is test L1 of PIANO-lotti-invii.md.

Usage: python golden.py [--write | --against FILE] [--processes 4]        exits with 1 if anything differs (half a minute with 4 processes)
"""
import argparse
import collections
import contextlib
import hashlib
import io
import json
import os
import random
import re
import sys
import tempfile
from fractions import Fraction

import prove as P
import controlla4
import dividi4
import processi as PR

HERE = os.path.dirname(os.path.abspath(__file__))
FILE = os.path.join(HERE, 'golden.txt')
TIMES = {'secondi', 'secondi_sposta', 'memoria', 't_div', 'tempo', 'secondi_div'}      # what changes from one run to the next


# what the batches added to what comes out without --exchange: the options, the numbers of a candidate, the report and the file
ADDED = {'exchange', 'batches_per_pair', 'row_cost', 'sends', 'period', 'batches', 'collection', 'out.batches.json'}
left_out = set(TIMES)


# ---- the chips ----

def add_corners(f, r):
    """adds what random circuits never have: dead state, wide memories without instructions, a constant output, work without connections."""
    def constant(w, v):
        return f.op('const', w, [], [v])
    if r.random() < .5:                                       # dead state: a register and a memory that write each other
        x, m = f.registro('dead_reg', 16, 5), f.memoria('dead_mem', r.choice([16, 40]), 8, 'dead_mem')
        f.prossimo(x, f.op('add', 16, [x, f.op('extract', 16, [f.op('memr', f.mems[m]['larghezza'], [m, f.op('extract', 3, [x], [0])])], [0])]))
        f.scrivi(m, f.op('extract', 1, [x], [0]), f.op('extract', 3, [x], [1]), constant(f.mems[m]['larghezza'], 9))
    if r.random() < .3:                                       # memories without instructions
        for j in range(r.randint(1, 4)):
            f.memoria(f'idle{j}', r.choice([16, 33, 48]), r.choice([10, 3000, 5000, 9000]), f'idle{j}')
    if r.random() < .3:
        f.uscita('constant', constant(33, r.choice([0, 5, 1 << 32])))
    if r.random() < .3:                                       # registers fed by the host only, that nobody else reads
        i = [f.ingresso(f'in{j}', 16) for j in range(3)]
        for j in range(r.randint(2, 9)):
            x = f.registro(f'alone{j}', 16, j)
            f.prossimo(x, f.op('add', 16, [i[j % 3], i[j // 3]]))
            f.uscita(f'alone{j}', x)
    return P.fnx.leggi_testo(f.testo())


def rich_case(s):
    """a chip with corners and the options of a real run: mostly the default ones. -> (chip, F, options, arguments of `compila`)."""
    r = random.Random(1000003 * (s + 1))
    f = [lambda: P.circuito(r), lambda: P.circuito_largo(r), lambda: P.circuito_grande(r), lambda: P.circuito_grande(r, 6),
         lambda: P.unlinked(r.randint(4, 20))][s % 5]()
    f = add_corners(f, r)
    F = r.choice([1, 1, 2, 2, 3, 4, 8])
    NX, NY = r.choice([(1, 1), (2, 1), (2, 2), (3, 2), (4, 2), (3, 3), (4, 3), (4, 4), (2, 5)])
    k = {}
    if r.random() < .3:
        k = dict(R=r.choice([32, 48, 64]), Rn=r.choice([8, 16]))
    if r.random() < .2:
        k['tieni_parole'] = True
    if r.random() < .2:
        k['L'] = 3
    if r.random() < .5:
        k['sposta'] = True
    o = P.C.Opzioni(NX, NY, r.choice([n for n in (1, 1, 2, 3, 4, 8) if n <= NX * NY]), r.choice([(1,), (2, 1), (3,)]), r.choice([(2,), (2,), (1,), (2, 1)]), **k)
    names = [d['nome'] for d in [*f.regs.values(), *f.mems.values()]]
    how = r.random()
    return f, F, o, dict(tieni_stato=how < .3, osserva=r.sample(names, min(2, len(names))) if how > .7 else [])


def early_case(s):
    """a rich chip with at least two FPGAs, --exchange, and batches that cost something three times out of four."""
    f, F, o, kw = rich_case(s + 1000)
    r = random.Random(7 * s + 1)
    o.exchange, o.batches_per_pair, o.row_cost = r.choice([1, 7, 30, 150, 2000]), r.randint(1, 7), Fraction(r.choice([0, 1, Fraction(47, 10), 12]))
    return f, max(F, r.choice([2, 3, 5, 8])), o, kw


def sparse_reads():
    """a register of 40 words; another one reads only the words 32, 17 and 1, in this order."""
    f = P.fnx.Fnx()
    f.nome, f.clock = 'sparse_reads', 'clk'
    x, y = f.registro('wide', 640, 5), f.registro('other', 16, 1)
    f.prossimo(x, f.op('add', 640, [x, f.op('const', 640, [], [(1 << 512) + (1 << 272) + (1 << 16) + 1])]))
    v = y
    for word in (32, 17, 1):
        v = f.op('add', 16, [v, f.op('extract', 16, [x], [16 * word])])
    f.prossimo(y, v)
    f.uscita('o', y)
    return P.fnx.leggi_testo(f.testo())


def _by_name(where):
    """a partition with each register in the FPGA given, and the outputs in the last one."""
    return lambda g: P.DF.dividi_fpga(g, 2, fissa={**{('r', n): p for n, p in where.items()}, ('o', 0): 1})


def edges():
    """name -> (chip, F, options, arguments): one by one, the chips at a limit of the plan."""
    O, M = P.C.Opzioni, P.chip_memorie
    return {
        'constant only': (P.constant_only(), 1, O(2, 1), {}),
        'constant only, observed': (P.constant_only(), 1, O(2, 1), dict(osserva=['a'])),
        'observed name missing': (P.constant_only(), 1, O(2, 1), dict(osserva=['b'])),
        'wide idle memories that fit': (P.wide_memories(1, 3, 5000), 1, O(4, 1, 2), dict(tieni_stato=True)),
        'wide idle memories that do not': (P.wide_memories(1, 4, 5000), 1, O(4, 1, 2), dict(tieni_stato=True)),
        'wide memory too big': (P.wide_memories(1, 0, 11000), 1, O(4, 1, 2), {}),
        'unlinked urgent work': (P.unlinked(16), 2, O(2, 2, 1), {}),
        'unlinked urgent work, two cores': (P.unlinked(14), 2, O(2, 1, 1), {}),
        'one instruction, L 1': (P.one_instruction(), 1, O(1, 1, 1, (1,), L=1), {}),
        'memories placed again, N 4': (M(9, [3000] * 8 + [30000], 8), 1, O(8, 4, 4, (1,)), dict(tieni_stato=True)),
        'memories placed again, N 2': (M(5, [14833, 13288, 9182, 11031, 10551]), 1, O(4, 1, 2, (1,)), {}),
        'memories placed again, N 1': (M(4, [8400, 8200, 4300, 4100]), 1, O(2, 1, 1, (1,)), {}),
        'memories moved to other FPGAs': (P.many_memories([16000] * 4, []), 4, O(4, 2, 8, (1,)), {}),
        'memories placed again in two FPGAs': (P.many_memories([9000, 8000, 7000, 6000] * 2, [23000, 24000] * 2), 2, O(4, 2, 2, (1,)), dict(tieni_stato=True)),
        'too long with the first arrangement': (P.many_memories([13458, 10068], [], 508), 1, O(2, 1, 1, (1,)), {}),
        'idle memory that fills its core': (M(3, [5000, 4000, 32768], 2), 1, O(6, 1, 2, (1,)), dict(tieni_stato=True)),
        'idle memories placed again, N 1': (M(16, [8300, 8200] + [4150] * 14, 0), 1, O(8, 1, 1, (1,)), dict(tieni_stato=True)),
        'memories, one core': (M(2, 20000), 1, O(1, 1, 1), {}),
        'memories, one core each': (M(2, 20000), 1, O(2, 1, 1), {}),
        'memories, N 2': (M(2, 10000), 1, O(2, 1, 2), {}),
        'fewer than N cores': (M(1, 100), 1, O(2, 1, 4), {}),
        'idle memories, biggest first': (P.idle_memories((6000, 6000, 6000, 14000, 32000)), 1, O(4, 1, 2), dict(tieni_stato=True)),
        'wide register, few words read by the other FPGA': (sparse_reads(), 2, O(2, 2, 1), dict(divisione=_by_name({'wide': 0, 'other': 1}))),
        'mux chain': (P.catena_di_mux(12), 1, O(3, 1, 1), {}),
        'mux chain, two FPGAs': (P.catena_di_mux(12), 2, O(3, 1, 1), {}),
        '64 cores': (P.circuito_grande(random.Random(5), 6), 2, O(8, 8, 4, (1,)), {}),
        '8 FPGAs': (P.circuito_grande(random.Random(6), 6), 8, O(2, 2, 4, (1,)), {}),
    }


# ---- what is looked at ----

def canonical(x):
    """the same value as plain lists and texts, without times and in an order that does not depend on the run."""
    if isinstance(x, dict):
        return [[canonical(k), canonical(v)] for k, v in sorted(x.items(), key=lambda kv: str(kv[0])) if k not in left_out]
    if isinstance(x, (set, frozenset)):
        return sorted(map(canonical, x), key=str)
    if isinstance(x, (list, tuple)):
        return [canonical(y) for y in x]
    if x is None or isinstance(x, (int, float, str, bool)):
        return x
    if isinstance(x, Fraction):
        return str(x)
    if isinstance(x, dividi4.D.Divisione):
        return [x.NX, x.NY, x.km1, canonical(x.core), canonical(x.mem_core), getattr(x, 'urgenti', None)]
    raise TypeError(f'{type(x).__name__} in a result: say in `canonical` what to look at')


def clean(text, folder=''):
    """a message without times, memory used, temporary folders, and the lines of code of an error in another process."""
    text = re.sub(r'Traceback .*\n(?=\S)', '', text.strip(), flags=re.S)
    text = text.replace(folder, 'FOLDER') if folder else text
    return re.sub(r'\b[\d.]+ s\b', 'TIME', re.sub(r'\b\d+ MiB\b', 'MEMORY', text))


def in_any_order(text):
    """a refusal with the reasons of the candidates sorted: with more processes they come in the order in which they end."""
    reasons = re.split(r"\), \((?=\d+, )", text.replace('[(', '), (').replace(')]', ''))
    return sorted(reasons) if len(reasons) > 2 else text


def sha(x):
    return hashlib.sha256(x if isinstance(x, bytes) else json.dumps(x).encode()).hexdigest()[:16]


def in_memory(f, F, o, kw):
    """`compila` -> (fingerprint of the program, fingerprint of the rest)."""
    said = []
    try:
        doc, prog, info = P.C.compila(f, F, o, detto=lambda *a: said.append(clean(' '.join(map(str, a)))), **kw)
    except Exception as e:                                    # any other type of error is a fingerprint too
        return 'refused', sha([type(e).__name__, clean(str(e)), said])
    front = info['fronte']
    rest = [said, info['tolti'], info['provate_a_spostare'], front.info, front.stati, [x and x.testo() for x in front.pezzi], front.chip.testo(),
            [q and [q.esporta, q.arrivi, q.non_lette] for q in front.fpga], info['conti'], info['candidati'], info['scelti'], info['prima_di_spostare']]
    if 'batches' not in left_out:
        rest += [info['batches'], info['batches_facts']]
    return sha([doc, sorted(prog.items())]), sha(canonical(rest))


def command_line(f, F, o, kw, processes):
    """`main` with those options: messages, exit code and every file it writes (not the pickles: `disco` in prove.py reads those)."""
    with tempfile.TemporaryDirectory() as d:
        chip, out = os.path.join(d, 'chip.fnx'), os.path.join(d, 'out')
        with open(chip, 'w', encoding='utf-8') as h:
            h.write(f.testo())
        a = ['compila4.py', chip, '--F', F, '--toro', f'{o.NX}x{o.NY}', '--memorie-ogni', o.N, '--semi', *o.semi, '--passi', max(o.passi), '--L', o.L, '--R', o.R,
             '--Rn', o.Rn, '--processi', processes, '--uscita', out]
        a += ['--anche-un-passo'] * (len(o.passi) > 1) + ['--sposta'] * o.sposta + ['--tieni-parole'] * o.tieni_parole + ['--tieni-stato-morto'] * kw.get('tieni_stato', False)
        a += ['--exchange', o.exchange, '--batches', o.batches_per_pair, '--row-cost', o.row_cost] if o.exchange else []
        a += ['--osserva', *kw['osserva']] if kw.get('osserva') else []
        before, sys.argv, said, code = sys.argv, list(map(str, a)), io.StringIO(), 0
        try:
            with contextlib.redirect_stdout(said):
                P.C.main()
        except SystemExit as e:
            code = e.code
        finally:
            sys.argv = before
        files = {}
        for folder, _dirs, names in os.walk(d):
            for n in names:
                name = os.path.relpath(os.path.join(folder, n), d)
                with open(os.path.join(folder, n), 'rb') as h:
                    files[name] = sha(h.read()) if not n.endswith(('.pkl', '.rapporto.json')) else None
        lines = clean(said.getvalue(), d).splitlines()
        report = None
        if os.path.exists(out + '.rapporto.json'):
            with open(out + '.rapporto.json', encoding='utf-8') as h:
                report = canonical(json.load(h))
        return ('refused' if code else sha([files.get('out.fnxp.json'), files.get('out.fnxp.bin')]),
                sha([in_any_order(clean(str(code), d)) if processes > 1 else clean(str(code), d), sorted(lines) if processes > 1 else lines, canonical(files), report]))


def checker(s):
    """what the check says of a finished program damaged on purpose: which errors, where, how many."""
    import coverage_check
    f, F, o, kw = P.caso(s) if s >= 0 else coverage_check.SPECIAL[-1 - s]()
    try:
        doc, prog, info = P.C.compila(f, F, o, **kw)
    except Exception as e:
        return 'refused', sha([type(e).__name__, clean(str(e))])
    Ws, r, out = {q.p: q.W for q in info['fronte'].fpga if q}, random.Random(s), []

    def look(*x):
        e, counts = controlla4.controlla(*x, Ws, o.N, not o.tieni_parole, P.TAB)
        in_order = lambda v: {k: in_order(y) for k, y in v.items()} if isinstance(v, dict) else sorted(map(str, v))      # some come from a set of names
        return canonical([in_order(e), counts])
    for kind in coverage_check.DAMAGES * 2:
        x = coverage_check.damage(kind, doc, prog, r)
        if x is not None:
            out.append([kind, look(*x)])
    return sha(look(doc, prog)), sha(out)


def names():
    """the cases, those that see most first: `kind number`, or `edge name`."""
    numbered = [[f'{kind} {s}' for kind, top in (('rich', 200), ('random', 200), ('command', 60), ('early', 150), ('early-command', 40)) for s in range(a, min(b, top))]
                for a, b in ((0, 5), (5, 20), (20, 60), (60, 200))]
    return numbered[0] + [f'edge {n}' for n in edges()] + sum(numbered[1:], []) + FOUND


# Chips that `coverage_check.py reasons` found: each one shows that a change of the code thought to have no effect has one.
FOUND = ['random 1107', 'random 1217', 'random 1263', 'random 3083', 'random 4002', 'random 4641', 'random 6315', 'random 7254', 'random 8539',
         'checker 202', 'checker 228', 'checker 315']


CHECKER = [f'checker {s}' for s in range(-4, 60)] + [n for n in FOUND if n.startswith('checker')]


def fingerprint(name):
    kind, x = name.split(' ', 1)
    if kind == 'edge':
        a = edges()[x]
        return '/'.join((*in_memory(*a), *command_line(*a, 1)))
    s = int(x)
    if kind == 'checker':
        return '/'.join(checker(s))
    if kind == 'random':
        return '/'.join(in_memory(*P.caso(s)))
    if kind == 'early':
        return '/'.join(in_memory(*early_case(s)))
    if kind == 'early-command':
        return '/'.join(command_line(*early_case(s + 500), 1 + s % 2))
    return '/'.join(in_memory(*rich_case(s)) if kind == 'rich' else command_line(*rich_case(s + 500), 1 + s % 2))


def read(file=None):
    with open(file or FILE, encoding='utf-8') as h:
        return dict(line.rsplit(' | ', 1) for line in h.read().splitlines() if not line.startswith('#'))


def check(some, file=None):
    """-> counters, as every test of `prove.py`."""
    fixed, count = read(file), collections.Counter()
    for n in some:
        now = fingerprint(n)
        count['same as when they were fixed' if fixed.get(n) == now else 'SBAGLIATO'] += 1
        count[f'{n}: {now} instead of {fixed.get(n)}'] += fixed.get(n) != now
    return count


def check_all(processes, file=None):
    todo, count = [n for n in dict.fromkeys(names() + CHECKER) if not file or not n.startswith('early')], collections.Counter()
    for _a, c in PR.in_processi(lambda some: check(some, file), [todo[i::40] for i in range(40)], processes):
        count += c
    for n in set(read(file)) - set(todo):
        count['SBAGLIATO'] += 1
        count[f'{n}: fixed but no longer tried'] += 1
    return count


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--write', action='store_true', help='fix the fingerprints of today')
    a.add_argument('--against', metavar='FILE', help='the fingerprints of before the batches: without what they added')
    a.add_argument('--processes', type=int, default=4)
    x = a.parse_args()
    P.tempi.libreria()
    P.veloce.libreria()
    if x.write:
        todo = [*dict.fromkeys(names() + CHECKER)]
        now = dict(PR.in_processi(fingerprint, todo, x.processes))
        old = read() if os.path.exists(FILE) else {}
        with open(FILE, 'w', encoding='utf-8') as h:
            h.write('# case | fingerprints (see golden.py). Written by `golden.py --write`: never by hand.\n' + ''.join(f'{n} | {now[n]}\n' for n in todo))
        print(f'{len(todo)} cases written, {sum(old.get(n) != now[n] for n in todo)} new or different: {[n for n in todo if old.get(n) != now[n]][:20]}')
        return
    if x.against:
        left_out.update(ADDED)
    count = check_all(x.processes, x.against)
    for k, n in sorted(count.items()):
        print(f'   {n:6d}  {k}')
    print('ALL GOOD' if not count['SBAGLIATO'] else 'FAILED')
    sys.exit(bool(count['SBAGLIATO']))


if __name__ == '__main__':
    main()
