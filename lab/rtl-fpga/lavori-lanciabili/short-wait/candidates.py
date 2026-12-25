"""Reads the reports of run.sh and says what the rules written before the run say (STRADA-5.5x-25-12.md, par. 7).
Usage: candidates.py L5.rapporto.json [L7.rapporto.json ...]
For each L: the cycle (VCPL) and the last send of the program with the shortest period, the shortest cycle with X = 0, and the shortest
cycle among the saved schedules whose last send is not after 700 (a program made of one schedule per FPGA, all already computed)."""
import json
import sys

NEED = {250: 250000 / (5.5 * 19.96), 229.9: 229900 / (5.5 * 19.96)}
LATE = 700


def main():
    for path in sys.argv[1:]:
        r = json.load(open(path, encoding='utf-8'))
        lat, x = r['opzioni']['L'], r['opzioni']['exchange']
        good = [c for c in r['candidati'] if 'errore' not in c]
        bad = len(r['candidati']) - len(good)
        fpgas = sorted({c['p'] for c in good})
        chosen = sorted(r['scelti'], key=lambda c: c['p'])
        assert r['vcpl'] == max(c['vcpl'] for c in chosen)
        plain = {p: min((c['vcpl'], c['seme']) for c in good if c['p'] == p and not c['exchange']) for p in fpgas}
        early = {p: min(((c['vcpl'], c['ultimo_xsend']) for c in good if c['p'] == p and c['ultimo_xsend'] <= LATE), default=None) for p in fpgas}
        least = {p: min(c['ultimo_xsend'] for c in good if c['p'] == p) for p in fpgas}
        cycle, last, free = r['vcpl'], max(c['ultimo_xsend'] for c in chosen), max(v for v, _s in plain.values())
        print(f'L {lat}, exchange {x}, attempts {r["opzioni"]["semi"]}, schedules {len(good)} good and {bad} that do not fit')
        print(f'  cycle {cycle}  last send {last}  period {r["batches"]["period"]}  cycle with X = 0: {free}')
        print('  per FPGA: cycle', [c['vcpl'] for c in chosen], 'last send', [c['ultimo_xsend'] for c in chosen], 'X = 0', [plain[p][0] for p in fpgas])
        print('  per FPGA: words of the longest program', [c['programma'] for c in chosen], 'work for other FPGAs', [c['urgenti'] for c in chosen])
        print('  earliest last send ever seen per FPGA', [least[p] for p in fpgas], '-> chip', max(least.values()))
        same = {p: min((c['vcpl'], c['ultimo_xsend'], c['seme']) for c in good if c['p'] == p and c['exchange'] and c['ultimo_xsend'] <= last) for p in fpgas}
        print(f'  shortest cycle among the programs already made, last send not after {last}:', max(v[0] for v in same.values()), 'seeds', [same[p][2] for p in fpgas])
        print(f'  shortest cycle with every last send up to {LATE}:', max(v for v, _u in early.values()) if all(early.values()) else 'none', [early[p] for p in fpgas])
        for mhz, low, mid, high, now, late in ((250, 2224, 2424, 2524, 353, 700), (229.9, 2045, 2245, 2345, 269, 610)):
            a = 'enough alone' if cycle <= low else 'enough with richer instructions' if cycle <= mid else 'NOT DECIDED' if cycle <= high or free <= high - 50 else 'NOT ENOUGH'
            b = 'enough' if last <= now else 'NOT DECIDED' if last <= late else 'TOO LATE: measure the deadlines first'
            print(f'  rules at {mhz} MHz: computation {a}; exchange {b}')


main()
