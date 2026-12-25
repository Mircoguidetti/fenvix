"""Table of the runs of both.py (results/both/*.jsonl): shortest period with deadline 0 and with deadlines, and the speed against the 19.96 kHz of Verilator.
speed = clock / cycles / 19.96, cycles = the longer of the period and of the computation with the 2.4 % of received words that both.py does not count.
Usage: table.py [folder]      second way, written apart: table.awk"""
import glob
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
KHZ, RECEIVE = 19.96, 1.024


def main():
    print('cores|stages|lane|exchange|cycles, deadline 0|last send|x at 250 MHz|x at 229.9|cycles with deadlines|x at 250 MHz|x at 229.9|computation|mistakes')
    for name in sorted(glob.glob(os.path.join(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'results', 'both'), '*.jsonl'))):
        rows = [json.loads(x) for x in open(name, encoding='utf-8')]
        if not rows:
            continue
        cores = 315 if '315' in os.path.basename(name) else 324
        cost = [max(r['period'], r['computation'] * RECEIVE) for r in rows]
        best = min(range(len(rows)), key=cost.__getitem__)
        out = [cores, rows[0]['L'], 'yes' if rows[0]['lane'] else 'no', rows[0]['X'], round(cost[0]), rows[0]['last_send']]
        out += [f'{mhz * 1000 / cost[0] / KHZ:.2f}' for mhz in (250, 229.9)]
        out += [round(cost[best])] + [f'{mhz * 1000 / cost[best] / KHZ:.2f}' for mhz in (250, 229.9)] if rows[0]['X'] else ['-'] * 3
        print('|'.join(map(str, out + [min(r['computation'] for r in rows), sum(len(r['wrong']) for r in rows)])))


main()
