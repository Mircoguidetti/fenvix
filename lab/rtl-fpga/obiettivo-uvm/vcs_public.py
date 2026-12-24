"""Speed of VCS on the full OpenTitan Earl Grey chip with its UVM bench, from the public regression report of 2025-02-08, and what limits us.

vcs_public.csv: the longest tests at the nominal clock, https://reports.opentitan.org/hw/top_earlgrey/dv/latest/report.html
"""
import csv, pathlib, statistics
CLOCK = 100e6  # main clock, assumed
rows = list(csv.DictReader(open(pathlib.Path(__file__).with_suffix('.csv')), delimiter=';'))
speed = sorted(float(r['simulated_ms']) / 1000 * CLOCK / (float(r['hours']) * 3600) for r in rows)
rom = sorted(v for r, v in ((r, float(r['simulated_ms']) / 1000 * CLOCK / (float(r['hours']) * 3600)) for r in rows) if r['test'].startswith('rom_'))
other = sorted(set(speed) - set(rom))
print(f'{len(speed)} tests, VCS {speed[0]:.0f}-{speed[-1]:.0f} main clock cycles/s, median {statistics.median(speed):.0f}')
print(f'{len(rom)} ROM boot tests: median {statistics.median(rom):.0f}; {len(other)} others: median {statistics.median(other):.0f}')
for name, vcs in (('all', statistics.median(speed)), ('others', statistics.median(other)), ('fastest', speed[-1])):
    for ours in (5e3, 20e3, 64e3):  # assumed speeds of our engine on this chip, exchange with the host included: never estimated
        engine = ours / vcs
        # Whole-test gain with the bench as heavy as today, then with packets that make it 4 times lighter for us and for VCS
        text = [f'{b:.0%} {1 / (b + 1 / engine):.1f} and {(b / 4 + 1 - b) / (b / 4 + 1 / engine):.1f}' for b in (.2, .5)]
        print(f'{name}, ours {ours / 1000:.0f} kHz: gain with a bench of ' + ', '.join(text))
    print(f'{name}: engine needed for 5 times with packets and a bench of 20%: {vcs / (.85 / 5 - .05) / 1000:.1f} kHz')
