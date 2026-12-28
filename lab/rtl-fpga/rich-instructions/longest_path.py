"""Longest path between registers of the core and of the lane, with and without richer instructions, estimated from the netlist of Yosys
(`../core-v4-shell/tempi_yosys.py`): good to compare circuits, not to know a clock.
Usage: FNX_YOSYS=.../yowasp-yosys python longest_path.py [--processes 3]      about 1 minute; results/longest-path.txt
"""
import argparse
import concurrent.futures as cf
import os
import re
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


def with_registers(name):
    """`corsia_in`, in a file beside `name`: the lane with a register on each input. Outside it they are there (corsia.v, "ingressi registrati"), and a path that starts at
    an input would not be counted"""
    with open(name, encoding='utf-8') as f:
        text = f.read()
    start = text.index(') (', text.index('module corsia #')) + 3
    found, way, wide = [], '', ''
    for port in re.sub('//.*', '', text[start:text.index(');', start)]).split(','):          # a port without its own direction has the one of the port before
        m = re.fullmatch(r'\s*(?:(input|output reg)\s*(\[[^\]]*\])?)?\s*(\w+)\s*', port)
        way, wide = (m[1], m[2] or '') if m[1] else (way, wide)
        found.append((way, wide, m[3]))
    inputs = [(w, n) for way, w, n in found if way == 'input' and n != 'clk']
    out = os.path.join(os.path.dirname(name), 'corsia_in.v')
    with open(out, 'w', encoding='utf-8') as f:
        f.write('module corsia_in #(parameter S = 8, A = 8, NCOP = 4, LF = 4) (input clk, ' + ', '.join(f'input {w} {n}' for w, n in inputs) + ', '
                + ', '.join(f'output {w} {n}' for way, w, n in found if way != 'input') + ');\n'
                + ''.join(f'  reg {w} in_{n};\n' for w, n in inputs) + '  always @(posedge clk) begin\n' + ''.join(f'    in_{n} <= {n};\n' for _w, n in inputs) + '  end\n'
                + '  corsia #(.S(S), .A(A), .NCOP(NCOP), .LF(LF)) u (.clk(clk), ' + ', '.join(f'.{n}(in_{n})' for _w, n in inputs) + ', '
                + ', '.join(f'.{n}({n})' for way, _w, n in found if way != 'input') + ');\nendmodule\n')
    return out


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
            lane = os.path.join(made, 'corsia.v')
            files, top, options = [lane, with_registers(lane)], 'corsia_in', '-GLF=4'
        S.sintetizza(d, files, top, options)
        r = T.rete(os.path.join(d, 'b.json'), top)
        with open(os.path.join(d, 'b.stat')) as f:
            cells = S.conta(f.read())
        paths = [next(iter(T.peggiori(r, wire).values())) for wire in T.FILI]
        first = T.peggiori(r, T.FILI[1], lambda x: 'first' if any(n.startswith('in_') for n in x[1]) else '', lambda start, _end: start).get('first')
    where = f'ALU at t + {alu}' if what == 'core' else f'ALU at t + {3 if alu else 2}'
    ns = ' / '.join(f'{p[0]:.2f}' for p in paths)
    return f'{what} | {"field step" if field else "today"} | {where} | {ns} | {paths[1][1]} | {cells["LUT"]:g} + {cells["LUTRAM"]:g} + {cells["SRL"]:g} | {cells["FF"]:g} | {name(paths[1][2])} to {name(paths[1][3])}' + (f' | first cycle, at 0.3: {first[0]:.2f}, {first[1]} levels, {name(first[2])} to {name(first[3])}' if first else '')


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--processes', type=int, default=3)
    a.add_argument('--only', default='', help='core or lane')
    x = a.parse_args()
    print(f'core with L = {L}, lane with Lf = 4. ns with 0.2 / 0.3 / 0.4 ns for each wire; levels of logic of the path at 0.3; LUT: logic + memory + shift registers')
    print('what | instructions | ALU | ns | levels | LUT | registers | path at 0.3')
    with cf.ThreadPoolExecutor(x.processes) as pool:
        for line in pool.map(one, [f for f in FORMS if f[0].startswith(x.only)]):
            print(line, flush=True)


if __name__ == '__main__':
    main()
