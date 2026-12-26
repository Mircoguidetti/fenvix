"""The instruction words with a field step, and what the step does: the only place of both (contract: docs/rtl-fpga/rich-instructions/CONTRATTO.md).

An instruction is (name, fields) as in `isa-v4.csv` and `corsia-v4.csv`, with two more fields: `fld` = (source, (lo, w, pos)): the source goes through
((x >> lo) & (2^w - 1)) << pos before the instruction uses it; `bit`: the bit of c that a MUX looks at, when it is not bit 0. An instruction without them has the word of today.

    install()     from here on, in this process, everybody who writes or reads words (`isa.py`, `corsia_isa.py`) and who calculates (`alu` of the two reference machines) knows them

The bits (they are those of `circuit.write_machine`), rot = (lo - pos) mod 16:
    core   71:70 source (1 a, 2 b, 3 c), 69:66 rot, 65:64 and 14:13 w - 1, 12:9 pos; 8:5 bit of a MUX. In a LUT they take the place of source d
    lane   18:15 rot, 14:11 w - 1, 10:7 pos; source 6:5, or for a LUT the code of the instruction, 25 a, 26 b, 27 c; 4:1 bit of a MUX
"""
import rich  # noqa: F401  (first: the folders)
from lane import modello_v5, paths

FIELD_OK = {'SHR': 'a', 'AND': 'ab', 'OR': 'ab', 'XOR': 'ab', 'SEQ': 'ab', 'MUX': 'ab', 'LUT': 'abc'}        # who may have a step, and on which sources
SOURCES = 'abc'
CORE_BITS, CORE_BIT, LANE_BITS, LANE_BIT = 0xFF << 64 | 0x3F << 9, 0xF << 5, 0xFFF << 7 | 3 << 5, 0xF << 1
LANE_LUT, LUT_IN_LANE = 25, 30
ISA, K = paths.ISA, paths.LANE_ISA
TODAY = ISA.codifica, ISA.decodifica, K.codifica, K.decodifica
NEW = {'fld', 'bit'}


def stepped(x, f):
    lo, w, pos = f
    return (x >> lo & (1 << w) - 1) << pos


def taken(v, a, b, c):
    """sources a, b, c as the instruction uses them"""
    if 'fld' in v:
        s, f = v['fld']
        a, b, c = (stepped(x, f) if q == s else x for q, x in zip(SOURCES, (a, b, c)))
    return a, b, c >> v.get('bit', 0)


def packed(v):
    """the step and the bit of an instruction in one number, for the fast programs in C; 0: neither"""
    c, (lo, w, pos) = v.get('fld', ('', (0, 1, 0)))
    return (SOURCES.index(c) + 1 if c else 0) << 16 | lo << 12 | w - 1 << 8 | pos << 4 | v.get('bit', 0)


IN_C = '''static inline void field_step(unsigned s, unsigned *a, unsigned *b, unsigned *c) {       /* s: `packed` */
    unsigned *x = (s >> 16 & 3) == 1 ? a : (s >> 16 & 3) == 2 ? b : c;
    if (s >> 16 & 3) *x = (*x >> (s >> 12 & 15) & ((2u << (s >> 8 & 15)) - 1)) << (s >> 4 & 15);
    *c >>= s & 15;
}
'''


def _accept(good, text, error):
    if not good:
        raise error(text)


def _look(name, v, error):
    """(source 1-3 or 0, rot, w - 1, pos, bit) of the fields, after the checks of the contract"""
    fld, bit = v.get('fld'), v.get('bit', 0)
    _accept(type(bit) is int and 0 <= bit <= 15 and ('bit' not in v or bit and name == 'MUX'), f'{name}: bit {bit!r}', error)
    if fld is None:
        _accept('fld' not in v, f'{name}: no step in fld', error)
        return 0, 0, 0, 0, bit
    c, (lo, w, pos) = fld
    _accept(c in FIELD_OK.get(name, ''), f'{name}: no step for source {c}', error)
    _accept(all(type(x) is int for x in (lo, w, pos)) and lo >= 0 and w >= 1 and pos >= 0 and lo + w <= 16 and pos + w <= 16, f'{name}: step {lo, w, pos}', error)
    _accept('d' not in v, f'{name}: a step and source d', error)
    return SOURCES.index(c) + 1, (lo - pos) % 16, w - 1, pos, bit


