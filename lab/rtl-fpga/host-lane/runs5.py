"""Proof 3 of docs/rtl-fpga/host-lane/PIANO.md: the random sequences of `host-v4/tests/runs.py` (runs held, streamed and reactive, reads, deposits, snapshots,
restores, loads, errors), on the model of a machine with the lane, 1-3 FPGAs, with programs that have it on all, some or none of them, and programs of isa 4. After
every action every register, those of the lane included, is that of the reference.

Usage: python3 runs5.py [--sequences 1000] [--first 0] [--steps 25] [--processes 4] [--one]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import chip5  # noqa: E402
import runs  # noqa: E402  (of host-v4/tests)


def many(x):
    return runs.many(x, chip5.life)


if __name__ == '__main__':
    sys.exit(runs.main(many))
