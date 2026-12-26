"""One family of programs for the drills, and what they compute, written twice: as instructions for the cores and as a few lines of numpy.
drills_test.py compares the two with the C++ model of the core.

Each FPGA f has `words` registers x_f. In Vcycle k
    x_f(k) = x_f(k-1) + the x_g(k-1) of every other g + in_f(k)      (16 bits)
it sends x_f(k) to every other FPGA (a state lot), x_f(k)[:outs] + 7919 to the host in each of its `outputs` output lots (plus the number of the lot), and takes in_f(k) from the host.
With `stop` (a power of 2), FPGA 0 sends to everybody a stop word that is 1 in the Vcycles with count % stop == 0.
`only_in`: the FPGAs that only take an input and send nothing (nothing to collect)."""
import numpy as np

import board
import shape

prove4 = board.real_cores.prove4
R, TEMP, SUM, OUT, ADDEND = 20, 200, 800, 1300, 7919


class Program:
    def __init__(self, conf, F=3, words=3, inputs=2, outs=2, outputs=1, Q=2, stop=0, state=True, only_in=(), slack=0, deadline=2, one_core_input=False, still=False):
        self.conf, self.F, self.words, self.inputs, self.outs, self.outputs, self.Q, self.stop, self.state, self.only_in = conf, F, words, inputs, outs, outputs, Q, stop, state, tuple(only_in)
        self.still, self.one_core_input = still, one_core_input
        L_, nc = conf['L'], conf['NX'] * conf['NY']
        code, lots, regs, inp, outp = {}, [], {}, {}, {}
        top = -(-words // nc)
        self.first = lambda f: np.array([(1000 * f + 37 * q + 1) & 0xFFFF for q in range(words)], np.uint16)
        others = {f: [g for g in range(F) if g != f and g not in only_in] if state else [] for f in range(F)}
        boxes, init, ends = {}, {}, []
        for f in range(F):
            for c in range(nc):
                code[f, c], init[f, c], boxes[f, c] = [], [[1, ADDEND], [2, 1]], []
            x0 = self.first(f)
            for q in range(words):
                init[f, q % nc].append([R + q // nc, int(x0[q])])
                regs[f'x{f}_{q}'] = dict(w=16, padrone=[[f, q % nc, R + q // nc]], copie=[])
            blocks = len(others[f]) + (inputs > 0)
            wide = max(top, -(-inputs // nc))
            t1 = deadline + blocks * wide + L_
            step, adds = max(wide, L_), {}
            for i, g in enumerate(others[f]):
                for q in range(words):
                    c, k = q % nc, q // nc
                    code[f, c] += [(deadline + i * wide + k, 'XRCV', dict(rd=TEMP + i * wide + k, posto=i * wide + k))]
                    adds.setdefault(q, []).append(i)
                    boxes[f, c].append([i * wide + k, int(self.first(g)[q])])
            i = len(others[f])
            for q in range(inputs):
                c, k = q % nc, q // nc
                code[f, c] += [(deadline + i * wide + k, 'XRCV', dict(rd=TEMP + i * wide + k, posto=i * wide + k))]
                if q < words:
                    adds.setdefault(q, []).append(i)
            for q, those in adds.items():                              # a register of the state is written once: the sums on the way are elsewhere
                c, k = q % nc, q // nc
                for i in those:
                    before = [z for z in those if z < i]
                    code[f, c] += [(t1 + i * step + k, 'ADD', dict(rd=R + k if i == those[-1] else SUM + i * wide + k, a=SUM + before[-1] * wide + k if before else R + k, b=TEMP + i * wide + k))]
            t2 = t1 + blocks * step + L_
            sends = f not in only_in
            t = t2
            for o in range(outputs if sends else 0):
                for q in range(outs):
                    c, k = q % nc, q // nc
                    code[f, c] += [(t + k, 'ADD', dict(rd=OUT + o * top + k, a=R + k, b=1 if o == 0 else 100 + o))]
                t += max(1, top)
            for c in range(nc):
                init[f, c] += [[100 + o, ADDEND + o] for o in range(1, outputs)]
            t += L_
            if sends and state:
                for q in range(words):
                    code[f, q % nc].append((t + q // nc, 'XSEND', dict(slot=10000 * f + q, a=R + q // nc)))
                t += top
            for o in range(outputs if sends else 0):
                for q in range(outs):
                    code[f, q % nc].append((t + q // nc, 'XSEND', dict(slot=10000 * f + 1000 * (o + 5) + q, a=OUT + o * top + q // nc)))
                    outp.setdefault(f'o{f}_{o}', dict(w=16 * outs, parole=[[f, z % nc, OUT + o * top + z // nc] for z in range(outs)]))
                t += max(1, -(-outs // nc))
            if stop and f == 0:                                        # core 1: nobody else uses its registers 10-13
                bits = stop.bit_length() - 1
                assert stop == 1 << bits, 'stop: a power of two'
                code[0, nc - 1] += [(0, 'ADD', dict(rd=10, a=10, b=2)), (L_, 'SLICE', dict(rd=12, a=10, lo=0, w=bits))]
                t = max(t, 2 * L_ + 1)
                code[0, nc - 1] += [(t, 'SEQ', dict(rd=13, a=12, b=3)), (t + L_, 'XSEND', dict(slot=9999, a=13))]
                init[0, nc - 1] += [[10, 0], [3, 0]]
                regs['count'] = dict(w=16, padrone=[[0, nc - 1, 10]], copie=[])
                t += L_ + 1
            ends.append(t)
        self.V = V = max(ends) + L_ + 2 + slack
        for f in range(F):                                            # every core counts, with the last instruction that the contract allows
            for c in range(nc):
                if all(t != V - L_ for t, *_ in code[f, c]):
                    code[f, c].append((V - L_, 'ADD', dict(rd=11, a=11, b=2)))
                    init[f, c].append([11, 0])
                    regs[f'n{f}_{c}'] = dict(w=16, padrone=[[f, c, 11]], copie=[])
        for f in range(F):
            wide = max(top, -(-inputs // nc))
            for g in range(F):
                if f in others[g]:
                    i = others[g].index(f)
                    lots.append(dict(tipo='stato', da=f, a=g, scadenza=deadline, voci=[dict(casella=10000 * f + q, stato=[f'x{f}_{q}', 0], posti=[[q % nc, i * wide + q // nc]]) for q in range(words)]))
            if inputs:
                inp[f'i{f}'] = dict(w=16 * inputs)
                lots.append(dict(tipo='ingresso', da='host', a=f, scadenza=deadline, voci=[dict(ingresso=[f'i{f}', q], posti=[[q % nc, len(others[f]) * wide + q // nc]]) for q in range(inputs)]))
            for o in range(outputs if f not in only_in else 0):
                lots.append(dict(tipo='uscita', da=f, a='host', voci=[dict(casella=10000 * f + 1000 * (o + 5) + q, uscita=[f'o{f}_{o}', q]) for q in range(outs)]))
        if stop:
            lots += [dict(tipo='fermata', da=0, a=a, voci=[dict(casella=9999)]) for a in (*range(F), 'host')]
        for fc, ii in code.items():
            assert len({t for t, *_ in ii}) == len(ii), f'{fc}: two instructions in one cycle'
        self.doc, self.code = prove4.a_mano(dict(NX=conf['NX'], NY=conf['NY'], L=L_), code, lots, F=F, Q=Q, vcpl=V, registri=regs, cassetta=boxes, ingr=inp, uscite=outp)
        for x in self.doc['core']:
            x['init'] = init[x['fpga'], x['core']]
        self.others = others
        self.car = board.C4.Caricatore(self.doc, self.code, shape.LIM)
        self.lots = [dict(type=x['tipo'], frm=board.HOST if x['da'] == 'host' else x['da'], to=board.HOST if x['a'] == 'host' else x['a'], at_to=self.car.locale_a.get(i, i), at_from=self.car.locale_da.get(i, i),
                          entries=len(x['voci'])) for i, x in enumerate(self.car.p.lotti)]
        self.lines = [(x['entries'] + 31) // 32 for x in self.lots]
        numbers = {}
        for x in self.lots:
            x['output'] = numbers.setdefault(x['frm'], 0) if x['type'] == 'uscita' else 0
            if x['type'] == 'uscita':
                numbers[x['frm']] += 1

    # ------------------------------------------------------------------ what it computes
    def input(self, f, k):
        k = 0 if self.still else k
        return ((np.arange(self.inputs, dtype=np.int64) * 31 + 977 * k + 13 * f + 5) * 40503 >> 3).astype(np.uint16)

    def values(self, start=0):
        """yields, Vcycle after Vcycle, ({f: x_f(k)}, stop word)"""
        x, k = {f: self.first(f) for f in range(self.F)}, 0
        while True:
            new = {}
            for f in range(self.F):
                s = x[f].copy()
                for g in self.others[f]:
                    s = s + x[g]
                n = min(self.inputs, self.words)
                if n:
                    s[:n] = s[:n] + self.input(f, k)[:n]
                new[f] = s
            x, k = new, k + 1
            yield x, int(bool(self.stop) and k % self.stop == 0)

    def lot_words(self, i, k, x, word):
        o = self.lots[i]
        if o['type'] == 'ingresso':
            return self.input(o['to'], k)
        if o['type'] == 'stato':
            return x[o['frm']]
        if o['type'] == 'fermata':
            return np.array([word], np.uint16)
        return (x[o['frm']][:self.outs].astype(np.int64) + ADDEND + o['output']).astype(np.uint16)
