#!/usr/bin/env python3
"""Proof 2 of the model: the words with a field step in the circuits of `circuit.write_machine`, the whole machine in Verilator, cores, lane and exchange.

    rich_circuits.py REPO [--count 60] [--from SEED] [--processes 2] [--keep FOLDER]          rc 1 when a proof does not pass

REPO: like in space.py, the repository with the circuit of the lane: only read. Each program goes, through the host port of 64 bits, in three machines:
the reference one (`rich_isa.with_steps`), against a C++ model at the end of the runs, registers included; the C++ model against Verilator at every cycle (`lane-circuit/rtl5.py`).
dense    programs of lane-circuit/dense5.py, 8 slots and 8 ports busy, with a random step on most of the instructions that may have one
cores    programs of core-v4/banco/denso4.py, without the lane, the same way
chips    programs of `rich_compile.py` for random circuits
faults   one thing wrong in the step of the circuit: seen

The machine, the loader and the C++ model are copies with the changes written below: the loader writes bits 71:64 of a word before the others, the C++ model has the step."""
import argparse
import collections
import copy
import hashlib
import multiprocessing
import os
import pickle
import random
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))           # inside the copy of the repository that `overlay` makes
sys.dont_write_bytecode = True
sys.path.insert(0, HERE)
LAB = os.path.dirname(HERE)
from rich_isa import IN_C  # noqa: E402

PROGRAM = '            out += [(a_core(c, SP_PROG, i), x) for i, x in enumerate(w)]\n'
WIDE = '            out += [y for i, x in enumerate(w) for y in ((a_core(c, SP_PROG, i | 1 << 17), x >> 64), (a_core(c, SP_PROG, i), x & (1 << 64) - 1))]\n'
CHANGES = {
    'core-v4/modello/carica4.py': ((PROGRAM, WIDE), ("else v[imm] if imm else 0\n", "else v[imm] if imm else 0\n                x |= rich_step(nome, v)\n"),
                                   ("CODICI = {n:", "\ndef rich_step(name, v):\n    import rich_isa\n    return rich_isa.packed(v) << 8 if name in rich_isa.FIELD_OK else 0\n\n\nCODICI = {n:")),
    'lane-circuit/loader5.py': (("else v[field] if field else 0\n", "else v[field] if field else 0\n                x |= C4.rich_step(name, v)\n"),),
    'core-v4/modello/motore4.cpp': (('        switch (y.op) {\n        case SET: return k;\n', '''        if (y.op == SHR || y.op == AND_ || y.op == OR_ || y.op == XOR_ || y.op == SEQ || y.op == MUX || y.op == LUT) {
            field_step(k >> 8, &a, &b, &c);
            k &= 255;
        }
        switch (y.op) {
        case SET: return k;
'''), ('#include <algorithm>\n', '#include <algorithm>\n' + IN_C))}
CONF = [dict(NX=4, NY=3, L=5, Lf=4, Sc=4, DP=3, DT=2, XF=256), dict(NX=3, NY=2, L=14, Lf=4, Sc=4, DP=2)]           # the first two of prove5.py
# what a fault changes, in `fnx4_core.sv` or in `fnx5_lane.sv`. The bits 71:64 on their way from the host have their own proof, clock-250/tests/high_bits.py
CORE_FAULTS = (("16'({from, from} >> s1_rot)", "16'({16'd0, from} >> s1_rot)"), ("(4'd15 - {testa[65:64], testa[14:13]})", "(4'd15 - {testa[65:64], 2'b11})"),
               ("s1_rot <= testa[69:66];", "s1_rot <= testa[69:66] ^ 4'd8;"), ("<< testa[12:9];", "<< {testa[12:10], 1'b0};"), ("testa[8:5] : 4'd0;", "{1'b0, testa[7:5]} : 4'd0;"),
               ("(op_t == MUX) ? testa[8:5]", "(op_t == LUT) ? testa[8:5]"), ("(s1_which == 2'd1) ? rd0[15:0] : (s1_which == 2'd2)", "(s1_which != 2'd2) ? rd0[15:0] : (s1_which == 2'd2)"),
               ("{4'b1111, !SPLIT || im_q[WB-1 -: 2] == 2'd0}", "{4'b0111, !SPLIT || im_q[WB-1 -: 2] == 2'd0}"), ("!SPLIT || im_q[WB-1 -: 2] == 2'd0}", "1'b1}"),
               (">> s1_rot) & s1_mask}", ">> s1_rot)}"), ("v0 <= (s1_which == 2'd1) ? step : rd0;", "v0 <= rd0;"), ("v1 <= (s1_which == 2'd2) ? step", "v1 <= (s1_which == 2'd3) ? step"),
               ("v2 <= (s1_which == 2'd3) ? step", "v2 <= (s1_which == 2'd2) ? step"), ("im[h_off[PB-1:0]] <= WB'({high, h_wd});", "im[h_off[PB-1:0]] <= WB'({high[7:1], 1'b0, h_wd});"))
