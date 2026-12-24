"""Parendi's chip as published (Main + TestHarness, asynchronous resets, $readmemh), ready for Verilator, with a 64 KiB memory.

Usage: python3 -I prepare_original.py DEMO CONFIG OUT      (DEMO: clone of parendi-paperspace-demo at the pinned commit)

Same sources as n4-memoria/a4/prepara_a4.sh (variant s8192), for any CONFIG, plus one block in TestHarness.sv that only reads:
with +bus=FILE it writes the two buses at every clock edge, one line per cycle, in the order of BUS. The names are the wires
of TestHarness, so a mistake in harness.py (which brings the same wires to the top of the converted chip) shows up.
SimRAMLoadHex.sv is the copy of n4-memoria/a4, which counts accesses and prints the fingerprints of writes and contents.
"""
import glob
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
_A = (('a_valid', 1), ('a_bits_opcode', 3), ('a_bits_param', 3), ('a_bits_size', 3), ('a_bits_source', 4), ('a_bits_address', None),
      ('a_bits_mask', 8), ('a_bits_data', 64), ('a_bits_corrupt', 1), ('d_ready', 1))
_D = (('a_ready', 1), ('d_valid', 1), ('d_bits_opcode', 3), ('d_bits_param', 2), ('d_bits_size', 4), ('d_bits_source', 4),
      ('d_bits_sink', 1), ('d_bits_denied', 1), ('d_bits_data', 64), ('d_bits_corrupt', 1))
# (name of the output of the converted chip, wire of TestHarness, width): from the chip, then towards the chip
BUS = [(f'{b}_{n}', f'_chiptop0_tl_{b}_0_bits_{n}', w or address) for b, address in (('mem', 32), ('mmio', 31)) for n, w in _A]
BUS += [(f'{b}_{n}', f'_{b}_io_tl_0_{n}', w) for b in ('mem', 'mmio') for n, w in _D]


def replace_once(text, old, new, what):
    if text.count(old) != 1:
        raise SystemExit(f'{what}: expected exactly once, found {text.count(old)}: {old[:80]!r}')
    return text.replace(old, new)


def read(path):
    with open(path, encoding='utf-8') as h:
        return h.read()


def write(path, text):
    with open(path, 'w', encoding='utf-8') as h:
        h.write(text)


def main(demo, config, out):
    source = os.path.join(demo, 'workloads', 'src', 'rocket', config)
    os.makedirs(out)
    for f in glob.glob(os.path.join(source, '*.sv')) + glob.glob(os.path.join(source, '*.v')):
        shutil.copy(f, out)
    shutil.copy(os.path.join(demo, 'workloads', 'src', 'chipyard-common', 'Main.sv'), out)
    shutil.copy(os.path.join(HERE, '..', 'n4-memoria', 'a4', 'SimRAMLoadHex.sv'), out)
    ram = os.path.join(out, 'SimTLRAM.sv')
    write(ram, replace_once(read(ram), '    .SIZE(16384),\n', '    .SIZE(8192),\n', 'memory size'))
    top = os.path.join(out, 'TestHarness.sv')
    text = read(top)
    for _n, wire, w in BUS:
        kind = f'wire [{w - 1}:0]' if w > 1 else 'wire'
        if not any(' '.join(line.split(';')[0].split()) == f'{kind} {wire}' for line in text.split('\n')):
            raise SystemExit(f'TestHarness.sv: no wire {wire} of {w} bits')
    form = ' '.join('%h' for _ in BUS)
    monitor = ('  // read-only monitor of the two buses (lr10-program/prepare_original.py)\n  integer bus_file = 0;\n'
               '  logic [7:0][255:0] bus_name;\n  initial if ($value$plusargs("bus=%s", bus_name)) bus_file = $fopen(bus_name, "w");\n'
               f'  always @(posedge clock) if (bus_file != 0) $fwrite(bus_file, "%h {form}\\n", reset,\n    '
               + ',\n    '.join(wire for _n, wire, _w in BUS) + ');\n')
    write(top, replace_once(text, '  assign io_success = 1\'h0;', monitor + '  assign io_success = 1\'h0;', 'end of TestHarness'))


if __name__ == '__main__':
    main(*sys.argv[1:])
