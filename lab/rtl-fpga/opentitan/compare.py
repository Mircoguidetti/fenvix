"""Verilator on OpenTitan, measured by measure.sh, beside the published VCS times of the same programs: cycles per second only.

python3 -I compare.py results/ROWS.txt ...     compare.awk gives the same numbers in a second way
What is counted: cycles of the main clock per second of run. VCS: simulated ms at 100 MHz / hours, with its UVM bench and coverage, on a machine
that is not declared. The programs are built for a declared clock of 100 MHz there and 500 kHz here, so only the speeds are compared, not the durations. The source of
randomness is also at another speed: csrng runs in VCS with rng_srate_value 15-20 (chip_sim_cfg.hjson), here with 120.
Only the rows that ended with PASS, or stopped at the cycles asked for, with exit 0, are counted; the others are named."""
import collections
import csv
import pathlib
import re
import statistics
import sys

VCS_NAME = {"csrng_edn_concurrency_test": "chip_sw_csrng_edn_concurrency", "otp_ctrl_mem_access_test": "chip_sw_otp_ctrl_dai_lock"}
rows = csv.DictReader(open(pathlib.Path(__file__).parent.parent / "obiettivo-uvm" / "vcs_public.csv"), delimiter=";")
vcs = {r["test"]: float(r["simulated_ms"]) * 1e5 / (float(r["hours"]) * 3600) for r in rows}
for path in sys.argv[1:]:
    runs = collections.defaultdict(list)
    for line in open(path):
        m = re.match(r"(\S+)-(csrng\w+|otp\w+?)(-\d+)? \| (\d+) cycles \| ([\d.]+) s ", line)
        good = re.search(r"\| (PASS|stopped at \d+) +\| exit 0\b", line)
        if not good and not line.startswith("#"): print("left out:", line.strip())
        if m and good: runs[m[1], m[2], m[3] or " whole"].append(int(m[4]) / float(m[5]))
    print(pathlib.Path(path).name)
    for (variant, program, part), speeds in sorted(runs.items()):
        s = statistics.median(speeds); v = vcs[VCS_NAME[program]]
        print(f"  {variant:13} {program:27}{part:8} runs {len(speeds)}  {s:6.0f} cycles/s  VCS {v:.0f}  ratio {s / v:.1f}  5.5 times this: {5.5 * s / 1000:.0f} kHz")
