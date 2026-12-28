"""Runs a finished program for F FPGAs fast, from its files: a table of instructions and a small C loop, no code made for the program.

    m = Machine(doc, words, data)       # or Machine.from_files(NAME)
    out = m.vcycle({'reset': 1})        # {output: value}
    m.registers(); m.memories(); m.set_register('pc', 4)

It trusts the checks of the contract: no register is read or written while a write to it is on its way, and every word of the other FPGAs is there
when it is read. So the FPGAs run one after the other, each for a whole Vcycle, an effect is there at its issue cycle, and the words of state
go from the slots to the cassettes between two Vcycles. Inside a cycle, first every read, then every write.
"""
import ctypes
import hashlib
import json
import os
import subprocess
import tempfile

import numpy as np

import lane
from lane import paths

NORMAL, LANE = 2048, 4096                                   # registers of a normal core and of the lane
OPS = ('ADD', 'ADDC', 'SUB', 'SUBB', 'GETC', 'MUL', 'MULH', 'AND', 'OR', 'XOR', 'SHL', 'SHR', 'SRA', 'FSHR', 'SLICE', 'SEQ', 'SLTU', 'SLTS', 'MUX', 'LUT', 'SET',
       'SEND', 'LLD', 'LST', 'XRCV', 'XSEND')
NUMBER = {n: i for i, n in enumerate(OPS)}
ROW = 9                                                     # cycle, op, a, b, c, d, destination, two constants
SOURCE = '''#include <stdint.h>
#include <stdlib.h>
typedef uint16_t u; typedef uint32_t w;
enum {%s};
static u lut(u t, u a, u b, u c, u d) {
    u r = 0;
    for (int i = 0; i < 16; i++) r |= (u)((t >> ((a >> i & 1) | (b >> i & 1) << 1 | (c >> i & 1) << 2 | (d >> i & 1) << 3) & 1) << i);
    return r;
}
int run(const int32_t *I, long n, u *V, uint8_t *C, u *M, const u *K, u *X, const u *T) {
    long most = 0, i, j;
    for (i = 0; i < n; i = j) { for (j = i; j < n && I[9 * j] == I[9 * i]; j++); if (j - i > most) most = j - i; }
    w *value = malloc((most + 1) * sizeof *value), *extra = malloc((most + 1) * sizeof *extra);
    if (!value || !extra) return 1;
    for (i = 0; i < n; i = j) {
        for (j = i; j < n && I[9 * j] == I[9 * i]; j++) {
            const int32_t *q = I + 9 * j; w a = q[2] < 0 ? 0 : V[q[2]], b = q[3] < 0 ? 0 : V[q[3]], c = q[4] < 0 ? 0 : V[q[4]], r = 0, e = 0; int k = q[7];
            switch (q[1]) {
            case ADD: r = a + b; e = r >> 16 & 1; break;
            case ADDC: r = a + b + C[q[4]]; e = r >> 16 & 1; break;
            case SUB: r = a - b; e = r >> 16 & 1; break;
            case SUBB: r = a - b - C[q[4]]; e = r >> 16 & 1; break;
            case GETC: r = C[q[2]]; break;
            case MUL: r = a * b; break;
            case MULH: r = a * b >> 16; break;
            case AND: r = a & b; break;
            case OR: r = a | b; break;
            case XOR: r = a ^ b; break;
            case SHL: r = a << k; break;
            case SHR: r = a >> k; break;
            case SRA: r = (w)((int16_t)a >> k); break;
            case FSHR: r = (b << 16 | a) >> k; break;
            case SLICE: r = a >> k & ((1u << q[8]) - 1); break;
            case SEQ: r = a == b; break;
            case SLTU: r = a < b; break;
            case SLTS: r = (int16_t)a < (int16_t)b; break;
            case MUX: r = c & 1 ? a : b; break;
            case LUT: r = lut(T[k], a, b, c, V[q[5]]); break;
            case SET: r = k; break;
            case SEND: case XSEND: r = a; break;
            case LLD: r = M[k + a]; break;
            case LST: r = b; e = c & 1; extra[j - i] = k + a; break;
            case XRCV: r = K[k]; break;
            }
            value[j - i] = (r & 0xFFFF) | e << 16;
        }
        for (long x = i; x < j; x++) {
            const int32_t *q = I + 9 * x; w v = value[x - i];
            if (q[1] == LST) { if (v >> 16) M[extra[x - i]] = v; }
            else if (q[1] == XSEND) X[q[6]] = v;
            else { V[q[6]] = v; C[q[6]] = v >> 16; }
        }
    }
    free(value); free(extra); return 0;
}
''' % ', '.join(OPS)
_built = []


