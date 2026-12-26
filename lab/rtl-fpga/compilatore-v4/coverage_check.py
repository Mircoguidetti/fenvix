"""Checks that the tests are enough: no rule and no check in the code can disappear without a test noticing.

  rules    `rules.txt` holds §3 of the plan of the first part word for word, `rules_batches.txt` §2 of that of the batches, in pieces: each piece is
           either a rule, with the faults of `prove.py` or `test_batches.py` that break it, or says why it is not one. A changed or new sentence in the
           plan, a rule without a fault, or a fault that no rule names: fails.
           (That the faults are caught is proved by `prove.py guasti` and `test_batches.py faults`.)
  errors   every error type written in `controlla4.py` really comes out when finished programs are damaged on purpose, and no damaged program
           that gives different results passes the check.
  mutants  every statement and every operation of the compiler is changed by machine, one at a time, in the ways listed in `Mutant`: either a test
           notices, or the change is listed in `mutants.txt` with the reason why it is not an error. A mutant neither seen nor listed, or a line
           of `mutants.txt` that no longer matches the code: fails. So does a test that fails without any change. Texts of messages are left out.
  reasons  the lines of `mutants.txt` are claims ("this change has no effect"): each one is compared with the code of today on hundreds of other
           small chips that really reach that line (all of them, if it is reached rarely). One chip where anything differs: fails, and says which
           (it goes into `FOUND` of golden.py, and the line out of `mutants.txt`).

Usage: python coverage_check.py [rules | errors | mutants | reasons | all] [--processes 4] [--include-listed] [--modules compila4 ...]
Exits with 1 on failure. `rules` is instant, `errors` takes a quarter of a minute, `mutants` about three hours with 4 processes, `reasons` about one and a half.
"""
import argparse
import ast
import collections
import contextlib
import copy
import io
import os
import random
import re
import resource
import shutil
import signal
import sys
import tempfile
import time

import prove as P
import batches
import check_batches
import controlla4
import golden
import isa as ISA
import modello_rif
import processi as PR
import test_batches as TB

HERE = os.path.dirname(os.path.abspath(__file__))
PLANS = os.path.join(HERE, '..', '..', '..', 'docs', 'rtl-fpga', 'compilatore-v4')
MODULES = {m.__name__: m for m in (P.morti, P.fronte, P.dividi4, P.tempi, P.registri4, P.documento, P.C, PR, controlla4, batches, check_batches)}


# ---- rules ----

def _section(plan, n):
    with open(os.path.join(PLANS, plan), encoding='utf-8') as h:
        t = h.read()
    return ' '.join(t[re.search(rf'^## {n}\.', t, re.M).start():re.search(rf'^## {n + 1}\.', t, re.M).start()].split())


def read_rules(file):
    """rules.txt -> [(faults or None, reason or None, text of the plan)]."""
    pieces = []
    with open(os.path.join(HERE, file), encoding='utf-8') as h:
        for line in h.read().splitlines():
            if line.startswith('[faults] '):
                pieces.append((line[9:].split('; '), None, []))
            elif line.startswith('[not a rule]'):
                pieces.append((None, line[12:].strip(), []))
            elif line.startswith('> '):
                pieces[-1][2].append(line[2:])
            elif line and not line.startswith('# '):
                raise SystemExit(f'{file}: cannot parse this line: {line}')
    return [(g, m, ' '.join(' '.join(x).split())) for g, m, x in pieces]


def rules():
    """-> what is wrong."""
    return _rules('rules.txt', 'PIANO-compilatore-v4.md', 3, P.GUASTI, 'prove.py') + \
        _rules('rules_batches.txt', 'PIANO-lotti-invii.md', 2, TB.FAULTS, 'test_batches.py')


def _rules(file, plan_file, section, faults_, where):
    pieces, plan = read_rules(file), _section(plan_file, section)
    wrong, at = [], 0
    for faults, why, x in pieces:                             # the pieces, one after the other, are §3
        if not x or not plan.startswith(x, at):
            return [f'{file} is no longer §{section} of {plan_file}. In the plan: "{plan[at:at + 80]}", in {file}: "{x[:80]}"']
        at += len(x)
        at += plan[at:at + 1] == ' '
        if not faults and not why:
            wrong.append(f'neither a fault nor a reason: {x[:80]}')
    if at != len(plan):
        wrong.append(f'the end of §{section} is missing in {file}: "{plan[at:at + 80]}"')
    known = {x[0]: x[1] for x in faults_}
    if len(known) != len(faults_):
        wrong.append('two faults with the same name')
    used = {n for g, _m, _x in pieces for n in g or ()}
    wrong += [f'fault not in {where}: {n}' for n in sorted(used - set(known))]
    wrong += [f'fault of §{section} that no rule names: {n}' for n, r in known.items() if r.startswith(str(section)) and n not in used]
    for x in faults_:                                         # each one can still be put in the code
        try:
            x[2]()()
        except (AssertionError, SyntaxError) as e:
            wrong.append(f'fault that no longer enters the code: {x[0]}: {e}')
    print(f'rules: {len(pieces)} pieces of §{section} of {plan_file}, {sum(bool(g) for g, _m, _x in pieces)} with their faults ({len(used)} different), '
          f'{sum(bool(m) for _g, m, _x in pieces)} that are not rules')
    return wrong


# ---- errors of the checker ----

def error_types():
    """the error types written in controlla4.py, as regular expressions."""
    with open(controlla4.__file__, encoding='utf-8') as h:
        t = h.read()
    names = re.findall(r"""err\[f?'((?:[^'\\]|\\.)+)'\]""", t) + re.findall(r"""errori\['([^']+ [^']+)'\] =""", t)
    return sorted({re.sub(r'\\{\w+\\}', '.+', re.escape(n.replace("\\'", "'"))) for n in names})


DAMAGES = ('init', 'init beyond R', 'instruction', 'register', 'carry', 'memory base', 'wait', 'swapped', 'Vcycle', 'place of a slot', 'slot missing a place',
           'empty slot', 'owner', 'owner elsewhere', 'copy', 'missing copy', 'missing register', 'width', 'name', 'place of an input', 'place of an output',
           'missing output', 'memory', 'missing memory', 'memory elsewhere', 'table', 'missing core', 'P', 'extra FPGA', 'SEND', 'same slot', 'extra SEND', 'extra SET', 'same SET',
           'renamed register', 'renamed LLD register', 'LLD after LST', 'idle slot', 'core outside the torus',
           'one more word', 'one word less', 'unknown input', 'core twice', 'unknown FPGA', 'negative register', 'short table', 'place twice', 'slot twice',
           'one word elsewhere')


def _all_places(doc):
    """every list of places [FPGA, core, register] of the document."""
    return [ps for x in doc['registri'].values() for ps in [x['padrone'], *x['copie']]] + [x['destinazioni'] for x in doc['scambi']] + \
        [ps for x in doc['ingressi'].values() for ps in x['parole']] + [x['parole'] for x in doc['uscite'].values()]


