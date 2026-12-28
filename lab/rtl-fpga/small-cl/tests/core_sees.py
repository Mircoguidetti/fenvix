#!/usr/bin/env python3
"""Bits that no recording of this shape sees when they are held at 0, asked of the tests of the core (core-v4/prove4.py, through guasti4.py): random runs with a mask of one bit, other shapes,
other tables. It says which test sees each of them, and that the same tests pass with nothing held. A bit that is seen there is tested, by other tests than the replays: a reason to write beside it.

Usage: core_sees.py [--processes 3]"""
import argparse
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'core-v4'))
import guasti4  # noqa: E402

HELD = {
    'fnx4_macchina.sv maschera: 2': (guasti4.S, '|(ferm_w & maschera)', "|(ferm_w & maschera & 16'hFFFB)"),
    'fnx4_consegna.sv cf[]: 2': (guasti4.K, 'assign ferm_w = cf[DT];', "assign ferm_w = cf[DT] & 16'hFFFB;"),
}


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('--processes', type=int, default=3)
    a = p.parse_args()
    guasti4.GUASTI.update(HELD)
    bad = 0
    for name, test, message, seconds in guasti4.tutti([None, *HELD], a.processes):
        if name is None:
            bad += bool(test or message)
            print(f'nothing held: {f"WRONG, {test}: {message}" if test or message else f"all the {len(guasti4.PROVE)} tests pass"} [{seconds:.0f} s]', flush=True)
        else:
            bad += test is None
            print(f'{name}: {f"seen by {test}: {message[:120]}" if test else f"NOT SEEN {message}"} [{seconds:.0f} s]', flush=True)
    return bad


if __name__ == '__main__':
    sys.exit(main())
