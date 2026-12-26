"""Programs that keep the lane full: 8 slots and 8 ports busy at almost every cycle, an XSEND at every cycle, reads in the first useful cycle (the value taken
on its way to the bank), registers written again in the cycle of their last read. One FPGA; the values say nothing about a chip.

    doc, (words, data), counts = dense5.generate(seed, NX, NY, L, Lf, Sc)         arguments of modello_v5.Programma: (doc, words, data)"""
import collections
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import loader5  # noqa: E402

V5, K, MV = loader5.V5, loader5.K, loader5.MV
FIELDS = {n: [x for x in 'abcd' if x in f[1] and n not in ('SET',)] for n, f in V5.TAB.items()}
SUMS, CARRY = V5.SOMME, MV.RIPORTO
MATH = ['SET', 'ADD', 'ADDC', 'SUB', 'SUBB', 'GETC', 'MUL', 'MULH', 'AND', 'OR', 'XOR', 'SHL', 'SHR', 'SRA', 'FSHR', 'SLICE', 'SEQ', 'SLTU', 'SLTS', 'MUX',
        'LUT', 'LUT', 'ADD', 'ADDC', 'ADDC', 'SUBB']


class Bank:
    """the registers of a bank of the lane, or of the network half of a core"""

    def __init__(self, r, first, constants, states):
        self.names = r.sample(range(first, first + 256), 256)
        self.constant = [self.names.pop() for _ in range(constants)]
        self.state = [self.names.pop() for _ in range(states)]
        self.free = [(0, x) for x in self.names]                # (from which cycle it may be written, register)
        self.live = {}                                          # register -> [ready, last read, is it a sum]

    def write(self, r, t, ready, a_sum):
        ok = [x for x in self.free if x[0] <= t]
        if not ok:
            return None
        x = max(ok) if r.random() < .5 else r.choice(ok)        # the last one that became free, in the very cycle when it can
        self.free.remove(x)
        self.live[x[1]] = [ready, ready, a_sum]
        return x[1]

    def retire(self, r, t, keep):
        """registers that nobody will read again can be written from the cycle of their last read, or when they have arrived"""
        for x, (ready, last, _s) in list(self.live.items()):
            if x not in keep and ready < t and r.random() < .3:
                del self.live[x]
                self.free.append((max(ready, last), x))