def damage(kind, doc, prog, r):
    """a random change of the requested kind in a finished program. -> (doc, instructions), or None if impossible here."""
    doc, prog = copy.deepcopy(doc), {k: list(v) for k, v in prog.items()}

    def pick(wanted):
        v = [(fc, i, n, x) for fc, p in sorted(prog.items()) for i, w in enumerate(p) for n, x in [ISA.decodifica(P.TAB, w)] if wanted(n)]
        return r.choice(v) if v else None

    def put(fc, i, n, v):
        try:
            prog[fc][i] = ISA.codifica(P.TAB, n, **v)
        except (ISA.ErroreISA, ValueError):
            return None
        return doc, prog

    def other(x):
        """the same place with another register."""
        return [x[0], x[1], r.choice([x[2] ^ 1, r.randrange(doc['R']), doc['R']])]
    core = r.choice(doc['core'])
    if kind == 'init':
        if core['init'] and r.random() < .7:
            i = r.randrange(len(core['init']))
            core['init'][i] = [core['init'][i][0], core['init'][i][1] ^ 1]
        else:
            q = r.randrange(doc['R'])
            if q in dict(map(tuple, core['init'])):
                return None
            core['init'].append([q, r.randint(1, 9)])
    elif kind == 'init beyond R':
        core['init'].append([doc['R'], 1])
    elif kind in ('instruction', 'register', 'carry', 'memory base'):
        x = pick({'instruction': lambda n: n != 'NOP', 'register': lambda n: n != 'NOP', 'carry': lambda n: n in ('ADDC', 'SUBB', 'GETC'),
                    'memory base': lambda n: n in ('LLD', 'LST')}[kind])
        if not x:
            return None
        fc, i, n, v = x
        v = dict(v)
        if kind == 'carry':
            c = 'a' if n == 'GETC' else 'c'
        elif kind == 'memory base':
            c = 'base'
        else:
            c = r.choice([c for c in v if kind == 'instruction' or c in ISA.REGISTRI] or [None])
        if c is None:
            return None
        v[c] = r.choice([v[c] ^ 1, max(0, v[c] - 1), r.randrange(doc['R']), doc['R']]) if c in ISA.REGISTRI else max(c in ('w', 'n'), v[c] + r.choice([-1, 1, 2]))
        return put(fc, i, n, v)
    elif kind == 'wait':
        x = pick(lambda n: n == 'NOP')
        if not x:
            return None
        fc, i, n, v = x
        if v['n'] > 1:
            return put(fc, i, n, {'n': v['n'] + r.choice([-1, 1])})
        del prog[fc][i]
    elif kind == 'swapped':
        fc = r.choice(sorted(prog) or [None])
        if len(prog.get(fc, ())) < 2:
            return None
        i = r.randrange(len(prog[fc]) - 1)
        prog[fc][i], prog[fc][i + 1] = prog[fc][i + 1], prog[fc][i]
    elif kind == 'Vcycle':
        doc['vcpl'] -= r.choice([1, 2, doc['vcpl'] // 2])
    elif kind in ('place of a slot', 'slot missing a place', 'empty slot'):
        v = [s for s in doc['scambi'] if s['destinazioni']]
        if not v:
            return None
        d = r.choice(v)['destinazioni']
        i = r.randrange(len(d))
        if kind == 'empty slot':
            d.clear()
        elif kind == 'slot missing a place':
            del d[i]
        else:
            d[i] = other(d[i])
    elif kind in ('owner', 'owner elsewhere', 'copy', 'missing copy'):
        v = [x for x in doc['registri'].values() if kind.startswith('owner') or x['copie']]
        if not v or (kind == 'owner elsewhere' and doc['F'] == 1):
            return None
        x = r.choice(v)
        if kind == 'missing copy':
            del x['copie'][r.randrange(len(x['copie']))]
            return doc, prog
        places = r.choice(x['copie']) if kind == 'copy' else x['padrone']
        i = r.randrange(len(places))
        places[i] = other(places[i]) if kind != 'owner elsewhere' else [(places[i][0] + 1) % doc['F'], *places[i][1:]]
    elif kind in ('missing register', 'width', 'name', 'missing output', 'missing memory'):
        where = {'missing register': 'registri', 'missing output': 'uscite', 'missing memory': 'memorie'}.get(kind) or r.choice(['registri', 'uscite', 'ingressi'])
        if not doc[where]:
            return None
        n = r.choice(sorted(doc[where]))
        if kind == 'width':
            doc[where][n]['w'] += 1
        else:
            x = doc[where].pop(n)
            if kind == 'name':
                doc[where][n + '_'] = x
    elif kind in ('place of an input', 'place of an output'):
        v = [p for x in doc['ingressi'].values() for p in x['parole'] if p] if kind == 'place of an input' else [x['parole'] for x in doc['uscite'].values()]
        if not v:
            return None
        places = r.choice(v)
        i = r.randrange(len(places))
        places[i] = other(places[i])
    elif kind in ('memory', 'memory elsewhere'):
        if not doc['memorie']:
            return None
        m = r.choice([doc['memorie'][n] for n in sorted(doc['memorie'])])
        if kind == 'memory elsewhere':
            m['core'] = r.randrange(doc['NX'] * doc['NY'] + 1)
        else:
            c = r.choice(['base', 'profondita', 'w', 'parole_per_voce'])
            m[c] = max(c != 'base', m[c] + r.choice([-1, 1, doc['W']]))
    elif kind == 'table':
        x = pick(lambda n: n == 'LUT')
        if not x:
            return None
        core = next(c for c in doc['core'] if (c['fpga'], c['core']) == x[0])
        core['tabella'] = list(core['tabella'])
        core['tabella'][x[3]['f']] ^= r.choice([0xFFFF, 1 << r.randrange(16)])
    elif kind == 'missing core':
        doc['core'].remove(core)
    elif kind == 'P':
        doc['P'] = max(map(len, prog.values()), default=1) - 1
    elif kind == 'extra FPGA':
        prog[(doc['F'], 0)] = [ISA.codifica(P.TAB, 'NOP', n=1)]
    elif kind in ('SEND', 'same slot'):
        x = pick(lambda n: n == ('SEND' if kind == 'SEND' else 'XSEND'))
        if not x:
            return None
        fc, i, n, v = x
        field, top = ('core', doc['NX'] * doc['NY'] + 1) if kind == 'SEND' else ('slot', 1 + len(doc['scambi']))
        return put(fc, i, n, dict(v, **{field: r.randrange(top)}))
    elif kind == 'extra SEND':                              # a wait becomes a SEND: it collides with the others
        x = pick(lambda n: n == 'NOP')
        y = pick(lambda n: n == 'SEND')
        if not x or not y:
            return None
        fc, i, _n, v = x
        if put(fc, i, 'SEND', dict(y[3], core=r.randrange(doc['NX'] * doc['NY']))) and v['n'] > 1:
            prog[fc].insert(i + r.randrange(2), ISA.codifica(P.TAB, 'NOP', n=v['n'] - 1))
    elif kind in ('extra SET', 'same SET'):                   # a wait becomes a SET on a constant, an input or an arrival; 'same SET': on a constant,
        x = pick(lambda n: n == 'NOP')                        # with the value it already has
        if not x:
            return None
        fc, i, _n, v = x
        state = {tuple(p) for x in doc['registri'].values() for ps in [x['padrone'], *x['copie']] for p in ps}
        constants = {q: k for c in doc['core'] if (c['fpga'], c['core']) == fc for q, k in c['init'] if (*fc, q) not in state}
        host = {p[2] for x in doc['ingressi'].values() for ps in x['parole'] for p in ps if tuple(p[:2]) == fc}
        host |= {p[2] for x in doc['scambi'] for p in x['destinazioni'] if tuple(p[:2]) == fc}
        q = r.choice(sorted(q for q in (constants if kind == 'same SET' else set(constants) | host) if q < doc['R'] - doc['Rn']) or [None])
        if q is None:
            return None
        put(fc, i, 'SET', {'rd': q, 'v': constants[q] if kind == 'same SET' else r.randrange(1 << 16)})
        if v['n'] > 1:
            prog[fc].insert(i + r.randrange(2), ISA.codifica(P.TAB, 'NOP', n=v['n'] - 1))
    elif kind == 'idle slot':                                 # a slot that goes nowhere: the results are right, but nobody needs it (§3.3)
        x = pick(lambda n: n == 'NOP')
        y = sorted(q for c in doc['core'] if x and (c['fpga'], c['core']) == x[0] for q, _k in c['init'])
        if not y:
            return None
        fc, i, _n, v = x
        slot = 1 + max((s['casella'] for s in doc['scambi']), default=0)
        doc['scambi'].append({'fpga': fc[0], 'casella': slot, 'destinazioni': []})
        prog[fc][i] = ISA.codifica(P.TAB, 'XSEND', a=r.choice(y), slot=slot)
        if v['n'] > 1:
            prog[fc].insert(i + r.randrange(2), ISA.codifica(P.TAB, 'NOP', n=v['n'] - 1))
    elif kind == 'core outside the torus':                    # everywhere, program and document
        k = doc['NX'] * doc['NY']
        fc = core['fpga'], core['core']
        for w in prog.values():
            for i, x in enumerate(w):
                n, v = ISA.decodifica(P.TAB, x)
                if n == 'SEND' and v['core'] == fc[1]:
                    w[i] = ISA.codifica(P.TAB, n, **dict(v, core=k))
        if fc in prog:
            prog[fc[0], k] = prog.pop(fc)
        core['core'] = k
        for places in _all_places(doc):
            places[:] = [[p[0], k, p[2]] if tuple(p[:2]) == fc else p for p in places]
        for m in doc['memorie'].values():
            m['core'] = k if (m['fpga'], m['core']) == fc else m['core']
    elif kind in ('one more word', 'one word less', 'one word elsewhere'):      # of an input or of an output
        v = [x['parole'] for where in ('uscite', 'ingressi') for x in doc[where].values()]
        words = r.choice(v)
        if kind == 'one more word':
            words.append(copy.deepcopy(words[-1]))
        elif kind == 'one word less':
            words.pop()
        else:
            v = [x['parole'] for x in doc['uscite'].values()]
            if not v:
                return None
            words = r.choice(v)
            place, i = words[r.randrange(len(words))], r.randrange(2)
            place[i] = (place[i] + 1) % (doc['F'] + 1 if i == 0 else doc['NX'] * doc['NY'] + 1)
    elif kind == 'unknown input':
        doc['ingressi']['nobody'] = {'w': 16, 'parole': [[[core['fpga'], core['core'], doc['R'] - 1]]]}
    elif kind == 'core twice':
        doc['core'].append(copy.deepcopy(core))
    elif kind == 'unknown FPGA':
        which = r.choice(['core', 'registri', 'memorie', 'scambi'])
        if which == 'core':
            doc['core'].append(dict(copy.deepcopy(core), fpga=r.choice([-1, doc['F']])))
        elif which == 'registri':
            v = [ps for x in doc['registri'].values() for ps in x['copie']]
            if not v:
                return None
            r.choice(v)[0][0] = doc['F']
        elif not doc[which]:
            return None
        elif which == 'memorie':
            doc['memorie'][r.choice(sorted(doc['memorie']))]['fpga'] = doc['F']
        else:
            doc['scambi'].append({'fpga': doc['F'], 'casella': 0, 'destinazioni': []})
    elif kind == 'negative register':
        v = [p for places in _all_places(doc) for p in places]
        if r.random() < .3:
            core['init'].append([-1, 5])
        else:
            r.choice(v)[2] = -1
    elif kind == 'short table':
        core['tabella'] = core['tabella'][:-1]
    elif kind in ('place twice', 'slot twice'):
        v = [s for s in doc['scambi'] if s['destinazioni']]
        if not v:
            return None
        s = r.choice(v)
        if kind == 'slot twice':
            doc['scambi'].append(copy.deepcopy(s))
        else:
            s['destinazioni'].append(list(s['destinazioni'][0]))
    elif kind == 'LLD after LST':
        x = pick(lambda n: n == 'LST')
        y = [i for i, w in enumerate(prog[x[0]]) if ISA.decodifica(P.TAB, w)[0] == 'LLD' and i < x[1]] if x else None
        if not y:
            return None
        w, i, j = prog[x[0]], r.choice(y), x[1]
        w[i], w[j] = w[j], w[i]
    elif kind in ('renamed register', 'renamed LLD register'):      # everywhere in a core, program and document: only the parts of the bank can be wrong
        fc = r.choice(sorted(prog) or [None])
        new = r.choice([doc['R'], doc['R'] - 1, doc['R'] - doc['Rn'], doc['R'] - doc['Rn'] - 1, r.randrange(doc['R'])])
        q = r.choice(sorted({v[c] for w in prog.get(fc, ()) for n, v in [ISA.decodifica(P.TAB, w)] if n != 'NOP' for c in ISA.REGISTRI if c in v}) or [None])
        q = r.choice([q, r.choice(sorted({v['rd'] for (f, _c), w in prog.items() if f == fc[0] for x in w for n, v in [ISA.decodifica(P.TAB, x)]
                                          if n == 'SEND' and v['core'] == fc[1]}) or [q])])
        if kind == 'renamed LLD register':
            x = pick(lambda n: n == 'LLD')
            fc, q = (x[0], x[3]['rd']) if x else (fc, None)
            new = r.choice([new, doc['R'] - doc['Rn']])
        if q is None:
            return None
        swap = {q: new, new: q}
        for (f, c), w in prog.items():
            for i, x in enumerate(w):
                n, v = ISA.decodifica(P.TAB, x)
                here = {k: swap.get(v[k], v[k]) for k in ISA.REGISTRI if k in v and (k != 'rd' or n != 'SEND') and (f, c) == fc}
                if n == 'SEND' and (f, v['core']) == fc:
                    here['rd'] = swap.get(v['rd'], v['rd'])
                if here and not put((f, c), i, n, dict(v, **here)):
                    return None
        for c in doc['core']:
            if (c['fpga'], c['core']) == fc:
                c['init'] = [[swap.get(a, a), b] for a, b in c['init']]
        for places in _all_places(doc):
            places[:] = [[*p[:2], swap.get(p[2], p[2])] if tuple(p[:2]) == fc else p for p in places]
    return doc, prog


def _chip(name):
    f = P.fnx.Fnx()
    f.nome, f.clock = name, 'clk'
    return f


def lone_constant():
    """a constant output, zero, alone in its FPGA: if its core is not declared nothing else is wrong."""
    f = _chip('lone_constant')
    a = f.registro('a', 16, 3)
    f.prossimo(a, f.op('add', 16, [a, a]))
    f.uscita('a', a)
    f.uscita('z', f.op('const', 16, [], [0]))
    return P.fnx.leggi_testo(f.testo()), 2, P.C.Opzioni(2, 2, 1, (1,)), dict(divisione=lambda g: P.DF.dividi_fpga(g, 2, a_caso=random.Random(3)))


def wide_initial_value():
    """a register of three words, all with different initial values, that every FPGA reads."""
    f = _chip('wide_initial_value')
    a, b = f.registro('a', 48, 0x123456789ABC), f.registro('b', 48, 0xFEDCBA987654)
    f.prossimo(a, f.op('add', 48, [a, b]))
    f.prossimo(b, f.op('xor', 48, [a, b]))
    f.uscita('a', a)
    f.uscita('b', b)
    return P.fnx.leggi_testo(f.testo()), 2, P.C.Opzioni(2, 1, 1, (1,)), dict(divisione=lambda g: P.DF.dividi_fpga(g, 2, a_caso=random.Random(1)))


def idle_memories():
    """four memories, three without instructions: if they overlap no instruction is wrong."""
    return P.chip_memorie(4, 16, 1), 1, P.C.Opzioni(1, 1, 1, (1,), R=1024, Rn=128), dict(tieni_stato=True)


def one_memory_core_in_eight():
    """two memories on a 4 x 4 torus with N 8."""
    return P.chip_memorie(2, 16), 1, P.C.Opzioni(4, 4, 8, (1,), R=1024, Rn=128), {}


SPECIAL = (lone_constant, wide_initial_value, idle_memories, one_memory_core_in_eight)      # the seeds -1, -2, -3, -4


def recount(doc, prog, p):
    """the counts of `controlla_fpga`, done again from the instructions: highest register written in each part, longest program."""
    split = doc['R'] - doc['Rn']
    mine = [ISA.decodifica(P.TAB, x) for (f, _c), w in prog.items() if f == p for x in w]
    written = {v['rd'] for n, v in mine if 'rd' in v}
    return {'istruzioni': sum(n != 'NOP' for n, _v in mine), 'pipeline': max((q + 1 for q in written if q < split), default=0),
            'rete': max((q + 1 - split for q in written if q >= split), default=0), 'programma': max((len(w) for (f, _c), w in prog.items() if f == p), default=0)}


def tight(doc, prog):
    """the same program with every limit exactly at its value: program length, Vcycle filled with waits, local memory."""
    doc, prog = copy.deepcopy(doc), {k: list(v) for k, v in prog.items()}
    for w in prog.values():
        free = doc['vcpl'] - sum(v['n'] if n == 'NOP' else 1 for n, v in (ISA.decodifica(P.TAB, x) for x in w))
        if free:
            w.append(ISA.codifica(P.TAB, 'NOP', n=free))
    doc['memorie'] = dict(reversed(doc['memorie'].items()))   # and the memories listed the other way round
    doc['P'] = max(map(len, prog.values()))
    doc['W'] = max((m['base'] + m['parole_per_voce'] * m['profondita'] for m in doc['memorie'].values()), default=doc['W'])
    return doc, prog


def errors(seeds, times=2):
    """finished programs damaged on purpose. -> counters: `error: TYPE` for every type that came out."""
    count = collections.Counter()
    for s in seeds:
        f, F, o, kw = P.caso(s) if s >= 0 else SPECIAL[-1 - s]()
        try:
            doc, prog, info = P.C.compila(f, F, o, **kw)
        except (P.morti.ErroreMorti, P.C.ErroreCompila4) as e:
            if isinstance(e, P.C.ErroreCompila4) and not P.motivo(e):
                count['SBAGLIATO'] += 1
                count[f'seed {s}: {str(e)[:150]}'] += 1
            continue
        Ws, r = {q.p: q.W for q in info['fronte'].fpga if q}, random.Random(s)
        for p, counts in controlla4.controlla(doc, prog, Ws, o.N, not o.tieni_parole, P.TAB)[1].items():
            if {**counts, **recount(doc, prog, p)} != counts:
                count['SBAGLIATO'] += 1
                count[f'seed {s}: FPGA {p}, counts {counts}, recounted {recount(doc, prog, p)}'] += 1
        x = tight(doc, prog)
        wrong = controlla4.controlla(*x, Ws, o.N, not o.tieni_parole, P.TAB)[0] or P.esegui(f, *x, 12, s, python=True, tolti=info['tolti'])
        count['programs exactly at their limits'] += not wrong
        if wrong:
            count['SBAGLIATO'] += 1
            count[f'seed {s}: a program exactly at its limits is refused: {str(wrong)[:100]}'] += 1
        for kind in DAMAGES * times:
            x = damage(kind, doc, prog, r)
            if x is None or x == (doc, prog):
                continue
            e = controlla4.controlla(*x, Ws, o.N, not o.tieni_parole, P.TAB)[0]
            count['damaged programs'] += 1
            for q, v in e.items():
                for n in v if isinstance(v, dict) else [q]:
                    count[f'error: {n}'] += 1
            if not e and kind == 'idle slot' and not o.tieni_parole:
                count['SBAGLIATO'] += 1
                count[f'seed {s}, {kind}: not refused'] += 1
            if e and (kind == 'same SET' or (kind == 'idle slot' and o.tieni_parole)) and not P.esegui(f, *x, 12, s, python=True, tolti=info['tolti']):
                count['SBAGLIATO'] += 1
                count[f'seed {s}, {kind}: a right program is refused: {str(e)[:100]}'] += 1
            if not e:                                         # it must be the same program written in another way: the Python model accepts it, with
                try:                                          # every rule of the ISA, and it gives the same results
                    differs = P.esegui(f, *x, 12, s, python=True, tolti=info['tolti'])
                except (KeyError, IndexError) as y:           # a changed name
                    differs = str(y)
                count['no error, same results'] += not differs
                if differs:
                    count['SBAGLIATO'] += 1
                    count[f'seed {s}, {kind}: the checker sees nothing, but {differs[:100]}'] += 1
    return count


def split_carry(seeds):
    """a carry chain split between two cores: the value travels with a SEND, the carry does not. The checker refuses whatever the model refuses."""
    count, undo = collections.Counter(), P.spezza(('ADDC', 'SUBB', 'GETC'))()
    try:
        for s in seeds:
            f, F, o, kw = P.caso(s)
            try:
                doc, prog, info = P.C.compila(f, F, o, ferma=False, **kw)
            except (P.morti.ErroreMorti, P.C.ErroreCompila4):
                continue
            wrong = P.esegui(f, doc, prog, 12, s, python=True, tolti=info['tolti'])
            count['split carry chains'] += bool(wrong)
            if wrong and not info['errori']:
                count['SBAGLIATO'] += 1
                count[f'seed {s}, split carry chain: the checker sees nothing, but {wrong[:100]}'] += 1
    finally:
        undo()
    return count


def memories_in_wrong_cores():
    """a program for N 1, with memories also in odd cores, checked as if only one core in two, or in four, had memory: it must be refused."""
    count, f = collections.Counter(), P.chip_memorie(4, 16)
    doc, prog, info = P.C.compila(f, 1, P.C.Opzioni(2, 2, 1, (1,)))
    for N in (1, 2, 4):
        e = controlla4.controlla(doc, prog, {0: info['fronte'].fpga[0].W}, N, True, P.TAB)[0]
        ok = set(e.get(0, ())) == ({'memoria in un core senza memoria'} if N > 1 else set())
        count['memories in cores without memory' if ok else 'SBAGLIATO'] += 1
        count[f'seed -: memories of a program for N 1 checked with N {N}: {e}'] += not ok
    return count


def write_to_a_memory_only_read():
    """a wait that becomes an `LST` into a memory that the chip only reads: nothing else changes, and it must be refused."""
    count, f = collections.Counter(), P.chip_memorie(2, 16, written=1)
    doc, prog, info = P.C.compila(f, 1, P.C.Opzioni(1, 1, 1, (1,)))
    program, base = prog[0, 0], doc['memorie']['m1']['base']
    read = [ISA.decodifica(P.TAB, w) for w in program]
    last = max(i for i, (n, _v) in enumerate(read) if n in ('LLD', 'LST'))
    i = next(i for i, (n, _v) in enumerate(read) if i > last and n == 'NOP')
    program[i:i + 1] = [ISA.codifica(P.TAB, 'LST', a=read[last][1]['a'], b=read[last][1]['a'], c=read[last][1]['a'], base=base)] + \
        [ISA.codifica(P.TAB, 'NOP', n=read[i][1]['n'] - 1)] * (read[i][1]['n'] > 1)
    e = controlla4.controlla(doc, prog, {0: info['fronte'].fpga[0].W}, 1, True, P.TAB)[0]
    ok = e == {0: {'scritture in memoria diverse o in altro ordine': ['m1']}}
    count['writes to a memory that is only read' if ok else 'SBAGLIATO'] += 1
    count[f'seed -: a write to a memory that is only read: {e}'] += not ok
    return count


def places_in_unknown_fpga():
    """the last place of every list of a document, and every core, memory and slot, moved to an FPGA that does not exist: the check of the exchanges,
    alone, says so."""
    count, base = collections.Counter(), None
    for s in range(200):                                      # the first program with everything: copies, slots, inputs, outputs, memories
        f, F, o, kw = P.caso(s)
        try:
            base, _prog, info = P.C.compila(f, F, o, **kw)
        except (P.morti.ErroreMorti, P.C.ErroreCompila4):
            continue
        if all(base[k] for k in ('scambi', 'ingressi', 'uscite', 'memorie')) and any(x['copie'] for x in base['registri'].values()):
            break
    initial = {x['nome']: x['init'] for q in info['fronte'].fpga if q for x in q.W.stato.values()}
    places = lambda d: [ps for ps in _all_places(d) if ps and not any(ps is x['destinazioni'] for x in d['scambi'])]      # those have their own error
    changes = [lambda d, i=i: places(d)[i].__setitem__(-1, [d['F'], *places(d)[i][-1][1:]]) for i in range(len(places(base)))]
    changes += [lambda d, i=i, k=k: (d[k][i] if k != 'memorie' else list(d[k].values())[i]).update(fpga=d['F'])
                for k in ('core', 'memorie', 'scambi') for i in range(len(base[k]))]
    for i, change in enumerate(changes):
        doc = copy.deepcopy(base)
        change(doc)
        e = controlla4.controlla_scambi(doc, {}, initial, not o.tieni_parole)
        named = e.get('FPGA that does not exist') == [[doc['F']]]
        count['places in an FPGA that does not exist' if named else 'SBAGLIATO'] += 1
        count[f'seed -: place {i} in an FPGA that does not exist: {e}'] += not named
    return count


def came_out(count):
    """{error type: how many times it came out}."""
    return {t: sum(n for k, n in count.items() if k.startswith('error: ') and re.fullmatch(t, k[7:])) for t in error_types()}


def all_errors(processes, say=print):
    count = collections.Counter()
    for _a, c in PR.in_processi(errors, [range(-4, 0)] * 10 + [range(i, i + 10) for i in range(0, 240, 10)], processes):
        count.update(c)
    count.update(split_carry(range(60)))
    count.update(memories_in_wrong_cores())
    count.update(write_to_a_memory_only_read())
    count.update(places_in_unknown_fpga())
    out = came_out(count)
    say(f'errors: {count["damaged programs"]} damaged programs, {count["no error, same results"]} without errors and with the same results; '
        f'{count["split carry chains"]} split carry chains refused; '
        f'{count["programs exactly at their limits"]} programs exactly at their limits accepted; '
        f'{sum(map(bool, out.values()))} error types came out of {len(out)}')
    for t, n in out.items():
        say(f'   {n:6d}  {t}')
    return [f'controlla4 error that never came out: {t}' for t, n in out.items() if not n] + [k for k, n in count.items() if n and k.startswith('seed')]


FAST_SEEDS = (-1, -2, -3, -4, 1, 60, 102, 32, 100)               # together they bring out every error type at least twice, in two seconds


def fast_errors():
    count = errors(FAST_SEEDS)
    count.update(errors(range(-4, 0), 40))
    count.update(split_carry(range(24)))
    count.update(memories_in_wrong_cores())
    count.update(write_to_a_memory_only_read())
    count.update(places_in_unknown_fpga())
    count['SBAGLIATO'] += not all(came_out(count).values())
    return count


# ---- mutants ----

COSMETIC = {'help', 'description', 'formatter_class', 'metavar', 'flush', 'encoding', 'protocol', 'indent', 'secondi', 'secondi_sposta', 'memoria', 'detto'}
OPERATORS = {ast.Lt: ast.LtE, ast.LtE: ast.Lt, ast.Gt: ast.GtE, ast.GtE: ast.Gt, ast.Eq: ast.NotEq, ast.NotEq: ast.Eq, ast.In: ast.NotIn, ast.NotIn: ast.In,
         ast.Is: ast.IsNot, ast.IsNot: ast.Is}


def _all_but_last(x):
    return ast.copy_location(ast.parse(f'list({ast.unparse(x)})[:-1]', mode='eval').body, x)


class Mutant(ast.NodeTransformer):
    """applies mutation number k (none with k = -1). `names`: the name of each one: function | what changes | original text | statement it is in,
    and a number if that statement has more than one like it. It is stable when only other statements change."""

    def __init__(self, k=-1):
        self.k, self.names, self.counts, self.path, self.line, self.touched, self.statements = k, [], collections.Counter(), [], '', set(), {}
        self.spans = []                                       # the lines of each mutation

    def visit(self, n):
        if not isinstance(n, ast.stmt):
            return super().visit(n)
        before = self.line, self.now if hasattr(self, 'now') else None
        body = [f for f in ('body', 'orelse', 'handlers', 'finalbody') if hasattr(n, f)]
        self.line = ' '.join(ast.unparse(n).split('\n', 1)[0].split()) if body else ' '.join(ast.unparse(n).split())
        self.now = n.lineno, self.line
        self.statements[self.now] = type(n).__name__
        r = super().visit(n)
        self.line, self.now = before
        return r

    def hit(self, node, what):
        text = ' '.join(ast.unparse(node).split())
        name = f'{".".join(self.path) or "-"} | {what} | {text[:160]}' + (f' | {self.line[:200]}' if text != self.line else '')
        self.touched.add(self.now)
        self.counts[name] += 1
        self.names.append(name + (f' #{self.counts[name]}' if self.counts[name] > 1 else ''))
        self.spans.append(range(node.lineno, node.end_lineno + 1))
        return len(self.names) - 1 == self.k

    def visit_JoinedStr(self, n):                             # texts and messages are left alone
        return n

    def visit_Raise(self, n):
        return n

    def visit_FunctionDef(self, n):
        self.path.append(n.name)
        self.generic_visit(n)
        self.path.pop()
        return n

    def visit_ClassDef(self, n):
        return self.visit_FunctionDef(n)

    def visit_Compare(self, n):
        self.generic_visit(n)
        for i, op in enumerate(n.ops):
            b = OPERATORS[type(op)]
            if self.hit(n, f'{type(op).__name__} -> {b.__name__}' + (f' in place {i + 1}' if len(n.ops) > 1 else '')):
                n.ops[i] = b()
        return n

    def visit_BoolOp(self, n):
        self.generic_visit(n)
        for i in range(len(n.values)):
            if self.hit(n, f'without term {i + 1}'):
                v = n.values[:i] + n.values[i + 1:]
                return v[0] if len(v) == 1 else ast.copy_location(ast.BoolOp(n.op, v), n)
        return n

    def visit_BinOp(self, n):
        if ast.unparse(n.left) == 'time.time()':              # how long it took
            return n
        self.generic_visit(n)
        if isinstance(n.op, ast.Mult) and isinstance(n.right, ast.BinOp) and isinstance(n.right.op, (ast.Add, ast.Sub)) and self.hit(n, 'parenthesis moved'):
            return ast.copy_location(ast.BinOp(ast.BinOp(n.left, ast.Mult(), n.right.left), n.right.op, n.right.right), n)
        for a, b in ((ast.Add, ast.Sub), (ast.Sub, ast.Add)):
            if isinstance(n.op, a) and not isinstance(n.left, (ast.Constant, ast.JoinedStr)):
                if self.hit(n, f'{a.__name__} -> {b.__name__}'):
                    n.op = b()
                break
        else:
            if not isinstance(n.left, (ast.Constant, ast.JoinedStr)) or isinstance(n.op, (ast.Mult, ast.LShift)):
                if self.hit(n, f'{type(n.op).__name__}: only the left side'):
                    return n.left
                if isinstance(n.op, (ast.Mult, ast.BitAnd, ast.BitOr, ast.Mod)) and self.hit(n, f'{type(n.op).__name__}: only the right side'):
                    return n.right
        return n

    def visit_Constant(self, n):
        if type(n.value) is int and self.hit(n, 'constant + 1'):
            return ast.copy_location(ast.Constant(n.value + 1), n)
        if type(n.value) is bool and self.hit(n, 'negated'):
            return ast.copy_location(ast.Constant(not n.value), n)
        return n

    def visit_Call(self, n):
        self.generic_visit(n)
        if isinstance(n.func, ast.Name) and n.func.id in ('min', 'max') and self.hit(n, 'min <-> max'):
            n.func.id = {'min': 'max', 'max': 'min'}[n.func.id]
        if isinstance(n.func, ast.Name) and n.func.id == 'sorted' and self.hit(n, 'sorted -> list'):
            return ast.copy_location(ast.Call(ast.Name('list', ast.Load()), n.args, []), n)
        for i, x in enumerate(n.keywords):
            if x.arg and x.arg not in COSMETIC and self.hit(n, f'without argument {x.arg}'):
                n.keywords = n.keywords[:i] + n.keywords[i + 1:]
                break
        if len(n.args) > 1 and not isinstance(n.args[-1], ast.Starred) and self.hit(n, 'without the last argument'):
            n.args = n.args[:-1]
        return n

    def visit_UnaryOp(self, n):
        self.generic_visit(n)
        if isinstance(n.op, ast.USub) and not isinstance(n.operand, ast.Constant) and self.hit(n, 'without the minus'):
            return n.operand
        if isinstance(n.op, ast.Not) and self.hit(n, 'without the not'):
            return n.operand
        return n

    def visit_Subscript(self, n):
        self.generic_visit(n)
        if isinstance(n.slice, ast.Slice):
            for side in ('lower', 'upper'):
                if getattr(n.slice, side) is not None and self.hit(n, f'slice without {side}'):
                    setattr(n.slice, side, None)
        return n

    def visit_Lambda(self, n):                                # the keys of a choice: each part of them counts
        self.generic_visit(n)
        self.shorter(n, 'body')
        return n

    def shorter(self, n, field):
        x = getattr(n, field)
        if isinstance(x, ast.Tuple) and len(x.elts) > 1:
            for i in range(len(x.elts)):
                if self.hit(x, f'without element {i + 1}'):
                    x.elts = x.elts[:i] + x.elts[i + 1:]
                    return
            self.swapped(x)

    def swapped(self, x):                                     # what comes first in a key, or in the values of a loop
        if isinstance(x, ast.Tuple) and len(x.elts) > 1 and self.hit(x, 'the first two swapped'):
            x.elts[:2] = x.elts[1::-1]

    def visit_If(self, n):
        self.generic_visit(n)
        for value in (False, True):
            if self.hit(n.test, 'if always' if value else 'if never'):
                n.test = ast.copy_location(ast.Constant(value), n)
                break
        return n

    def visit_While(self, n):
        self.generic_visit(n)
        if self.hit(n.test, 'while never'):
            n.test = ast.copy_location(ast.Constant(False), n)
        return n

    def visit_For(self, n):
        self.generic_visit(n)
        if self.hit(n.iter, 'without the last'):
            n.iter = _all_but_last(n.iter)
        else:
            self.swapped(n.iter)
        return n

    def visit_ExceptHandler(self, n):
        self.generic_visit(n)
        if self.hit(n.type or n, 'not caught'):
            n.body = [ast.copy_location(ast.Raise(), n)]
        return n

    def visit_With(self, n):
        self.generic_visit(n)
        if all(x.optional_vars is None for x in n.items) and self.hit(n.items[0].context_expr, 'with removed'):
            return n.body
        return n

    def visit_Return(self, n):
        self.generic_visit(n)
        if n.value is not None and not (isinstance(n.value, ast.Constant) and n.value.value is None):
            if self.hit(n, 'returns None'):
                n.value = ast.copy_location(ast.Constant(None), n)
            else:
                self.shorter(n, 'value')
        return n

    def visit_Assign(self, n):
        if self.path and self.hit(n, 'line removed'):         # outside the functions the name would be missing: nothing would load
            return ast.copy_location(ast.Pass(), n)
        self.generic_visit(n)
        return n

    def visit_Delete(self, n):
        return ast.copy_location(ast.Pass(), n) if self.hit(n, 'line removed') else n

    def visit_Break(self, n):
        return ast.copy_location(ast.Pass(), n) if self.hit(n, 'line removed') else n

    def visit_Continue(self, n):
        return self.visit_Break(n)

    def visit_IfExp(self, n):
        self.generic_visit(n)
        for first in (True, False):
            if self.hit(n, 'always the first' if first else 'always the second'):
                return n.body if first else n.orelse
        return n

    def visit_comprehension(self, n):
        self.generic_visit(n)
        if self.hit(n.iter, 'without the last'):
            n.iter = _all_but_last(n.iter)
        for i, x in enumerate(n.ifs):
            if self.hit(x, 'without the filter'):
                n.ifs = n.ifs[:i] + n.ifs[i + 1:]
                break
        return n

    def visit_Expr(self, n):
        if isinstance(n.value, ast.Constant) or ast.unparse(n).startswith('detto('):      # a docstring, or a message
            return n
        if isinstance(n.value, ast.Call) and self.hit(n, 'call removed'):
            return ast.copy_location(ast.Pass(), n)
        self.generic_visit(n)
        return n

    def visit_AugAssign(self, n):
        if self.hit(n, 'line removed'):
            return ast.copy_location(ast.Pass(), n)
        self.generic_visit(n)
        return n


def _tree(module):
    with open(MODULES[module].__file__, encoding='utf-8') as h:
        return ast.parse(h.read())


def mutations(module):
    m = Mutant()
    m.visit(_tree(module))
    return m.names


def untouched(module):
    """the statements that no mutation touches: (line, text). Left out: definitions, imports, docstrings, `raise`, messages, `try`."""
    m = Mutant()
    m.visit(_tree(module))
    return sorted(x for x, kind in m.statements.items() if x not in m.touched and kind not in ('FunctionDef', 'ClassDef', 'Import', 'ImportFrom', 'Raise', 'Try'))


def _tests(module):
    """the tests, in pieces: first those that usually notice at once."""
    once = lambda f: lambda: f()
    fixed = golden.CHECKER if module == 'controlla4' else golden.names()
    for n in golden.FOUND:
        yield 'golden', lambda n=n: golden.check([n])
    for n in fixed[:50]:
        yield 'golden', lambda n=n: golden.check([n])
    if module == 'controlla4':
        for n in fixed[50:]:
            yield 'golden', lambda n=n: golden.check([n])
        yield 'errors', fast_errors
        yield 'limiti', once(P.limiti)
        for s in range(0, 60, 5):
            yield 'errors', lambda s=s: errors(range(s, s + 5), 1)
        yield 'command line', once(P.riga_di_comando)
        return
    if module in ('batches', 'check_batches'):
        if module == 'batches':                               # rare cases: the same end with fewer batches, an XSEND in cycle 0, a long batch with cost 0
            for s in (146, 1137, 2172, 8336):
                yield 'cuts', lambda s=s: TB.cuts(s)
        first = (('cuts', TB.cuts, 60), ('pace', TB.pace, 6)) if module == 'batches' else (('every error', TB.every_error, 1), ('queues', TB.queues, 40), ('pace', TB.pace, 6))
        for name, f, a in (*first, ('programs', TB.program, 20), ('check', TB.check_one, 30), ('one FPGA shorter', lambda _s: TB.one_fpga_shorter(), 1), ('command', TB.command, 1), ('exact', TB.exact, 1),
                           ('programs', TB.with_moves, 60), ('disk', TB.disk, 10), ('cuts', TB.cuts, 600), ('queues', TB.queues, 200), ('pace', TB.pace, 60), ('awkward', TB.awkward, 1)):
            for s in range(a):
                yield name, lambda f=f, s=s: f(s)
        for n in golden.names():
            if n.startswith('early'):
                yield 'golden', lambda n=n: golden.check([n])
        return
    if module == 'compila4':                                  # short, and made for the choice between the candidates
        for name, f, a in (('command', TB.command, 1), ('roads', TB.roads, 200), ('stopped', TB.stopped, 2), ('awkward', TB.awkward, 1)):
            for s in range(a):
                yield name, lambda f=f, s=s: f(s)
    if module in ('fronte', 'dividi4', 'compila4'):             # short, and made for the memories
        for name, f in (('together', P.together), ('rooms', P.rooms), ('three ways', P.three_ways), ('own memories', P.own_memories), ('second partition', P.second_partition), ('sure splits', P.sure_splits), ('ceilings', P.ceilings), ('second try', P.second_try), ('busy', P.busy_cores)):
            yield name, once(f)
    for name, f in (('mano', P.a_mano), ('images', P.first_contents), ('big', P.big_memories), ('rimedi', P.rimedi), ('opzioni', P.opzioni), ('processi', P.process_counts), ('processi', P.killed_process), ('library', P.library_from_nothing), ('old files', P.old_files), ('malformed', P.malformed_document),  ('moves', P.moves),
                    ('catene', P.catene), ('morti', lambda: P.prova_morti([])), ('limiti', P.limiti), ('comando', P.riga_di_comando)):
        yield name, once(f)
    for n in fixed[50:]:
        yield 'golden', lambda n=n: golden.check([n])
    for name, f in (('packing', P.memory_packing), ('split', P.split_memories), ('certain', P.certain_room), ('level', P.level_memories), ('disk again', P.disk_again)):
        yield name, once(f)
    for name, f, start, a in (('uguale', P.uguale_uno, 0, 40), ('caso', P.caso_uno, 0, 100), ('divisione', P.divisione_uno, 0, 1), ('riparto', P.riparto_uno, 0, 40),
                           ('room', P.room_uno, 0, 20), ('disco', P.disco_uno, 0, 10), ('disco_ferma', P.disco_ferma, 0, 8)):
        for s in range(start, a):
            yield name, lambda f=f, s=s: f(s)
    if module in ('compila4', 'tempi', 'registri4'):          # the lines for the batches
        for name, f, a in (('roads', TB.roads, 200), ('programs', TB.program, 20), ('programs', TB.with_moves, 60), ('disk', TB.disk, 25), ('stopped', TB.stopped, 3),
                           ('command', TB.command, 1), ('awkward', TB.awkward, 1)):
            for s in range(a):
                yield name, lambda f=f, s=s: f(s)
    for s in (105, 216, 238):                                 # network full: exactly full of copies; too many constants for delays to be enough; full to the last register
        yield 'riparto', lambda s=s: P.riparto_uno(s)
    for s in (16, 35):                                        # memories in the wrong cores, seen only on disk
        yield 'disco_ferma', lambda s=s: P.disco_ferma(s)
    yield 'disco', lambda: P.disco_uno(12)                    # refused after a run that worked: the list of what was taken out goes away too


class _Timeout(BaseException):
    pass


def _ring(*_a):
    raise _Timeout


def try_mutant(a):
    """-> (who notices or None, seconds)."""
    module, k = a
    t0, m = time.time(), Mutant(k)
    os.dup2(os.open(os.devnull, os.O_WRONLY), 2)
    resource.setrlimit(resource.RLIMIT_AS, (3 << 30, 3 << 30))
    tree = ast.fix_missing_locations(m.visit(_tree(module)))
    signal.signal(signal.SIGALRM, _ring)
    signal.alarm(120)
    who = 'loading'
    folder = tempfile.mkdtemp()                             # the real command line runs the files: the changed one is needed there too
    P.QUI = os.path.join(folder, 'compilatore-v4')
    shutil.copytree(HERE, P.QUI, ignore=lambda d, names: [n for n in names if not n.endswith('.py')])
    for n in os.listdir(os.path.join(HERE, '..')):
        if n != 'compilatore-v4':
            os.symlink(os.path.abspath(os.path.join(HERE, '..', n)), os.path.join(folder, n))
    with open(os.path.join(P.QUI, module + '.py'), 'w', encoding='utf-8') as h:
        h.write(ast.unparse(tree))
    try:
        exec(compile(tree, MODULES[module].__file__, 'exec'), MODULES[module].__dict__)      # noqa: S102  (our own code, with one change)
        for who, f in _tests(module):
            signal.alarm(120)
            c = f()
            if c['SBAGLIATO'] or c['semi uguali']:
                return who, time.time() - t0
    except _Timeout:
        return who + ' (never ends)', time.time() - t0
    except BaseException as e:                                # noqa: B902  (the compiler or the test stops)
        return f'{who} ({type(e).__name__})', time.time() - t0
    finally:
        signal.alarm(0)
        shutil.rmtree(folder)
    return None, time.time() - t0


def _alone(a):
    """try_mutant in its own process: if the mutant kills it (KaHyPar crashes, out of memory), a test has noticed."""
    try:
        return list(PR.in_processi(try_mutant, [a], 1))[0][1]
    except PR.ErroreProcesso as e:
        return f'dies ({str(e)[:80]})', 0


def read_mutants():
    """mutants.txt: `# reason`, then the mutants with that reason, one per line: module | function | what changes | text."""
    listed, why = {}, None
    with open(os.path.join(HERE, 'mutants.txt'), encoding='utf-8') as h:
        for line in h.read().splitlines():
            if line.startswith('# '):
                why = line[2:]
            elif line.strip():
                listed[line] = why
    return listed


def mutants(processes, modules, include_listed=False, say=print, functions=(), part=(0, 1)):
    """functions: only the mutants in these, for a change that touches nothing else ('-': outside every function). part: (i, n) one n-th of them, for n machines."""
    listed = read_mutants()
    every = {f'{m} | {n}': (m, k) for m in modules for k, n in enumerate(mutations(m))}
    wrong = [f'listed but not in the code: {n}' for n in listed if n.split(' | ')[0] in modules and n not in every]
    wrong += [f'without a reason: {n}' for n, x in listed.items() if not x]
    todo = [n for n in every if (include_listed or n not in listed) and (not functions or n.split(' | ')[1] in functions)]
    for (m, _k), (seen, _sec) in PR.in_processi(_alone, [(m, -1) for m in modules], processes):      # if a test already fails, every mutant would seem to be seen
        if seen:
            return [f'{m}: a test fails without any change ({seen}): nothing can be said about the mutants']
    say(f'mutants: {len(every)}, listed in mutants.txt {sum(n in listed for n in every)}, to try {len(todo)}' + f', part {part[0]} of {part[1]}' * (part[1] > 1))
    random.Random(0).shuffle(todo)
    todo = todo[part[0]::part[1]]
    who = collections.Counter()
    name_of = {a: n for n, a in every.items()}
    for a, (seen, _sec) in PR.in_processi(_alone, [every[n] for n in todo], processes, lambda a: name_of[a]):
        n = name_of[a]
        who[seen.split(' (')[0] if seen else 'nobody'] += 1
        if not sum(who.values()) % 100:
            say(f'tried {sum(who.values())}')
        if not seen and n not in listed:
            wrong.append(f'NOT SEEN: {n}')
            say(wrong[-1])
        elif seen and n in listed:
            say(f'listed, but a test notices ({seen}): {n}')
    say(f'mutants seen by: {dict(who)}')
    return wrong


# ---- the reasons of mutants.txt, measured ----

GROUND = {**dict.fromkeys(MODULES, [f'random {s}' for s in range(200, 9000)] + [f'rich {s}' for s in range(200, 1200)] + [f'early {s}' for s in range(150, 1150)]),      # not those `golden` already has
          'controlla4': [f'checker {s}' for s in range(60, 460)]}
ON_DISK = [f'command {s}' for s in range(60, 140)] + [f'early-command {s}' for s in range(40, 80)]            # lines that only the command line runs
MOST, RARE = 1000, 2500                                       # chips for one line; all of them if no more than RARE reach it


def _serial(fun, jobs, _processes, _name=str):
    """in place of `in_processi`: the same work in this process, where the lines run are seen."""
    for x in jobs:
        yield x, fun(x)


def lines_run(action):
    """-> (what `action` returns, {module: lines run in this process})."""
    files, lines, m = {x.__file__: n for n, x in MODULES.items()}, collections.defaultdict(set), sys.monitoring

    def line(code, number):
        if code.co_filename in files:
            lines[files[code.co_filename]].add(number)
        return m.DISABLE                                      # once per line is enough
    m.use_tool_id(m.COVERAGE_ID, 'reached')
    m.register_callback(m.COVERAGE_ID, m.events.LINE, line)
    m.set_events(m.COVERAGE_ID, m.events.LINE)
    try:
        return action(), dict(lines)
    finally:
        m.set_events(m.COVERAGE_ID, 0)
        m.free_tool_id(m.COVERAGE_ID)
        m.restart_events()


def _load(module):
    """runs the file of a module in a copy: what is there is not changed."""
    exec(compile(_tree(module), MODULES[module].__file__, 'exec'), dict(MODULES[module].__dict__))      # noqa: S102


def reached(name):
    """-> (name, fingerprint of today, {module: lines run}). For the command line also the lines that its processes run."""
    fingerprint, lines = lines_run(lambda: golden.fingerprint(name))
    if name.startswith('command'):
        real, PR.in_processi = PR.in_processi, _serial
        try:
            for module, numbers in lines_run(lambda: golden.fingerprint(name))[1].items():
                lines[module] = lines.get(module, set()) | numbers
        finally:
            PR.in_processi = real
    return fingerprint, lines


def _reached_some(names):
    return [(n, *reached(n)) for n in names]


def differs(a):
    """a changed line against the fingerprints of today. -> name of the first chip where something differs, or None."""
    module, k, today = a
    os.dup2(os.open(os.devnull, os.O_WRONLY), 2)
    resource.setrlimit(resource.RLIMIT_AS, (3 << 30, 3 << 30))
    exec(compile(ast.fix_missing_locations(Mutant(k).visit(_tree(module))), MODULES[module].__file__, 'exec'), MODULES[module].__dict__)      # noqa: S102
    signal.signal(signal.SIGALRM, _ring)
    for n, fixed in today:
        signal.alarm(120)
        try:
            if golden.fingerprint(n) != fixed:
                return n
        except BaseException as e:                            # noqa: B902
            return f'{n} ({type(e).__name__})'
    signal.alarm(0)
    return None


def _differs_alone(a):
    try:
        return list(PR.in_processi(differs, [a], 1))[0][1]
    except PR.ErroreProcesso as e:
        return f'dies ({str(e)[:80]})'


def reasons(processes, modules, say=print, listed=None):
    listed, wrong, jobs = listed or read_mutants(), [], []
    ground = sorted({n for m in modules for n in GROUND[m]} | set(ON_DISK))
    random.Random(0).shuffle(ground)                          # the same number of heavy ones in each piece
    today, by_line = {}, collections.defaultdict(list)
    loading = {m: lines_run(lambda m=m: _load(m))[1][m] for m in modules}                               # run once, before every chip: default values, constants
    for _a, some in PR.in_processi(_reached_some, [ground[i::200] for i in range(200)], processes):
        for n, fingerprint, lines in some:
            today[n] = fingerprint
            for m, numbers in lines.items():
                for x in numbers:
                    by_line[m, x].append(n)
    for m in modules:
        every = Mutant()
        every.visit(_tree(m))
        for k, (n, span) in enumerate(zip(every.names, every.spans)):
            if f'{m} | {n}' in listed:
                there = ground if loading[m] & set(span) else sorted({c for x in span for c in by_line[m, x]})
                some = (there if len(there) <= RARE else random.Random(k).sample(there, MOST)) or ON_DISK + GROUND[m][:300]
                jobs.append(((m, k, [(c, today[c]) for c in some]), f'{m} | {n}', len(there)))
    say(f'reasons: {len(jobs)} lines of mutants.txt, on {len(ground)} chips')
    found, count = {id(a): (name, there) for a, name, there in jobs}, collections.Counter()
    for a, seen in PR.in_processi(_differs_alone, [a for a, _n, _t in jobs], processes, lambda a: found[id(a)][0]):
        name, there = found[id(a)]
        what = 'DIFFERS on ' + seen if seen else 'the same' if there else 'NOT REACHED, only explained'
        count[what.split(' on ')[0]] += 1
        say(f'{what} ({len(a[2])} tried, {there or "none"} reach it): {name}')
        wrong += [f'listed, but {seen} differs: {name}'] if seen else []
    say(f'reasons: {dict(count)}')
    return wrong


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('which', nargs='?', default='all', choices=['rules', 'errors', 'mutants', 'reasons', 'all'])
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--include-listed', action='store_true', help='also try the mutants of mutants.txt')
    a.add_argument('--modules', nargs='+', default=list(MODULES), choices=list(MODULES))
    a.add_argument('--functions', nargs='+', default=[], help='mutants: only in these functions; - is outside every function')
    a.add_argument('--part', nargs=2, type=int, default=(0, 1), metavar=('I', 'N'), help='mutants: only the I-th of N parts, from 0')
    x = a.parse_args()
    if not 0 <= x.part[0] < x.part[1]:
        a.error('--part I N: I from 0 to N - 1')
    P.tempi.libreria()
    P.veloce.libreria()
    wrong = []
    if x.which in ('rules', 'all'):
        wrong += rules()
    if x.which in ('errors', 'all'):
        wrong += all_errors(x.processes)
    if x.which in ('mutants', 'all'):
        wrong += mutants(x.processes, x.modules, x.include_listed, lambda *b: print(*b, flush=True), x.functions, x.part)
    if x.which in ('reasons', 'all'):
        wrong += reasons(x.processes, x.modules, lambda *b: print(*b, flush=True))
    print('\n'.join(wrong + ['ALL GOOD' if not wrong else 'FAILED']))
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