LANE_FAULTS = (("ft = 16'({fx, fx} >> r1[s]) & m1[s];", "ft = 16'({16'd0, fx} >> r1[s]) & m1[s];"), ('<< z0[s];', '<< 0;'), ("(4'd15 - n0[s])", "(4'd14 - n0[s])"),
               ("(op0[s] == 5'd20) ? t0[s] : 4'd0;", "4'd0;"), ("(head[s][71:67] == 5'd26) ? 2'd2", "(head[s][71:67] == 5'd26) ? 2'd1"),
               ("5'd20, 5'd25, 5'd26, 5'd27: fields", "5'd20, 5'd25, 5'd26: fields"), ("(w1[s] == 2'd3) opnd_f", "(w1[s] == 2'd0) opnd_f"))


def overlay(repo, folder, change=None):
    """a repository whose files are links, with our folder in it, the circuits of `write_machine` and the changes"""
    import circuit
    old, new = os.path.join(repo, 'lab', 'rtl-fpga'), os.path.join(folder, 'lab', 'rtl-fpga')
    tables = [[os.path.join(x, 'docs', 'rtl-fpga', n) for x in (repo, folder)] for n in ('isa-v4', 'corsia-v4')]
    for top, to in (old, new), *tables, (HERE, os.path.join(new, 'rich-instructions')):
        for at, folders, files in os.walk(top):             # the folders are true ones: `..` of a link is somewhere else
            folders[:] = [x for x in folders if x not in ('costruito', '__pycache__', 'results', 'risultati', 'node_modules') and not (top == old and x == 'rich-instructions')]
            here = os.path.join(to, os.path.relpath(at, top))
            os.makedirs(here, exist_ok=True)
            for n in files:
                os.symlink(os.path.join(at, n), os.path.join(here, n))
    rtl = os.path.join(new, 'core-v4', 'rtl')
    for n in os.listdir(rtl):
        os.remove(os.path.join(rtl, n))
        shutil.copy(os.path.join(old, 'core-v4', 'rtl', n), rtl)
    circuit.write_machine(rtl, os.path.join(old, 'core-v4', 'rtl'), os.path.join(old, 'lane-circuit', 'rtl', 'fnx5_lane.sv'))
    for name, pairs in CHANGES.items():
        rewrite(os.path.join(new, name), pairs)
    if change:
        rewrite(os.path.join(rtl, change[0]), [change[1]])
    return os.path.join(new, 'rich-instructions', os.path.basename(__file__))