def generate(seed, NX, NY, L, Lf, Sc, cycles=None, full=1.0, xsend=True):
    r = random.Random(f'dense5 {seed}')
    base, cycles = NX * NY, cycles or r.choice([60, 120, 200])
    end = cycles + L + Sc + 2
    banks = [Bank(r, 256 * b, 4, 2 if b >= 8 else 0) for b in range(16)]
    init = [[x, r.choice([0, 1, 0xFFFF, 0x8000, r.getrandbits(16)])] for b in banks for x in b.constant + b.state]
    slots, count = [[] for _ in range(8)], collections.Counter()
    core_ops, core_const = [dict() for _ in range(base)], [[[q, r.getrandbits(16)] for q in range(8)] for _ in range(base)]
    net = [Bank(r, 1792, 0, 0) for _ in range(base)]
    arrivals, outputs, keep = set(), [], set()                  # (core, cycle) of the messages towards the cores; values that go to the host
    regs = {}
    # state: read until the cycle in which it is written again, once, at the end
    rewrite = {b: sorted(r.sample(range(cycles - 12, cycles), 2)) for b in range(8, 16)}
    shared = {}
    for t in range(cycles):
        for j in range(8):                                      # a message for every port in every cycle, from any core that is free
            who = [c for c in range(base) if t not in core_ops[c]]
            if who and r.random() < full:
                c, ready = r.choice(who), t + L + Sc + 1
                rd = banks[j].write(r, t, ready, False)
                if rd is not None:
                    core_ops[c][t] = ('SEND', dict(core=base, rd=rd, a=r.randrange(8)))
                    count['to the lane'] += 1
        shared.clear()
        sender = r.randrange(8) if xsend else None
        for s in r.sample(range(8), 8):
            if r.random() > full:
                continue
            state = [q for q, when in enumerate(rewrite[8 + s]) if when == t]
            name = 'XSEND' if s == sender else r.choice(['SEND', 'SEND', *MATH]) if not state else r.choice(['ADD', 'XOR', 'LUT', 'ADDC'])
            v, used = {}, []

            def read(field, a_sum=False, once=False):
                """a register that has arrived, in a bank whose copy for this field is free, or already gives that register"""
                for _ in range(12):
                    b = r.randrange(16)
                    if (b, field) in shared:
                        x = shared[(b, field)]
                    else:
                        just = [x for x, y in banks[b].live.items() if y[0] == t]
                        some = [x for x, y in banks[b].live.items() if y[0] <= t]
                        x = r.choice(just) if just and r.random() < .7 else r.choice(some) if some and r.random() < .8 else \
                            r.choice(banks[b].constant + [x for q, x in enumerate(banks[b].state) if t <= rewrite[b][q]])
                    info = banks[b].live.get(x)
                    if a_sum and not (info and info[2]) or once and (not info or x in keep):      # a value goes to the host once
                        continue
                    return b, x
                return None
            fields = FIELDS[name]
            for f in fields:
                y = read(f, f == CARRY.get(name), name == 'XSEND')
                if y is None:
                    break
                v[f] = y[1]
                used.append((f, *y))
            if len(used) < len(fields):                         # no sum to read a carry from, or every copy is taken
                count['left out'] += 1
                if not state:
                    continue
                name, v, used = 'SET', {}, []                   # the state is written at every Vcycle
            if name == 'SET':
                v['v'] = r.getrandbits(16)
            if name in ('SHL', 'SHR', 'SRA', 'FSHR'):
                v['k'] = r.randrange(16)
            if name == 'SLICE':
                v['lo'] = r.randrange(16)
                v['w'] = r.randint(1, 16 - v['lo'])
            if name == 'LUT':
                v['f'] = r.randrange(32)
            if name == 'XSEND':
                v['slot'] = len(outputs)
                outputs.append(v['a'])
                keep.add(v['a'])
            elif name == 'SEND':
                to = [c for c in range(base) if (c, t + Lf + Sc) not in arrivals]
                rd = None
                if to:
                    v['core'] = r.choice(to)
                    rd = net[v['core']].write(r, t, t + Lf + Sc + 1, False)
                if rd is None:
                    continue
                v['rd'] = rd
                arrivals.add((v['core'], t + Lf + Sc))
                count['from the lane'] += 1
            elif state:
                v['rd'] = banks[8 + s].state[state[0]]
                regs[f's{s}_{state[0]}'] = v['rd']
            else:
                rd = banks[8 + s].write(r, t, t + Lf, name in SUMS)
                if rd is None:
                    continue
                v['rd'] = rd
            for f, b, x in used:
                shared[(b, f)] = x
                info = banks[b].live.get(x)
                if info:
                    count['just arrived'] += info[0] == t
                    info[1] = max(info[1], t)
            if 'u' in V5.TAB[name][1]:
                v['u'] = 0
            slots[s].append((t, name, v))
            count[name] += 1
        for b in banks:
            b.retire(r, t, keep)
        for b in net:
            b.retire(r, t, ())

    def line(items, nop):
        out, now = [], 0
        for t, w in sorted(items):
            out += [nop(t - now)] if t > now else []
            out.append(w)
            now = t + 1
        return out
    words = {(0, c): line([(t, V5.ISA.codifica(V5.TAB4, n, **dict(v, u=0))) for t, (n, v) in core_ops[c].items()],
                          lambda n: V5.ISA.codifica(V5.TAB4, 'NOP', n=n)) for c in range(base)}
    table = [r.getrandbits(16) for _ in range(32)]
    lanes, data, sha = K.scrivi_corsie([dict(fpga=0, init=init, tabella=table, posti=[
        line([(t, K.codifica(V5.TAB, n, **v)) for t, n, v in x], lambda n: K.codifica(V5.TAB, 'NOP', n=n)) for x in slots])])
    lots, order = [], list(range(len(outputs)))
    r.shuffle(order)
    for q in range(4):
        part = order[q::4]
        if part:
            lots.append(dict(tipo='uscita', da=0, a='host', voci=[dict(casella=i, uscita=[f'o{i}', 0]) for i in part]))
    doc = dict(isa=5, voli=1, F=1, NX=NX, NY=NY, R=2048, Rn=256, Rnd=0, W=64, P=4096, L=L, Lf=Lf, Sc=Sc, Pc=4096, Cp=64, X=1, Q=2, vcpl=end + r.randrange(3),
               corsie=lanes, corsia_sha256=sha, lotti=lots, condizioni=[], memorie={}, ingressi={}, derivati=[], loadable=[],
               core=[dict(fpga=0, core=c, Rd=0, init=core_const[c], tabella=table, cassetta=[]) for c in range(base)],
               registri={n: dict(w=16, padrone=[[0, base, x]], copie=[]) for n, x in regs.items()},
               uscite={f'o{i}': dict(w=16, parole=[[0, base, x]]) for i, x in enumerate(outputs)})
    count['cycles'] = cycles
    return doc, (words, data), count
