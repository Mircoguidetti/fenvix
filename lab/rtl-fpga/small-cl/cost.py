#!/usr/bin/env python3
"""How much the run on one real FPGA costs, and how much it does in its hours (STIMATO), before paying.
Usage: cost.py RECORDINGS          first way: from the files of record.py and the times measured on an f2.6xlarge on 21/12/2026
       cost.py --counted LOG       second way: from what small_run has really asked of the simulated card (LOG: on_the_circuit.py good)
What is counted: calls of the DMA and reads of registers of a round, one after the other, each with the median measured on F2 (lab/rtl-fpga/fase3a/risultati/corsa-21-12.txt, M7 and M6,
MISURATO); the time of the circuit; for one round out of 64, the waits of a trial. Not counted: the computer, that prepares the lots in the meantime.
The euros are those of f2-exchange-prep/aws/cost.py and core-v4-shell/aws/costo.py, which this program runs: no price is written here, only the exchange rate of the day of the decision."""
import os
import re
import struct
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, 'tests'), HERE]
import shape  # noqa: E402
import words as W  # noqa: E402

DMA, READ, WRITE = 26.9e-6, 0.97e-6, 0.1e-6                                   # seconds. WRITE: posted, never measured alone: STIMATO
MOST = 1024                                                                   # words in one call of the DMA (V4_DMA_MOST)
TRIAL, EVERY = 3 * 1.25e-3 + 1e-3, 64                                         # the waits of a trial, at most (replay.h: REPLAY_KEEP_US, REPLAY_WRONG_US); one round of every 64
WANTED = 1 << 24
USD_PER_EUR = 1.0695                                                          # ECB, 24/12/2026: the two programs still use an older one
CAPS = {'ore di FPGA': 68, 'sintesi': 20}                                     # EUR, docs/rtl-fpga/tabella-di-marcia/QUOTA-AWS.md


def lines(path, real):
    """at least so many lines for each round, in the ring that moves the least (FNXR, f2-exchange-prep/host/replay.h): one line for each message"""
    data = open(path, 'rb').read()
    _magic, _v, _n, _copies, lots, _vcycles, messages, *_ = struct.unpack_from('<10I', data)
    lot = [struct.unpack_from('<6i', data, 40 + 24 * i) for i in range(lots)]
    moved = {}
    for i in range(messages):
        which, _k, _w = struct.unpack_from('<3I', data, 40 + 24 * lots + 12 * i)
        a, b = lot[which][1:3]
        if real in (a, b):
            moved[a, b] = moved.get((a, b), 0) + 1
    return min(moved.values())


def first_way(folder):
    """{name: (seconds of a round, lines)}"""
    out = {}
    for name in sorted(x for x in os.listdir(folder) if x.endswith('.fnxw')):
        data = open(os.path.join(folder, name), 'rb').read()
        h, at = W.header(data), W.HEADER.size
        calls = [0, 0]                                                        # to the card, from the card
        period = 0
        for i in range(h['loads'] + h['states']):
            a, n = struct.unpack_from('<2I', data, at)
            count = n & 0x3FFFFFFF
            calls[i >= h['loads']] += -(-count // MOST)
            if a <= W.MACHINE < a + count and i < h['loads'] and not n & W.ZEROS:
                period = struct.unpack_from('<Q', data, at + 8 + 8 * (W.MACHINE - a))[0]
            at += 8 + (0 if n & W.ZEROS else 8 * count)
        assert period, name
        to, back = calls[0] + 1, calls[1] + 1 + bool(h['departures'])         # the run number; a piece read back, and the credits
        reads = 3 * to + back + 10
        circuit = h['until'] * period / (shape.SHAPE['MHZ'] * 1e6)
        out[name[:-5]] = (to + back) * DMA + reads * READ + 5 * WRITE + circuit + TRIAL / EVERY, lines(os.path.join(folder, name[:-7] + '.fnxr'), h['real'])
    return out


def second_way(log):
    """the calls that the simulated card has counted, all trials: 24 rounds and their opening. The time of the circuit is the simulated one, waits of the trials included: a round takes no longer"""
    out = {}
    for x in open(log):
        m = re.match(r'ok (\S+) .*\|asked: rounds (\d+), lines (\d+), writes (\d+), reads (\d+), DMA (\d+) and (\d+), cycles (\d+)', x)
        if m:
            rounds, moved, writes, reads, to, back, cycles = map(int, m.groups()[1:])
            out[m[1]] = ((to + back) * DMA + reads * READ + writes * WRITE + cycles * 4e-9) / rounds, moved / rounds
    return out


def hours():
    """how long small_run goes on, from the limits of the machine"""
    limits, payload = (open(os.path.join(shape.LAB, x)).read() for x in ('f2-exchange-prep/aws/limits.sh', 'small-cl/aws/small_payload.sh'))
    return (int(re.search(r'^RUN_MAX_MIN=(\d+)$', limits, re.M)[1]) - int(re.search(r'\bEND_BEFORE_MIN=(\d+)$', payload, re.M)[1])) / 60


def euros(script, folder, line):
    text = subprocess.run([sys.executable, os.path.join(shape.LAB, folder, script)], capture_output=True, text=True, check=True).stdout
    vat = float(re.search(r'^(?:USD_PER_EUR, VAT|CAMBIO, IVA) = [\d.]+, ([\d.]+)$', open(os.path.join(shape.LAB, folder, script)).read(), re.M)[1])
    return float(re.search(line + r': \d+ min, ([\d.]+) \$', text)[1]) / USD_PER_EUR * vat


def main():
    if len(sys.argv) not in (2, 3):
        raise SystemExit(__doc__)
    each = second_way(sys.argv[2]) if sys.argv[1] == '--counted' else first_way(sys.argv[1])
    assert len(each) == 74, f'{len(each)} recordings with their real FPGA, not 74'
    for name, (s, n) in sorted(each.items(), key=lambda x: -x[1][1] / x[1][0])[:3]:
        print(f'{name}: {1e3 * s:.2f} ms a round, {n:.0f} lines: {WANTED / n * s / 60:.0f} minutes for the 24 bits of the position')
    slow = max(each, key=lambda x: each[x][0])
    print(f'the slowest: {slow}, {1e3 * each[slow][0]:.2f} ms')
    first = sum(128 * s for s, _n in each.values())
    best = min(WANTED / n * s for s, n in each.values())
    share = (hours() * 3600 - first - best) / len(each)
    print(f'first round of all of them: {first:.0f} s; then the position: {best / 60:.0f} minutes; then {share / 60:.1f} minutes for each, {sum(share / s for s, _n in each.values()) / 1e6:.1f} million rounds in all')
    assert first + best < hours() * 3600 / 2, 'the position does not wrap in half of the time'
    run, cap = (euros('cost.py', 'f2-exchange-prep/aws', x) for x in ('corsa intera', 'tetto'))
    synthesis, longest = (euros('costo.py', 'core-v4-shell/aws', x) for x in ('tipico', 'tetto'))
    longest *= (1160 + 15) / (1100 + 15)                                      # FNX_AFI: the cap of small-cl/aws/tetto.sh
    print(f'FPGA: {run:.2f} EUR, at most {cap:.2f}; synthesis: {synthesis:.2f} EUR, at most {longest:.2f}; together {run + synthesis:.2f} EUR, at most {cap + longest:.2f}')
    assert cap <= CAPS['ore di FPGA'] and longest <= CAPS['sintesi'], 'over a cap that Mirco has approved'


if __name__ == '__main__':
    main()
