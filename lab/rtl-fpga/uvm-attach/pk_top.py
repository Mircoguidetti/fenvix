"""PkTop: the chip and pk_logic in one module. The text of lavori-lanciabili/probes/pk_top.py, with the limits of the bench as inputs and,
for the faulty chip, the choice of the fault. Usage: python3 pk_top.py CORES [faulty] > pktop.sv"""
import os
import subprocess
import sys

here = os.path.dirname(os.path.abspath(__file__))
s = subprocess.run([sys.executable, '-I', f'{here}/../lavori-lanciabili/probes/pk_top.py', sys.argv[1]], check=True, capture_output=True, text=True).stdout
edits = [(".max_open(32'd100000)", '.max_open(max_open)'), (".window(32'd50000)", '.window(window)'),
         ('input [31:0] limit,', 'input [31:0] limit, input [31:0] max_open, input [31:0] window,')]
if 'faulty' in sys.argv[2:]:
    edits += [('input ack,', 'input ack, input [2:0] fault,'), ('.clock(clock),\n    .reset(reset),\n    .mem_tl_0', '.clock(clock),\n    .fnx_fault_sel(fault),\n    .reset(reset),\n    .mem_tl_0')]
for old, new in edits:
    if s.count(old) != 1:
        sys.exit(f'{s.count(old)} times: {old}')
    s = s.replace(old, new)
print(s, end='')
