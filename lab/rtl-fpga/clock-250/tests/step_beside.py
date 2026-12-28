#!/usr/bin/env python3
"""The step of the FPGA (core-v4/rtl/fnx4_passo.sv) beside the one before the decision was made shorter, taken from git: same inputs, every output compared at every cycle.
   step_beside.py [--seeds 6] [--runs 3000] [--processes 4]          rc 1 if an output is different, or a fault is not seen
Agendas of 0, 1, 2, 3, 256 and any number of entries, several in a row on the same lot, Q from 1 to 7, runs that a reset breaks off, a start in the first cycle in which it can come,
stops, pauses, and one run in ten with arrivals and credits that make no sense: there too the two must agree."""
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
BEFORE = '75d488050'
FORMS = ((5, 3, 33), (14, 1, 0), (5, 2, 1), (3, 12, 6))          # L, DP, HMAX
FAULTS = {
    'the agenda starts from its second entry': ("ia <= '0;\n    else", "ia <= 1;\n    else"),
    'the entry after is not kept ready while stopped': ('if (scorre || riposo) begin voce_dopo', 'if (scorre) begin voce_dopo'),
    'the end of the agenda is not seen in advance': ('voce_dopo <= ag[ia]; ultima_dopo <= ia_ultima;', 'voce_dopo <= ag[ia]; ultima_dopo <= ultima;'),
    'the place after the last is not the first': ("ia <= ia_ultima ? '0 : ia + 1'b1;", "ia <= ia + 1'b1;"),
    'the first entry does not move on at the start': ('scorre = prep_inizio || passa;', 'scorre = passa;'),
    'arrived: looked at a cycle late': ('si_pronto[i] <= pr_n != 0;', 'si_pronto[i] <= pronti[i] != 0;'),
    'room: looked at a cycle late': ('si_posto[i] <= oc_n < q_max;', 'si_posto[i] <= occupati[i] < q_max;'),
    'room: one more': ('si_posto[i] <= oc_n < q_max;', 'si_posto[i] <= oc_n <= q_max;'),
    'the last Vcycle one early': ('n_ultimo <= n_resta == 2;', 'n_ultimo <= n_resta == 3;'),
    'a run of one Vcycle': ('n_ultimo <= n_vcycle == 1;', "n_ultimo <= 1'b0;"),
    'the pause one cycle longer': ('p_finita <= p_cnt == 1;', 'p_finita <= p_cnt == 0;'),
    'no pause of zero': ('p_finita <= PAUSA == 0;', "p_finita <= 1'b0;"),
    'a start too many while it drains': ("riposo && !(stato == FERMO && avvio)", 'riposo && !avvio'),
}


