#!/usr/bin/env python3
"""What the customer sees with a UVM bench. ESTIMATES. Same formula as lab/rtl-fpga/obiettivo-uvm/soglie.py, case b: against Verilator with the
same packets, the hardest comparison. Time of Verilator with today's bench = 1: bench b, chip 1-b; engine k times faster; bench R times
cheaper with packets (R 4 is an estimate); trip between host and FPGA per cycle: 0-2.5 us with packets, 0-10 us without (OBIETTIVO.md section 4); 50.1 us (19.96 kHz, measured by us on 25/12) is the chip
alone, so with the bench a cycle of Verilator lasts 50.1 / (1-b)."""
TRIPS = (0, 2.5 / (1000 / 19.96))      # share of the chip alone


def seen(k, b, r, v):
    return (b / r + 1 - b) / (b / r + (1 - b) / k + v * (1 - b))


def text(k, b, r):
    return f"{seen(k, b, r, TRIPS[1] * (4 if r == 1 else 1)):.2f}-{seen(k, b, r, TRIPS[0]):.2f}"


def engine(s, b, r, v):
    left = (b / r + 1 - b) / s - b / r - v * (1 - b)
    return f"{(1 - b) / left:.2f}" if left > 0 else "impossible"


for k in (3, 5.5, 7.8, 10.5):
    for b in (.2, .5):
        print(f"engine {k}x, bench {100 * b:.0f} %: {text(k, b, 1)}x without packets, {text(k, b, 4)}x with packets")
for s in (2.45, 5.5):
    for b in (.2, .5):
        print(f"to give {s}x with packets, bench {100 * b:.0f} %: engine {engine(s, b, 4, TRIPS[0])} (no trip), {engine(s, b, 4, TRIPS[1])} (2.5 us)")
