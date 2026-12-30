#!/usr/bin/env python3
"""What the run of December 21 (fase3a/risultati/corsa-21-12.txt, one real F2) already says about the trip. Second way: already_measured.awk; the outputs must be equal.
M1: one read of the host memory. M2: the FPGA writes 64 bytes, waits for the ack and reads the same 64 bytes back, new data every time: there and back through the host.
M5: the FPGA writes and the CPU sees it; its clock starts on the CPU BEFORE the start command goes to the FPGA (misura.c, M5), so M5 + M1 counts that command too."""
import os
import re

text = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'fase3a', 'risultati', 'corsa-21-12.txt')).read()


def row(name):
    line = re.search(rf'^FNX\|{re.escape(name)}\|.*$', text, re.M)[0]
    unit = 1 if line.endswith('ns') else 4                                    # cycles of 250 MHz
    return {k: int(v) * unit for k, v in re.findall(r'(\w[\w.]*)=(\d+)', line) if k != 'beat'}


m1, m2, m5 = row('M1|beat=1'), row('M2|beat=1'), row('M5|scheda_scrive_host_vede')
print(f'M5 + M1, the sum used until now: {m5["p50"] + m1["p50"]} ns')
for q in ('min', 'p50', 'p99', 'max'):
    print(f'M2, there and back, {q}: {m2[q]} ns; with one read at a time, the worst wait: {m2[q] + m1[q]} ns')
