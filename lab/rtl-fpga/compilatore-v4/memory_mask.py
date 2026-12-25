"""MEM_MASK for the synthesis (O8, PIANO-lotti-invii.md §7): which cores of the FPGA are built with their local memory, bit c for core c. It must be
that of `--toro` and `--memorie-ogni` of `compila4.py`: the places come from the same function of the compiler.

Usage: python memory_mask.py --torus 12x8 --every 4        prints the value of the parameter MEM_MASK, as Verilog wants it
"""
import argparse

import dividi4

BITS = 2048                                                   # of MEM_MASK in fnx4_per_cl.sv and fnx_cl.sv


def mask(NX, NY, N):
    return sum(1 << c for c in dividi4.posti_memoria(NX, NY, N))


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--torus', required=True, help='NXxNY, for example 12x8')
    a.add_argument('--every', type=int, default=4, metavar='N', help='memories in 1 core out of N; 1 = in all of them')
    x = a.parse_args()
    try:
        NX, NY = (int(v) for v in x.torus.lower().split('x'))
    except ValueError:
        a.error(f'--torus {x.torus}: it is written NXxNY, for example 12x8')
    if NX < 1 or NY < 1 or NX * NY > BITS or not 1 <= x.every <= NX * NY:
        a.error(f'--torus {x.torus} --every {x.every}: from 1 to {BITS} cores, and N at most the cores')
    print(f"{BITS}'h{mask(NX, NY, x.every):x}")


if __name__ == '__main__':
    main()
