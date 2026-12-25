"""What genera.py wrote about the random comparison, without the names of the chip that are in it. Usage: python3 -I wrapper_summary.py WRAPPER_DIR
Counts only: for each run the cycles, the registers and memories compared at every edge, how many registers were never compared bit
by bit (X in Verilator); then the warnings of the converter by type, what the converter dropped, and the hashes of the wrapper."""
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
print(f'random comparison: {len(runs)} runs' if runs else 'random comparison: NOT DONE')
for i, (cycles, regs, mems, strict, never) in enumerate(runs):
    print(f'run {i}: {cycles} cycles the same, ' + (f'{regs} registers and {mems} memories at every edge, {strict}% of the bits compared one by one, '
          f'{0 if never == "nessuno" else never} registers never' if regs else 'OUTPUTS ONLY'))
report = json.load(open(f'{d}/report.json'))
kinds = collections.Counter(re.findall(r'\bH\d+\b', x)[0] if re.findall(r'\bH\d+\b', x) else 'other' for x in report['avvisi'])
print('warnings of the converter, by type: ' + (', '.join(f'{k} {n}' for k, n in sorted(kinds.items())) or 'none'))
print(f'operations dropped by the converter: {sum(report["scartate"].values()) if report["scartate"] else 0}')
print(subprocess.run([sys.executable, '-I', os.path.join(os.path.dirname(os.path.realpath(__file__)), 'wrapper_hash.py'), d],
                     capture_output=True, text=True, check=True).stdout.strip())
