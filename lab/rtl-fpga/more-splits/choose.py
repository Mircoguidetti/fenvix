"""Which partitions of the pool are worth a compilation (docs/rtl-fpga/more-splits/PIANO.md §1): first, which of the three loads of pool.py follows the
instructions that the compiler really made for the FPGAs of the four partitions compiled before; then the pool, from the lightest heaviest FPGA.

    python choose.py FOLDER         FOLDER: the .loads.json of pool.py, with ops-1-0.03, words-1-0.03, ops-2-0.03 and words-2-0.03 among them
"""
import glob
import json
import os
import statistics as st
import sys

LAB = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KNOWN = {'ops-1-0.03': 'ops-L5', 'words-1-0.03': 'words-L5', 'ops-2-0.03': 'ops-L5-split2', 'words-2-0.03': 'words-L5-split2'}
KINDS = 'ops', 'words', 'cost'


def compiled(name):
    with open(os.path.join(LAB, 'speed-ideas', 'results', name + '.rapporto.json'), encoding='utf-8') as f:
        return [x['istruzioni'] for x in sorted(json.load(f)['scelti'], key=lambda x: x['p'])]


def main():
    pool = {}
    for name in glob.glob(os.path.join(sys.argv[1], '*.loads.json')):
        with open(name, encoding='utf-8') as f:
            pool[os.path.basename(name)[:-len('.loads.json')]] = json.load(f)
    true = {s: compiled(n) for s, n in KNOWN.items()}
    good = []
    for kind in KINDS:
        x, y = [v for s in true for v in pool[s][kind]], [v for s in true for v in true[s]]
        slope, zero = st.linear_regression(x, y)
        error = st.pstdev(b - zero - slope * a for a, b in zip(x, y))
        first = min(true, key=lambda s: max(pool[s][kind]))
        print(f'{kind}: correlation {st.correlation(x, y):.4f}, error {error:.0f} instructions, instructions = {zero:.0f} + {slope:.4f} x load; the lightest of the four: {first};',
              *(f'{s} {zero + slope * max(pool[s][kind]):.0f} ({max(true[s])})' for s in true))
        if first == 'words-1-0.03':
            good.append((error, kind, slope, zero))
    if not good:
        sys.exit('no load puts words-1-0.03 first: count the real instructions')
    _error, kind, slope, zero = min(good)
    print('chosen load:', kind)
    for s in sorted(pool, key=lambda s: max(pool[s][kind])):
        loads = [zero + slope * v for v in pool[s][kind]]
        print(f'{s:16} heaviest {max(loads):.0f}, mean {st.mean(loads):.0f}, over the mean {max(loads) / st.mean(loads) - 1:.1%}, exchange weight {pool[s]["km1"]:.0f}', *(f'{v:.0f}' for v in loads))


if __name__ == '__main__':
    main()
