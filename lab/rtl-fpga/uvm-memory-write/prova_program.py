"""Closing proof 2: a UVM test (program.sv, UVM 2020.3.2) writes a program in the memory of a chip with a PicoRV32 (chips/soc.v) by name and
runs it, twice, with one instruction and one datum changed while the second one runs. The chip in Verilator and the wrapper with 1 and 2 FPGAs
print the same lines (each output with its cycle, all the memory at the end), and the results of the first program are the ones
that Python computes. Usage: venv/bin/python -I prova_program.py WORK       about 5 minutes on 4 cores"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
G1 = os.path.realpath(os.path.join(HERE, '..', 'g1-g2'))
TOOLS = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
UVM = f'{TOOLS}/src-verilator/test_regress/t/uvm'
FILES = [f'{TOOLS}/src-picorv32/picorv32.v', os.path.join(HERE, 'chips', 'soc.v')]
N, DATA, OUT = 40, 256, 0x10000000


def imm(op, rd, f3, rs, x):
    return (x & 0xfff) << 20 | rs << 15 | f3 << 12 | rd << 7 | op


def store(rs2, rs1, x):
    return (x >> 5 & 0x7f) << 25 | rs2 << 20 | rs1 << 15 | 2 << 12 | (x & 31) << 7 | 0x23


def reg(f7, rd, f3, a, b):
    return f7 << 25 | b << 20 | a << 15 | f3 << 12 | rd << 7 | 0x33


def bne(a, b, x):
    x &= 0x1fff
    return (x >> 12) << 31 | (x >> 5 & 63) << 25 | b << 20 | a << 15 | 1 << 12 | (x >> 1 & 15) << 8 | (x >> 11 & 1) << 7 | 0x63


def program(first):
    """x5 = first; for k in 0..N-1: x5 = (x5 << 1) ^ data[k]; result[k] = x5; out = x5; at the end out = word 300; ebreak"""
    code = [0x10000237,                             # 0  lui  x4, 0x10000
            imm(0x13, 5, 0, 0, first),              # 1  addi x5, x0, first
            imm(0x13, 6, 0, 0, 4 * DATA),           # 2  addi x6, x0, DATA
            imm(0x13, 7, 0, 6, 4 * N),              # 3  addi x7, x6, 4N
            imm(0x03, 8, 2, 6, 0),                  # 4  lw   x8, 0(x6)
            imm(0x13, 5, 1, 5, 1),                  # 5  slli x5, x5, 1
            reg(0, 5, 4, 5, 8),                     # 6  xor  x5, x5, x8
            store(5, 6, 4 * 64),                    # 7  sw   x5, 256(x6)
            imm(0x13, 5, 0, 5, 0),                  # 8  addi x5, x5, 0
            store(5, 4, 0),                         # 9  sw   x5, 0(x4)
            imm(0x13, 6, 0, 6, 4),                  # 10 addi x6, x6, 4
            bne(6, 7, -4 * 7),                      # 11 bne  x6, x7, 4
            imm(0x03, 8, 2, 0, 4 * 300),            # 12 lw   x8, 1200(x0)
            store(8, 4, 0),                         # 13 sw   x8, 0(x4)
            0x00100073]                             # 14 ebreak
    return code


def values(seed):
    x, got = seed, []
    for _ in range(N):
        x = x * 1103515245 + 12345 & 0xffffffff
        got.append(x)
    return got


def expected(first, data):
    x, got = first, []
    for d in data:
        x = (x << 1 ^ d) & 0xffffffff
        got.append(x)
    return got


def run(command, log, errors=None):
    """errors: another file for stderr, where the wrapper writes its messages: in the same file they can cut a line of the bench"""
    with open(log, 'w') as fh, open(errors or os.devnull, 'w') as other:
        return subprocess.Popen(command, stdout=fh, stderr=other if errors else subprocess.STDOUT)


def main():
    work = os.path.abspath(sys.argv[1])
    os.makedirs(work, exist_ok=True)
    for part, (first, seed) in enumerate(((1, 7), (77, 11))):
        words = program(first) + [0] * (DATA - 15) + values(seed) + [0] * (300 - DATA - N) + [0xcafe0000 + part]
        with open(os.path.join(work, f'p{part}.hex'), 'w') as fh:
            fh.write('\n'.join(f'{x:08x}' for x in words) + '\n')
    going = [run([sys.executable, '-I', f'{G1}/genera.py', '--top', 'soc', '--verilog', *FILES, '--F', str(n), '--backdoor', '--accetta-rapporto', '--cicli-confronto', '1500',
                  '-o', f'{work}/gen{n}'], f'{work}/gen{n}.log') for n in (1, 2)]
    if [p.wait() for p in going] != [0, 0]:
        sys.exit('genera.py: ' + ' | '.join(open(f'{work}/gen{n}.log').read()[-400:] for n in (1, 2)))
    vlt, dpi = os.path.join(work, 'names.vlt'), f'{UVM}/v2020_3_2/dpi'
    with open(vlt, 'w') as fh:
        fh.write('`verilator_config\npublic_flat_rw -module "soc" -var "ram"\n')
    builds = {'chip': [*FILES, vlt, '--vpi', f'{dpi}/uvm_dpi.cc']}
    for n in (1, 2):
        builds[f'wrapper{n}'] = [f'{work}/gen{n}/guscio_soc.sv', f'{G1}/fnx_uvm.sv', f'{work}/gen{n}/guscio_soc.cpp', f'{G1}/uvm_dpi_fnx.cpp', '--vpi', f'{G1}/uvm_hdl_fnx.cpp',
                                 f'{G1}/guscio_comune.cpp', f'{G1}/nomi.cpp', os.path.realpath(f'{G1}/../fase2/modello/motore.cpp'), '-CFLAGS', f'-I{G1}', '-CFLAGS', '-std=c++17']
    going = {k: run(['verilator', '--binary', '--timing', '-j', '1', '-Wno-fatal', '-Wno-lint', '-Wno-style', '--x-assign', '0', '--x-initial', '0', '--top-module', 'tb',
                     '-CFLAGS', '-O1', '-CFLAGS', f'-I{dpi}', f'-I{UVM}/v2020_3_2', '-Mdir', f'{work}/{k}', f'{UVM}/uvm_pkg_all_v2020_3_2_dpi.svh', *x,
                     os.path.join(HERE, 'program.sv')], f'{work}/{k}.log') for k, x in builds.items()}
    for k, p in going.items():
        if p.wait():
            sys.exit(f'{k} does not build, see {work}/{k}.log')
    going = {k: run([f'{work}/{k}/Vtb', '+UVM_NO_RELNOTES', f'+PROGRAM={work}/p'], f'{work}/{k}.txt', f'{work}/{k}.err') for k in builds}
    lines, wrong = {}, 0
    for k, p in going.items():
        rc, text = p.wait(), open(f'{work}/{k}.txt').read()
        lines[k] = [x for x in text.split('\n') if x.startswith('RUN ')]
        errors = re.search(r'UVM_ERROR :\s+(\d+)', text)
        bad = rc or not errors or int(errors.group(1)) or len([x for x in lines[k] if 'trap 1' in x]) != 2 or lines[k] != lines['chip']
        wrong += bool(bad)
        print(f'{k}: {"WRONG" if bad else "ok"}: {len(lines[k])} lines, {sum("out" in x for x in lines[k])} outputs, {sum(x != y for x, y in zip(lines[k], lines["chip"]))} '
              f'different from the chip, UVM_ERROR {errors and errors.group(1)}, exit {rc}')
    outs = [int(x.split()[-1], 16) for x in lines['chip'] if ' out ' in x]
    want, other = expected(1, values(7)), expected(77, values(11))
    second = outs[N + 1:]
    ok = outs[:N + 1] == [*want, 0xcafe0000] and len(second) == N + 1 and second != [*other, 0xcafe0001] and second[0] == other[0] and second[-1] == 0x12345678
    print(f'{"ok" if ok else "WRONG"}: the first program gives what Python computes, the second one changes with the words written while it runs')
    sys.exit(bool(wrong or not ok))


if __name__ == '__main__':
    main()
