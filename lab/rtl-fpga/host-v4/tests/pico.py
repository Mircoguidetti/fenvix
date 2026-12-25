"""Test 5: PicoRV32 on one FPGA, with its real names, widths and memories, compiled by the tools that are already in the repository
(phase 1: Verilog -> FNX-IR; phase 3: FNX-IR -> ISA v2; `core-v4/chip/chip4.py`: ISA v2 -> v4).

- loader: the same image as the Python one;
- names: registers, memories, inputs and outputs of the library, with their widths, are those of the FNX-IR;
- run: the whole firmware with the reactive bench of phase 1 on the machines of `machines/model.cpp`; outputs at every cycle and the state by
  name now and then are those of the interpreter of phase 1, which knows nothing of the ISA; text, final value and cycles are the known ones.

With --cl a piece of the firmware runs on E2's whole CL in Verilator instead, as in cl.py.

Usage: python3 pico.py [--cycles 700000] [--cl [--cycles 3000]]"""
import argparse
import os
import random
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import chip  # noqa: E402
from chip import lib  # noqa: E402

LAB = chip.programs.LAB
PHASE1 = os.path.join(LAB, 'fase1')
sys.path[:0] = [os.path.join(LAB, 'core-v4', 'chip'), os.path.join(PHASE1, 'fnxir'), os.path.join(PHASE1, 'banco')]
TOOLS = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
WORK = os.path.join(chip.programs.BUILD, 'pico')
EXPECTED = {'text': 'ok\n', 'end': 3331305460, 'cycles': 621533}


def build():
    """(document, instructions, FNX-IR, firmware); what takes long is done once"""
    import chip4
    import converti
    import fnx
    name, text, fw = (os.path.join(WORK, x) for x in ('pico', 'pico.fnx', 'fw/firmware.bin'))
    os.makedirs(WORK, exist_ok=True)
    if not os.path.exists(name + '.fnxp.bin'):
        subprocess.run(['bash', os.path.join(PHASE1, 'banco', 'firmware', 'compila.sh'), os.path.join(WORK, 'fw')], check=True, capture_output=True)
        verilog = os.path.join(TOOLS, 'src-picorv32', 'picorv32.v')
        f, _ = converti.converti_testo(converti.mlir_da_verilog([verilog], 'picorv32')[0], 'verilog')
        with open(text, 'w') as o:
            o.write(f.testo())
        subprocess.run([os.environ.get('FNX_PYTHON', os.path.join(TOOLS, 'venv', 'bin', 'python')), os.path.join(LAB, 'fase3', 'programmi', 'prova_v2.py'), text, '--uscita', name], check=True, stdout=subprocess.DEVNULL)
    doc, istr = chip4.converti(*chip4.leggi_v2(name))
    with open(text) as o, open(fw, 'rb') as b:
        return doc, istr, fnx.leggi_testo(o.read()), b.read()


class Bench:
    """the bench of phase 1 seen by the library, and the interpreter beside it"""

    def __init__(self, f, firmware, info):
        import interprete
        from banco_pico import BancoPico
        self.f, self.b, self.it = f, BancoPico(firmware), interprete.Interprete(f)
        self.places_in = [(x['name'], x['place'], lib.words(x['w'])) for x in info if x['scope'] == lib.INPUT]
        self.places_out = [(x['name'], x['place'], lib.words(x['w'])) for x in info if x['scope'] == lib.OUTPUT]
        self.wanted, self.done, self.error, self.next = {}, None, None, 0
        self.F = (lib.F_GROUP(self.guarded(self.inputs)), lib.F_BENCH_OUTPUTS(self.guarded(self.outputs)))
        self.struct = lib.Bench(x=None, inputs=self.F[0], outputs=self.F[1], reactive=1)

    def guarded(self, fn):
        def g(_x, *a):
            try:
                fn(*a)
                return 0
            except BaseException as e:                          # noqa: BLE001  (an exception does not cross C)
                self.error = self.error or repr(e)
                return 1
        return g

    def inputs(self, k, val):
        v = self.b.ingressi(k)
        for n, p, w in self.places_in:
            for i in range(w):
                val[p + i] = v[n] >> 32 * i & 0xffffffff
        self.it.imposta(v)
        self.wanted[k] = self.it.valuta()
        self.it.fronte()

    def outputs(self, k, val):
        o = {n: sum(val[p + i] << 32 * i for i in range(w)) for n, p, w in self.places_out}
        assert k == self.next, f'outputs of cycle {k}, not {self.next}'
        self.next += 1
        assert o == self.wanted.pop(k), f'cycle {k}: outputs different from the interpreter'
        if not self.b.finito:
            self.b.osserva(k, o)
            if self.b.finito:
                self.done = k + 1


