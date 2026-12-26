"""The small Rocket for genera.py --backdoor. Its FNX-IR (g4/fnx_da_firrtl.py) shows 0 on the outputs of the two modules with
an asynchronous reset as soon as the reset is 1, like the original chip; chip_sync.sv of G4 shows it one edge later, so with a
random reset the check of deposit_check.py stops, and it is right. This writes the same chip with a reset read at the edge
(genera.py stops on the other) and the outputs at 0 while the reset is 1.
Usage: python -I reset_at_once.py CHIP.sv OUT.sv"""
import re
import sys

text = open(sys.argv[1]).read()
text, blocks = re.subn(r'always @\(posedge clock or posedge reset\)', 'always @(posedge clock)', text)
text, outputs = re.subn(r"(module AsyncResetRegVec_\w+\((?:(?!endmodule).)*?assign io_q = )reg_0;", r"\1reset ? '0 : reg_0;", text, flags=re.S)
if blocks != outputs or not blocks:
    sys.exit(f'{blocks} blocks with an asynchronous reset, {outputs} outputs changed')
open(sys.argv[2], 'w').write(text)
print(f'{blocks} modules')