def _library():
    if not _built:
        with tempfile.TemporaryDirectory() as d:            # once loaded, the library does not need its file any more
            with open(os.path.join(d, 'run.c'), 'w', encoding='utf-8') as f:
                f.write(SOURCE)
            subprocess.run(['gcc', '-O2', '-shared', '-fPIC', '-o', os.path.join(d, 'run.so'), os.path.join(d, 'run.c')], check=True)
            run = ctypes.CDLL(os.path.join(d, 'run.so')).run
        run.argtypes, run.restype = [ctypes.c_void_p, ctypes.c_long] + [ctypes.c_void_p] * 6, ctypes.c_int
        _built.append(run)
    return _built[0]


class Machine:
    def __init__(self, doc, words, data=b''):
        assert doc['voli'] == 1, 'one Vcycle at a time'
        self.doc, self.run = doc, _library()
        self.lane, F, W = doc['NX'] * doc['NY'], doc['F'], doc['W']
        cores = {(k['fpga'], k['core']): k for k in [*doc['core'], *({**x, 'core': self.lane} for x in doc.get('corsie', ()))]}
        base = {}
        for at in sorted(cores):
            base[at] = base.get('end', 0)
            base['end'] = base[at] + (LANE if at[1] == self.lane else NORMAL)
        end = base.get('end', 0)                            # no core: a chip of which only the names of the inputs are left
        self.at = lambda f, c, r: base[f, c] + r
        self.memory_at = {at: i * W for i, at in enumerate(sorted({(x['fpga'], x['core']) for x in doc['memorie'].values()}))}
        self.V, self.C = np.zeros(end, np.uint16), np.zeros(end, np.uint8)
        self.M, tables, table_at = np.zeros(max(1, len(self.memory_at)) * W, np.uint16), [], {}
        for at, k in cores.items():
            table_at[at] = len(tables)
            tables += k['tabella']
            for r, v in k['init']:
                self.V[base[at] + r] = v
        self.tables = np.array(tables or [0], np.uint16)
        self.inputs, self.outputs, places, slots, moves = [], [], {}, {}, []
        for b in doc['lotti']:
            for v in b['voci']:
                for c, q in v.get('posti', ()):
                    places[b['a'], c, q] = len(places)
                if 'casella' in v:
                    slots.setdefault((b['da'], v['casella']), len(slots))
                if b['tipo'] == 'ingresso':
                    self.inputs += [(*v['ingresso'], places[b['a'], c, q]) for c, q in v['posti']]
                elif b['tipo'] == 'uscita':
                    self.outputs.append((*v['uscita'], slots[b['da'], v['casella']]))
                else:
                    moves += [(places[b['a'], c, q], slots[b['da'], v['casella']]) for c, q in v['posti']]
        self.K, self.X = np.zeros(max(1, len(places)), np.uint16), np.zeros(max(1, len(slots)), np.uint16)
        self.to, self.of = (np.array([m[i] for m in moves], np.int64) for i in (0, 1))
        for (f, c), k in cores.items():
            for q, v in k.get('cassetta', ()):
                self.K[places[f, c, q]] = v
        self.programs = [self._table([(at, ws) for at, ws in words.items() if at[0] == f], [x for x in doc.get('corsie', ()) if x['fpga'] == f], data,
                                     base, table_at, places, slots) for f in range(F)]
        self._names()

    def _table(self, words, lanes, data, base, table_at, places, slots):
        """the instructions of one FPGA in order of cycle, one row each"""
        out = []

        def stream(f, c, decoded):
            t, first = 0, base[f, c]
            for op, v in decoded:
                if op == 'NOP':
                    t += v['n']
                    continue
                a, b, carry, d = (first + v[x] if x in v else -1 for x in 'abcd')
                k, more = v.get('k', v.get('lo', v.get('v', 0))), v.get('w', 0)
                to = first + v['rd'] if 'rd' in v else -1
                if op == 'SEND':
                    to = base[f, v['core']] + v['rd']
                elif op == 'XSEND':
                    to = slots[f, v['slot']]
                elif op == 'XRCV':
                    k = places[f, c, v['posto']]
                elif op == 'LUT':
                    k = table_at[f, c] + v['f']
                elif op in ('LLD', 'LST'):
                    k = self.memory_at[f, c] + v['base']
                out.append((t, NUMBER[op], a, b, carry, d, to, k, more))
                t += 1
        for (f, c), ws in words:
            stream(f, c, (paths.ISA.decodifica(paths.TABLE4, w) for w in ws))
        for x in lanes:
            for first, n in x['posti']:
                stream(x['fpga'], self.lane, (paths.LANE_ISA.decodifica(paths.LANE_TABLE, int.from_bytes(data[16 * i:16 * i + 16], 'little')) for i in range(first, first + n)))
        rows = np.array(out, np.int32).reshape(-1, ROW)
        return np.ascontiguousarray(rows[np.argsort(rows[:, 0], kind='stable')])

    def _names(self):
        """{register: [indexes in V of its words]}, first the master, then the copies"""
        self.places = {n: [[self.at(*q) for q in p] for p in (x['padrone'], *x['copie'])] for n, x in self.doc['registri'].items()}

    @classmethod
    def from_files(cls, name):
        with open(name + '.fnxp.json', encoding='utf-8') as f:
            doc = json.load(f)

        def file(suffix, digest):
            with open(name + suffix, 'rb') as f:
                content = f.read()
            if hashlib.sha256(content).hexdigest() != digest:
                raise ValueError(f'{name}{suffix} is not the file that {name}.fnxp.json was written with')
            return content
        flat = np.frombuffer(file('.fnxp.bin', doc['bin_sha256']), '<u8')
        words = {(k['fpga'], k['core']): flat[k['inizio']:k['inizio'] + k['lunghezza']].tolist() for k in doc['core']}
        return cls(doc, words, file('.fnxc.bin', doc['corsia_sha256']) if doc['isa'] % 100 == 5 else b'')

    def vcycle(self, inputs):
        for name, j, q in self.inputs:
            self.K[q] = inputs[name] >> 16 * j & 0xFFFF
        rest = [x.ctypes.data for x in (self.V, self.C, self.M, self.K, self.X, self.tables)]
        for p in self.programs:
            if self.run(p.ctypes.data, len(p), *rest):
                raise MemoryError
        self.K[self.to] = self.X[self.of]
        out, X = dict.fromkeys(self.doc['uscite'], 0), self.X.tolist()
        for name, j, s in self.outputs:
            out[name] |= X[s] << 16 * j
        return out

    def registers(self):
        V, out = self.V.tolist(), {}
        for n, copies in self.places.items():
            master, *others = ([V[i] for i in p] for p in copies)
            if any(x != master for x in others):
                raise AssertionError(f'{n}: a copy is different from its master')
            out[n] = sum(v << 16 * j for j, v in enumerate(master))
        return out

    def memories(self):
        out = {}
        for n, x in self.doc['memorie'].items():
            first, k = self.memory_at[x['fpga'], x['core']] + x['base'], x['parole_per_voce']
            m = self.M[first:first + k * x['profondita']].tolist()
            out[n] = [sum(v << 16 * j for j, v in enumerate(m[i:i + k])) for i in range(0, len(m), k)]
        return out

    def set_register(self, name, value):
        """in all its copies, and in the cassettes of the FPGAs that read it"""
        for p in self.places[name]:
            for j, i in enumerate(p):
                self.V[i], self.C[i] = value >> 16 * j & 0xFFFF, 0
        for j, q in self._cassettes().get(name, ()):
            self.K[q] = value >> 16 * j & 0xFFFF

    def _cassettes(self):
        if not hasattr(self, 'cassettes'):
            self.cassettes, at = {}, 0
            for b in self.doc['lotti']:
                for v in b['voci']:
                    for _place in v.get('posti', ()):       # numbered in this same order
                        if b['tipo'] == 'stato':
                            self.cassettes.setdefault(v['stato'][0], []).append((v['stato'][1], at))
                        at += 1
        return self.cassettes
