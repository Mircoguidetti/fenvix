#!/usr/bin/env python3
"""How many times Verilator lr10 runs on the circuit with the lane, from the cycles that the circuit itself has counted (results/lr10-chip.txt), in two ways.
   speed.py        The clock is a supposition: only a synthesis says it. Verilator: 19.96 kHz, measured (docs/rtl-fpga/verilator-lr10/RISULTATI-MISURA.md)"""
import os
import re
from fractions import Fraction

VERILATOR = Fraction(19960)
text = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'results', 'lr10-chip.txt'), encoding='utf-8').read()
one, many = (int(x) for x in re.findall(r'Vcycles 1-1: .*?; (\d+) cycles of the board|Vcycles 2-11: .*?; (\d+) cycles of the board', text) for x in x if x)
cycles = Fraction(many - one, 9)
print(f'cycles for one more cycle of lr10: ({many} - {one}) / 9 = {float(cycles):g}')
for mhz in (250, 229.9):
    f = Fraction(str(mhz)) * 10**6
    first = f / cycles / VERILATOR                              # cycles of the chip in a second
    hour = 3600 * VERILATOR                                     # second way: an hour of Verilator, and the time that the board takes for the same cycles
    second = 3600 / (hour * cycles / f)
    assert first == second
    print(f'at {mhz} MHz: {float(f / cycles) / 1000:.1f} kHz, {float(first):.2f} times Verilator')
print(f'5.5 times needs {float(Fraction(11, 2) * VERILATOR * cycles) / 1e6:.1f} MHz')
