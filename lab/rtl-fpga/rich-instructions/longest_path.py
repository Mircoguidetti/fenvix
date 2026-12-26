"""Longest path between registers of the core with and without richer instructions, estimated from the netlist of Yosys (`../core-v4-shell/tempi_yosys.py`):
good to compare circuits, not to know a clock. Usage: FNX_YOSYS=.../yowasp-yosys python longest_path.py [L ...]
"""
import concurrent.futures as cf
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, '..', 'core-v4-shell')]
import circuit  # noqa: E402
import stima_yosys as S  # noqa: E402
import tempi_yosys as T  # noqa: E402

KINDS = {'today': (False, False), 'field step before the ALU': (True, False), 'ALU in its own stage': (False, True), 'field step, then the ALU in its own stage': (True, True)}
BANK = 'lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v'


def one(job):
    L, kind = job
    with tempfile.TemporaryDirectory() as d:
        made = os.path.join(d, 'made')
        os.mkdir(made)
        circuit.write(made, *KINDS[kind])
        S.sintetizza(d, [BANK, *(os.path.join(made, x) for x in ('fnx4_alu.sv', 'fnx4_core.sv'))], 'fnx4_core', f'-GL={L}')
        r = T.rete(os.path.join(d, 'b.json'), 'fnx4_core')
        cells = {}
        for line in open(os.path.join(d, 'b.stat')):
            w = line.split()
            if len(w) >= 2 and w[0].isdigit() and w[-1][:1].isupper():
                cells[w[-1]] = int(w[0])
        total = lambda *start: sum(v for k, v in cells.items() if k.startswith(start))
        paths = [next(iter(T.peggiori(r, wire).values())) for wire in T.FILI]
    return (f'L {L}, {kind}: LUT {total("LUT")}, registers {total("FD")}, shift registers {total("SRL")}; ns with wire 0.2 / 0.3 / 0.4: '
            + ' / '.join(f'{p[0]:.2f}' for p in paths) + f'; {paths[1][1]} levels, {paths[1][2]} to {paths[1][3]}')


if __name__ == '__main__':
    jobs = [(int(L), k) for L in sys.argv[1:] or [5] for k in KINDS]
    with cf.ThreadPoolExecutor(2) as pool:
        for line in pool.map(one, jobs):
            print(line, flush=True)
