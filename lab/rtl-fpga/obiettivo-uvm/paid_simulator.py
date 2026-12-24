"""Our estimated speed on Gemmini 16x16 (chip alone) against a paid simulator, through published paid/Verilator ratios."""
import csv, pathlib
rows = csv.DictReader(open(pathlib.Path(__file__).parents[1] / 'mercato/dati/velocita-commerciale-verilator.csv'), delimiter=';')
gem = [float(r['commerciale_hz']) / float(r['verilator1_hz']) for r in rows if r['fonte'] == 'GEM-DAC2025' and r['design'] == 'Gemmini']
verilator = (44199, 50935)  # cycles/s, one thread, measured: docs/rtl-fpga/luce-giro5-ia/RISULTATO.md section 4
ours = 250e6 / 3368         # clock / cycles per simulated cycle, 160 cores
print(f'ours {ours / 1000:.1f} kHz, {ours / verilator[1]:.2f}-{ours / verilator[0]:.2f} times Verilator')
for name, ratios in (('GEM on Gemmini', gem), ('Snyder on SweRV', (.23, .42))):
    paid = min(ratios) * verilator[0], max(ratios) * verilator[1]
    print(f'{name}: paid {paid[0] / 1000:.0f}-{paid[1] / 1000:.0f} kHz, ours {ours / paid[1]:.2f}-{ours / paid[0]:.2f} times')
