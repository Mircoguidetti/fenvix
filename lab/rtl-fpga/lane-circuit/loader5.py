"""Loader for a machine built with the lane (docs/rtl-fpga/lane-circuit/PIANO.md §3.4, contract CORSIA-v4.md §6 and §8).

    loader5.lane(program, sizes)      program: `modello_v5.Programma` (isa 5) or (doc, instructions) of an isa 4 program

It adds to `carica4.Caricatore` what the host writes in the lane, the check of register 21 and the longer pause. The eight lengths are written always, for a
program or an FPGA without a lane too: otherwise the lane would go on with the program of before, and nobody would see an error."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'corsia-v4'))
import modello_v5 as V5  # noqa: E402

C4, K, MV = V5.CARICA, V5.K, V5.MV
SLOTS = 8
CTL_LENGTH = 32                                                 # space 3, 32-39: words of program of a slot
M_LANE = 21                                                     # register of the machine: LF, SC, LPC
SIZES = dict(LANE=1, HR=1, LF=4, SC=4, LPC=4096)


def a_program(slot, word, half):
    return slot << 13 | word << 1 | half


class _Lane:
    """what a machine with the lane needs from any program"""

    def _lane_sizes(self):
        p, lim = self.p, self.lim
        C4.chiede(lim.get('LANE') == 1 and lim.get('HR') == 1, 'loader5: the machine must have a lane and the registers on the host port')
        C4.chiede(p.NX * p.NY <= 2047, 'with a lane at most 2,047 cores: the lane is number NX x NY')
        C4.chiede(p.L <= 255, f'L = {p.L}: register 18 has 8 bits')
        self.lanes = getattr(p, 'corsie', {})
        self.pause = K.pausa_minima(p.NX, p.NY, p.L, lim['LF'], lim['SC'])

    def controlla_misure(self, leggi):
        v = leggi(C4.a_macchina(C4.Z_REG, M_LANE))
        built = dict(LF=v & 255, SC=v >> 8 & 255, LPC=v >> 16 & 0xFFFF)
        C4.chiede(v, 'the machine built has no lane')
        for n in ('LF', 'SC'):
            C4.chiede(built[n] == self.lim[n], f'the machine built has {n} = {built[n]}, the program was made for {self.lim[n]}')
        longest = max((len(x) for c in self.lanes.values() for x in c['posti']), default=0)
        C4.chiede(built['LPC'] >= longest, f'the machine built has {built["LPC"]} words for a slot of the lane, the program needs {longest}')
        if self.lanes:
            self.p.controlla_circuito([v] * self.p.F)
        return dict(super().controlla_misure(leggi), **built)

    def scritture(self, f, corsa=0):
        base, at, lane = self.p.NX * self.p.NY, C4.a_core, self.lanes.get(f)
        slots = lane['posti'] if lane else [[]] * SLOTS
        init = dict(lane['init']) if lane else {}
        out = []
        for s, words in enumerate(slots):
            for i, w in enumerate(words):
                out += [(at(base, C4.SP_PROG, a_program(s, i, 0)), w & (1 << 64) - 1), (at(base, C4.SP_PROG, a_program(s, i, 1)), w >> 64)]
        out += [(at(base, C4.SP_CTL, CTL_LENGTH + s), len(words)) for s, words in enumerate(slots)]
        out += [(at(base, C4.SP_CTL, i), x) for i, x in enumerate(lane['tabella'] if lane else [0] * 32)]
        out += [(at(base, C4.SP_REG, r), init.get(r, 0)) for r in range(K.RC)]
        return out + super().scritture(f, corsa)

    def scambio_massimo(self, trasporto, DP):
        """an FPGA can start later than another one by its pauses: with a lane they are longer (CORSIA §6)"""
        return super().scambio_massimo(trasporto, DP) + self.pause - max(1, self.p.NX + self.p.NY - 2)


class Loader4(_Lane, C4.Caricatore):
    """an isa 4 program in a machine with the lane"""

    def __init__(self, doc, words, sizes=None):
        C4.MV = MV
        super().__init__(doc, words, dict(SIZES, **(sizes or {})))
        self._lane_sizes()


class Loader5(_Lane, V5.Limiti):
    def __init__(self, p, sizes=None):
        sizes = {**SIZES, 'LF': p.Lf, 'SC': p.Sc, **(sizes or {})}
        super().__init__(p, sizes)
        self._lane_sizes()
        C4.chiede((sizes['LF'], sizes['SC']) == (p.Lf, p.Sc), 'Lf and Sc of the program are not those of the machine')

    def blocco(self):
        """like that of the v4, for `motore4.cpp`: the lane is one more core, with up to eight instructions in a cycle; Lf and Sc are in the word of L"""
        p, cores, progs = self.p, self.p.core, self.p.prog
        if not self.lanes:
            return super().blocco()
        lane = {(f, p.base): cores[(f, p.base)] for f in self.lanes}
        try:                                                    # the v4 writes the head, the cores and the lots
            p.core = {k: x for k, x in cores.items() if k not in lane}
            out = super().blocco()
        finally:
            p.core = cores
        HEAD = 12
        out[3] |= p.Lf << 8 | p.Sc << 16
        out[10] += len(lane)
        more = []
        for (f, c), k in lane.items():
            words = [(t, s, name, v) for t, ii in p.veloci[f].items() for s, name, v in ii if name != 'NOP']
            more += [f, c, 0, *k['tabella'], len(self.lanes[f]['init'])] + [x for q in self.lanes[f]['init'] for x in q] + [0, len(words)]
            for t, _s, name, v in sorted(words, key=lambda x: x[:2]):
                field = {'SET': 'v', 'SHL': 'k', 'SHR': 'k', 'SRA': 'k', 'FSHR': 'k', 'SEND': 'core', 'XSEND': 'slot', 'LUT': 'f'}.get(name)
                x = v['lo'] | v['w'] << 8 if name == 'SLICE' else v[field] if field else 0
                more += [t, C4.CODICI[name], *(v.get(q, 0) for q in ('rd', 'a', 'b', 'c', 'd')), x]
        assert progs is p.prog
        return out[:HEAD] + more + out[HEAD:]


def lane(program, sizes=None):
    return Loader4(*program, sizes) if isinstance(program, tuple) else Loader5(program, sizes)
