#!/usr/bin/env python3
"""The core with 5 stages or more (`SPLIT` in core-v4/rtl/fnx4_core.sv) beside the one of before, taken from git, with the lane and without: random programs, pauses, network, mailbox, the double zone of the registers, runs broken off in the middle, the core without memory, and the host while stopped; every output compared at every cycle.
   core_beside.py [--stages 5 6 14] [--no-memory 5] [--no-lane 5] [--seeds 8] [--programs 1500] [--processes 4]
Then its own faults, at 5 stages: each must be seen. The last one is a program that breaks the contract (LLD of a word with a write in flight): there the two may differ, and the bench sees it."""
import argparse
import concurrent.futures
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.dont_write_bytecode = True
BEFORE = '1db53d2bc'                     # the last commit with the calculation in the stage of the registers, whatever the number of stages

FAULTS = {
    'the word of the memory goes on a cycle early': ("begin mem_v <= mem_q; cas_v <= cas_q; end", "begin cas_v <= cas_q; end  assign mem_v = mem_q;"),
    'the word of the mailbox a cycle early': ("begin mem_v <= mem_q; cas_v <= cas_q; end", "begin mem_v <= mem_q; end  assign cas_v = cas_q;"),
    'the address with the value not registered': ("{1'b0, s2_base} + v0[15:0]", "{1'b0, s2_base} + rd0[15:0]"),
    'the predicate not registered': ("v2[0] ? 3'd3", "rd2[0] ? 3'd3"),
    'the second k of FSHR from the instruction after': ('.s1_k2(s2_k2)', '.s1_k2(s1_k2)'),
    'the last operand from the instruction after': ('.rd3(v3)', '.rd3(rd3)'),
    'a SEND with the core of the instruction after': (": s2_core}", ": s1_core}"),
    'the lane asked by the instruction after': ("LANE != 0 && s2_to_lane", "LANE != 0 && s1_to_lane"),
    'the port of the lane from the instruction after': ("{8'b0, s2_rd[10:8]}", "{8'b0, s1_rd[10:8]}"),
    'a value of the memory never becomes a write': ("(st_t[M] == 3'd2 || st_t[M] == 3'd6) ? 3'd1", "(st_t[M] == 3'd6) ? 3'd1"),
    'a value of the mailbox never becomes a write': ("(st_t[M] == 3'd2 || st_t[M] == 3'd6) ? 3'd1", "(st_t[M] == 3'd2) ? 3'd1"),
}


