#!/usr/bin/env python3
"""The program of the Rocket with 64 cores, so that at least half of its registers move (rule 6): integers, floating point, atomics, branches, faults,
and Sv39 pages seen at many random addresses. It never ends. The source of the numbers is fixed: the program is always the same.
The 64 cores share one bus, and every line that a cache takes asks all the other caches first. So the program uses few lines: it is short, each core has
its own lines of data, the page tables fill few lines, and the registers move because the same code and data are seen at another virtual address on every
turn (tables bases_code and bases_data).
Core 0 copies it from the ROM, which is not cached, to the main memory: read from the ROM, each core ran 40 instructions in 75,000 cycles.
Usage: python3 rocket_program.py OUT.S     then rocket_generate.sh compiles it into the boot ROM (0x10000, at most 32 KB)."""
import random
import sys

TURNS, LENGTH = 4, 70
WEIGHTS, LOADS = (4, 2, 5, 2), 0.55      # integer, memory, floating, branch
R = random.Random(20261224)
OUT = ["# written by rocket_program.py", ".option norvc", '.section .text.start, "ax", @progbits', ".globl _start"]
X = [f"x{i}" for i in (*range(6, 28),)]       # free registers; x3, x4 and x28-x31 are ours, x5 belongs to the fault handlers
F = [f"f{i}" for i in range(32)]
MODES = ("rne", "rtz", "rdn", "rup", "rmm", "dyn")


def put(*lines): OUT.extend("  " + x for x in lines)
def x(): return R.choice(X)
def f(): return R.choice(F)


