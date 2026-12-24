"""Proofs on two real chips, PicoRV32 with its whole firmware and the small Rocket (docs/rtl-fpga/lane-compiler/PIANO.md §4, P6, P7, P8).

    python chips.py compile pico|rocket WORK [--torus 8x8] [--memories-every 4] [--seeds 1 2 3]
    python chips.py run     pico|rocket WORK [--cycles N]     P7: against Verilator and, in the same loop, against the FNX-IR interpreter
    python chips.py mid     pico|rocket WORK                  P6: fast run against the reference machine, register by register
    python chips.py words   pico|rocket WORK                  P8: the lane words inside the real lane circuit, in Verilator

`compile` goes first: it writes the chip and the program in WORK, the others read them from there. Tools: `installa.sh`, `installa-rocket.sh`.
"""
import argparse
import collections
import glob
import json
import os
import random
import subprocess
import sys
import tempfile
import time

import paths
import circuits
import compile_lane as C
import fast_run
import fnx
import interprete
import modello_v5 as V5
import proofs

TOOLS = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
PHASE1 = os.path.join(paths.LAB, 'fase1')
PICO = os.path.join(TOOLS, 'src-picorv32', 'picorv32.v')
ROCKET = os.path.join(TOOLS, 'src-rocket', 'gen-tiny-prova2')
TOP = {'pico': 'picorv32', 'rocket': 'FnxRocketTop'}
MID = 5000                              # state in the middle of a run: the interpreter's after this many cycles
PICO_END = dict(text='ok\n', end=3331305460, cycles=621533)     # phase 1, `fase1/risultati/picorv32-fine-firmware.txt`
ROCKET_CYCLES = 24000                   # phase 1, `fase1/risultati/rocket-piccolo-programma.txt`: the second reset is at half


def rocket_files():
    return os.path.join(ROCKET, 'FnxRocketTop.fir'), glob.glob(os.path.join(ROCKET, '*.anno.json'))[0]


def make_chip(chip, work):
    """the chip in FNX-IR, by the converter of phase 1; for the Rocket also the Verilog of the same firtool"""
    import converti
    os.makedirs(work, exist_ok=True)
    if chip == 'pico':
        text, _info = converti.mlir_da_verilog([PICO], TOP[chip])
        f, _report = converti.converti_testo(text, 'verilog')
        subprocess.run(['bash', os.path.join(PHASE1, 'banco', 'firmware', 'compila.sh'), os.path.join(work, 'firmware')], check=True, capture_output=True)
    else:
        fir, anno = rocket_files()
        converti._esegui(converti.comando_firtool(fir, anno, True, '-o', os.path.join(work, 'rocket.sv')))
        text, _info = converti.mlir_da_firrtl(fir, anno, ignora_sconosciute=True)
        f, _report = converti.converti_testo(text, 'firrtl')
    with open(os.path.join(work, 'chip.fnx'), 'w', encoding='utf-8') as h:
        h.write(f.testo())


def read(work):
    """(chip, program) from the files, as whoever runs them would"""
    with open(os.path.join(work, 'chip.fnx'), encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read())
    return f, V5.Programma.da_file(os.path.join(work, 'program'))


