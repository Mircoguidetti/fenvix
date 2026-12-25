#!/usr/bin/env python3
"""Test 6 of docs/rtl-fpga/cl-v4-exchange/PIANO.md: block RAMs, URAMs and longest path, from Yosys. It is not Vivado: only an estimate.
   space.py [--save]      about 3 minutes; rc 1 if something is over the limits, or if a circuit that must be over them is not
First the top, on the ports of AWS: Yosys must read it and find no signal driven twice or by nobody, which Verilator lets through.
Yosys chooses the memory by itself (no -uram): so `ram_style` decides, as in Vivado, and the core of today has none. The circuits come
from `core-v4-shell/stima_yosys.py`, the times from `tempi_yosys.py`: a URAM starts and ends paths like a register."""
import argparse
import glob
import multiprocessing
import os
import re
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
sys.dont_write_bytecode = True
sys.path[:0] = [HERE, os.path.join(LAB, 'core-v4-shell')]
import make_rtl  # noqa: E402
import stima_yosys as stima  # noqa: E402
import tempi_yosys as tempi  # noqa: E402

URAM_NS = tempi.URAM_NS
REPO = lambda p: os.path.relpath(p, stima.RADICE)
RTL = os.environ.get('XCL_RTL')                                      # files that take the place of the real ones with the same name
NEW = [REPO(f) for f in make_rtl.cl_files(RTL) if not re.search(r'\.vlt$|fnxs_|exchange_|fnx_cl_f2', f)]
BEFORE = {os.path.basename(f): REPO(f) for f in glob.glob(os.path.join(HERE, 'frozen', 'before', '*.sv'))}      # the circuit before the exchange, with the ring
OLD = [BEFORE.get(os.path.basename(f), f) for f in NEW] + [REPO(os.path.join(LAB, 'core-v4-shell', 'rtl', 'fnx4_anello.sv'))]
assert len(BEFORE) == 3 and set(BEFORE.values()) < set(OLD)
PLAIN = lambda name: ('fnx4_core.sv', f'(* ram_style = "ultra" *) logic [63:0] {name} [', f'logic [63:0] {name} [')
# name: (files, module, parameters, change, is it within the limits?)
CORES = {
    'core with the URAMs': (NEW, 'fnx4_core', '', None, True),
    'core of today': (OLD, 'fnx4_core', '', None, False),
    'no ram_style on the program': (NEW, 'fnx4_core', '', PLAIN('im'), False),
    'no ram_style on the data': (NEW, 'fnx4_core', '', PLAIN('mem'), False),
}
WHOLE = {'CL 2 x 2': (NEW, 'fnx_cl', '-GNX=2 -GNY=2', None, True), 'CL 2 x 2 of today': (OLD, 'fnx_cl', '-GNX=2 -GNY=2', None, True)}
MOST = dict(BRAM36=5, URAM=2)                                       # for each core
SLOWER = 1.02                                                       # how much longer than today's the worst path may be


def one_or_why(name):
    """a broken circuit is made from the real file: if that is not as it should be, the text to break may be missing. The real circuits must still be judged"""
    try:
        return one(name)
    except AssertionError as e:
        if CORES.get(name, (0, 0, 0, None))[3] is None:
            raise
        return name, f'{name}: it cannot be made from the real file: {e}'


def one(name):
    files, module, par, change, _good = {**CORES, **WHOLE}[name]
    d = tempfile.mkdtemp(prefix='space-')
    try:
        stima.sintetizza(d, files, module, par, change)
        r = tempi.rete(os.path.join(d, 'b.json'), module)
        text = open(os.path.join(d, 'b.stat')).read()
        wide = stima.larghi(d, r) if module == 'fnx_cl' else None
    finally:
        shutil.rmtree(d, ignore_errors=True)
    c = {b: int(a) for a, b in re.findall(r'^ +(\d+) +([A-Z][A-Z0-9_]+)$', text, re.M)}
    parte, _viene, arrivi = r
    uram = lambda chi: bool(re.search(r'\bmem\b|\bim\b', chi[0]))
    v = dict(LUT=sum(n for k, n in c.items() if re.fullmatch('LUT[1-6]', k)), FF=sum(n for k, n in c.items() if k.startswith('FD')),
             BRAM36=c.get('RAMB36E2', 0) + c.get('RAMB18E2', 0) / 2, URAM=c.get('URAM288', 0) + c.get('URAM288_BASE', 0))
    ends = (sum(ns == URAM_NS for ns, _chi in parte.values()), sum(uram(a) for _b, a in arrivi))
    from_uram = {}
    for wire in tempi.FILI:                                         # the worst path that starts at a URAM
        only = {b: x for b, x in parte.items() if x[0] == URAM_NS}
        w = tempi.peggiori(({**{b: (-99, chi) for b, (_ns, chi) in parte.items()}, **only}, _viene, arrivi), wire).get('')
        from_uram[wire] = w if w and w[0] > 0 else None
    return name, v, [tempi.peggiori(r, wire)[''] for wire in tempi.FILI], ends, from_uram, wide