# pages: every table is one page of the main memory, entries are written only where an alias needs them
ROOT, L1_CODE, L1_DATA, L0_CODE, L0_DATA = (0x80000000 + p * 0x1000 for p in (8, 9, 10, 11, 12))
entries, code, data = {}, [], []
def few(lines):
    """entries of a page table that fill few lines of 8, taken in pairs with opposite numbers so that every bit of the address changes"""
    half = R.sample(range(1, 32), lines // 2); return [8 * line + k for h in half for line in (h, 63 - h) for k in range(8)]


FREE = few(4)      # of the root: code and data use different entries
for kind, l1, l0, first, wanted in (("code", L1_CODE, L0_CODE, 0x80004, 14), ("data", L1_DATA, L0_DATA, 0x80000, 28)):
    blocks = [b for h in R.sample(range(16), 2) for b in (h, 31 - h)]; middle = few(2)
    for b in blocks:
        for i in range(8):
            rights = 0xCB if kind == "code" else R.choice((0xC7, 0xC7, 0xC7, 0xC3))      # some data pages are read only: they fault
            entries[l0 + 8 * (16 * b + i)] = (first + i % 4) << 10 | rights      # four pages of data, then four of code, then the tables
    for n in range(wanted):
        i2 = R.choice([k for k in FREE if entries.get(ROOT + 8 * k, l1 >> 12 << 10 | 1) == l1 >> 12 << 10 | 1]); i1 = R.choice(middle[4:])
        entries[ROOT + 8 * i2] = l1 >> 12 << 10 | 1; entries[l1 + 8 * i1] = l0 >> 12 << 10 | 1
        va = i2 << 30 | i1 << 21 | R.choice(blocks) << 16
        (code if kind == "code" else data).append(va - (1 << 39) if va >> 38 else va)

    for n in range(4):      # and four pages of 2 MB, which the TLB keeps apart from the others
        i1 = middle[n]; entries[l1 + 8 * i1] = 0x80000 << 10 | (0xCB if kind == "code" else 0xC7)
        va = R.choice([k for k in FREE if entries.get(ROOT + 8 * k) == l1 >> 12 << 10 | 1]) << 30 | i1 << 21 | (0x4000 if kind == "code" else 0)
        (code if kind == "code" else data).append(va - (1 << 39) if va >> 38 else va)
big = 4
bases = {}
for kind, found in (("code", code), ("data", data)):      # every page of 4 KB is seen from its four blocks and from both halves of a block
    many = [(v & ~0x1F0000) | b << 16 | half | (R.randrange(4) << 12 if kind == "data" else 0) for v in found[:-big] for b in sorted({k >> 7 & 31 for k in ((a - (L0_CODE if kind == "code" else L0_DATA)) for a in entries) if 0 <= k < 4096}) for half in (0, 0x4000)]
    R.shuffle(many); bases[kind] = (found[-big:] + many)[:64]; R.shuffle(bases[kind])


def physical(va):
    """walks our own tables: a wrong base would leave a core in an endless fault"""
    table = ROOT
    for level in (2, 1, 0):
        entry = entries[table + 8 * (va >> 12 + 9 * level & 511)]
        if entry & 0xE: return (entry >> 10 << 12) + (va & (1 << 12 + 9 * level) - 1)
        table = entry >> 10 << 12


assert all(physical(v + p) == 0x80004000 + p for v in bases["code"] for p in (0, 0x1FFC)) and all(physical(v) >> 14 == 0x80000000 >> 14 for v in bases["data"])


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
    if R.random() < 0.15: put(f"li {base}, {R.choice(data[:-big]) + 0x1000 * R.randrange(8):#x}", f"add {base}, {base}, x4")
    size, load, store = R.choice(((8, "ld", "sd"), (8, "ld", "sd"), (8, "fld", "fsd"), (4, "lw", "sw"), (4, "flw", "fsw"), (2, "lhu", "sh"), (1, "lb", "sb")))
    offset = R.randrange(64 // size) * size + (R.random() < 0.02)
    reg = f() if load[0] == "f" else x()
    if R.random() < 0.12 and size == 8:
        put(f"addi x30, {base}, {R.randrange(8) * 8}", f"{R.choice(('amoadd.d', 'amoxor.d', 'amoswap.d', 'amomax.d', 'amominu.d', 'amoand.w', 'amoor.w'))} {x()}, {x()}, (x30)")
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
# core 0 copies the program and writes the tables, the others wait for the last entry; the divisions keep them off the bus of the ROM
put("csrr x3, mhartid", "slli x4, x3, 6", "beqz x4, 6f", f"li x30, {min(entries):#x}", "4:", "ld x31, 0(x30)", *["div x28, x30, x30"] * 3, "beqz x31, 4b", "j 5f")
put("6:", "li x30, 0x10000", "la x31, tables", f"li x28, {0x80004000:#x}", "7:", "ld x29, 0(x30)", "sd x29, 0(x28)", "addi x30, x30, 8", "addi x28, x28, 8", "bltu x30, x31, 7b", "fence")
put("la x30, tables", "la x31, tables_end", "1:", "ld x28, 0(x30)", "ld x29, 8(x30)", "sd x29, 0(x28)", "addi x30, x30, 16", "bltu x30, x31, 1b", "5:")
put(f"li x5, {8 << 60 | ROOT >> 12:#x}", "csrw satp, x5", "sfence.vma", "fence.i", f"li x28, {data[0]:#x}", f"li x29, {data[1]:#x}")
put("li x5, 0x1000", "csrc mstatus, x5", "li x5, 0x800", "csrs mstatus, x5", f"li x5, {code[0]:#x} - 0x10000", "la x30, again", "add x5, x5, x30", "csrw mepc, x5", "mret")


def move(target):
    """the next turn runs at another address: x3 counts, the tables give the bases (x5 is free here: the fault handlers put it back)"""
    put("addi x3, x3, 1", "andi x30, x3, 63", "slli x30, x30, 3", "la x31, bases_data", "add x31, x31, x30", "ld x28, 0(x31)", "ld x29, 256(x31)", "add x28, x28, x4",
        "la x31, bases_code", "add x31, x31, x30", "ld x31, 0(x31)", f"la x30, {target}", "la x5, _start", "sub x30, x30, x5", "add x31, x31, x30", "jr x31")


OUT.append("again:")
for turn in range(TURNS):
    put("la x30, supervisor_fault", "csrw stvec, x30")
    for _ in range(LENGTH): R.choices((integer, memory, floating, branch), WEIGHTS)[0]()
    if turn % 5 == 0: put(f"csrw fcsr, {x()}", f"csrrw {x()}, scounteren, {x()}")
    move("again" if turn == TURNS - 1 else f"turn{turn + 1}")
    if turn < TURNS - 1: OUT.append(f"turn{turn + 1}:")
handler("machine_fault", "m"); handler("supervisor_fault", "s")
OUT.append(".balign 8")
for kind in ("data", "code"): OUT.append(f"bases_{kind}:"); put(*(f".dword {v:#x}" for v in (bases[kind] + bases[kind][:32] if kind == "data" else bases[kind])))
OUT.append("tables:")
for a, v in sorted(entries.items(), reverse=True): put(f".dword {a:#x}, {v:#x}")
OUT.append("tables_end:")
with open(sys.argv[1], "w") as g: g.write("\n".join(OUT) + "\n")
