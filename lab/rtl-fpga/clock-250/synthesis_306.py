#!/usr/bin/env python3
"""The numbers of docs/rtl-fpga/clock-250/SINTESI-306.md: what the run costs, how long, and how fast lr10 is at each clock. It calls nobody.
   What is counted: one m7i.4xlarge from the start to raccogli.sh, its disk and its address, with VAT. Prices as in core-v4-shell/aws/costo.py; the exchange is the ECB rate of 18/12/2026."""
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
with open(os.path.join(HERE, '..', 'core-v4-shell', 'aws', 'tetto.sh')) as f:
    T = {k: int(v) for k, v in re.findall(r'^(\w+)=(\d+)$', f.read(), re.M)}
DOLLARS_HOUR = 0.8064 + 200 * 0.08 / 730 + 0.005
USD_PER_EUR, VAT = 1.0704, 1.22
VERILATOR = 0.01996                                     # MHz: 19.96 kHz, measured (verilator-lr10/RISULTATI-MISURA.md)
PROGRAMS = {'2152, seen on the circuit, bears an exchange of 2600': 2152, '2046, only with an exchange up to 1992': 2046}


def euros(minutes):
    return minutes / 60 * DOLLARS_HOUR / USD_PER_EUR * VAT


if __name__ == '__main__':
    for name, m in (('early', T['PRESTO_MIN']), ('typical', T['TIPICO_MIN']), ('collected after 14 hours', 840), ('ceiling', T['TETTO_MIN'] + T['AVVIO_MIN'])):
        print(f'{name}: {m} min, {euros(m):.2f} EUR with VAT')
    print(f'one hour more: {euros(60):.2f} EUR')
    # second way for the time: 64 cores took 56 minutes of Vivado with 126,995 LUTs; the 306 cores have 704,017 after the synthesis (28/12)
    print(f'the time of 24/12 in proportion to the LUTs: {56 * 704017 / 126995 / 60:.1f} hours')
    for name, cycles in PROGRAMS.items():
        print(f'{name}: 5.5 times wants {5.5 * cycles * VERILATOR:.1f} MHz, 3 times {3 * cycles * VERILATOR:.1f}; ' + ', '.join(f'{f} MHz {f / cycles / VERILATOR:.2f}' for f in (250, 236.2, 229.9, 224.6, 200, 170)))
