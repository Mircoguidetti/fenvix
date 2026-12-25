"""One core v4 built by Yosys with 14, 5 and 4 stages: LUTs, registers and longest path (estimated, see core-v4-shell/tempi_yosys.py).
Usage: FNX_YOSYS=.../yowasp-yosys python3 core_latency.py [L ...]        about 2 minutes each, no Vivado: the real clock is not decided here"""
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'core-v4-shell'))
import stima_yosys as S  # noqa: E402
import tempi_yosys as T  # noqa: E402

def name(x):
    return T.detto(x) if len(x) == 3 and isinstance(x[1], tuple) else str(x)[:80]


for lat in [int(x) for x in sys.argv[1:]] or [14, 5, 4]:
    with tempfile.TemporaryDirectory() as d:
        S.sintetizza(d, S.V4, 'fnx4_core', f'-GL={lat}')
        r = T.rete(os.path.join(d, 'b.json'), 'fnx4_core')
        cells = {}
        for line in open(os.path.join(d, 'b.stat')):
            w = line.split()
            if len(w) >= 2:
                for a, b in ((w[0], w[-1]), (w[-1], w[0])):
                    if a.isdigit() and b[:1].isupper():
                        cells[b] = int(a)
        srl = sum(v for k, v in cells.items() if k.startswith('SRL'))
        lut = sum(v for k, v in cells.items() if k.startswith('LUT'))
        ff = sum(v for k, v in cells.items() if k.startswith('FD'))
        paths = []
        for wire in T.FILI:
            (ns, levels, a, b), = T.peggiori(r, wire).values()
            paths.append(f'{ns:.2f} ns {levels} levels ({name(a)} to {name(b)})')
        print(f'L {lat}: logic LUT {lut}, shift registers {srl}, registers {ff}; longest path with wire 0.2 / 0.3 / 0.4 ns: ' + '; '.join(paths), flush=True)
