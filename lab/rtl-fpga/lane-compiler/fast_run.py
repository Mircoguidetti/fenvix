"""Runs a finished program fast: the instruction words become C, one block per cycle, and the C runs one Vcycle per call.

The contract checks (K6 and K9 above all) have already refused programs that read or write a register while a write is on its way, so an
effect can be applied at its issue cycle. Inside a cycle, first every read of every core and slot, then every write: who reads a register in the
cycle in which another instruction rewrites it must see the old value.

    m = Machine(p)                      # p: `modello_v5.Programma`, or the v4 one
    out = m.vcycle({'reset': 1})        # {output: value}
    m.register('pc'); m.memory('ram'); m.load(registers, memories)
"""
import ctypes
import os
import subprocess
import tempfile

import numpy as np

import paths  # noqa: F401

NORMAL, LANE = 2048, 4096               # registers of a normal core and of the lane
WRITERS = {'ADD', 'ADDC', 'SUB', 'SUBB'}
CARRY = {'ADDC': 'c', 'SUBB': 'c', 'GETC': 'a'}
HEAD = '''#include <stdint.h>
typedef uint16_t u; typedef uint32_t w; typedef uint8_t b;
static inline u lut(u t, u a, u b_, u c, u d) {
    u r = 0;
    for (int i = 0; i < 16; i++) r |= (u)((t >> ((a >> i & 1) | (b_ >> i & 1) << 1 | (c >> i & 1) << 2 | (d >> i & 1) << 3) & 1) << i);
    return r;
}
'''


def _expression(op, v, x, carry, table):
    """C text of (value, carry or None); x[f]: C text of the operand f"""
    a, b, c, d = (x.get(f) for f in 'abcd')
    if op in ('ADD', 'ADDC'):
        return f'(w){a} + {b}' + (f' + {carry}' if op == 'ADDC' else '')
    if op in ('SUB', 'SUBB'):
        return f'(w){a} - {b}' + (f' - {carry}' if op == 'SUBB' else '')
    if op == 'SET':
        return str(v['v'])
    if op == 'LUT':
        return f'lut({table[v["f"]]}, {a}, {b}, {c}, {d})'
    return {'GETC': lambda: carry, 'MUL': lambda: f'(w){a} * {b}', 'MULH': lambda: f'(w){a} * {b} >> 16', 'AND': lambda: f'{a} & {b}',
            'OR': lambda: f'{a} | {b}', 'XOR': lambda: f'{a} ^ {b}', 'SHL': lambda: f'(w){a} << {v["k"]}', 'SHR': lambda: f'{a} >> {v["k"]}',
            'SRA': lambda: f'(int16_t){a} >> {v["k"]}', 'FSHR': lambda: f'((w){b} << 16 | {a}) >> {v["k"]}',
            'SLICE': lambda: f'{a} >> {v["lo"]} & {(1 << v["w"]) - 1}', 'SEQ': lambda: f'{a} == {b}', 'SLTU': lambda: f'{a} < {b}',
            'SLTS': lambda: f'(int16_t){a} < (int16_t){b}', 'MUX': lambda: f'{c} & 1 ? {a} : {b}'}[op]()


