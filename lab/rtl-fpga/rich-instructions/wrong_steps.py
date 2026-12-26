#!/usr/bin/env python3
"""A program with 5 wrong steps, to see that the comparison of `rich_model.py` with the chip says so also on a big one.
   wrong_steps.py NAME OUT            OUT.*: the program NAME, with the first bit of a step moved by one in 5 cores; its files have the right hashes"""
import random
import shutil
import sys

import rich_compile  # noqa: F401  (first: the folders)
import rich_isa
import rich_model


def main():
    name, out = sys.argv[1:]
    doc, words, data = rich_model.read_files(name)
    r, table = random.Random(1), rich_isa.paths.TABLE4
    for at in r.sample(sorted(k for k, ws in words.items() if any(w >> 70 for w in ws)), 5):
        i = r.choice([i for i, w in enumerate(words[at]) if w >> 70])
        op, v = rich_isa.core_read(table, words[at][i])
        right, (lo, w, pos) = v['fld'], v['fld'][1]
        v['fld'] = right[0], (lo ^ 1 if (lo ^ 1) + w <= 16 else lo - 1, w, pos)
        words[at][i] = rich_isa.core_word(table, op, **v)
        print(f'FPGA {at[0]}, core {at[1]}, word {i}, {op}: {right} -> {v["fld"]}')
    for end, content in rich_model.contents(doc, words, data).items():
        with open(out + end, 'wb') as f:
            f.write(content)
    shutil.copy(name + '.removed.txt', out + '.removed.txt')


if __name__ == '__main__':
    main()
