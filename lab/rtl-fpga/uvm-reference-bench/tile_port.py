"""The TileLink port of one Rocket tile, as packed in the observation output tileK_tl.

One list, used by expose_tiles.py (Verilog), compare_ports.py (3x3 against lr10) and gen_sv() (the SystemVerilog struct),
so the bit order is written once. First field = most significant bits, as in a packed struct.
"""
PREFIX = 'auto_tl_master_clock_xing_out_'
CHANNELS = [
    ('a', [('valid', 1), ('ready', 1), ('opcode', 3), ('param', 3), ('size', 4), ('source', 2), ('address', 32),
           ('mask', 8), ('data', 64), ('corrupt', 1)]),
    ('b', [('valid', 1), ('ready', 1), ('opcode', 3), ('param', 2), ('size', 4), ('source', 2), ('address', 32),
           ('mask', 8), ('data', 64), ('corrupt', 1)]),
    ('c', [('valid', 1), ('ready', 1), ('opcode', 3), ('param', 3), ('size', 4), ('source', 2), ('address', 32),
           ('data', 64), ('corrupt', 1)]),
    ('d', [('valid', 1), ('ready', 1), ('opcode', 3), ('param', 2), ('size', 4), ('source', 2), ('sink', 3),
           ('denied', 1), ('data', 64), ('corrupt', 1)]),
    ('e', [('valid', 1), ('ready', 1), ('sink', 3)]),
]


def port_name(channel, field):
    return f'{PREFIX}{channel}_{field}' if field in ('valid', 'ready') else f'{PREFIX}{channel}_bits_{field}'


FIELDS = [(port_name(c, f), f'{c}_{f}', w) for c, fs in CHANNELS for f, w in fs]
WIDTH = sum(w for _p, _f, w in FIELDS)


def gen_sv():
    rows = [f'    logic {f"[{w - 1}:0] " if w > 1 else ""}{f};' for _p, f, w in FIELDS]
    return ('// Written by tile_port.py: same field order as the tileK_tl outputs of expose_tiles.py.\n'
            f'localparam int TILE_W = {WIDTH};\ntypedef struct packed {{\n' + '\n'.join(rows) + '\n} tile_tl_t;\n')
