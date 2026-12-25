"""Added cost (ESTIMATED) of runs with the all-cores program at the end of the paid Verilator measure on lr10.

What is counted: only the extra minutes of the same machine, disk and address, in euro with VAT, on top of the measure as it is; and whether
they fit before the limit of the final stage, so that the ceiling does not move. Pairs = one run of mt-mm_32 and one of the new program.
Speed: 9.27 kHz is reported (Parendi); 6 and 12 show how much the answer depends on it. LOAD_S, start and load of a run, is assumed.
Usage: python3 allcores_cost.py      written a second time in allcores_cost.awk
"""
import pathlib

AWS = pathlib.Path(__file__).resolve().parent.parent / 'verilator-lr10/aws'
v = {}
for name in ('limits.sh', 'prices.txt'):
    v.update(x.split('=', 1) for x in (AWS / name).read_text().split('\n') if '=' in x and x[0] != '#')
OLD, NEW, LOAD_S = 451524, 491403, 5
hour = (float(v['c8a.16xlarge']) + int(v['DISK_GB']) * 0.08 / 730 + 0.005) / 1.0855 * 1.22
ceiling = (int(v['CEILING_MIN']) + int(v['START_MIN'])) / 60 * hour
print(f'c8a.16xlarge: {hour:.4f} EUR per hour; ceiling {ceiling:.2f} EUR')
for pairs in (5, 10):
    for khz in (6.0, 9.27, 12.0):
        minutes = pairs * ((OLD + NEW) / (khz * 1000) + 2 * LOAD_S) / 60
        end = int(v['TYPICAL_MIN']) + minutes
        fits = 'fits' if end <= int(v['FINAL_END_MIN']) else 'DOES NOT FIT'
        print(f'{pairs} pairs at {khz:.2f} kHz: {minutes:.1f} min, {minutes / 60 * hour:.2f} EUR more; ends at minute {end:.0f} of a typical run, {fits}')
