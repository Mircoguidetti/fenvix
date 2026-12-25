"""Writes isa_table.h from docs/rtl-fpga/isa-v4/isa-v4.csv, read with the same functions as the Python model.

Usage: python3 make_isa_table.py [--check]     --check: changes nothing, exits with 1 if the file is old."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.environ.get('FNX_ISA_V4', os.path.join(HERE, '..', '..', 'isa-v4')))
import modello_v4 as MV  # noqa: E402

FIELDS = {'rd': 'RD', 'a': 'A', 'b': 'B', 'c': 'C', 'd': 'D', 'k': 'K', 'lo': 'LO', 'w': 'W', 'n': 'N', 'v': 'V', 'f': 'F', 'slot': 'SLOT',
          'base': 'BASE', 'core': 'CORE', 'u': 'U', 'posto': 'PLACE'}


def text():
    tab = MV.ISA.leggi_tabella(MV.TABELLA)
    out = ['/* Written by make_isa_table.py from docs/rtl-fpga/isa-v4/isa-v4.csv: do not change it by hand. */',
           'enum { ' + ', '.join(f'F_{x}' for x in FIELDS.values()) + ', FIELDS };',
           'enum { ' + ', '.join(f'OP_{n}' for n in tab) + ', OPS };',
           '#ifdef V4_ISA_DATA',
           '/* smallest and largest value of a field */',
           'static const uint16_t isa_range[FIELDS][2] = {',
           *(f'  [F_{x}] = {{{", ".join(map(str, (0, 2047) if n in MV.ISA.REGISTRI else MV.ISA.INTERVALLI[n]))}}},' for n, x in FIELDS.items()),
           '};',
           '/* pieces of a field, the high one first: {field, lowest bit, bits} */',
           'static const struct isa_op isa_ops[OPS] = {']
    for n, i in tab.items():
        mask = (1 << i.cod_alto - i.cod_basso + 1) - 1 << i.cod_basso
        pieces = [f'{{F_{FIELDS[c]}, {b}, {a - b + 1}}}' for c, pz in i.campi.items() for a, b in pz]
        out.append(f'  [OP_{n}] = {{"{n}", 0x{mask:016x}u, 0x{i.cod_val << i.cod_basso:016x}u, 0x{i.maschera_usata():016x}u, {len(pieces)}, {{{", ".join(pieces)}}}}},')
    return '\n'.join(out + ['};', '#endif', ''])


if __name__ == '__main__':
    path = os.path.join(HERE, 'isa_table.h')
    if '--check' in sys.argv:
        with open(path) as f:
            sys.exit(f.read() != text())
    with open(path, 'w') as f:
        f.write(text())
