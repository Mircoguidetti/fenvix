"""Closing proof 5: random chips with a memory, one, two or three clocks and asynchronous resets (multi-clock-wrapper/fuzz_multi.py), whose benches also read
and write the words of the memory by name, at any moment. The ports at every instant and what is read by name are the ones of the chip, or the
wrapper stops with a message. The chips with an even number are made for 2 FPGAs.
Usage: venv/bin/python -I prova_clocks.py NEW_FOLDER [CHIPS with a memory] [FIRST SEED]"""
import os
import random
import re
import sys
import threading

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'multi-clock-wrapper'))
import common as K  # noqa: E402
import fuzz_multi as FM  # noqa: E402

plain_bench, plain_generate = FM.bench, K.generate
early, lock = {}, threading.Lock()


def bench(r, clocks, resets, inputs, outputs, names, **more):
    # each word twice, so that a third or more of the accesses is to the memory
    return plain_bench(r, clocks, resets, inputs, outputs, [*names, *((f'm[{k % 4}]', 8) for k in range(8))], **more)


def generate(folder, top, files, clocks=(), more=()):
    seed = int(os.path.basename(os.path.dirname(folder)))
    got = plain_generate(folder, top, files, clocks, [*more, '--F', '1' if seed % 2 else '2'])
    if not got[0]:
        text = open(os.path.join(folder, f'guscio_{top}.cpp')).read()
        with lock:
            early[seed] = int((re.search(r'"EARLY (\d+)', text) or [0, 0])[1])
    return got


def main(folder, chips='12', first='1'):
    FM.bench, K.generate = bench, generate
    seeds, s = [], int(first)
    while len(seeds) < int(chips):
        if 'reg [7:0] m [0:3];' in FM.chip(random.Random(s))[0]:
            seeds.append(s)
        s += 1
    # fuzz_multi.main takes a range: here the seeds are the ones of the chips with a memory
    FM.range = lambda a, b: seeds if (a, b) == (1, len(seeds) + 1) else range(a, b)
    bad = FM.main(folder, f'1:{len(seeds)}', '300', 'names')
    print(f'early reads: {sum(early.values())} in {sum(x > 0 for x in early.values())} chips of {len(early)}')
    return int(bad or not any(early.values()))


if __name__ == '__main__':
    K.main(main)
