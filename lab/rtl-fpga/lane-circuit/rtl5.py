"""The machine with the lane seen from Python: `rtl4.Macchina` (C++ model and Verilator, compared at every cycle) with the lane as core NX x NY.

    rtl5.Machine(loader5.lane(program), seed, DP=3)"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, '..', 'core-v4', 'modello'), os.path.join(HERE, '..', 'core-v4', 'banco')]
import loader5  # noqa: E402
import motore4  # noqa: E402
import rtl4  # noqa: E402

K, MV = loader5.K, loader5.MV
Different = rtl4.DifferenzaRTL


class _Fpga(motore4._Fpga):
    """the lane has 4,096 registers, no memory and no mailbox"""

    def __init__(self, m, f):
        super().__init__(m, f)
        base = m.p.NX * m.p.NY
        if f in getattr(m.p, 'corsie', {}):
            self.V[base].n = self.C[base].n = K.RC
            del self.M[base], self.K[base]
            self.nuclei.remove(base)                            # the normal cores


motore4._Fpga = _Fpga                                           # a program without a lane sees no difference
Model = motore4.Macchina                                        # the C++ model alone


class Lane:
    """what a machine compared with the model does more when it has a lane; the class of the machine comes after it"""

    def avvelena(self):
        """the registers of the lane too: random, but the constants and the states"""
        super().avvelena()
        p = self.p
        base, kept = p.NX * p.NY, p.posti_stato | p.costanti
        for f in getattr(p, 'corsie', {}):
            for r in range(K.RC):
                if (f, base, r) not in kept:
                    self._scrivi_reg(f, base, r, self.rnd.getrandbits(17))

    def ricarica(self):
        """a whole load, here and in the model: the lane too goes back to its first values"""
        p, lanes, cores = self.p, getattr(self.p, 'corsie', {}), self.p.core
        base = p.NX * p.NY
        for f, c in lanes.items():
            first = dict(c['init'])
            for r in range(K.RC):
                motore4.Macchina._scrivi_reg(self, f, base, r, first.get(r, 0))
        p.core = {k: x for k, x in cores.items() if k[1] != base}
        try:
            super().ricarica()
        finally:
            p.core = cores


class Machine(Lane, rtl4.Macchina):
    pass
