"""Cost (ESTIMATED) of the second short run: one f2.6xlarge on demand in us-east-1, its gp3 disk and its public IPv4 address, in euro with 22% VAT.
Nothing else is created. Prices and exchange rate are those of lab/rtl-fpga/fase3a/costo.py (f2.6xlarge 1.98 $/h, Price List API of 11/12/2026);
the disk is counted as 300 GB, the most launch.sh accepts. The times come from limits.sh. Second way: cost.awk."""
import os
import re

F2, GB_MONTH, IPV4 = 1.98, 0.08, 0.005
RATE, VAT, GB, MONTH_H = 1.0855, 1.22, 300, 730
t = {k: int(v) for k, v in re.findall(r'^([A-Z_]+)=([0-9]+)$', open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'limits.sh')).read(), re.M)}
for name, minutes in (('caso tipico', t['TYPICAL_MIN']), ('massimo', t['CAP_MIN'] + t['START_MAX_MIN'])):
    print(f'{name}: {minutes} min, {minutes / 60 * (F2 + GB * GB_MONTH / MONTH_H + IPV4) / RATE * VAT:.2f} euro con IVA (stima)')
