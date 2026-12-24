#!/usr/bin/env python3
"""A random program for the Rocket with 64 cores, so that at least half of its registers move (rule 6): integers, floating point, atomics, branches,
faults, and Sv39 pages seen at many random addresses. It never ends.
Core 0 first copies it from the ROM to the main memory: the ROM is not cached, and with 64 cores fetching from it each one ran 40 instructions in 75,000 cycles. The source of the numbers is fixed: the program is always the same.
Usage: python3 rocket_program.py OUT.S [CORES]     then rocket_generate.sh compiles it into the boot ROM (0x10000, at most 32 KB)."""
import random
import sys

CORES = int(sys.argv[2]) if len(sys.argv) > 2 else 1
# with many cores on one bus every store takes a line away from the others: fewer memory operations, mostly loads, and an address that depends on the core (x4)
WEIGHTS, LOADS = ((3, 3, 4, 2), 0.55) if CORES == 1 else ((4, 1, 5, 2), 0.8)
R = random.Random(20261224)
OUT = ["# written by rocket_program.py", ".option norvc", '.section .text.start, "ax", @progbits', ".globl _start"]
X = [f"x{i}" for i in (*range(6, 28),)]       # free registers; x28-x31 are ours, x5 belongs to the fault handlers
F = [f"f{i}" for i in range(32)]
MODES = ("rne", "rtz", "rdn", "rup", "rmm", "dyn")


def put(*lines): OUT.extend("  " + x for x in lines)
def x(): return R.choice(X)
def f(): return R.choice(F)


# pages: every table is one page of the main memory, entries are written only where an alias needs them
ROOT, L1_CODE, L1_DATA, L0_CODE, L0_DATA = (0x80000000 + p * 0x1000 for p in (8, 9, 10, 11, 12))
entries, code, data = {}, [], []
for kind, l1, l0, first, wanted in (("code", L1_CODE, L0_CODE, 0x80004, 14), ("data", L1_DATA, L0_DATA, 0x80000, 28)):
    blocks = R.sample(range(32), 4)
    for b in blocks:
        for i in range(8):
            rights = 0xCB if kind == "code" else R.choice((0xC7, 0xC7, 0xC7, 0xC3))      # some data pages are read only: they fault
            entries[l0 + 8 * (16 * b + i)] = (first + i % 4) << 10 | rights      # four pages of data, then four of code, then the tables
    for n in range(wanted):
        i2 = R.randrange(1, 512); i2 = i2 if (ROOT + 8 * i2) not in entries else R.choice([k for k in range(1, 512) if ROOT + 8 * k not in entries]); i1 = R.randrange(512)
        entries[ROOT + 8 * i2] = l1 >> 12 << 10 | 1; entries[l1 + 8 * i1] = l0 >> 12 << 10 | 1
        va = i2 << 30 | i1 << 21 | R.choice(blocks) << 16
        (code if kind == "code" else data).append(va - (1 << 39) if va >> 38 else va)


def integer():
    k = R.randrange(9)
    if k < 3: put(f"{R.choice(('add', 'sub', 'xor', 'or', 'and', 'sll', 'srl', 'sra', 'slt', 'sltu', 'addw', 'subw', 'sllw', 'sraw'))} {x()}, {x()}, {x()}")
    elif k < 5: put(f"{R.choice(('addi', 'xori', 'ori', 'andi', 'slti', 'addiw'))} {x()}, {x()}, {R.randrange(-2048, 2048)}")
    elif k == 5: put(f"lui {x()}, {R.randrange(1 << 20)}")
    elif k == 6: put(f"{R.choice(('mul', 'mulh', 'mulhu', 'mulhsu', 'mulw', 'div', 'divu', 'rem', 'remuw'))} {x()}, {x()}, {x()}")
    elif k == 7: put(f"{R.choice(('slli', 'srli', 'srai'))} {x()}, {x()}, {R.randrange(64)}")
    else: put(f"auipc {x()}, {R.randrange(1 << 20)}")