def build(folder, form, fault=None):
    old = subprocess.run(['git', '-C', LAB, 'show', f'{BEFORE}:./core-v4/rtl/fnx4_passo.sv'], capture_output=True, text=True, check=True).stdout
    with open(os.path.join(LAB, 'core-v4', 'rtl', 'fnx4_passo.sv'), encoding='utf-8') as f:
        new = f.read()
    if fault:
        assert new.count(FAULTS[fault][0]) == 1, (fault, new.count(FAULTS[fault][0]))
        new = new.replace(*FAULTS[fault])
    wide = lambda w: w.replace('$clog2(NAG)', '8').replace('$clog2(NLOT)', '6')
    head = re.sub('//.*', '', old[old.index(') (\n') + 3:old.index(');\n  localparam')])
    ports = [(d, wide(w or ''), n) for d, w, names in re.findall(r'(input|output)\s+logic\s*((?:\[[^\]]*\])?)\s*((?:\w+\s*,\s*)*\w+)\s*(?=,\s*(?:input|output)|$)', head.strip()) for n in re.split(r'\s*,\s*', names)]
    assert len(ports) == 46, len(ports)          # 29 inputs, 17 outputs
    par = '#(.L({}), .DP({}), .HMAX({}))'.format(*form)
    top = 'module top (\n' + ',\n'.join(f'  input logic {w} {n}' if d == 'input' else f'  output logic {w} a_{n}, output logic {w} b_{n}' for d, w, n in ports) + ');\n' + ''.join(
        f'  passo_{m} {par} u_{m} (' + ', '.join(f'.{n}({n})' if d == 'input' else f'.{n}({side}_{n})' for d, _w, n in ports) + ');\n' for m, side in (('old', 'a'), ('new', 'b')))
    top += '  wire same = {' + ', '.join(f'a_{n}' for d, _w, n in ports if d == 'output') + '} == {' + ', '.join(f'b_{n}' for d, _w, n in ports if d == 'output') + '};\n  export "DPI-C" function is_same;\n'
    top += '  function int is_same(); return int\'(same); endfunction\nendmodule\n'
    for n, t in (('old.sv', old.replace('module fnx4_passo #(', 'module passo_old #(')), ('new.sv', new.replace('module fnx4_passo #(', 'module passo_new #(')), ('top.sv', top)):
        with open(os.path.join(folder, n), 'w', encoding='utf-8') as f:
            f.write(t)
    with open(os.path.join(folder, 'show.h'), 'w', encoding='utf-8') as f:
        f.write('static void show(Vtop *d) {' + ''.join(f'if (d->a_{n} != d->b_{n}) printf(" {n} %llx %llx", (unsigned long long)d->a_{n}, (unsigned long long)d->b_{n});' for d, _w, n in ports if d == 'output') + '}\n')
    r = subprocess.run(['verilator', '--cc', '--exe', '--build', '-j', '1', '-O3', '--x-assign', 'unique', '--x-initial', 'unique', '-Wno-fatal', '-Wno-lint', '--top-module', 'top', '--public-flat-rw',
                        '-CFLAGS', f'-O2 -I{folder}', '-Mdir', os.path.join(folder, 'o'), *(os.path.join(folder, x) for x in ('old.sv', 'new.sv', 'top.sv')), os.path.join(HERE, 'step_beside.cpp')], capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(r.stderr[-2500:])
    return os.path.join(folder, 'o', 'Vtop')


def play(exe, seed, runs):
    r = subprocess.run([exe, str(seed), str(runs)], capture_output=True, text=True, timeout=1500)
    if r.returncode not in (0, 1) or not r.stdout.strip():
        raise RuntimeError(f'the bench stopped: {r.returncode} {r.stdout[-300:]} {r.stderr[-300:]}')
    return r.returncode == 0, r.stdout.strip().splitlines()[-1]


def faulty(fault):
    for form in FORMS:
        with tempfile.TemporaryDirectory() as d:
            exe = build(d, form, fault)
            for s in (1, 2):
                same, said = play(exe, s, 1500)
                if not same:
                    return said
    return None


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--seeds', type=int, default=6)
    a.add_argument('--runs', type=int, default=3000)
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    good = True
    with tempfile.TemporaryDirectory() as d, concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        folders = [os.path.join(d, str(i)) for i in range(len(FORMS))]
        for x in folders:
            os.mkdir(x)
        exes = list(pool.map(build, folders, FORMS))
        jobs = [(f, e, s) for f, e in zip(FORMS, exes) for s in range(1, a.seeds + 1)]
        for (form, _e, _s), (same, said) in zip(jobs, pool.map(lambda j: play(j[1], j[2], a.runs), jobs)):
            good &= same
            print('ok   ' if same else 'WRONG', 'L {}, DP {}, HMAX {}: '.format(*form) + said, flush=True)
        for f, said in zip(FAULTS, pool.map(faulty, FAULTS)):
            good &= bool(said)
            print('ok   ' if said else 'WRONG', f'fault, {f}: {said or "not seen"}', flush=True)
    print('THE SAME' if good else 'NOT PASSED')
    return not good


if __name__ == '__main__':
    sys.exit(main())