class Machine:
    def __init__(self, p, optimize='-O1'):
        """`optimize`: for the C compiler; `-O0` is right for a few Vcycles, because it builds a long program much sooner"""
        assert p.F == 1 and p.voli == 1, 'one FPGA, one Vcycle at a time'
        self.p, self.lane = p, p.NX * p.NY
        lane = p.corsie.get(0) if hasattr(p, 'corsie') else None
        self.cores = sorted(c for _f, c in p.core)
        self.register_at = lambda c, r: c * NORMAL + r
        self.memory_at = {c: i * p.W for i, c in enumerate(sorted({x['core'] for x in p.memorie.values()}))}
        self.input_at = {}                                  # (input, word) -> cassette places in one array
        self.slot_of = {}                                   # (output, word) -> slot
        places = {}
        for x in p.lotti:
            for v in x['voci']:
                if x['tipo'] == 'ingresso':
                    for c, q in v['posti']:
                        places[c, q] = len(places)
                        self.input_at.setdefault(tuple(v['ingresso']), []).append(places[c, q])
                else:
                    self.slot_of[tuple(v['uscita'])] = v['casella']
        self.program = self.listing(p)
        tables = {c: p.core[0, c]['tabella'] for c in self.cores}
        if lane:
            tables[self.lane] = lane['tabella']
        self.V = np.zeros(self.lane * NORMAL + LANE, dtype=np.uint16)
        self.C = np.zeros(len(self.V), dtype=np.uint8)
        self.M = np.zeros(max(1, len(self.memory_at)) * p.W, dtype=np.uint16)
        self.K = np.zeros(max(1, len(places)), dtype=np.uint16)
        self.X = np.zeros(max(self.slot_of.values(), default=0) + 1, dtype=np.uint16)
        self.carries = np.zeros(2, dtype=np.uint64)         # carry = 1 read by a normal core, by the lane
        self._run = self._build(tables, places, optimize)
        self._pointers = [a.ctypes.data_as(ctypes.c_void_p) for a in (self.V, self.C, self.M, self.K, self.X, self.carries)]
        for (_f, c), k in p.core.items():
            for r, v in k['init']:
                self.V[self.register_at(c, r)] = v
        for r, v in lane['init'] if lane else ():
            self.V[self.register_at(self.lane, r)] = v

    @staticmethod
    def listing(p):
        """[(cycle, core, instruction, fields)] in order of cycle, lane included"""
        lane = p.NX * p.NY if getattr(p, 'corsie', None) else None
        out = [(t, c, name, v) for (_f, c), by_cycle in p.prog.items() if c != lane for t, (name, v) in by_cycle.items()]
        if lane is not None:
            out += [(t, lane, name, v) for t, items in p.veloci[0].items() for _s, name, v in items]
        return sorted(out, key=lambda x: x[:2])

    def _build(self, tables, places, optimize):
        text, i = [HEAD, 'void run(u *restrict V, b *restrict C, u *restrict M, const u *restrict K, u *restrict X, uint64_t *restrict N) {'], 0
        at = self.register_at
        while i < len(self.program):
            t, reads, writes = self.program[i][0], [], []
            while i < len(self.program) and self.program[i][0] == t:
                _t, c, op, v = self.program[i]
                x = {f: f'V[{at(c, v[f])}]' for f in 'abcd' if f in v}
                carry = f'C[{at(c, v[CARRY[op]])}]' if op in CARRY else None
                n = f't{i}'
                if op == 'LST':
                    reads.append(f'w {n} = {v["base"]}u + {x["a"]}; u {n}d = {x["b"]}; b {n}e = {x["c"]} & 1;')
                    writes.append(f'if ({n}e) M[{self.memory_at[c]} + {n}] = {n}d;')
                elif op == 'XSEND':
                    writes.append(f'X[{v["slot"]}] = {n};')
                    reads.append(f'u {n} = {x["a"]};')
                else:
                    if op == 'LLD':
                        reads.append(f'u {n} = M[{self.memory_at[c]} + {v["base"]} + {x["a"]}];')
                    elif op == 'XRCV':
                        reads.append(f'u {n} = K[{places[c, v["posto"]]}];')
                    elif op == 'SEND':
                        reads.append(f'u {n} = {x["a"]};')
                    else:
                        reads.append(f'w {n} = {_expression(op, v, x, carry, tables[c])};')
                        if carry:
                            reads.append(f'N[{int(c == self.lane)}] += {carry};')
                    q = at(v['core'] if op == 'SEND' else c, v['rd'])
                    writes.append(f'V[{q}] = {n}; C[{q}] = {f"{n} >> 16 & 1" if op in WRITERS else 0};')
                i += 1
            text.append('{ ' + ' '.join(reads + writes) + ' }')
        text.append('}')
        with tempfile.TemporaryDirectory() as d:            # once loaded, the library does not need its file any more
            with open(os.path.join(d, 'run.c'), 'w', encoding='utf-8') as f:
                f.write('\n'.join(text))
            subprocess.run(['gcc', optimize, '-shared', '-fPIC', '-o', os.path.join(d, 'run.so'), os.path.join(d, 'run.c')], check=True)
            run = ctypes.CDLL(os.path.join(d, 'run.so')).run
        run.argtypes, run.restype = [ctypes.c_void_p] * 6, None
        return run

    # ---- one Vcycle
    def vcycle(self, inputs):
        for (name, j), at in self.input_at.items():
            self.K[at] = inputs[name] >> 16 * j & 0xFFFF
        self._run(*self._pointers)
        out, X = dict.fromkeys(self.p.uscite, 0), self.X.tolist()
        for (name, j), s in self.slot_of.items():
            out[name] |= X[s] << 16 * j
        return out

    # ---- state by name
    def _value(self, places):
        return sum(int(self.V[self.register_at(c, r)]) << 16 * j for j, (_f, c, r) in enumerate(places))

    def register(self, name):
        x = self.p.registri[name]
        v = self._value(x['padrone'])
        for copy in x['copie']:
            if self._value(copy) != v:
                raise AssertionError(f'{name}: a copy is different from its master')
        return v

    def output(self, name):
        return self._value(self.p.uscite[name]['parole'])

    def _memory(self, name):
        x = self.p.memorie[name]
        first = self.memory_at[x['core']] + x['base']
        return self.M[first:first + x['parole_per_voce'] * x['profondita']].reshape(x['profondita'], x['parole_per_voce'])

    def memory(self, name):
        words = self._memory(name).tolist()
        return [sum(v << 16 * j for j, v in enumerate(entry)) for entry in words]

    def load(self, registers, memories):
        """the whole state: with a register missing, one computed from another or from a memory could stay as it was"""
        missing = sorted(set(self.p.registri) - set(registers))
        if missing:
            raise ValueError(f'load: registers missing: {missing[:5]}')
        for name, v in registers.items():
            x = self.p.registri[name]
            for places in (x['padrone'], *x['copie']):
                for j, (_f, c, r) in enumerate(places):
                    self.V[self.register_at(c, r)] = v >> 16 * j & 0xFFFF
        for name, entries in memories.items():
            m = self._memory(name)
            for i, v in enumerate(entries):
                m[i] = [v >> 16 * j & 0xFFFF for j in range(m.shape[1])]
