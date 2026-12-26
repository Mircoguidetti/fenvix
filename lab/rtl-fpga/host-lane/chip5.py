"""Programs with the lane for the random sequences of `host-v4/tests` (`chip.py`, `runs.py`, `cl.py`): the same names, reference and actions. The reference is
the C++ model with the lane (`lane-circuit/rtl5.py`) and, for the circuits, their interpreter, which knows nothing of the ISA."""
import copy
import random

import programs5
from programs5 import G5, K, V5, loader5, programs
import chip
import rtl5                                                     # it teaches `motore4.py` that a core can be the lane

SHAPES = [(2, 1), (4, 3), (3, 2), (1, 1)]


def silence(doc, words, data, r, everything=False):
    """`chip.silence`, and the XSENDs of the lane too"""
    silent, words = chip.silence(doc, words, r, everything)
    used = {(x['da'], z['casella']) for x in silent['lotti'] if x['da'] != 'host' for z in x['voci']}
    some = programs5.lanes(silent, data)
    for c in some:
        for p in c['posti']:
            for i, w in enumerate(p):
                name, v = K.decodifica(V5.TAB, w)
                if name == 'XSEND' and (c['fpga'], v['slot']) not in used:
                    p[i] = K.codifica(V5.TAB, 'NOP', n=1, u=0)
    silent, data = programs5.with_lanes(silent, some)
    return silent, words, data


class Program(chip.Program):
    """`words`: (instructions of the cores, bytes of the lane); None instead of the bytes: a program of isa 4 on a machine with the lane"""

    def loader(self, doc, words, lim):
        self.words, self.data = words
        lim = dict(lim, LPC=doc.get('Pc', 4096))
        return loader5.lane(V5.Programma(doc, self.words, self.data) if self.data is not None else (doc, self.words), lim)

    @property
    def lane(self):
        x = self.car.lim
        return x['LF'] | x['SC'] << 8 | x['LPC'] << 16

    def write(self, name):
        programs5.write(name, self.doc, self.words, self.data)


def life(seed, r, confs=None, kinds=('circuit', 'circuit', 'circuit', 'silent', 'mute', 'dense', 'no lanes', 'isa 4')):
    """a program to run. `confs`: the sizes of the machines, dict(NX, NY, L, Lf, Sc) and limits; None: any"""
    while True:
        kind, conf = r.choice(kinds), r.choice(confs) if confs else None
        try:
            if kind == 'isa 4':
                c = conf or r.choice(programs.CONF)
                name, doc, words, lim, circuit = chip.life(seed, r, [c], ('circuit', 'ahead', 'dense', 'silent'))
                lim = dict(lim, **({'LF': conf['Lf'], 'SC': conf['Sc']} if conf else {}))
                return Program(f'isa4 {name}', doc, (words, None), lim, circuit)
            if kind == 'dense':
                NX, NY = (conf['NX'], conf['NY']) if conf else r.choice([(4, 3), (2, 2)])
                L = conf['L'] if conf else r.choice([5, 8])
                doc, (words, data), _count = programs5.dense5.generate(seed, NX, NY, L, conf['Lf'] if conf else r.randint(2, L - 1), conf['Sc'] if conf else r.randint(1, 6), cycles=60)
                circuit = None
            else:
                circuit = G5.Circuito(seed)
                par = {k: conf[k] for k in ('NX', 'NY', 'L', 'Lf', 'Sc')} if conf else {}
                doc, (words, data) = G5.compila(circuit, seed, F=r.choice([1, 2, 2, 3]), corsie=[] if kind == 'no lanes' else None, **par)
        except (G5.NonSta, programs.denso4.NonSta):
            seed += 100000
            continue
        if kind in ('silent', 'mute'):
            doc, words, data = silence(doc, words, data, r, kind == 'mute')
        some = random.Random(f'loadable {seed}')
        doc = dict(copy.copy(doc), loadable=[n for n in doc.get('loadable', []) if some.random() < .8])
        lim = {k: x for k, x in conf.items() if k in loader5.C4.LIMITI} if conf else {}
        return Program(f'{kind.split()[0]} {seed}', doc, (words, data), lim, circuit)
