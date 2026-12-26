"""Longest path between registers of the core and of the lane, with and without richer instructions, estimated from the netlist of Yosys
(`../core-v4-shell/tempi_yosys.py`): good to compare circuits, not to know a clock.
Usage: FNX_YOSYS=.../yowasp-yosys python longest_path.py [--processes 3]      about 1 minute; results/longest-path.txt
"""
import argparse
import concurrent.futures as cf
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, '..', 'core-v4-shell')]
import circuit  # noqa: E402
import stima_yosys as S  # noqa: E402
import tempi_yosys as T  # noqa: E402

BANK = 'lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v'
L = 5
FORMS = [('core', False, 1), ('core', False, 2), ('core', True, 1), ('core', True, 2), ('core', True, 3),
         ('lane', False, False), ('lane', False, True), ('lane', True, False), ('lane', True, True)]


def name(x):
    return T.detto(x) if len(x) == 3 and isinstance(x[1], tuple) else str(x)[:80]


def one(form):
    what, field, alu = form
    with tempfile.TemporaryDirectory() as d:
        made = os.path.join(d, 'made')
        os.mkdir(made)
        if what == 'core':
            circuit.write(made, field, alu)
            files, top, options = [BANK, *(os.path.join(made, x) for x in ('fnx4_alu.sv', 'fnx4_core.sv'))], 'fnx4_core', f'-GL={L}'
        else:
            circuit.write_lane(made, field, alu)
            files, top, options = [os.path.join(made, 'corsia.v')], 'corsia', '-GLF=4'
        S.sintetizza(d, files, top, options)
        r = T.rete(os.path.join(d, 'b.json'), top)
        with open(os.path.join(d, 'b.stat')) as f:
            cells = S.conta(f.read())
        paths = [next(iter(T.peggiori(r, wire).values())) for wire in T.FILI]
    where = f'ALU at t + {alu}' if what == 'core' else f'ALU at t + {3 if alu else 2}'
    ns = ' / '.join(f'{p[0]:.2f}' for p in paths)
    return f'{what} | {"field step" if field else "today"} | {where} | {ns} | {paths[1][1]} | {cells["LUT"]:g} + {cells["LUTRAM"]:g} + {cells["SRL"]:g} | {cells["FF"]:g} | {name(paths[1][2])} to {name(paths[1][3])}'


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--processes', type=int, default=3)
    x = a.parse_args()
    print(f'core with L = {L}, lane with Lf = 4. ns with 0.2 / 0.3 / 0.4 ns for each wire; levels of logic of the path at 0.3; LUT: logic + memory + shift registers')
    print('what | instructions | ALU | ns | levels | LUT | registers | path at 0.3')
    with cf.ThreadPoolExecutor(x.processes) as pool:
        for line in pool.map(one, FORMS):
            print(line, flush=True)


if __name__ == '__main__':
    main()