def same_names(rt, f):
    want = {(lib.STATE, d['nome']): (d['larghezza'], 1) for d in f.regs.values()}
    want |= {(lib.STATE, d['nome']): (d['larghezza'], d['profondita']) for d in f.mems.values()}
    want |= {(lib.INPUT, n): (w, 1) for _i, n, w in f.ingressi} | {(lib.OUTPUT, n): (f.larghezza(v), 1) for n, v in f.uscite}
    got = {(x['scope'], x['name']): (x['w'], x['entries']) for x in rt.info}
    assert got == want, sorted(set(got.items()) ^ set(want.items()))[:5]
    return len(got)


def same_state(rt, f, it):
    for i, d in f.regs.items():
        assert (v := rt.read(lib.STATE, d['nome'])) == it.R[i], f'cycle {rt.cycle()}: {d["nome"]} is {v:#x}, not {it.R[i]:#x}'
    for i, d in f.mems.items():
        assert rt.read(lib.STATE, d['nome'], 0, d['profondita']) == list(it.M[i]), f'cycle {rt.cycle()}: memory {d["nome"]}'


def run(rt, f, firmware, cycles, piece=20000, say=False):
    """the firmware until it ends, or `cycles`; state by name after each piece"""
    b, t0, looks = Bench(f, firmware, rt.info), time.time(), 0
    while rt.cycle() < cycles and b.done is None:
        n = min(piece, cycles - rt.cycle())
        code, done, *_ = rt.run(n, 0, b.struct)
        assert not b.error, b.error
        assert (code, done) == (0, n), (code, done, lib.L.fnxrt_error(rt.r))
        same_state(rt, f, b.it)
        looks += 1
        if say and looks % 5 == 0:
            print(f'  {rt.cycle()} cycles, {time.time() - t0:.0f} s', flush=True)
    return dict(text=b.b.testo, end=b.b.fine, cycles=b.done), looks, time.time() - t0


def main():
    import loader
    import runs
    a = argparse.ArgumentParser()
    a.add_argument('--cycles', type=int)
    a.add_argument('--cl', action='store_true')
    a = a.parse_args()
    a.cycles = a.cycles or (3000 if a.cl else 700000)
    doc, istr, f, firmware = build()
    assert loader.compare('PicoRV32', doc, istr, loader.sizes_of(doc, {})) == 'good'
    print('loader: the same image as the Python one')
    p = chip.Program('PicoRV32', doc, istr, {})
    if a.cl:
        import cl
        sizes = cl.sizes_of(p.car)
        print('on the CL with', ' '.join(f'{k}={v}' for k, v in sizes.items()), flush=True)
        m = cl.Machine(random.Random(5), 1, sizes, wait_ns=1000000000)
        m.cl.bench_pace(m.b, 40)
    else:
        m = runs.Machine(random.Random(5), 1, p.sizes(), 1000000000)
        runs.SO.model_pace(m.m, 3, 30, 1)
    name = os.path.join(WORK, 'v4')
    p.write(name)
    rt = lib.Rt(name, m.backend)
    m.program(p)
    rt.load()
    print(f'names: {same_names(rt, f)}, with their widths and depths, as in the FNX-IR')
    got, looks, t = run(rt, f, firmware, a.cycles, 50 if a.cl else 20000, say=True)
    print(f'{rt.cycle()} cycles in {t:.0f} s: outputs equal to the interpreter at each one, {looks} looks at the whole state; firmware {got}')
    if a.cl:
        m.check()
    rt.close()
    m.close()
    if a.cycles > EXPECTED['cycles']:
        assert got == EXPECTED, f'known values: {EXPECTED}'
    print('RIGHT')


if __name__ == '__main__':
    main()
