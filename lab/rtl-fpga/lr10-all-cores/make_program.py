"""Builds the program where every core works: 8,192 words of 64 bits for $readmemh and for the load port.

Usage: python3 -I make_program.py OUT.hex CORES LAPS REPS [--report [--packed]] [--wrong CORE]
The expected result of every core is worked out here, without the chip, and put in the program: core 0 compares.
--report: at the end core 0 also sends cycles and useful instructions of every core (read_report.py); same run up to there.
  With more than 63 cores, or with --packed, both numbers of a core go in one word: the mmio area is 1 KiB.
--wrong: one bit of the expected result of that core is changed (CORE = CORES: of the total): the test must not end with 1.
Needs clang with riscv64, ld.lld and llvm-objcopy.
"""
import argparse
import math
import os
import struct
import subprocess
import tempfile
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
M64 = 2 ** 64 - 1
K = 0x9e3779b97f4a7c15
CODE_LIMIT, EXPECTED, PARAMETERS, UNREAD = 0xc00, 0xc00, 0xfc0, 0xfff8


def signed(v, bits=64):
    v &= 2 ** bits - 1
    return v - 2 ** bits if v >> (bits - 1) else v


def bits_d(x):
    return struct.unpack('<Q', struct.pack('<d', x))[0]


def single(x):
    return struct.unpack('<f', struct.pack('<f', x))[0]                   # double to single, to nearest even


def bits_s(x):
    return signed(struct.unpack('<I', struct.pack('<f', x))[0], 32) & M64  # fmv.x.w extends the sign


def divide(a, b):
    """quotient towards zero and remainder with the sign of a"""
    q = abs(a) // abs(b)
    q = -q if (a < 0) != (b < 0) else q
    return q, a - q * b


def units(acc, reps, memory, fs0):
    for left in range(reps, 0, -1):
        word = bytearray(struct.pack('<Q', acc))
        word[1] = acc >> 9 & 0xff
        word[2:4] = struct.pack('<H', acc >> 21 & 0xffff)
        word[4:8] = struct.pack('<I', acc >> 5 & 0xffffffff)
        t3 = struct.unpack('<Q', word)[0]
        t3 = (t3 + signed(word[1], 8)) & M64 ^ struct.unpack('<H', word[2:4])[0]
        t3 = (t3 - struct.unpack('<i', word[4:8])[0]) & M64
        memory['lr'] = (memory['lr'] + t3) & M64
        acc ^= memory['lr']
        high = acc * K >> 64
        high_signed = (signed(acc) * signed(K) >> 64) & M64
        shifted = signed(acc, 32) >> 7
        acc = ((((acc + high) & M64) ^ high_signed) + shifted + (high < high_signed)) & M64
        x, y = float((acc & 0xffff) + 1), float((acc >> 16 & 0xffff) + 1)
        product = x * y
        fused = float(Fraction(fs0) * Fraction(y) + Fraction(x))           # one rounding, as fmadd.d
        difference = fused - product
        acc ^= bits_d(difference)
        acc = (acc + bits_s(single(single(difference) * single(fused)))) & M64
        acc ^= fused < product
        acc = (acc + int(fused)) & M64
        if left % 8 == 0:
            by = acc >> 40 | 1
            a, b, c = acc // by, divide(signed(acc), by)[1], divide(signed(acc, 32), signed(by, 32))[0]
            acc = ((acc ^ a) + b & M64) ^ signed(c, 32) & M64
            fs0 = x / y
            acc = (acc ^ bits_d(fs0)) + bits_d(math.sqrt(y)) & M64
            acc = (acc ^ bits_s(single(x / y))) + bits_s(single(math.sqrt(x))) & M64   # 53 >= 2 * 24 + 2: rounding twice is exact
        acc = (acc * K + left) & M64
    return acc, fs0


def result(core, cores, laps, reps):
    blocks = 64 // cores * 14 if cores <= 64 else 7
    acc, fs0, memory = core + 1, 0.0, {'lr': 0}
    for lap in range(laps):
        for j in range(1, blocks + 1):
            acc = ((acc ^ memory.get((j, (lap + 7) % 8), 0)) * K + j) & M64
            memory[j, lap % 8] = acc
        acc, fs0 = units(acc, reps, memory, fs0)
        acc ^= (lap + 1) * K & M64
    for j in range(1, blocks + 1):
        acc = (acc ^ memory[j, laps - 1]) * K & M64
    return acc


def code(packed=False):
    with tempfile.TemporaryDirectory() as d:
        subprocess.run(['clang', '--target=riscv64', '-march=rv64gc', '-mabi=lp64d', '-mno-relax', f'-Wa,-defsym,PACKED={int(packed)}', '-c', f'{HERE}/sw/all_cores.S', '-o', f'{d}/t.o'], check=True)
        subprocess.run(['ld.lld', '-Ttext=0x80000000', '-e', '_start', f'{d}/t.o', '-o', f'{d}/t.elf'], check=True)
        subprocess.run(['llvm-objcopy', '-O', 'binary', '-j', '.text', f'{d}/t.elf', f'{d}/t.bin'], check=True)
        with open(f'{d}/t.bin', 'rb') as h:
            return h.read()


def main():
    p = argparse.ArgumentParser()
    p.add_argument('out')
    for n in ('cores', 'laps', 'reps'):
        p.add_argument(n, type=int)
    p.add_argument('--report', action='store_true')
    p.add_argument('--packed', action='store_true')
    p.add_argument('--wrong', type=int, default=-1)
    a = p.parse_args()
    if not (1 <= a.cores <= 120 and 2 <= a.laps <= 4 and a.reps >= 8 and a.reps % 8 == 0 and -1 <= a.wrong <= a.cores):
        p.error('cores 1-120, laps 2-4 (from the second lap on data is read back; the scratch needs at most 4), reps a multiple of 8')
    if a.cores <= 64 and 64 % a.cores == 0:
        p.error('with this number of cores the last word belongs to a core: it must stay unread')
    text = code()
    if a.report and (a.packed or a.cores > 63):
        plain, text = text, code(packed=True)
        different = [i for i in range(len(plain)) if plain[i] != text[i]] if len(plain) == len(text) else [0, len(text)]
        if different[-1] - different[0] > 32:
            raise SystemExit('the report version differs from the program outside its own loop')
    if len(text) > CODE_LIMIT:
        raise SystemExit(f'code is {len(text)} bytes, the limit is {CODE_LIMIT}')
    results = [result(h, a.cores, a.laps, a.reps) for h in range(a.cores)]
    total = a.laps * a.cores * (a.cores + 1) // 2 + a.cores * a.laps * (a.laps + 1) // 2
    if a.wrong >= 0:
        if a.wrong == a.cores:
            total ^= 1
        else:
            results[a.wrong] ^= 1 << 17
    image = bytearray(65536)
    image[:len(text)] = text
    struct.pack_into(f'<{a.cores}Q', image, EXPECTED, *results)
    struct.pack_into('<5Q', image, PARAMETERS, a.cores, a.laps, a.reps, total, a.report)
    struct.pack_into('<Q', image, UNREAD, K)
    with open(a.out, 'w', encoding='ascii') as h:
        h.writelines(f'{w:016x}\n' for (w,) in struct.iter_unpack('<Q', image))
    print(f'{a.out}: code {len(text)} bytes, {a.cores} cores, {a.laps} laps, {a.reps} repetitions, total {total}'
          + (', report' if a.report else '') + (f', WRONG on purpose at {a.wrong}' if a.wrong >= 0 else ''))


if __name__ == '__main__':
    main()
