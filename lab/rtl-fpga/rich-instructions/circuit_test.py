"""The circuits of `circuit.py` compute the right values, in Verilator.

    python circuit_test.py [old] [core] [lane] [faults] [--count 20] [--processes 3]

old     the core with the field step, in the machine of `../core-v4`, on programs of today: the same as the model at every cycle
core    the core alone, on random instructions with and without a field step: every write, its cycle, its value and its carry against `value`
lane    the same for the lane, on the random programs of `../corsia-calendario/registri/prova_corsia.py` with field steps added
faults  the circuits with one thing wrong: `core` or `lane` has to see each one
"""
import argparse
import collections
import concurrent.futures as cf
import multiprocessing
import os
import random
import shutil
import subprocess
import sys
import tempfile
import types

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import circuit  # noqa: E402

REGISTRI = os.path.join(LAB, 'corsia-calendario', 'registri')
BANK = os.path.join(LAB, 'n4-memoria', 'banco-diviso', 'rf_diviso_rete256_lutram.v')
M16, L, TRIES, DOUBLE = 0xFFFF, 5, 6, 300
FIELD_OK = {'ADD': 'ab', 'ADDC': 'ab', 'SUB': 'ab', 'SUBB': 'ab', 'MUL': 'ab', 'MULH': 'ab', 'AND': 'ab', 'OR': 'ab', 'XOR': 'ab', 'SHR': 'a', 'SEQ': 'ab', 'SLTU': 'ab', 'SLTS': 'ab', 'MUX': 'ab', 'LUT': 'abc'}


def source(name, changes):
    with open(name, encoding='utf-8') as f:
        return circuit.replaced(f.read(), changes)


# ------------------------------------------------------------------------------------------------------------------------------- what a field step is
def random_step(r):
    lo = r.randrange(16)
    w = r.randint(1, 16 - lo)
    return lo, w, r.randint(0, 16 - w)


def stepped(x, f):
    """a source of 17 bits after the step: the carry is lost"""
    lo, w, pos = f
    return ((x & M16) >> lo & (1 << w) - 1) << pos


def bits(which, f):
    """what the program holds of a step: which source, rot, w - 1, pos"""
    lo, w, pos = f
    return 'abc'.index(which) + 1, (lo - pos) % 16, w - 1, pos


def without_d(t):
    """the function t, made not to look at its source d"""
    return t & 0xFF | (t & 0xFF) << 8


def lane_steps():
    """`prova_corsia.py` with field steps in its programs, as a module; the first 16 functions of its table do not look at d"""
    text = source(os.path.join(REGISTRI, 'prova_corsia.py'), (
        ('    tab = [rnd.getrandbits(16) for _ in range(32)]\n', '    tab = [without_d(rnd.getrandbits(16)) if i < 16 else rnd.getrandbits(16) for i in range(32)]\n'),
        ("            r = esegui(o, x, y, c, d, k, tab) & 0x1FFFF\n", "            fw, (x, y, c) = choose(rnd, o, ff, x, y, c, conta)\n            riga['fw'][s] = fw\n            r = esegui(o, x, y, c, d, k, tab) & 0x1FFFF\n"),
        ("        riga = {'posti': [None] * S,", "        riga = {'fw': [0] * S, 'posti': [None] * S,"),
        ('    WS, WA = 71, 26\n', '    WS, WA = 89, 26\n'),
        ('(d << 54) | (ff << 66)\n', "(d << 54) | (ff << 66) | (r['fw'][s] << 71)\n")))

    def choose(r, o, ff, x, y, c, count):
        v, bit, word = dict(a=x, b=y, c=c), 0, 0
        if o == 'MUX' and r.random() < .7:
            bit = r.randrange(16)
            v['c'] = c >> bit
            count['MUX with a bit'] += 1
        if o in FIELD_OK and r.random() < .7 and (o != 'LUT' or ff < 16):
            which, f = r.choice(FIELD_OK[o]), random_step(r)
            v[which] = stepped(v[which], f)
            a, rot, w1, pos = bits(which, f)
            word = a << 16 | rot << 12 | w1 << 8 | pos << 4
            count['field steps'] += 1
        return word | bit, (v['a'], v['b'], v['c'])
    m = types.ModuleType('prova_corsia_with_steps')
    m.__file__ = os.path.join(REGISTRI, 'prova_corsia.py')
    m.without_d, m.choose = without_d, choose
    exec(compile(text, m.__file__, 'exec'), m.__dict__)
    return m