def build(folder, stages, fault=None, memory=1, lane=12):
    old = subprocess.run(['git', '-C', LAB, 'show', f'{BEFORE}:./core-v4/rtl/fnx4_core.sv'], capture_output=True, text=True, check=True).stdout
    with open(os.path.join(LAB, 'core-v4', 'rtl', 'fnx4_core.sv'), encoding='utf-8') as f:
        new = f.read()
    if fault:
        assert new.count(FAULTS[fault][0]) == 1, (fault, new.count(FAULTS[fault][0]))
        new = new.replace(*FAULTS[fault])
    ports = [(d, w, n) for d, w, names in re.findall(r'^  (input|output)\s+logic\s*(\[[^\]]*\])?\s*([\w, ]+?),?\s*(?://.*)?$', old[old.index(') (\n'):old.index('  localparam')], re.M) for n in names.replace(' ', '').split(',')]
    top = 'module top (\n' + ',\n'.join(f'  input logic {w} {n}' if d == 'input' else f'  output logic {w} a_{n},\n  output logic {w} b_{n}' for d, w, n in ports) + ');\n' + ''.join(
        f'  core_{m} #(.L({stages}), .MEM({memory}), .LANE({lane}), .W(16384), .CP(256), .XF(512), .P(4096)) u_{m} (' + ', '.join(f'.{n}({n})' if d == 'input' else f'.{n}({side}_{n})' for d, _w, n in ports) + ');\n'
        for m, side in (('old', 'a'), ('new', 'b'))) + 'endmodule\n'
    head = re.search(r'module fnx4_core #\((.*?)\) \(\n', old, re.S)[1]
    known = dict(re.findall(r'(\w+)\s*=\s*([^,\n)]+)', head), L=stages, W=16384, CP=256, XF=512, P=4096)
    top = re.sub(r'\[([^\]]*)\]', lambda m: '[' + re.sub(r'\b([A-Z]\w*)\b', lambda x: str(known.get(x[1], x[1])), m[1]) + ']', top.split(');\n', 1)[0]) + ');\n' + top.split(');\n', 1)[1]
    for n, t in (('old.sv', old.replace('module fnx4_core #(', 'module core_old #(')), ('new.sv', new.replace('module fnx4_core #(', 'module core_new #(')), ('top.sv', top)):
        with open(os.path.join(folder, n), 'w', encoding='utf-8') as f:
            f.write(t)
    rf = subprocess.run(['grep', '-rl', '--include=*.v', '--include=*.sv', 'module rf_diviso_rete256_lutram', LAB], capture_output=True, text=True).stdout.split()
    r = subprocess.run(['verilator', '--cc', '--exe', '--build', '-j', '1', '-O3', '--x-assign', 'unique', '--x-initial', 'unique', '-Wno-fatal', '-Wno-lint', '--top-module', 'top', '-CFLAGS', f'-O2 -DLST_STAGES={stages} -DLANE_NUMBER={lane}',
                        '-Mdir', os.path.join(folder, 'o'), *(os.path.join(folder, x) for x in ('old.sv', 'new.sv', 'top.sv')), os.path.join(LAB, 'core-v4', 'rtl', 'fnx4_alu.sv'), sorted(rf, key=len)[0],
                        os.path.join(HERE, 'core_beside.cpp')], capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(r.stderr[-1500:])
    return os.path.join(folder, 'o', 'Vtop')


def play(exe, seed, programs, strict=1):
    r = subprocess.run([exe, str(seed), str(programs), str(strict)], capture_output=True, text=True, timeout=1200)
    last = (r.stdout.strip().splitlines() or [''])[-1]
    found = re.search(r'DIFFERENCES (\d+)$', last)
    if r.returncode or not found:
        raise RuntimeError(f'the bench stopped: {r.returncode} {r.stdout[-200:]} {r.stderr[-200:]}')
    return int(found[1]), last


def one(job):
    fault, seeds, programs = job
    with tempfile.TemporaryDirectory() as d:
        exe = build(d, 5, fault)
        return any(play(exe, s, programs)[0] for s in range(1, seeds + 1))


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--stages', type=int, nargs='+', default=[5, 6, 14])
    a.add_argument('--no-memory', type=int, nargs='*', default=[5], help='stages for the core without memory')
    a.add_argument('--no-lane', type=int, nargs='*', default=[5], help='stages for the core of a machine without a lane')
    a.add_argument('--seeds', type=int, default=8)
    a.add_argument('--programs', type=int, default=1500)
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    good = True
    with tempfile.TemporaryDirectory() as d, concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        exes = {}
        forms = [(n, 1, 12) for n in a.stages] + [(n, 0, 12) for n in a.no_memory] + [(n, 1, 0) for n in a.no_lane]
        for n, m, k in forms:
            os.makedirs(os.path.join(d, f'{n}_{m}_{k}'))
            exes[n, m, k] = pool.submit(build, os.path.join(d, f'{n}_{m}_{k}'), n, None, m, k)
        for f in forms:
            for diff, said in pool.map(lambda s: play(exes[f].result(), s, a.programs), range(1, a.seeds + 1)):
                good &= diff == 0
                print('ok   ' if diff == 0 else 'WRONG', f'{f[0]} stages, {"" if f[1] else "no memory, "}{"" if f[2] else "no lane, "}{said}', flush=True)
        for f, seen in zip(FAULTS, pool.map(one, [(f, 3, 200) for f in FAULTS])):
            good &= seen
            print('ok   ' if seen else 'WRONG', f'fault, {f}: {"seen" if seen else "not seen"}', flush=True)
        if (5, 1, 12) in exes:
            diff, said = play(exes[5, 1, 12].result(), 1, 300, strict=0)
            good &= diff > 0
            print('ok   ' if diff else 'WRONG', 'programs that break the contract:', said)
    print('ALL AS IT SHOULD BE' if good else 'NOT PASSED')
    return not good


if __name__ == '__main__':
    sys.exit(main())
