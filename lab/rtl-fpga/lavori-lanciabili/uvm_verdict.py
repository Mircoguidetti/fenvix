"""The final sum of the UVM packets job (CONTROLLO-24-12-banco-uvm.md, check 7): how much faster than Verilator, bench included.

Inputs, one call per number of agents; times in microseconds per cycle:
  bench   today's bench on the CPU, or its corrected version if that is faster
  logic   the synthesizable part of the packets when Verilator runs it with one thread; on our side it is inside the FPGA
  uvm     what stays in UVM with the packets
  trips   host-FPGA trips per cycle, 10 us each (RT in obiettivo-uvm/dati.txt)
  bytes   time to move the bytes of the packets, us per cycle
  growth  operations of (chip + new logic) / operations of the chip, 1 or more
  chip    Verilator on lr10 without a bench: 107.87 (9.27 kHz with 28 threads, reported by Parendi) until we measure it
Verilator takes its faster way, with or without packets (OBIETTIVO.md, section 2). The verdict uses the case that is worst for us:
  - logic counts 0 for Verilator, because its threads could absorb it; a larger value can only raise our result;
  - our chip slows down with its operations and 15 % more, the spread seen between FPGAs of lr10 (schedule 2862 against 2408 with
    3.6 % fewer operations, lr10-program/results/lr10-compile.txt at 2ea5d561). Estimated: the engine does not run in this job.
Noise: call it twice, with the medians and with the lowest bench and the highest uvm of the repetitions. Only two yes make a yes.
Usage: python3 uvm_verdict.py            checks, exit 1 if one is wrong
       python3 uvm_verdict.py bench logic uvm trips bytes growth [chip]
"""
import random
import sys

TRIP, SPREAD, CHIP, TARGET = 10.0, 1.15, 107.87, 2.45


def speedup(bench, logic, uvm, travel, k, growth=1.0, chip=CHIP):
    return (chip + min(bench, logic + uvm)) / (chip / k * growth + uvm + travel)


def span(bench, logic, uvm, trips, bytes_us, growth, k, chip=CHIP):
    """(worst for us, best for us)"""
    if min(bench, logic, uvm, trips, bytes_us) < 0 or growth < 1 or chip <= 0:
        raise SystemExit('times and trips cannot be negative, growth is at least 1')
    travel = trips * TRIP + bytes_us
    return speedup(bench, 0, uvm, travel, k, growth * SPREAD, chip), speedup(bench, logic, uvm, travel, k, 1.0, chip)


def verdict(low, high):
    return 'yes' if low >= TARGET else 'no' if high < TARGET else 'open'


def checks():
    c = CHIP
    known = [  # uvm55.txt has logic 0 and packets 4 times lighter; the last two were found by reviewers
        ('engine 5.5, bench 20 %, no trip', speedup(c / 4, 0, c / 16, 0, 5.5), 4.35),
        ('engine 5.5, bench 20 %, travel 2.5', speedup(c / 4, 0, c / 16, 2.5, 5.5), 3.97),
        ('engine 5.5, bench 50 %, no trip', speedup(c, 0, c / 4, 0, 5.5), 2.89),
        ('engine 5.5, bench 50 %, travel 2.5', speedup(c, 0, c / 4, 2.5, 5.5), 2.75),
        ('engine 3, bench 20 %, travel 2.5', speedup(c / 4, 0, c / 16, 2.5, 3), 2.54),
        ('engine 3, bench 50 %, no trip', speedup(c, 0, c / 4, 0, 3), 2.14),
        ('Verilator keeps the bench of today when the logic is slow', speedup(60, 20, 50, 2.5, 5.5), 2.33)]
    wrong = [f'{n}: {v:.3f} instead of {e}' for n, v, e in known if abs(v - e) > 0.0051]
    if verdict(*span(43, 3, 10.75, 0.25, 0, 1, 3)) == 'yes':
        wrong.append('3 us of logic measured with one thread turn a no into a yes')
    r = random.Random(1)
    for _ in range(20000):      # nothing inside the declared ranges may be worse for us than the low end, or better than the high end
        b, l, u, t, y, g, k = r.uniform(0, 300), r.uniform(0, 300), r.uniform(0, 100), r.uniform(0, 1), r.uniform(0, 5), r.uniform(1, 2), r.uniform(3, 10)
        low, high = span(b, l, u, t, y, g, k)
        x = speedup(b, r.uniform(0, l), u, t * TRIP + y, k, r.uniform(1, g * SPREAD))
        if not low - 1e-9 <= x <= high + 1e-9:
            wrong.append(f'{b, l, u, t, y, g, k}: {x} outside {low}-{high}')
            break
    print('\n'.join(wrong) or f'{len(known) + 2} checks passed')
    return int(bool(wrong))


def main(a):
    if not a:
        return checks()
    if len(a) not in (6, 7):
        raise SystemExit(__doc__)
    *x, growth = map(float, a[:6])
    for k in (3.0, 5.5):
        low, high = span(*x, growth, k, *map(float, a[6:]))
        print(f'engine {k}x: from {low:.2f}x to {high:.2f}x; at least {TARGET}x: {verdict(low, high)}')
    return 0


sys.exit(main(sys.argv[1:]))