def _fields(which, rot, w1, pos, bit):
    out = dict(fld=(SOURCES[which - 1], ((rot + pos) % 16, w1 + 1, pos))) if which else {}
    return dict(out, bit=bit) if bit else out


# ------------------------------------------------------------------------------------------------------------------------------------------- core
def core_word(tab, name, **v):
    if not NEW & v.keys():
        return TODAY[0](tab, name, **v)
    which, rot, w1, pos, bit = _look(name, v, ISA.ErroreISA)
    old = {k: x for k, x in v.items() if k not in NEW}
    if which and name == 'LUT':
        old['d'] = 0
    return TODAY[0](tab, name, **old) | which << 70 | rot << 66 | (w1 >> 2) << 64 | (w1 & 3) << 13 | pos << 9 | bit << 5


def core_read(tab, w):
    if type(w) is not int or not 0 <= w < 1 << 72:
        raise ISA.ErroreISA(f'word {w!r} is not one of 72 bits')
    lut, which = w >> 60 & 15 == 15, w >> 70
    mux = not lut and w >> 59 & 31 == 20
    if not which and not (mux and w & CORE_BIT):
        return TODAY[1](tab, w)
    name, v = TODAY[1](tab, w & ~(CORE_BITS if which else 0) & ~(CORE_BIT if mux else 0))
    if lut and v.pop('d'):
        raise ISA.ErroreISA(f'LUT: a step and source d in {w:018x}')
    v.update(_fields(which, w >> 66 & 15, (w >> 64 & 3) << 2 | w >> 13 & 3, w >> 9 & 15, w >> 5 & 15 if mux else 0))
    _look(name, v, ISA.ErroreISA)
    return name, v


def core_stepped_lut(w):
    """the entry of the table of a LUT with a step, or None"""
    return w >> 55 & 16 | w & 15 if w >> 70 and w >> 60 & 15 == 15 else None


# ------------------------------------------------------------------------------------------------------------------------------------------- lane
class _K:
    """errors of the lane have the number of the check: words are check 2"""

    def __new__(cls, text):
        return K.Errore(2, text)


def lane_word(tab, name, **v):
    if not NEW & v.keys():
        return TODAY[2](tab, name, **v)
    which, rot, w1, pos, bit = _look(name, v, _K)
    old = {k: x for k, x in v.items() if k not in NEW}
    if which and name == 'LUT':
        w = TODAY[2](tab, name, **dict(old, d=0))
        w += LANE_LUT + which - 1 - LUT_IN_LANE << 67
    else:
        w = TODAY[2](tab, name, **old) | which << 5
    return w | rot << 15 | w1 << 11 | pos << 7 | bit << 1


def lane_read(tab, w):
    K.esige(type(w) is int and 0 <= w < 1 << 72, 2, 'a word is not one of 72 bits')
    code = w >> 67
    if code == LUT_IN_LANE or not w & (LANE_BITS | LANE_BIT) and not LANE_LUT <= code < LANE_LUT + 3:
        return TODAY[3](tab, w)
    mux = code == 20
    if LANE_LUT <= code < LANE_LUT + 3:
        which = code - LANE_LUT + 1
        name, v = TODAY[3](tab, (w & ~(0xFFF << 7)) + (LUT_IN_LANE - code << 67))
        del v['d']
    else:
        which = w >> 5 & 3
        name, v = TODAY[3](tab, w & ~(LANE_BITS if which else 0) & ~(LANE_BIT if mux else 0))
    v.update(_fields(which, w >> 15 & 15, w >> 11 & 15, w >> 7 & 15, w >> 1 & 15 if mux else 0))
    _look(name, v, _K)
    return name, v


def lane_stepped_lut(w):
    return w >> 2 & 31 if LANE_LUT <= w >> 67 < LANE_LUT + 3 else None


# ------------------------------------------------------------------------------------------------------------------------------------------- meaning
def with_steps(alu):
    """the `alu` of the reference machine, on the sources after the step"""
    def calculate(name, v, a, b, c, d, cc, ca, tab):
        return alu(name, v, *taken(v, a, b, c), d, cc, ca, tab)
    calculate.steps = True
    return calculate


def install():
    ISA.codifica, ISA.decodifica, K.codifica, K.decodifica = core_word, core_read, lane_word, lane_read
    for m in (modello_v5.MV, paths.MODEL4):
        if m.ISA is not ISA:
            raise rich.Wrong('a reference machine reads its words from somewhere else')
        if not hasattr(m.alu, 'steps'):
            m.alu = with_steps(m.alu)