P = lane_steps()
sys.path.append(REGISTRI)
import prova_corsia as TODAY  # noqa: E402  (programs of today)
value = P.esegui                                            # an instruction of today on sources of 17 bits, written for the lane from isa.csv


# ------------------------------------------------------------------------------------------------------------------------------------------------- core
def word(o, rd, r, f):
    """72 bits: the word of today (isa-v4.csv) and the step. r: {source: register}; f: constants, `step`, `bit`"""
    op = P.CODICI[o]
    w = (0xF << 60 | (f['f'] >> 4) << 59 | f['f'] & 15) if o == 'LUT' else op << 59
    w |= rd << 48 | r.get('a', 0) << 37 | r.get('b', f.get('b', 0)) << 26 | r.get('c', f.get('c', 0)) << 15 | r.get('d', 0) << 4
    if o == 'SET':
        w = op << 59 | rd << 48 | f['v'] << 32
    if 'step' in f:
        a, rot, w1, pos = bits(*f['step'])
        w = w & ~(0x7FF << 4) if o == 'LUT' else w
        w |= a << 70 | rot << 66 | (w1 >> 2) << 64 | (w1 & 3) << 13 | pos << 9
    return w | f.get('bit', 0) << 5


def place(x):
    """where register x is in this Vcycle: the ones below DOUBLE are in pairs, and the parity of the Vcycle is 1"""
    return x ^ 1 if x < DOUBLE else x


def core_program(seed, n=380):
    r, tab, host, want, count = random.Random(seed), [], [], [], collections.Counter()
    tab = [without_d(r.getrandbits(16)) if i < 16 else r.getrandbits(16) for i in range(32)]
    host += [(3, i, t) for i, t in enumerate(tab)] + [(3, 32, n), (3, 33, DOUBLE)]
    have, ready = {}, []
    for x in range(200):
        have[x] = r.choice([r.getrandbits(17), r.getrandbits(17), M16, 0, 1 << r.randrange(17)])
        host.append((0, place(x), have[x]))
    ready, ops = [(x, -100) for x in have], [o for o in P.REG if o not in ('SEND', 'XSEND')]
    for t in range(n):
        o, rd, f = r.choice(ops + ['MUX', 'LUT', 'SHR']), 200 + t, {}
        seen = [x for x, made in ready if made + L <= t]
        regs = {c: seen[-1] if r.random() < .3 else r.choice(seen) for c in P.REG[o]}
        v = {c: have[x] for c, x in regs.items()}
        if o == 'SET':
            f['v'] = r.getrandbits(16)
        elif o in ('SHL', 'SHR', 'SRA'):
            f['b'] = r.randrange(16)
        elif o == 'FSHR':
            f['c'] = r.randrange(16)
        elif o == 'SLICE':
            f['b'] = r.randrange(16)
            f['c'] = r.randint(1, 16 - f['b'])
        elif o == 'LUT':
            f['f'] = r.randrange(32)
        if o == 'MUX' and r.random() < .7:
            f['bit'] = r.randrange(16)
            v['c'] >>= f['bit']
            count['MUX with a bit'] += 1
        if o in FIELD_OK and r.random() < .7 and (o != 'LUT' or f['f'] < 16):
            f['step'] = r.choice(FIELD_OK[o]), random_step(r)
            v[f['step'][0]] = stepped(v[f['step'][0]], f['step'][1])
            count['field steps'] += 1
            count[f'field step in {o}'] += 1
        host.append((2, t, word(o, rd, regs, f)))
        k = dict(a=f.get('v', 0) >> 8, b=f['v'] & 255 if 'v' in f else f.get('b', 0), c=f.get('c', 0), f=f.get('f'))
        have[rd] = value(o, *(v.get(c, 0) for c in 'abcd'), k, tab) & 0x1FFFF
        ready.append((rd, t))
        want.append((t + L - 1, place(rd), have[rd]))
    return host, want, count


