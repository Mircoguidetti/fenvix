"""What the credits cost: cycles of the cores for each cycle of the chip, over the period of the program, on the whole CL and with one FPGA.
The host of the simulation looks at its rings again at once: what is measured is the journey, not the software. The time to start and to end a run,
that does not depend on how long it is, is taken away: it is the difference between two runs.

Usage: python3 credits.py [--cycles 200]"""
import argparse
import concurrent.futures
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import map as the_map  # noqa: E402

MEMORY = [('at once', (5, 5, 0, 1, 0, 8, 0)), ('200-800 cycles to read, up to 100 to write', (200, 800, 100, 1, 0, 8, 0)),
          ('200-800 cycles to read, up to 1500 to write', (200, 800, 1500, 1, 0, 8, 0))]
SHORT = 50


def cost(job):
    """(the cost, the cycles of the cores that a run takes more, however long)"""
    times, period, Q, cycles = job
    the_map.tools()
    chip, spent = the_map.chip, []
    doc, istr = next((d, i) for n, d, i in chip.small() if n == 'wide input and output')
    with the_map.Room(dict(doc, W=64, Q=Q, vcpl=period), istr, the_map.SMALL, times=times) as x:
        for n in (SHORT, SHORT + cycles):
            x.m.cl.bench_pace(x.m.b, 1)                             # a run may choose another
            before = x.m.cl.bench_count(x.m.b, 6)
            x.s.run(n, chip.sequences.STREAMING)
            spent.append(x.m.cl.bench_count(x.m.b, 6) - before)
            x.s.check_same()
    each = (spent[1] - spent[0]) / cycles
    return each / period, spent[0] - SHORT * each


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--cycles', type=int, default=200)
    a = a.parse_args()
    lines = [(name, times, period) for name, times in MEMORY for period in (80, 1000)]
    jobs = [(times, period, Q, a.cycles) for _name, times, period in lines for Q in (1, 2, 4)]
    the_map.tools()
    with concurrent.futures.ProcessPoolExecutor(4) as pool:
        got = list(pool.map(cost, jobs))
    for i, (name, _times, period) in enumerate(lines):
        print(f'memory of the host {name}; period {period}:', ', '.join(f'Q {Q}: {c:.2f} (and {more:.0f} cycles)' for Q, (c, more) in zip((1, 2, 4), got[3 * i:])))


if __name__ == '__main__':
    main()
