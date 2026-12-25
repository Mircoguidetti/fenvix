#!/usr/bin/env python3
"""How many times Verilator on lr10 (19.96 kHz, measured by us on 25/12/2026; before it was 9.27, from a paper), and the clock that 5.5x needs. All ESTIMATES. Reuses numbers already measured, measures nothing.
Old programs: formulas and data of docs/rtl-fpga/core-v4/conti-d4/lr10_vero.py, with 5.5 in place of 3 (266 cores per FPGA).
New programs (early sends, NOT REVIEWED): periods in cycles read from the log of the compiler (324 cores per FPGA). The period already holds
the exchange, written in cycles at 250 MHz: at a higher clock the transport takes more cycles, so a clock above 250 is a minimum."""
import os, re, runpy, io, contextlib
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../..")
GOAL, HZ, MHZ = 5.5, 19960, 250
us = 1e6 / (GOAL * HZ)
print(f"one cycle of lr10 must last at most {us:.2f} us for {GOAL}x")
with contextlib.redirect_stdout(io.StringIO()):
    m = runpy.run_path(os.path.join(ROOT, "docs/rtl-fpga/core-v4/conti-d4/lr10_vero.py"))


CHAIN = 99 * 14      # lr10_vero.py starts with this value and changes it for its last line, so it is written again here


def old(q, longer):
    """clock for road v4, heavy transport, slowest division: bisection on the time of one cycle"""
    lo, hi = 1.0, 1e6
    for _ in range(80):
        f = (lo + hi) / 2
        t = 0
        for v in m["VCPL"]:
            v *= longer
            t = max(t, max(v, max(q * v, CHAIN + m["L"]) + m["L"] + m["TX"][1] * f + m["DENTRO"]) / f)
        lo, hi = (lo, f) if t <= us else (f, hi)
    return hi


for q in (.4, .6, .8, 1.0):
    print(f"old programs, v4, last send at {100 * q:.0f} %: {old(q, 1.024):.0f} MHz")
print(f"old programs, v4, last send at 100 %, program 7 % longer: {old(1.0, 1.07):.0f} MHz")
log = open(os.path.join(ROOT, "lab/rtl-fpga/compilatore-v4/unfinished/part2/logs/batches-measure.txt")).read().split("## lr10")[1]
for x, before, after in re.findall(r"X (\d+), row cost 0\.0000, K 1: period ([\d.]+) -> ([\d.]+)", log):
    for name, p in (("sends at the end", float(before)), ("early sends", float(after))):
        for longer in (1.0, 1.07):
            print(f"new compiler, exchange {x}, {name}, program x {longer}: {1e6 * MHZ / (p * longer) / HZ:.1f}x at {MHZ} MHz, "
                  f"{1e6 * 140 / (p * longer) / HZ:.1f}x at 140 MHz; 5.5x needs at least {p * longer / us:.0f} MHz")
for other in (9.27, 12, 15, 19.96):
    print(f"if the best Verilator measured by us is {other} kHz, 5.5x is {GOAL * other:.1f} kHz")
# how slow the exchange between FPGAs may be at 250 MHz, program 7 % longer: last send at 940 (log, X 2288), then L and the exchange inside
print(f"at 250 MHz the transport may last at most {us - (940 * 1.07 + 14 + 693) / 250:.1f} us, if nothing else is longer (estimated today: 2.74-6.38)")
