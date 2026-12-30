"""Cost (ESTIMATED) of one trip run: one F2 machine on demand in us-east-1, its gp3 disk and its public IPv4 address, in euro with 22% VAT.
Prices and exchange rate: lab/rtl-fpga/f2-short-run/aws/cost.py (f2.6xlarge 1.98 $/h; two FPGAs cost twice, eight cost eight times). Times: limits.sh. Second way: cost.awk."""
import os
import re

GB_MONTH, IPV4, RATE, VAT, GB, MONTH_H = 0.08, 0.005, 1.0855, 1.22, 300, 730
t = {k: int(v) for k, v in re.findall(r'^([A-Z_]+)=([0-9]+)$', open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'limits.sh')).read(), re.M)}
for fpgas, price in ((1, 1.98), (2, 3.96), (8, 15.84)):
    for name, minutes in (('tipico', t['TYPICAL_MIN']), ('massimo', t['CAP_MIN'] + t['START_MAX_MIN'])):
        print(f'{fpgas} FPGA, {name}: {minutes} min, {minutes / 60 * (price + GB * GB_MONTH / MONTH_H + IPV4) / RATE * VAT:.2f} euro con IVA (stima)')
