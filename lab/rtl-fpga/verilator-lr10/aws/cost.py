"""Cost of the run (ESTIMATED). What is counted: one on-demand Linux machine in us-east-1, on from the start to collect.sh or at most to the
ceiling (plus START_MIN), its gp3 disk and the public IPv4 address, in euro with 22% VAT. Written again in cost.awk.
Prices (AWS price list, index.csv of us-east-1 read on 2026-12-24) in prices.txt; gp3 0.08 $/GB-month, IPv4 0.005 $/h, 1.0855 $/euro and VAT
as in core-v4-shell/aws/costo.py; month = 730 h. Usage: python3 cost.py"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))


def read(name):
    return dict(x.strip().split('=', 1) for x in open(os.path.join(HERE, name)) if '=' in x and x[0] != '#')


T, PRICE = read('limits.sh'), read('prices.txt')
for machine in T['TYPES'].split(','):
    for name, minutes in (('early', int(T['EARLY_MIN'])), ('typical', int(T['TYPICAL_MIN']) + int(T['ALLCORES_MIN'])), ('ceiling', int(T['CEILING_MIN']) + int(T['START_MIN']))):
        dollars = minutes / 60 * (float(PRICE[machine]) + int(T['DISK_GB']) * 0.08 / 730 + 0.005)
        print(f'{machine} {name}: {minutes} min, {dollars:.2f} $ = {dollars / 1.0855 * 1.22:.2f} EUR with VAT')
