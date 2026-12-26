"""What genera.py wrote about the random comparison, without the names of the chip that are in it. Usage: python3 -I wrapper_summary.py WRAPPER_DIR
Counts only: for each run the cycles, the registers and memories read at every edge, how much of them was compared bit by bit (a bit that is X
in Verilator is not) and how many names (registers, memories and outputs together) never were. Runs: 0 every input random; 1 and 2 reset
active high; 3 and 4 active low, so there the chip is almost always in reset. genera.py prints its report only when all is done and written:
it reached its end if the report on the screen is the one in the file. Then the warnings of the converter by type, what the converter dropped, and the hashes of the wrapper."""
import collections
import json
import os
import re
import subprocess
import sys

d = sys.argv[1]
text = open(f'{d}/genera.log', errors='replace').read()
runs = re.findall(r'(\d+) cicli uguali(?:, (\d+) registri e (\d+) memorie a ogni fronte, .*?modo stretto (\d+)%, mai stretti \(X in Verilator\): (nessuno|\d+)| SOLO SULLE USCITE)', text)
print(f'files of the wrapper: {sum(os.path.exists(f"{d}/{x}") for x in ("guscio_FnxTop.sv", "guscio_FnxTop.cpp", "FnxTop.fnxm"))} of 3')
same = os.path.exists(f'{d}/guscio_FnxTop.txt') and text.strip() == open(f'{d}/guscio_FnxTop.txt', errors='replace').read().strip()
print(f'genera.py reached its end: {"yes" if same else "no"}')
print(f'random comparison: {len(runs)} runs' if runs else 'random comparison: NOT DONE')
for i, (cycles, regs, mems, strict, never) in enumerate(runs):
    print(f'run {i}: {cycles} cycles the same, ' + (f'{regs} registers and {mems} memories at every edge, {strict}% of the bits compared one by one, '
          f'{0 if never == "nessuno" else never} names never' if regs else 'OUTPUTS ONLY'))
report = json.load(open(f'{d}/report.json'))
kinds = collections.Counter(re.findall(r'\bH\d+\b', x)[0] if re.findall(r'\bH\d+\b', x) else 'other' for x in report['avvisi'])
print('warnings of the converter, by type: ' + (', '.join(f'{k} {n}' for k, n in sorted(kinds.items())) or 'none'))
print(f'operations dropped by the converter: {sum(report["scartate"].values()) if report["scartate"] else 0}')
print(subprocess.run([sys.executable, '-I', os.path.join(os.path.dirname(os.path.realpath(__file__)), 'wrapper_hash.py'), d],
                     capture_output=True, text=True, check=True).stdout.strip())