def top(fault):
    """the problems that `check` finds in the top; `fault`: a zero of the old PCIM section left there"""
    aws = os.environ.get('AWS_FPGA_CL', '/home/claude/ext/aws-fpga-f3')
    d = tempfile.mkdtemp(prefix='space-')
    try:
        files = [os.path.join(aws, 'hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv'), *(f for f in make_rtl.cl_files(RTL) if not f.endswith('.vlt'))]
        for f in [*files, os.path.join(aws, 'hdk/common/shell_stable/design/interfaces/cl_ports.vh'), os.path.join(aws, 'hdk/cl/examples/CL_TEMPLATE/design/cl_id_defines.vh'),
                  os.path.join(LAB, 'fase3/f2/fnx_cl_f2_defines.vh'), os.path.join(LAB, 'scambio-pcim/rtl/fnxs_crc.svh')]:
            shutil.copy(f, d)
        if fault:
            path, text = os.path.join(d, 'fnx_cl_f2.sv'), '  exchange_shell u_exchange ('
            new = make_rtl.change(open(path, encoding='utf-8').read(), [(text, "  assign cl_sh_pcim_awvalid = 1'b0;\n" + text)], 'the top')
            with open(path, 'w', encoding='utf-8') as f:
                f.write(new)
        stima.yosys(d, f'read_slang --threads 1 --top fnx_cl_f2 -GNX=2 -GNY=2 {" ".join(os.path.basename(f) for f in files)}; tee -q -o c.txt check')
        text = open(os.path.join(d, 'c.txt')).read()
        assert re.search(r'Found and reported \d+ problems', text), text[-500:]
        return re.findall(r'Warning: (.*)', text)
    finally:
        shutil.rmtree(d, ignore_errors=True)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--save', action='store_true')
    a = a.parse_args()
    changed = make_rtl.check()
    if changed:
        sys.exit('\n'.join(changed))
    with multiprocessing.get_context('fork').Pool(3) as pool:
        res = {x[0]: x[1:] for x in pool.imap_unordered(one_or_why, [*WHOLE, *CORES], chunksize=1)}
    failed = [res.pop(n)[0] for n in [*res] if len(res[n]) == 1]
    lines, bad = ['# Yosys 0.72, synth_xilinx -family xcup without -uram: MEASURED with Yosys, an ESTIMATE for Vivado',
                  f'{"":30s}{"LUT":>7s}{"FF":>7s}{"BRAM36":>8s}{"URAM":>6s}   worst path in ns, wires of 0.2 0.3 0.4 ns: from -> to'], []
    for n, (v, t, *_rest) in res.items():
        lines.append(f'{n:30s}{v["LUT"]:7d}{v["FF"]:7d}{v["BRAM36"]:8g}{v["URAM"]:6d}   ' + ' '.join(f'{x[0]:.2f}' for x in t) + f'  {t[0][2]} -> {t[0][3]}')
    clean, broken = top(False), top(True)
    lines.append(f'the top on the ports of AWS: {len(clean)} problems; with a zero of the old PCIM section left there: {"; ".join(broken) or "none"}')
    if clean or not any('cl_sh_pcim_awvalid' in x for x in broken):
        bad.append(f'the top: {clean[:3]}, and with the fault {broken[:3]}')
    within = lambda v, cores=1: all(v[k] <= m * cores for k, m in MOST.items())
    for n, (*_x, good) in CORES.items():                            # the real core comes first
        if n in res and within(res[n][0]) != good:
            bad.append(f'{n}: {"over" if good else "within"} the limits')
    bad += failed
    new, old = res['CL 2 x 2'], res['CL 2 x 2 of today']
    lines.append(f'the 4 cores of the CL 2 x 2 give back {old[0]["BRAM36"] - new[0]["BRAM36"]:g} BRAM36 and take {new[0]["URAM"] - old[0]["URAM"]} URAM')
    if old[0]['BRAM36'] - new[0]['BRAM36'] != 4 * (res['core of today'][0]['BRAM36'] - res['core with the URAMs'][0]['BRAM36']) or new[0]['URAM'] != 8:
        bad.append('the CL does not agree with its cores')
    for n, o in (('core with the URAMs', 'core of today'), ('CL 2 x 2', 'CL 2 x 2 of today')):
        times = [x[0] / y[0] for x, y in zip(res[n][1], res[o][1])]
        lines.append(f'{n}: worst path {" ".join(f"{x:.2f}" for x in times)} times the one of today; from a URAM ' +
                     ', '.join(f'{x[0]:.2f} ns' for x in res[n][3].values() if x) + f' ({res[n][3][.2][2]} -> {res[n][3][.2][3]}); {res[n][2][0]} wires start at a URAM, {res[n][2][1]} end there')
        if max(times) > SLOWER:
            bad.append(f'{n}: longest path {max(times):.2f} times the one of today')
        if not all(res[n][2]):
            bad.append(f'{n}: no path starts or ends at a URAM, so the times mean nothing')
    if [new[4][i] for i in (0, 1, 2, 4)] != [old[4][i] for i in (0, 1, 2, 4)]:            # 3: registers without a name, only counted
        bad.append(f'wires to all the cores: {new[4]}, today {old[4]}')
    else:
        lines.append('registers that reach all the cores, and paths to the copies of their signals: as today')
    lines.append('NOT PASSED: ' + '; '.join(bad) if bad else 'within the limits: at most 5 BRAM36 and 2 URAM for each core; the three circuits that must be over them are')
    print('\n'.join(lines))
    if a.save:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        with open(os.path.join(HERE, 'results', 'space.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
