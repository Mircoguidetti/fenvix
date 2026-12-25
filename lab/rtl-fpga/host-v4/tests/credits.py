"""What the credits cost: cycles of the cores for each cycle of the chip, over the period of the program, on the whole CL and with one FPGA.
The host of the simulation looks at its rings all the time: what is measured is the journey, not the software.

Usage: python3 credits.py [--cycles 200]"""
import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import map as the_map  # noqa: E402

MEMORY = [('at once', (5, 5, 0, 1, 0, 8, 0)), ('200-800 cycles to read, up to 100 to write', (200, 800, 100, 1, 0, 8, 0)),
          ('200-800 cycles to read, up to 1500 to write', (200, 800, 1500, 1, 0, 8, 0))]


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--cycles', type=int, default=200)
    a = a.parse_args()
    the_map.tools()
    chip = the_map.chip
    doc, istr = next((d, i) for n, d, i in chip.small() if n == 'wide input and output')
    for name, times in MEMORY:
        for period in (80, 1000):
            line = []
            for Q in (1, 2, 4):
                with the_map.Room(dict(doc, W=64, Q=Q, vcpl=period), istr, the_map.SMALL, times=times) as x:
                    before = x.m.cl.bench_count(x.m.b, 6)
                    x.s.run(a.cycles, chip.sequences.STREAMING)
                    line.append(f'Q {Q}: {(x.m.cl.bench_count(x.m.b, 6) - before) / a.cycles / period:.2f}')
                    x.s.check_same()
            print(f'memory of the host {name}; period {period}:', ', '.join(line), flush=True)


if __name__ == '__main__':
    main()
