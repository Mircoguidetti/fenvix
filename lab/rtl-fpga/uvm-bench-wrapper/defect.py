"""One wrong bit in one cycle, written by hand in the text of the wrapper. Usage: python3 -I defect.py WRAPPER_SV TILE_TL_SVH NAME NTH NEW_SV
NAME  mem_address  bit 6 of the address of a request to memory (another block of 64 bytes)
      mem_data     bit 0 of the data of a write to memory
      core_port    bit 0 of the data that core 0 receives (on the port that the bench only looks at)
The bit is wrong only in the NTH cycle where that channel really hands something over (valid and ready at 1, not in reset). It stops
if the value of the port is not a wire of the wrapper: nothing is changed in silence."""
import re
import sys


def offsets(path):
    """{field: (lowest bit, width)} of the packed struct of a core port: the first field is the highest"""
    fields = [(n, int(h or 0) + 1) for h, n in re.findall(r'^\s*logic (?:\[(\d+):0\] )?(\w+);', open(path).read(), re.M)]
    out, low = {}, 0
    for n, w in reversed(fields):
        out[n] = (low, w)
        low += w
    return out


def main(wrapper, tile, name, nth, new):
    f = offsets(tile)

    def core(x):
        low, w = f[x]
        return f'tile0_tl[{low + w - 1}:{low}]'
    port, bit, when = {
        'mem_address': ('mem_tl_0_a_bits_address', 6, 'mem_tl_0_a_valid & mem_tl_0_a_ready'),
        'mem_data': ('mem_tl_0_a_bits_data', 0, 'mem_tl_0_a_valid & mem_tl_0_a_ready & (mem_tl_0_a_bits_opcode < 2)'),
        'core_port': ('tile0_tl', f['d_data'][0], f'{core("d_valid")} & {core("d_ready")} & ({core("d_opcode")} == 5)')}[name]
    text = open(wrapper, errors='surrogateescape').read()
    net = re.findall(rf'^  assign {port} = (fnx_n_\w+);$', text, re.M)
    if len(net) != 1:
        sys.exit(f'{port}: its value is not one wire of the wrapper ({len(net)} found)')
    line = re.compile(rf'^  wire \[(\d+):0\] {net[0]} = (.*);$', re.M)
    if len(line.findall(text)) != 1:
        sys.exit(f'{port}: the wire {net[0]} is not written once')

    def wrong(m):
        w = int(m.group(1)) + 1
        return (f'  int fnx_defect_seen = 0; wire fnx_defect_when = ~reset & {when};\n'
                f'  wire fnx_defect = fnx_defect_when & fnx_defect_seen == {int(nth) - 1};\n'
                '  always @(posedge clock) if (fnx_defect_when) fnx_defect_seen <= fnx_defect_seen + 1;\n'
                '  int fnx_defect_cycles = 0; always @(posedge clock) if (fnx_defect) fnx_defect_cycles <= fnx_defect_cycles + 1;\n'
                '  final $display("DEFECT cycles %0d", fnx_defect_cycles);\n'
                f"  wire [{w - 1}:0] {net[0]} = ({m.group(2)}) ^ ({w}'(fnx_defect) << {bit});")
    open(new, 'x', errors='surrogateescape').write(line.sub(wrong, text))


if __name__ == '__main__':
    main(*sys.argv[1:])
