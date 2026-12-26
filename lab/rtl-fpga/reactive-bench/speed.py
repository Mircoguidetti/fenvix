"""Speed of lr10 on 8 FPGAs, in times Verilator, when the test bench answers at every cycle.

usage: python speed.py [RUN]   -> CSV on stdout: table;exchange;case;clock_mhz;value;speed
RUN is the text of the compile run with the 60 RESULT rows (default: run2 of multi-fpga).
MEASURED: `cycles`, counted on real programs, but for an ESTIMATED exchange; the time of Verilator; the time of the benches, on other chips.
ESTIMATED: `cycles_reactive`, by the compiler; the clocks.
speed.awk computes the same tables without this program; `diff` must find nothing.
"""
import json
import pathlib
import statistics
import sys

RUN = pathlib.Path(__file__).parent / '../multi-fpga/github/results/run2-86c3a8fd2.txt'
VERILATOR = 1000 / 19.96                    # us for one cycle of the chip: 19.96 kHz on 64 cores
CLOCKS = 250.0, 229.9                       # MHz: the aim, the highest seen
BENCHES = 0.0, 1.29, 2.29, 17.1, 36.0, 56.9  # us for one cycle of the chip: see RISULTATI.md
EVERY = 1, 2, 5, 10, 20, 100, 1020              # cycles of the chip between two answers of the computer
BEST = {'lane': 2064, 'no-lane': 2228}      # the programs chosen in docs/rtl-fpga/multi-fpga/RISULTATI.md


def speed(cycles, clock, bench=0.0):
    return (VERILATOR + bench) / (cycles / clock + bench)


def main(run):
    rows = [json.loads(l[l.index('{'):]) | {'lane': l.split()[3]} for l in open(run) if l.startswith('RESULT ')]
    out = [('table', 'exchange', 'case', 'clock_mhz', 'value', 'speed')]
    for exchange in 1919, 2700:
        mine = [r for r in rows if r['exchange'] == exchange]
        assert len(mine) == 30
        middle = {}
        for name in 'cycles', 'cycles_reactive':
            values = sorted(r[name] for r in mine)
            middle[name] = statistics.median(values)
            for case, v in ('lowest', values[0]), ('median', middle[name]), ('highest', values[-1]):
                out += [('A ' + name, exchange, case, c, v, speed(v, c)) for c in CLOCKS]
        fast, slow = middle['cycles'], middle['cycles_reactive']
        typical = slow if exchange == 1919 else typical
        for c in CLOCKS:
            for b in BENCHES:
                out.append(('B bench time', exchange, f'{b:g} us', c, slow, speed(slow, c, b)))
            for n in EVERY:                 # the bench works only when it answers, the packets at every cycle; for us and for Verilator
                for b, p in (0.0, 0.0), (17.1, 1.29), (17.1, 2.29):
                    mean = fast + (slow - fast) / n
                    out.append(('C one answer every n cycles', exchange, f'n={n} {b:g} us, packets {p:g} us', c, mean, speed(mean, c, b / n + p)))
            for saved in 0, 288, 533:       # reading without the bell, on one of the two trips
                for earlier in 0, 250, 500, 1000:
                    v = max(slow - saved - earlier, fast)
                    for b in 0.0, 17.1:
                        out.append(('D levers', exchange, f'bell -{saved} outputs -{earlier} {b:g} us', c, v, speed(v, c, b)))
            for saved in 0, 288, 533:
                out.append(('E only the two trips', exchange, f'no logic at all, bell -{saved}', c, 2 * exchange - saved, speed(2 * exchange - saved, c)))
    for lane in 'lane', 'none':
        BEST[f'median, {lane}'] = statistics.median(r['cycles'] for r in rows if r['exchange'] == 1919 and r['lane'] == lane)
    for name, v in BEST.items():
        for c in CLOCKS:
            for slower in 1.0, 1.15:        # the logic of the answers may slow the clock: 15% is an old ESTIMATE of uvm-packets
                for b in 0.0, 1.29, 2.29:
                    out.append(('F answer in the FPGA', '-', f'{name} {b:g} us, clock / {slower:g}', c, v, speed(v, c / slower, b)))
    for c in CLOCKS:                        # the low end of the estimate of the exchange: 1,636 instead of 1,919
        for saved in 0, 288, 533:
            for case, v in ('no logic at all', 2 * 1636 - saved), ('lr10', typical - 2 * (1919 - 1636) - saved):
                out.append(('I exchange of 1636', 1636, f'{case}, bell -{saved}', c, v, speed(v, c)))
    for b in BENCHES[1:]:
        out.append(('G engine that takes no time', '-', f'{b:g} us', '-', 0, speed(0, 1, b)))
    for aim in 4.0, 5.5:
        for b in BENCHES:
            for c in CLOCKS:                # below zero: no engine is fast enough
                out.append((f'H cycles allowed for {aim:g}x', '-', f'{b:g} us', c, ((VERILATOR + b) / aim - b) * c, aim))
    for r in out:
        print(';'.join(f'{x:.1f}' if i == 4 and isinstance(x, (int, float)) else f'{x:.2f}' if i == 5 and isinstance(x, float) else str(x) for i, x in enumerate(r)))


if __name__ == '__main__':
    main(*(sys.argv[1:] or [RUN]))
