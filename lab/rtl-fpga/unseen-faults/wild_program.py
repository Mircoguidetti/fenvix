"""The program of sw/wild.S with its random instructions, or that of sw/directed.S, as 8,192 words of 64 bits for the load port.

Usage: python3 -I wild_program.py OUT.hex SEED | --directed PART      needs clang with riscv64, ld.lld and llvm-objcopy, as lr10-all-cores/make_program.py
"""
import os
import random
import struct
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
out, part = sys.argv[1], int(sys.argv[3]) if sys.argv[2] == '--directed' else 0
r = random.Random(0 if part else int(sys.argv[2]))


def field(low, *choices):
    return lambda: r.choice(choices) << low


REGS = field(7, *range(32)), field(15, *range(32)), field(20, *range(32))
RD, RS1, RS2 = REGS
F3, IMM, F7 = field(12, *range(8)), lambda: r.getrandbits(12) << 20, field(25, 0, 0, 0, 32, 1, 1)
NEAR = lambda: (r.choice((0, 0, 1, 2, 4, 8, 16, 0xff8, 0xff0, 24, 32)) << 20)       # small distances from the pointer
FP = field(25, *(x << 2 | f for x in (0, 1, 2, 3, 4, 5, 11, 20, 24, 26, 28, 30, 8) for f in (0, 1)))
CSRS = field(20, 1, 2, 3, 0x100, 0x104, 0x105, 0x106, 0x140, 0x141, 0x142, 0x143, 0x144, 0x180, 0xc00, 0xc01, 0xc02, 0x300)
KINDS = [                                                   # weight, opcode, fields at random
    (10, 0x33, RD, RS1, RS2, F3, F7), (6, 0x3b, RD, RS1, RS2, F3, F7), (8, 0x13, RD, RS1, F3, IMM), (4, 0x1b, RD, RS1, F3, IMM),
    (12, 0x03, RD, RS1, F3, NEAR), (8, 0x23, RS1, RS2, field(12, 0, 1, 2, 3), field(7, 0, 0, 8, 16)), (6, 0x63, RS1, RS2, F3, field(7, 8, 16, 12, 24)),
    (2, 0x6f, RD, field(20, 8, 16, 4, 32)), (3, 0x67, RD, RS1, NEAR), (3, 0x67, field(7, 0, 0, 1, 5), field(15, 1, 5), field(20, 0, 4, 8)), (4, 0xef, field(20, 8, 16, 4, 32)), (2, 0x37, RD, lambda: r.getrandbits(20) << 12),
    (4, 0x07, RD, RS1, field(12, 2, 3), NEAR), (3, 0x27, RS1, RS2, field(12, 2, 3), field(7, 0, 8)), (12, 0x53, RD, RS1, RS2, F3, FP),
    (6, 0x43, RD, RS1, RS2, F3, field(25, *range(128))), (3, 0x4f, RD, RS1, RS2, F3, field(25, *range(128))),
    (6, 0x2f, RD, RS1, RS2, field(12, 2, 3), field(27, 0, 1, 2, 3, 4, 8, 12, 16, 20, 24, 28), field(25, 0, 1, 2, 3)),
    (4, 0x73, RD, RS1, field(12, 1, 2, 3, 5, 6, 7), CSRS), (3, 0x12000073, RS1, RS2), (1, 0x0f, field(12, 0, 1), IMM), (1, 0x73), (1, 0x10500073)]
kinds = [k for w, *k in KINDS for _ in range(w)]


def word():
    if r.random() < 0.2:                                    # two compressed ones, or anything
        return r.getrandbits(32)
    op, *fields = r.choice(kinds)
    for f in fields:
        op |= f()
    return op & 0xffffffff


with tempfile.TemporaryDirectory() as d:
    subprocess.run(['clang', '--target=riscv64', '-march=rv64g' + 'c' * (not part), '-mabi=lp64d', '-mno-relax', f'-Wa,-defsym,PART={part}', '-c',
                    f'{HERE}/sw/{"directed" if part else "wild"}.S', '-o', f'{d}/t.o'], check=True)
    subprocess.run(['ld.lld', '-Ttext=0x80000000', '-e', '_start', f'{d}/t.o', '-o', f'{d}/t.elf'], check=True)
    subprocess.run(['llvm-objcopy', '-O', 'binary', '-j', '.text', f'{d}/t.elf', f'{d}/t.bin'], check=True)
    with open(f'{d}/t.bin', 'rb') as h:
        text = h.read()
if len(text) > 0xe00:
    sys.exit(f'code is {len(text)} bytes')
image = bytearray(65536)
image[:len(text)] = text
if not part:
    PAGE = lambda p, bits: (0x80000 + p) << 10 | bits              # noqa: E731
    ROOT, SECOND = PAGE(2, 1), PAGE(3, 1)
    for entry, to in ((0x1000, ROOT), (0x1008, 0xdf), (0x1010, PAGE(0, 0xcf)), (0x1028, ROOT), (0x1ff8, ROOT), (0x2000, SECOND), (0x2008, PAGE(0, 0xdf)),
                      (0x2010, PAGE(0, 0xcf)), (0x2ff8, SECOND)):
        struct.pack_into('<Q', image, entry, to)
    struct.pack_into('<64Q', image, 0x3000, *(PAGE(p % 16, 0xcf | (p & 1) << 4) for p in range(64)))
    for i in range(0x4000, 0xc000, 4):
        struct.pack_into('<I', image, i, word())
    NUMBERS = (lambda: r.getrandbits(64), lambda: r.getrandbits(r.randrange(1, 64)), lambda: 0, lambda: r.randrange(1015, 1090) << 52 | r.getrandbits(3) << r.randrange(50),
               lambda: 0x80000000 + (r.getrandbits(16) & 0xfff8), lambda: 0xffffffff << 32 | r.getrandbits(1) << 31 | r.getrandbits(r.randrange(1, 24)),      # tiny singles
               lambda: r.getrandbits(r.randrange(1, 53)) | r.getrandbits(1) << 63, lambda: 0xffffffff << 32 | r.randrange(110, 160) << 23 | r.getrandbits(23))
    for i in range(0xc000, 0x10000, 8):
        struct.pack_into('<Q', image, i, r.choice(NUMBERS)())
with open(out, 'w', encoding='ascii') as h:
    h.writelines(f'{w:016x}\n' for (w,) in struct.iter_unpack('<Q', image))
print(f'{out}: code {len(text)} bytes, ' + (f'part {part}' if part else f'seed {sys.argv[2]}'))