def bench(chip, work, cycles):
    if chip == 'pico':
        from banco_pico import BancoPico
        with open(os.path.join(work, 'firmware', 'firmware.bin'), 'rb') as h:
            return BancoPico(h.read())
    from prova_rocket import BancoReset
    return BancoReset(20, cycles // 2)


# -------------------------------------------------------------------------------------------------------------------- P7
class Ours:
    """our program with the interface of the FNX-IR interpreter, so that the comparison of phase 1 runs it unchanged. The interpreter runs in
    the same loop: Verilator only tells the bits that do not depend on X, the interpreter tells all of them, internal registers included."""

    def __init__(self, f, p):
        self.f, self.p, self.machine, self.other = f, p, fast_run.Machine(p), interprete.Interprete(f)
        self.registers = [(i, d['nome'], d['interno']) for i, d in f.regs.items()]
        self.memories = [(i, d['nome']) for i, d in f.mems.items()]
        if {n for _i, n, _x in self.registers} != set(p.registri) or {n for _i, n in self.memories} != set(p.memorie):
            raise proofs.Different('the program does not have all the state of the chip')
        self.cycle = self.compared = 0

    def imposta(self, inputs):
        self.inputs = dict(inputs)
        self.other.imposta(inputs)

    def valuta(self):
        want = dict(self.other.valuta())
        out = self.machine.vcycle(self.inputs)
        proofs.same(f'cycle {self.cycle}: outputs, against the interpreter', out, want)
        return out

    def fronte(self):
        self.other.fronte()
        self.now = {}
        for i, n, internal in self.registers:
            v = self.machine.register(n)
            if v != self.other.R[i]:
                raise proofs.Different(f'cycle {self.cycle}: register {n} is {v:#x}, {self.other.R[i]:#x} in the interpreter')
            if not internal:
                self.now[n] = v
        for i, n in self.memories:
            v = self.now[n] = self.machine.memory(n)
            if v != list(self.other.M[i]):
                raise proofs.Different(f'cycle {self.cycle}: memory {n} is different from the interpreter')
        self.compared += len(self.registers)
        self.cycle += 1
        if self.cycle % 5000 == 0:
            print(f'  {self.cycle} cycles, {time.time() - self.t0:.0f} s', flush=True)

    def stato(self):
        return self.now


def run(chip, work, cycles):
    import confronto
    import nomi_firtool
    import verilator as V
    from prova_rocket import MEMORIA_MMIO, controllo_atteso
    f, p = read(work)
    cycles = cycles or (10 ** 6 if chip == 'pico' else ROCKET_CYCLES)
    inputs, outputs = [(n, w) for _i, n, w in f.ingressi], [(n, f.larghezza(v)) for n, v in f.uscite]
    source, extra = (PICO, {}) if chip == 'pico' else (os.path.join(work, 'rocket.sv'), dict(definizioni=('SYNTHESIS',)))
    libs = [V.compila([source], TOP[chip], os.path.join(work, f'vl{i}'), inputs, outputs, f.clock, x_assign=str(i), **extra,
                      **({'x_initial': 'unique'} if i else {})) for i in (0, 1)]
    models = [V.ModelloVerilator(lib, TOP[chip], inputs, outputs, f.clock, **({'rand_reset': 1} if i else {})) for i, lib in enumerate(libs)]
    ours, b, names, way = Ours(f, p), bench(chip, work, cycles), None, 'verilog'
    if chip == 'pico':
        allowed = {'uscita pcpi_insn', 'uscita trace_data', 'trace_data', 'current_pc'}       # the list declared in `fase1/prova_pico.py`
    else:
        names, way = nomi_firtool.leggi(*rocket_files(), ignora_sconosciute=True), 'firrtl'
        with open(os.path.join(PHASE1, 'rocket', 'mai-stretti-piccolo.txt'), encoding='utf-8') as h:
            allowed = {x.split('#', 1)[0].strip() for x in h} - {''}
    ours.t0 = time.time()
    r = confronto.confronta(ours, *models, f, TOP[chip], b, cycles, way, nomi=names)
    if cycles >= (PICO_END['cycles'] if chip == 'pico' else ROCKET_CYCLES):       # a short trial has not touched everything yet
        proofs.same('names never compared with Verilator and not declared by phase 1', sorted(set(r['mai_stretti']) - allowed), [])
    chains = sum(op in fast_run.CARRY and c == ours.machine.lane for _t, c, op, _v in ours.machine.program)
    carries = [int(x) for x in ours.machine.carries]
    if chains and not carries[1]:
        raise proofs.Different('there are carry chains in the lane, but no carry has ever been 1')
    if chip == 'pico':
        end = dict(text=b.testo, end=b.fine, cycles=r['cicli'])
        if cycles >= PICO_END['cycles']:
            proofs.same('end of the firmware', end, PICO_END)
    else:
        words = ours.now[MEMORIA_MMIO]
        end = dict(sign=hex(words[0] & 0xFFFFFFFF), value=hex(words[0] >> 32), want=hex(controllo_atteso()), cycles=r['cicli'])
        if cycles >= ROCKET_CYCLES:
            proofs.same('end of the program', (end['sign'], end['value']), ('0xc0ffee01', end['want']))
    return dict(chip=chip, vcpl=p.vcpl, **end, registers=len(ours.registers), memories=len(ours.memories), registers_against_verilator=r['registri_confrontati'],
                strict_bits=r['bit_ciclo_stretti'], bits_that_depend_on_x=r['bit_ciclo_x'], final_hash=r['hash_finale'], carry_reads_in_the_lane=chains,
                carry_1_in_cores=carries[0], carry_1_in_the_lane=carries[1], seconds=round(time.time() - ours.t0))


# -------------------------------------------------------------------------------------------------------------------- P6 on the chips
def middle(chip, work, f):
    """(registers, memories) of the chip after MID cycles, and the inputs of the cycles that follow"""
    rif, b, inputs = interprete.Interprete(f), bench(chip, work, ROCKET_CYCLES), []
    for k in range(MID + 20):
        if k == MID:
            state = {d['nome']: rif.R[i] for i, d in f.regs.items()}, {d['nome']: list(rif.M[i]) for i, d in f.mems.items()}
        v = b.ingressi(k)
        rif.imposta(v)
        b.osserva(k, rif.valuta())
        rif.fronte()
        if k >= MID:
            inputs.append(v)
    return state, inputs


def mid(chip, work):
    f, p = read(work)
    seen, r = collections.Counter(), random.Random(1)
    start, inputs = middle(chip, work, f)
    for state, given in ((start, lambda k: inputs[k]), (None, None)):
        proofs.every_register(p, V5.Macchina(p, 1), fast_run.Machine(p), r, 20, seen, state, given)
    proofs.same_cycle_rewrite(p, seen)
    return dict(seen)


# -------------------------------------------------------------------------------------------------------------------- P8
PRELOAD = V5.K.RC + 8                   # cycles to write every lane register and the table, before each Vcycle
RESULT_AT = 4                           # a write or a send leaves `corsia.v` this many bench cycles after its word goes in (Lf)


def record(slow):
    """follows the lane of the reference machine: what arrives, what it writes, what it sends, with their real cycles"""
    log, g, base = [], slow.fpga[0], slow.p.base
    apply = g._applica

    def watched(e):
        kind, c, where, value = e
        if kind == 'x' and c == base:
            log.append(('X', slow.n - slow.p.L, where, value[1]))
        elif kind == 'r':
            log.append(('R', slow.n, c, where, value))
        apply(e)
    g._applica = watched
    return log


def stimulus(p, state, inputs, seed, lane):
    """one Vcycle from the given state -> (bench rows, expected lines)"""
    slow = V5.Macchina(p, seed)
    slow.ripristina({'j': 0, 'registri': state[0], 'uscite': {}, 'memorie': state[1]})
    slow.avvelena()
    g = slow.fpga[0]
    rows = [{'host': (r, v | c << 16)} for r, (v, c) in enumerate(zip(g.V[p.base], g.C[p.base]))]
    for i, v in enumerate(p.corsie[0]['tabella']):
        rows[i]['lut'] = (i, v)
    rows += [{} for _ in range(PRELOAD - len(rows))]
    log = record(slow)
    first = slow.n
    slow.corsa(1, lambda _k: inputs)
    vcycle = [{'parole': [None] * 8, 'arrivi': [None] * 8} for _ in range(p.vcpl)]
    applied = {(n, c, r): v for kind, n, c, r, v in (x for x in log if x[0] == 'R')}
    slots = {(n, s): v for kind, n, s, v in (x for x in log if x[0] == 'X')}
    # a Vcycle can start late: the inputs have to arrive first. The first lane word tells by how much
    start = next(q for q in range(first, first + 500) if all(
        (q + t + (p.Lf + p.Sc + 1 if op == 'SEND' else p.Lf), v.get('core', p.base), v['rd']) in applied for t, _s, op, v, _w in lane if op != 'XSEND')
        and all((q + t, v['slot']) in slots for t, _s, op, v, _w in lane if op == 'XSEND'))
    want = collections.Counter()
    for t, s, op, v, word in lane:
        vcycle[t]['parole'][s] = word
        at = PRELOAD + t + RESULT_AT
        if op == 'XSEND':
            want['S', at, s, None, None, slots[start + t, v['slot']]] += 1
        elif op == 'SEND':
            want['S', at, s, v['core'], v['rd'], applied[start + t + p.Lf + p.Sc + 1, v['core'], v['rd']][0]] += 1
        else:
            x, c = applied[start + t + p.Lf, p.base, v['rd']]
            want['W', at, s, v['rd'], x | c << 16] += 1
    arrivals = 0
    for (n, c, r), (x, carry) in applied.items():
        if c == p.base and r < V5.K.PORTE * V5.K.BANCO:
            vcycle[n - start - 1]['arrivi'][r >> 8] = (r & 255, x | carry << 16)
            arrivals += 1
    return rows + vcycle + [{} for _ in range(12)], want, arrivals


def words(chip, work):
    f, p = read(work)
    sys.path.insert(0, V5.PROVA)
    bench_of_the_contract = V5.copia_privata(os.path.join(V5.PROVA, 'prove.py'), 'prove_of_the_lane_contract')
    lane = []
    for s, stream in enumerate(p.corsie[0]['posti']):
        t = 0
        for w in stream:
            op, v = V5.K.decodifica(V5.TAB, w)
            if op != 'NOP':
                lane.append((t, s, op, v, w))
            t += v['n'] if op == 'NOP' else 1
    r = random.Random(2)
    start, inputs = middle(chip, work, f)
    rif = interprete.Interprete(f)
    for i, d in f.regs.items():
        rif.R[i] = start[0][d['nome']]
    for i, d in f.mems.items():
        rif.M[i] = list(start[1][d['nome']])
    cases = []
    for v in inputs:                                         # 20 Vcycles in the middle of the run, then 20 from a random state
        cases.append((({d['nome']: rif.R[i] for i, d in f.regs.items()}, {d['nome']: list(rif.M[i]) for i, d in f.mems.items()}), v))
        rif.imposta(v)
        rif.valuta()
        rif.fronte()
    for _ in range(20):
        regs = {n: r.getrandbits(x['w']) for n, x in p.registri.items()}
        mems = {n: [r.getrandbits(x['w']) for _ in range(x['profondita'])] for n, x in p.memorie.items()}
        cases.append(((regs, mems), {n: circuits.biased(r, x['w']) for n, x in p.ingressi.items()}))
    seen = collections.Counter(lane_words_per_Vcycle=len(lane))
    with tempfile.TemporaryDirectory() as tmp:
        rows, want = [], collections.Counter()
        for k, (state, v) in enumerate(cases):
            at = len(rows)
            more, lines, arrivals = stimulus(p, state, v, k, lane)
            rows += more
            want.update({(x[0], x[1] + at, *x[2:]): n for x, n in lines.items()})
            seen.update(Vcycles=1, arrivals=arrivals)
        subprocess.run(['verilator', '--binary', '-Wno-fatal', '-Wno-WIDTH', '--top-module', 'tb_parole', f'-GN={len(rows)}',
                        os.path.join(bench_of_the_contract.REG, 'corsia.v'), os.path.join(V5.PROVA, 'tb_parole.sv'), '-o', 'tb', '--Mdir', tmp + '/obj',
                        '-j', '4'], check=True, capture_output=True, cwd=tmp)
        with open(tmp + '/stimoli.hex', 'w') as h:
            h.write('\n'.join(bench_of_the_contract.riga_hex(q) for q in rows) + '\n')

        def lines(*fault):
            subprocess.run([tmp + '/obj/tb', *fault], check=True, capture_output=True, cwd=tmp)
            with open(tmp + '/uscite.txt') as h:
                got = [(x.split()[0], *map(int, x.split()[1:])) for x in h]
            sends = {(x[1], x[2]) for x in want if x[0] == 'S' and x[3] is None}     # an XSEND has no destination: the bench prints garbage there
            return collections.Counter((*x[:3], None, None, x[5]) if x[0] == 'S' and (x[1], x[2]) in sends else x for x in got)
        # the carry leaves the circuit with the value of a SEND: the normal core ignores it
        strip = lambda c: collections.Counter({(*x[:5], x[5] & 0xFFFF) if x[0] == 'S' else x: n for x, n in c.items()})
        got = strip(lines())
        if got != want:
            raise proofs.Different(f'the circuit and the reference differ: only the circuit {sorted((got - want).items(), key=str)[:3]}, '
                                   f'only the reference {sorted((want - got).items(), key=str)[:3]}')
        seen['writes and sends compared'] = sum(want.values())
        for g in range(7):                                   # a field moved by one bit must be seen
            if strip(lines(f'+guasto={g}')) == want:
                raise proofs.Different(f'the bench does not see field {g} moved by one bit')
    return dict(seen)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('what', choices=('compile', 'run', 'mid', 'words'))
    a.add_argument('chip', choices=TOP)
    a.add_argument('work')
    a.add_argument('--torus', default='8x8')
    a.add_argument('--memories-every', type=int, default=4)
    a.add_argument('--seeds', type=int, nargs='+', default=[1, 2, 3])
    a.add_argument('--cycles', type=int)
    x = a.parse_args()
    if x.what == 'compile':
        make_chip(x.chip, x.work)
        return C.main([os.path.join(x.work, 'chip.fnx'), '--torus', x.torus, '--memories-every', str(x.memories_every), '--keep-dead-state',
                       '--seeds', *map(str, x.seeds), '--out', os.path.join(x.work, 'program')])
    try:
        out = run(x.chip, x.work, x.cycles) if x.what == 'run' else {'mid': mid, 'words': words}[x.what](x.chip, x.work)
    except Exception as e:                                   # whatever stops the comparison, the proof has not passed
        print(f'{x.what} {x.chip} DOES NOT PASS: {type(e).__name__}: {str(e)[:1500]}')
        return 1
    print(f'{x.what} {x.chip} passes: {json.dumps(out)}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