def compiled(job):
    """a random circuit through the compiler, for one of the first two shapes of prove5.CONF -> a file for `chips`. Out here, because the proofs of the circuit have modules with the
    names of ours"""
    folder, seed = job
    import rich_tests
    m, r, conf = rich_tests.modules(), random.Random(f'chips {seed}'), CONF[seed // 2 % 2]
    f = m.T.circuits.circuit(seed)
    o = m.CM.Options(conf['NX'], conf['NY'], 1, [1], r.choice([60, 150]), conf['L'], conf['Lf'], conf['Sc'], lane=seed % 2 == 1, search=m.T.SHORT)
    try:
        p = m.CM.compile_chip(f, r.choice([1, 2, 3]), o, keep_dead_state=True)
        doc = dict(p.doc, W=1024)
        out = doc, p.words, p.data, sum('fld' in v or 'bit' in v for _at, _n, v in rich_tests.decoded(m, doc, p.words, p.data))
        if doc['isa'] > 100 or any(x['base'] + x['parole_per_voce'] * x['profondita'] > 1024 for x in doc['memorie'].values()):
            out = 'memories with a first content, or too big for this circuit'
    except m.CM.CompileError:
        out = 'refused by the compiler'
    with open(os.path.join(folder, f'{seed}.pkl'), 'wb') as f:
        pickle.dump(out, f)


def rewrite(name, pairs):
    import circuit
    text = circuit.replaced(circuit.read(name), pairs)
    os.remove(name)                                         # it is a link: the file of the repository stays as it is
    with open(name, 'w', encoding='utf-8') as f:
        f.write(text)


# ----------------------------------------------------------------------------------------------------------------------- from here on, inside the overlay
def modules():
    import rich_isa
    rich_isa.install()
    sys.path.insert(0, os.path.join(LAB, 'lane-circuit'))
    import prove5
    for m in {prove5.V5.MV, prove5.P4.MV}:
        if m.ISA is not rich_isa.ISA:
            raise SystemExit('a reference machine reads its words from somewhere else')
        if not hasattr(m.alu, 'steps'):
            m.alu = rich_isa.with_steps(m.alu)
    return prove5, rich_isa


def add_steps(I, r, count, where, name, v, gentle):
    """the same instruction with a random step and, for a MUX, a random bit. `gentle`: the step never makes a value bigger, so an address stays in its memory"""
    if name not in I.FIELD_OK or name == 'LUT' and v['f'] >= 16:
        return v
    v = dict(v)
    if r.random() < .8:
        w = r.choice([1, r.randint(1, 16), 16])
        lo = r.randint(0, 16 - w)
        v['fld'] = r.choice(I.FIELD_OK[name]), (lo, w, r.randint(0, lo if gentle else 16 - w))
        if name == 'LUT':
            del v['d']
        count[f'{where}: {name} with a step on {v["fld"][0]}'] += 1
    if name == 'MUX' and (bit := r.randrange(16)):
        v['bit'] = bit
        count[f'{where}: MUX with a bit'] += 1
    return v


def with_steps(I, r, count, doc, words, data, gentle):
    """a program of today with steps: the first 16 functions of every table do not look at d"""
    doc = copy.deepcopy(doc)
    half = lambda t: [x & 255 | (x & 255) << 8 for x in t[:16]] + list(t[16:])
    for k in [*doc['core'], *doc.get('corsie', ())]:
        k['tabella'] = half(k['tabella'])

    def again(where, code, table, w):
        name, v = code.decodifica(table, w)
        return code.codifica(table, name, **add_steps(I, r, count, where, name, v, gentle))
    core = lambda w: again('core', I.ISA, I.paths.TABLE4, w)
    lane = lambda w: again('lane', I.K, I.paths.LANE_TABLE, w)
    words = {at: list(map(core, ws)) for at, ws in words.items()}
    data = b''.join(lane(int.from_bytes(data[i:i + 16], 'little')).to_bytes(16, 'little') for i in range(0, len(data), 16))
    if 'corsie' in doc:
        doc['corsia_sha256'] = hashlib.sha256(data).hexdigest()
    return doc, words, data


def dense(seed):
    P, I = modules()
    r, count, conf = random.Random(f'dense steps {seed}'), collections.Counter(), P.CONF[seed % len(P.CONF)]
    doc, (words, data), _n = P.dense5.generate(seed, **P.shape(conf), full=r.choice([1, 1, .9, .6]))
    doc, words, data = with_steps(I, r, count, doc, words, data, False)
    m = P.machine(P.V5.Programma(doc, words, data), conf, seed, **P.P4.trasporto(r))
    P.P4.corse(m, r, seed, 3)
    count['programs, dense'] += 1
    return count


# the contract refuses the program, not the step: an address that came from a step, or a state and its copy made by two instructions that now have different steps
LEFT = 'fuori dalla memoria', 'che non è di nessuna memoria', 'LLD con una LST in volo', 'una copia non vale come il registro'


def cores(seed):
    P, I = modules()
    conf = P.CONF[seed % len(P.CONF)]
    for gentle in (False, True):
        r, count = random.Random(f'dense cores {seed}'), collections.Counter()
        doc, words, _data = with_steps(I, r, count, *P.plain(seed, conf, F=r.choice([1, 2])), b'', gentle)
        try:
            m = P.machine((doc, words), conf, seed, **P.P4.trasporto(r))
            P.P4.corse(m, r, seed, 3)
        except (P.V5.ErroreV4, P.P4.MV.ErroreV4, P.rtl5.Different, P.rtl5.motore4.ErroreModello) as e:
            if any(x in str(e) for x in LEFT):
                continue
            raise
        count['programs, cores'] += 1
        return count
    return {'programs left out': 1}


def chips(seed):
    P, I = modules()
    with open(os.path.join(os.environ['RICH_CHIPS'], f'{seed}.pkl'), 'rb') as f:
        made = pickle.load(f)
    if isinstance(made, str):
        return {f'chips left out: {made}': 1}
    doc, words, data, new = made
    r = random.Random(f'chips {seed}')
    m = P.machine(P.V5.Programma(doc, words, data) if doc['isa'] == 5 else (doc, words), CONF[seed // 2 % 2], seed, **P.P4.trasporto(r))
    for n in (1, 6, 3):                                      # not `corse`: it writes inputs of 16 bits, and these are of any width
        m.corsa(n, ingressi=P.P4.ingressi(m, seed))
    m.svuota()
    m.confronta_n1()
    return {'programs, chips': 1, 'chips: instructions with a step or a bit': new}


KINDS = {'dense': dense, 'cores': cores, 'chips': chips}
NEEDS = [f'programs, {k}' for k in KINDS] + ['chips: instructions with a step or a bit'] + \
        [f'{w}: {n} with a step on {c}' for w in ('core', 'lane') for n, cs in dict(SHR='a', AND='ab', OR='ab', XOR='ab', SEQ='ab', MUX='ab', LUT='abc').items() for c in cs] + \
        ['core: MUX with a bit', 'lane: MUX with a bit']


def one(job):
    kind, seed = job
    try:
        return job, dict(KINDS[kind](seed)), None
    except Exception as e:
        return job, {}, f'{type(e).__name__}: {str(e)[:400]}'


def inside(a):
    t, seen, wrong = time.time(), collections.Counter(), 0
    jobs = [(k, a.first + a.step * i) for i in range(a.count) for k in a.only or KINDS]
    with multiprocessing.get_context('spawn').Pool(a.processes) as pool:
        for job, s, error in pool.imap_unordered(one, jobs):
            seen.update(s)
            if error:
                wrong += 1
                print(f'WRONG {job}: {error}', flush=True)
                if a.first_only:
                    pool.terminate()
                    return 1
    for k in sorted(seen):
        print(f'{seen[k]:7d}  {k}')
    missing = [n for n in NEEDS if not seen[n]] if not a.only else []
    print(f'{len(jobs)} programs, {wrong} wrong{f", never happened: {missing}" if missing else ""}; {time.time() - t:.0f} s', flush=True)
    return bool(wrong or missing)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('repo', nargs='?')
    a.add_argument('--count', type=int, default=60)
    a.add_argument('--from', type=int, default=0, dest='first')
    a.add_argument('--processes', type=int, default=2)
    a.add_argument('--step', type=int, default=1, help='5: only the first shape of machine, one to build')
    a.add_argument('--only', nargs='+', choices=list(KINDS))
    a.add_argument('--first-only', action='store_true', help='stop at the first difference')
    a.add_argument('--keep', help='where the machines built by Verilator stay')
    a.add_argument('--faults', action='store_true')
    a.add_argument('--fault', type=int, metavar='N', help='with --faults: only this one, from 0')
    a.add_argument('--inside', action='store_true', help=argparse.SUPPRESS)
    x = a.parse_args()
    if x.inside:
        return inside(x)
    if not x.repo:
        a.error('REPO: a copy of the repository with the circuit of the lane')
    faults = [None] if not x.faults else [('fnx4_core.sv', f) for f in CORE_FAULTS] + [('fnx5_lane.sv', f) for f in LANE_FAULTS]
    if x.faults and x.fault is not None:
        faults = [faults[x.fault]]
    bad = 0
    for fault in faults:
        with tempfile.TemporaryDirectory() as d:
            script = overlay(os.path.abspath(x.repo), os.path.join(d, 'repo'), fault)
            env = dict(os.environ, FNX4_CARTELLA=os.path.abspath(x.keep) if x.keep and not fault else os.path.join(d, 'built'))
            env.pop('FNX4_RTL', None)
            only = (['dense'] if 'lane' in fault[0] else ['cores', 'dense']) if fault else x.only
            if 'chips' in (only or KINDS):
                env['RICH_CHIPS'] = os.path.join(d, 'chips')
                os.mkdir(env['RICH_CHIPS'])
                with multiprocessing.get_context('spawn').Pool(x.processes) as pool:
                    pool.map(compiled, [(env['RICH_CHIPS'], x.first + x.step * i) for i in range(x.count)])
            args = [sys.executable, '-B', script, '--inside', '--count', str(x.count), '--from', str(x.first), '--processes', str(x.processes), '--step', str(5 if fault else x.step), *(['--only', *only] if only else []),
                    *(['--first-only'] if fault or x.first_only else [])]
            r = subprocess.run(args, env=env, capture_output=bool(fault), text=True)
        if fault:
            why = next((x for x in r.stdout.splitlines() if x.startswith('WRONG')), '')
            seen = 'DifferenzaRTL' in why                   # not a circuit that Verilator refuses
            print(f'{"seen" if seen else "NOT SEEN"}: {fault[0]}: {fault[1][1]}\n      {why[:200] or r.stderr[-300:]}', flush=True)
            bad += not seen
        else:
            bad += r.returncode
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
