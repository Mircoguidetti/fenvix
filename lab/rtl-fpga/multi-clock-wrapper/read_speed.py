"""Test 7, how long one reading of the state of the chip in Verilator takes in the random comparison, with the confronto_casuale.py of
another folder (the one before this work) and with this one, on a chip with 1,500 registers of 32 bits. The two run together, so that the
other programs of the machine slow both. Usage: python3 -I read_speed.py NEW_FOLDER BASE/lab/rtl-fpga/g1-g2"""
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402

N = 1500
ONE = r'''
import sys, time
folder, file = sys.argv[1:]
sys.path.insert(0, folder)
import genera as G
f, _r = G.PR.fnx_e_rapporto([file], 'many')
model = G.CC.ModelloVerilator; read = model.stato_grezzo; t = []
def timed(self):
    a = time.perf_counter(); got = read(self); t.append(time.perf_counter() - a)
    return got
model.stato_grezzo = timed
G.CC.confronta([file], 'many', f, None, 200)
print(f'{len(t)} readings, {1000 * sum(t) / len(t):.1f} ms each')
'''


def main(folder, base):
    file = os.path.join(folder, 'many.v')
    with open(file, 'w') as fh:
        fh.write('\n'.join(['module many(input clk, input rst, input [10:0] a, input [31:0] d, output reg [31:0] q);',
                            *(f"  reg [31:0] r{i} = 32'd{i}; always @(posedge clk) if (a == {i}) r{i} <= d;" for i in range(N)),
                            '  always @(posedge clk) if (rst) q <= 0; else q <= ' + ' ^ '.join(f'r{i}' for i in range(0, N, 50)) + ';', 'endmodule', '']))
    both = [subprocess.Popen([K.PYTHON, '-I', '-c', ONE, os.path.abspath(g), file], stdout=subprocess.PIPE, text=True) for g in (base, K.G12)]
    for name, p in zip(('before', 'now'), both):
        print(f'{name}: {p.communicate()[0].strip()}')
    return int(any(p.returncode for p in both))


if __name__ == '__main__':
    K.main(main)
