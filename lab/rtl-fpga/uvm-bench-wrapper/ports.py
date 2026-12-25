"""Writes, for each chip folder, what the fingerprint and the random bench need to know of the ports of FnxTop.
Usage: python3 -I ports.py CHIP_DIR...       Writes CHIP_DIR/ports/{fp_ports,fp_bits,out_bits,rnd_decl,rnd_set}.svh"""
import os
import re
import sys

for d in sys.argv[1:]:
    head = re.search(r'^module FnxTop\((.*?)^\);', open(f'{d}/src/fnx_top.sv').read(), re.S | re.M).group(1)
    ports = re.findall(r'^\s*(input|output)\s*(\[\d+:0\])?\s*(\w+),?$', head, re.M)
    if len(ports) != head.count('\n') - 1 or len(ports) < 40:
        sys.exit(f'{d}: {len(ports)} ports read, {head.count(chr(10)) - 1} lines')
    width = {n: int(r[1:-3]) + 1 if r else 1 for _way, r, n in ports}
    inputs = [n for way, _r, n in ports if way == 'input' and n not in ('clock', 'reset')]
    os.makedirs(f'{d}/ports', exist_ok=True)

    def put(name, text):
        open(f'{d}/ports/{name}.svh', 'w').write(text)
    put('fp_ports', ',\n'.join(f'  input [{width[n] - 1}:0] {n}' for _w, _r, n in ports) + '\n')
    names = [n for _w, _r, n in ports if n != 'clock']
    put('fp_bits', f'localparam int BITS = {sum(width[n] for n in names)};\nwire [BITS-1:0] all = {{{", ".join(names)}}};\n')
    outputs = [n for way, _r, n in ports if way == 'output']
    put('out_bits', f'localparam int OUT_BITS = {sum(width[n] for n in outputs)};\nwire [OUT_BITS-1:0] outputs = {{{", ".join(outputs)}}};\n')
    put('rnd_decl', ''.join(f'  {"wire" if way == "output" else "logic"} [{width[n] - 1}:0] {n};\n' for way, _r, n in ports if n != 'clock'))
    put('rnd_set', f'localparam int IN_BITS = {sum(width[n] for n in inputs)};\n'
        f'`define SET_INPUTS(x) {{{", ".join(inputs)}}} = x\n')
    print(f'{os.path.basename(os.path.normpath(d))}: {len(ports)} ports, {sum(width[n] for n in names)} bits without the clock')