def memory():
    base = R.choice(("x28", "x29"))
    if R.random() < 0.15: put(f"li {base}, {R.choice(data) + 0x1000 * R.randrange(8) + 64 * R.randrange(32):#x}", *([f"add {base}, {base}, x4"] if CORES > 1 else []))
    size, load, store = R.choice(((8, "ld", "sd"), (8, "ld", "sd"), (8, "fld", "fsd"), (4, "lw", "sw"), (4, "flw", "fsw"), (2, "lhu", "sh"), (1, "lb", "sb")))
    offset = R.randrange(0, 2048 // size) * size + (R.random() < 0.02)
    reg = f() if load[0] == "f" else x()
    if R.random() < 0.12 and size == 8:
        put(f"addi x30, {base}, {R.randrange(128) * 8}", f"{R.choice(('amoadd.d', 'amoxor.d', 'amoswap.d', 'amomax.d', 'amominu.d', 'amoand.w', 'amoor.w'))} {x()}, {x()}, (x30)")
    elif R.random() < LOADS: put(f"{load} {reg}, {offset}({base})")
    else: put(f"{store} {reg}, {offset}({base})")


def floating():
    s = R.choice("ds"); m = R.choice(MODES); k = R.randrange(12)
    if k < 4: put(f"{R.choice(('fadd', 'fsub', 'fmul'))}.{s} {f()}, {f()}, {f()}, {m}")
    elif k < 6: put(f"{R.choice(('fmadd', 'fmsub', 'fnmadd', 'fnmsub'))}.{s} {f()}, {f()}, {f()}, {f()}, {m}")
    elif k == 6: put(f"fdiv.{s} {f()}, {f()}, {f()}, {m}" if R.random() < 0.6 else f"fsqrt.{s} {f()}, {f()}, {m}")
    elif k == 7: put(f"{R.choice(('feq', 'flt', 'fle'))}.{s} {x()}, {f()}, {f()}")
    elif k == 8: put(f"fcvt.{s}.{R.choice(('l', 'lu', 'w', 'wu'))} {f()}, {x()}, {m}" if s == "s" else f"fcvt.d.{R.choice(('l', 'lu'))} {f()}, {x()}, {m}")
    elif k == 9: put(f"fcvt.{R.choice(('l', 'lu', 'w', 'wu'))}.{s} {x()}, {f()}, {m}")
    elif k == 10: put(R.choice((f"fmin.{s} {f()}, {f()}, {f()}", f"fsgnjn.{s} {f()}, {f()}, {f()}", f"fclass.{s} {x()}, {f()}", f"fcvt.s.d {f()}, {f()}, {m}", f"fcvt.d.s {f()}, {f()}")))
    else: put(f"fmv.d.x {f()}, {x()}" if s == "d" else f"fmv.w.x {f()}, {x()}")


label = 0
def branch():
    global label
    label += 1; k = R.randrange(4)
    if k < 3: put(f"{R.choice(('beq', 'bne', 'blt', 'bgeu'))} {x()}, {x()}, 1{label:04d}f")
    else: put(f"jal {x()}, 1{label:04d}f")
    for _ in range(R.randrange(3)): integer()
    OUT.append(f"1{label:04d}:")


def handler(name, level):
    OUT.extend([".balign 4", f"{name}:"])
    put(f"csrw {level}scratch, x5", f"csrr x5, {level}epc", "addi x5, x5, 4", f"csrw {level}epc, x5", f"csrr x5, {level}scratch", f"{level}ret")


OUT.append("_start:")
put("li x5, 0x6000", "csrs mstatus, x5", "la x5, machine_fault", "csrw mtvec, x5", f"li x5, {0xB1F0}", "csrw medeleg, x5")
for i in range(7): put(f"li x5, {R.getrandbits(53):#x}", f"csrw pmpaddr{i}, x5")
put("li x5, -1", "srli x5, x5, 10", "csrw pmpaddr7, x5", f"li x5, {0x1F << 56 | sum(R.choice((1, 3, 4, 5, 7)) << 8 * i for i in range(7)):#x}", "csrw pmpcfg0, x5")
for r in X: put(f"li {r}, {R.getrandbits(64) - (1 << 63)}")
for i, r in enumerate(F): put(f"fmv.d.x {r}, {X[i % len(X)]}", f"xor {X[i % len(X)]}, {X[i % len(X)]}, {X[(i + 5) % len(X)]}")
for c in ("mcounteren", "scounteren"): put(f"csrw {c}, x6")
if CORES > 1:      # core 0 writes the tables, the others wait for the last entry
    put("csrr x4, mhartid", "slli x4, x4, 6", "beqz x4, 6f", f"li x30, {min(entries):#x}", "4:", "ld x31, 0(x30)", "beqz x31, 4b", "j 5f")
put("6:", "li x30, 0x10000", "la x31, tables", f"li x28, {0x80004000:#x}", "7:", "ld x29, 0(x30)", "sd x29, 0(x28)", "addi x30, x30, 8", "addi x28, x28, 8", "bltu x30, x31, 7b", "fence")
put("la x30, tables", "la x31, tables_end", "1:", "ld x28, 0(x30)", "ld x29, 8(x30)", "sd x29, 0(x28)", "addi x30, x30, 16", "bltu x30, x31, 1b", "5:")
put(f"li x5, {8 << 60 | ROOT >> 12:#x}", "csrw satp, x5", "sfence.vma", "fence.i", f"li x28, {data[0]:#x}", f"li x29, {data[1]:#x}")
put("li x5, 0x1000", "csrc mstatus, x5", "li x5, 0x800", "csrs mstatus, x5", f"li x5, {code[0]:#x} - 0x10000", "la x30, again", "add x5, x5, x30", "csrw mepc, x5", "mret")
OUT.append("again:")
for turn in range(R.randrange(1) + 26):
    put("la x30, supervisor_fault", "csrw stvec, x30")
    for _ in range(90): R.choices((integer, memory, floating, branch), WEIGHTS)[0]()
    if turn % 5 == 0: put(f"csrw fcsr, {x()}", "sfence.vma" if turn % 10 else "fence.i", f"csrrw {x()}, scounteren, {x()}")
    put("auipc x30, 0", f"li x31, {code[(turn + 1) % len(code)] - code[turn % len(code)]:#x}", "add x30, x30, x31", "2:", "jr x30")      # patched below
    OUT[-5:] = ["  la x30, 3f", f"  li x31, {code[(turn + 1) % len(code)] - code[turn % len(code)]:#x}", "  add x30, x30, x31", "  jr x30", "3:"]
put(f"li x31, {code[0] - code[26 % len(code)]:#x}", "la x30, again", "add x30, x30, x31", "jr x30")
handler("machine_fault", "m"); handler("supervisor_fault", "s")
OUT.extend([".balign 8", "tables:"])
for a, v in sorted(entries.items(), reverse=True): put(f".dword {a:#x}, {v:#x}")
OUT.append("tables_end:")
with open(sys.argv[1], "w") as g: g.write("\n".join(OUT) + "\n")