def built(folder, files, top, *options):
    r = subprocess.run(['verilator', '--binary', '-Wno-fatal', '-Wno-WIDTH', '--timescale', '1ns/1ps', '--top-module', top, '-j', '1', *options, *files, '-o', 'bench'], cwd=folder, capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(r.stderr[-3000:])


def spoil(folder, name, change):
    if change:
        text = source(os.path.join(folder, name), [change])
        with open(os.path.join(folder, name), 'w', encoding='utf-8') as f:
            f.write(text)


def core_case(alu, seeds, change=None):
    """-> (wrong programs, counts)"""
    wrong, count = [], collections.Counter()
    with tempfile.TemporaryDirectory() as d:
        circuit.write(d, True, alu)
        spoil(d, 'fnx4_core.sv', change)
        built(d, [BANK, 'fnx4_alu.sv', 'fnx4_core.sv', os.path.join(HERE, 'core_bench.sv')], 'core_bench', f'-GL={L}')
        for seed in seeds:
            host, want, n = core_program(f'core {seed}')
            count.update(n)
            host += [host[0]] * (700 - len(host))
            with open(os.path.join(d, 'host.hex'), 'w') as f:
                f.write('\n'.join(f'{sp << 90 | off << 72 | w:x}' for sp, off, w in host))
            subprocess.run(['./obj_dir/bench'], cwd=d, check=True, capture_output=True)
            with open(os.path.join(d, 'writes.txt')) as f:
                lines = f.read().splitlines()
            got = [tuple(map(int, x.split())) for x in lines if x[0] != 'e']
            empty = [x for x in lines if x[0] == 'e' and int(x.split()[-1]) < len(want)]
            count['writes compared'] += len(want)
            if got != want or empty:
                wrong.append((seed, len(got), next(((a, b) for a, b in zip(want, got) if a != b), None), empty[:1]))
    return wrong, count


# ------------------------------------------------------------------------------------------------------------------------------------------------- lane
def lane_case(late, seeds, change=None, field=True):
    wrong, count, cycles = [], collections.Counter(), 200
    with tempfile.TemporaryDirectory() as d:
        circuit.write_lane(d, field, late)
        spoil(d, 'corsia.v', change)
        bench = source(os.path.join(REGISTRI, 'tb_corsia.sv'), (('1 + 5 + 12 * 5 + 5,', '1 + 5 + 12 * 5 + 5 + 18,'), ('  reg [S-1:0] v;', '  reg [S*18-1:0] fw; reg [S-1:0] v;'),
                                                                 ('        ff[s*5 +: 5] = r[o+66 +: 5];', '        ff[s*5 +: 5] = r[o+66 +: 5]; fw[s*18 +: 18] = r[o+71 +: 18];'), ('.ff(ff),', '.ff(ff), .fw(fw),' if field else '.ff(ff),')))
        with open(os.path.join(d, 'tb.sv'), 'w') as f:
            f.write(bench)
        N = 300 + cycles
        built(d, ['corsia.v', 'tb.sv'], 'tb_corsia', '-GNCOP=4', '-GLF=4', f'-GN={N}')
        for seed in seeds:
            first, rows, want, n = (P if field else TODAY).genera(f'lane {seed}', cycles, 4, 4)
            count.update({k: v for k, v in n.items() if 'field' in k or 'MUX' in k or 'LF' in k})
            for x in first + rows:
                x.setdefault('fw', [0] * P.S)
            lines = P.impacca(first, rows, 4)
            with open(os.path.join(d, 'stimoli.hex'), 'w') as f:
                f.write('\n'.join(lines + ['0'] * (N - len(lines))) + '\n')
            subprocess.run(['./obj_dir/bench'], cwd=d, check=True, capture_output=True)
            got = collections.defaultdict(list)
            with open(os.path.join(d, 'uscite.txt')) as f:
                for line in f:
                    kind, *x = line.split()
                    got[int(x[1])].append((kind, int(x[0]), int(x[2]), int(x[3])))
            for s in range(P.S):
                count['writes compared'] += len(want[s])
                if any([u for u in want[s] if u[0] == k] != [u for u in got[s] if u[0] == k] for k in 'WS'):
                    wrong.append((seed, s))
    return wrong, count


# ---------------------------------------------------------------------------------------------------------------------------------- programs of today
def old_case(alu, seeds, field=True):
    sys.path[:0] = [os.path.join(LAB, 'core-v4')]
    import prove4
    import rtl4
    count = collections.Counter()
    with tempfile.TemporaryDirectory() as d:
        rtl = os.path.join(d, 'rtl')
        shutil.copytree(circuit.RTL, rtl)
        circuit.write(rtl, field, alu)
        rtl4.RTL = rtl
        for seed in seeds:
            for conf in (dict(NX=3, NY=2, L=5, DP=2), dict(NX=2, NY=2, L=7, DP=3)):
                count.update(prove4.caso_denso(seed, conf))
    return [], {k: v for k, v in count.items() if k in ('programmi', 'istruzioni', 'vcycle', 'effetti')}


CORE_FAULTS = (("16'({fx, fx} >> s1_rot)", "16'({fx, 16'd0} >> s1_rot)"), ("(4'd15 - {testa[65:64], testa[14:13]})", "(4'd15 - {testa[65:64], 2'b11})"),
               ("s1_rot <= testa[69:66];", "s1_rot <= testa[69:66] ^ 4'd8;"), ('<< testa[12:9];', '<< {testa[12:10], 1\'b0};'), ("testa[8:5] : 4'd0;", "{1'b0, testa[7:5]} : 4'd0;"),
               ("(s1_which == 2'd1) ? rd0[15:0] : (s1_which == 2'd2)", "(s1_which != 2'd2) ? rd0[15:0] : (s1_which == 2'd2)"),
               ("& {4'b1111, im_q[71:70] == 2'd0}", "& {4'b0111, im_q[71:70] == 2'd0}"),
               ("|| s1_op == LLD || s1_op == XRCV)", "|| s1_op == LLD || s1_op == XRCV || s1_op == 5'd8)"), ("== 2'd3) ? {1'b0, ft & s1_mask}", "== 2'd3) ? {1'b0, ft}"), ("== 2'd2) ? {1'b0,", "== 2'd3) ? {1'b0,"))
LANE_FAULTS = (('fd2 = {fx, fx} >> r1[g2];', "fd2 = {16'd0, fx} >> r1[g2];"), ("(4'd15 - n0[h])) << z0[h];", "(4'd15 - n0[h])) << 0;"), ("(op0[h] == 5'd20) ? t0[h] : 4'd0;", 't0[h] ^ 4\'d1;'),
               ("{fw[s*18+16 +: 2] == 2'd0, 3'b111}", "4'b0111"), ('b1_s[y] <= b1[y];', 'b1_s[y] <= b0[y];'), ("w1[g2] == 2'd3) opnd_f", "w1[g2] == 2'd0) opnd_f"))


def job(a):
    f, *rest = a
    return globals()[f](*rest)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('what', nargs='*', default=['old', 'core', 'lane', 'faults'])
    a.add_argument('--count', type=int, default=20)
    a.add_argument('--processes', type=int, default=3)
    x = a.parse_args()
    seeds, jobs = range(x.count), []
    if 'old' in x.what:
        jobs += [(f'old: programs of today, ALU at t + {alu}', ('old_case', alu, range(max(2, x.count // 4)))) for alu in (2, 3)]
        jobs += [(f'old: the core of today with its ALU at t + {alu}', ('old_case', alu, range(max(2, x.count // 4)), False)) for alu in (2, 3)]
    if 'core' in x.what:
        jobs += [(f'core: field step, ALU at t + {alu}', ('core_case', alu, seeds)) for alu in (1, 2, 3)]
    if 'lane' in x.what:
        jobs += [(f'lane: field step, ALU at t + {3 if late else 2}', ('lane_case', late, seeds)) for late in (False, True)]
        jobs += [('lane: the lane of today with its ALU at t + 3', ('lane_case', True, seeds, None, False))]
    if 'faults' in x.what:
        jobs += [(f'fault in the core: {new}', ('core_case', 2, range(TRIES), (old, new))) for old, new in CORE_FAULTS]
        jobs += [(f'fault in the lane: {new}', ('lane_case', True, range(TRIES), (old, new))) for old, new in LANE_FAULTS]
    bad = 0
    with cf.ProcessPoolExecutor(x.processes, mp_context=multiprocessing.get_context('spawn')) as pool:
        for (name, _j), (wrong, count) in zip(jobs, pool.map(job, [j for _n, j in jobs])):
            fault = name.startswith('fault')
            good = bool(wrong) == fault
            bad += not good
            print(f'{"ok " if good else "BAD"} {name}: ' + (f'seen in {len(wrong)} programs' if fault else f'{len(wrong)} wrong {wrong[:2]}; {dict(count)}'), flush=True)
    print(f'{len(jobs)} proofs, {bad} not passed')
    return bad > 0


if __name__ == '__main__':
    sys.exit(main())
