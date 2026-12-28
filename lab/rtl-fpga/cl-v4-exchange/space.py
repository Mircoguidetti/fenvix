#!/usr/bin/env python3
"""Test 6 of docs/rtl-fpga/cl-v4-exchange/PIANO.md, and K1: block RAMs, URAMs and longest path, from Yosys. It is not Vivado: only an estimate.
   space.py [--save]      about 10 minutes; rc 1 if something is over the limits, or if a circuit that must be over them is not
First the top, on the ports of AWS: Yosys must read it and find no signal driven twice or by nobody, which Verilator lets through.
Yosys chooses the memory by itself (no -uram): so `ram_style` decides, as in Vivado, and the core of today has none. The circuits come
from `core-v4-shell/stima_yosys.py`, the times from `tempi_yosys.py`: a URAM starts and ends paths like a register.
The core comes in two forms: the one of the tests, mailbox in half a block RAM and queue of 512, and the one with fewer block RAMs, mailbox in LUTs and queue of 256
(fnx4_sizes.vh chooses). Yosys maps the whole CL at once, so a change anywhere moves paths that have nothing to do with it. For this every CL is made four times, with other
numbers in the version register (`stima.NEUTRO`): a path that the code makes long is long in all of them."""
import argparse
import glob
import json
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
NEW = [REPO(f) for f in make_rtl.cl_files(RTL) if not re.search(r'\.vlt$|fnxs_|fnxk_|exchange_|fnx_cl_f2', f)]
BEFORE = {os.path.basename(f): REPO(f) for f in glob.glob(os.path.join(HERE, 'frozen', 'before', '*.sv'))}      # the circuit before the exchange, with the ring
OLD = [BEFORE.get(os.path.basename(f), f) for f in NEW] + [REPO(os.path.join(LAB, 'core-v4-shell', 'rtl', 'fnx4_anello.sv'))]
assert len(BEFORE) == 3 and set(BEFORE.values()) < set(OLD)
E2 = [REPO(os.path.join(HERE, 'frozen', 'e2', 'fnx4_core.sv')) if os.path.basename(f) == 'fnx4_core.sv' else f for f in NEW]      # the core with the queue in a block RAM
CORE = lambda old, new: ('fnx4_core.sv', old, new)
NO_STYLE = (('fnx4_macchina.sv', ', .CAS_STYLE(CAS_STYLE), .LANE(LANE != 0 ? N : 0)) u_core', ') u_core'),      # the cores of before do not have these parameters
            ('fnx4_macchina.sv', '        .lane_v(tol_v[n]), .lane_port(tol_port[n]),\n', ''))
FEWER = '-GXF=256 -GCAS_STYLE="distributed"'                        # the form with fewer block RAMs
PLAIN = lambda name, style='ultra', bits='[63:0]': CORE(f'(* ram_style = "{style}" *) logic {bits} {name} [', f'logic {bits} {name} [')
# name: (files, module, parameters, change, is it within the limits?)
CORES = {
    'core': (NEW, 'fnx4_core', '', None, True),
    'core of E2': (E2, 'fnx4_core', '', None, False),
    'core before': (OLD, 'fnx4_core', '', None, False),
    'no ram_style on the program': (NEW, 'fnx4_core', '', PLAIN('im', bits='[WB-1:0]'), False),
    'no ram_style on the data': (NEW, 'fnx4_core', '', PLAIN('mem'), False),
    'no ram_style on the queue': (NEW, 'fnx4_core', '', PLAIN('xf', 'distributed', '[15:0]'), False),
    'core, fewer BRAMs': (NEW, 'fnx4_core', FEWER, None, True),
    'core, fewer BRAMs, queue of 512': (NEW, 'fnx4_core', FEWER.replace('256', '512'), None, True),
    'fewer, no ram_style on the queue': (NEW, 'fnx4_core', FEWER, PLAIN('xf', 'distributed', '[15:0]'), False),
    'fewer, no ram_style on the mailbox': (NEW, 'fnx4_core', FEWER, CORE('(* ram_style = CAS_STYLE *) ', ''), False),
}
TWINS = {'': None, **{f', twin {n}': stima.NEUTRO(n) for n in stima.NUMERI}}
WHOLE = {n + t: (files, 'fnx_cl', '-GNX=2 -GNY=2 ' + par, change, True) for n, files, par in (('CL 2 x 2', NEW, ''), ('CL of E2', E2, ''), ('CL before', OLD, ''), ('CL fewer BRAMs', NEW, FEWER))
         for t, change in TWINS.items()}
# paths made long on purpose: the first anywhere in the core, the others only at the queue and only at the mailbox
SLOW = {
    'a multiplication after the ALU': (NEW, 'fnx4_core', '', CORE("st_val[F] <= (s2_op == LST) ? {1'b0, v1[15:0]} : alu;", "st_val[F] <= (s2_op == LST) ? {1'b0, v1[15:0]} : 17'((32'(alu) * 32'(v1[15:0])) >> 7);"), True),
    'a multiplication after the queue': (NEW, 'fnx4_core', '', CORE('x_testa <= xf[x_rn[XB-1:0]];', "x_testa <= 16'((32'(xf[x_rn[XB-1:0]]) * 32'(vu)) >> 7);"), True),
    'a multiplication after the mailbox': (NEW, 'fnx4_core', FEWER, CORE('cas_q <= cas[k_ra];', "cas_q <= 16'((32'(cas[k_ra]) * 32'(vu)) >> 7);"), True),
}
ALL = {**WHOLE, **CORES, **SLOW}
MOST = dict(BRAM36=4.5, URAM=2)                                     # for each core
MOST_FEWER = dict(BRAM36=4, URAM=2)                                 # with the mailbox in LUTs: what is left is the registers
SLOWER = 1.02                                                       # how much longer than before the worst path may be
QUEUE = (1.81, 2.41, 3.01)                                          # ns, the paths of the queue measured when it went into LUTs. They may grow as much as the worst path
MAILBOX = (1.53, 2.03, 2.53)                                        # the same for the mailbox: far from the worst path of the core, which would hide a longer one
MAILBOX_CL = (2.43, 3.23, 4.03)                                     # and in the CL, the best of the twins: there the address of the host, which has its register outside the core, is a longer path.
# It was 2.13, 2.83, 3.53 in two twins and 2.43, 3.23, 4.03 in the other two; since the core with SPLIT it is the second in all four, with the same lines of Verilog from that register to the mailbox:
# a multiplexer more, chosen by Yosys, on a path that stays at 0.57-0.62 of the worst one of the CL
# With the mailbox in a block RAM the paths of the mailbox were 1.87, 2.17, 2.53 ns; the worst path of the CL is about twice as long


def one_or_why(name):
    """a broken circuit is made from the real file: if that is not as it should be, the text to break may be missing. The real circuits must still be judged"""
    try:
        return one(name)
    except AssertionError as e:
        if ALL[name][3] is None:
            raise
        return name, f'{name}: it cannot be made from the real file: {e}'


PLACES = {'queue': ('x_testa|x_r|x_w|xf', 'xf'), 'mailbox': ('cas_q|cas', 'cas')}      # signals, memory


def at_memory(js, module, r, which):
    """the worst path that starts or ends at the queue (its cells and its two counters, the word read and the word at its head) or at the mailbox (its cells, the word read)"""
    signals, memory = PLACES[which]
    parte, viene, arrivi = r
    with open(js, encoding='utf-8') as f:
        nets = json.load(f)['modules'][module]['netnames']
    mine = {b for n, x in nets.items() if re.search(rf'(^|\.)({signals})\b', n) and (module == 'fnx4_core' or '.u_core.' in n) for b in x['bits'] if isinstance(b, int)}
    regs = {chi[0] for b, (_ns, chi) in parte.items() if b in mine}      # by cell: Yosys takes the name away from most of these registers
    ends = [(b, a) for b, a in arrivi if a[0] in regs or re.search(rf'(^|\.){memory}\.\d', a[0])]
    starts = {b: (ns if chi[0] in regs else -99, chi) for b, (ns, chi) in parte.items()}
    assert regs and any(re.search(rf'(^|\.){memory}\.\d', a[0]) for _b, a in ends), f'{module}: the {which} is not in the netlist, or it is not in LUTs'
    out = []
    for wire in tempi.FILI:
        both = [tempi.peggiori(x, wire).get('', (-99,)) for x in ((starts, viene, arrivi), (parte, viene, ends))]
        out.append(max(both, key=lambda x: x[0]))
    return out


def one(name):
    files, module, par, change, _good = ALL[name]
    d = tempfile.mkdtemp(prefix='space-')
    try:
        stima.sintetizza(d, files, module, par, change, *(NO_STYLE if module == 'fnx_cl' and files in (OLD, E2) else ()))
        r = tempi.rete(os.path.join(d, 'b.json'), module)
        text = open(os.path.join(d, 'b.stat')).read()
        wide = stima.larghi(d, r) if module == 'fnx_cl' else None
        of = lambda which: at_memory(os.path.join(d, 'b.json'), module, r, which)
        at_queue = of('queue') if name.startswith(('CL 2 x 2', 'CL fewer')) or name in ('core', 'core, fewer BRAMs', *SLOW) else None
        at_mailbox = of('mailbox') if FEWER in par and change is None or name.startswith('CL fewer') or name == [*SLOW][2] else None
    finally:
        shutil.rmtree(d, ignore_errors=True)
    parte, _viene, arrivi = r
    uram = lambda chi: bool(re.search(r'\bmem\b|\bim\b', chi[0]))
    v = stima.conta(text)
    ends = (sum(ns == URAM_NS for ns, _chi in parte.values()), sum(uram(a) for _b, a in arrivi))
    from_uram = {}
    for wire in tempi.FILI:                                         # the worst path that starts at a URAM
        only = {b: x for b, x in parte.items() if x[0] == URAM_NS}
        w = tempi.peggiori(({**{b: (-99, chi) for b, (_ns, chi) in parte.items()}, **only}, _viene, arrivi), wire).get('')
        from_uram[wire] = w if w and w[0] > 0 else None
    return name, v, [tempi.peggiori(r, wire)[''] for wire in tempi.FILI], ends, from_uram, wide, at_queue, at_mailbox


def ratios(res, name, against):
    """for each twin of a circuit, its worst path with each wire against the shortest among the twins of the other. The twins, the nearest to it first, and the circuit with the real version number"""
    twins = lambda n: [[x[0] for x in res[n + t][1]] for t in TWINS if n + t in res]
    least = [min(x) for x in zip(*twins(against))]
    every = [[x / y for x, y in zip(t, least)] for t in twins(name)]
    return sorted(every, key=max), every[0]


def top(fault):
    """the problems that `check` finds in the top; `fault`: a zero of the old PCIM section left there"""
    aws = os.environ.get('AWS_FPGA_CL', '/home/claude/ext/aws-fpga-f3')
    d = tempfile.mkdtemp(prefix='space-')
    try:
        files = [os.path.join(aws, 'hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv'), *(f for f in make_rtl.cl_files(RTL) if not f.endswith('.vlt')), os.path.join(LAB, 'cl-v4-clock', 'bench', 'netlist_stubs.sv')]
        for f in [*files, os.path.join(aws, 'hdk/common/shell_stable/design/interfaces/cl_ports.vh'), os.path.join(aws, 'hdk/cl/examples/CL_TEMPLATE/design/cl_id_defines.vh'),
                  os.path.join(LAB, 'fase3/f2/fnx_cl_f2_defines.vh'), os.path.join(LAB, 'scambio-pcim/rtl/fnxs_crc.svh'), *(make_rtl.file(n, RTL) for n in make_rtl.HEADERS)]:
            shutil.copy(f, d)
        if fault:
            path, text = os.path.join(d, 'fnx_cl_f2.sv'), '  exchange_shell u_exchange ('
            new = make_rtl.change(open(path, encoding='utf-8').read(), [(text, "  assign cl_sh_pcim_awvalid = 1'b0;\n" + text)], 'the top')
            with open(path, 'w', encoding='utf-8') as f:
                f.write(new)
        stima.yosys(d, f'read_slang --threads 1 --top fnx_cl_f2 -GNX=2 -GNY=2 --blackboxed-module MMCME4_ADV --blackboxed-module BUFG {" ".join(os.path.basename(f) for f in files)}; tee -q -o c.txt check')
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
        res = {x[0]: x[1:] for x in pool.imap_unordered(one_or_why, ALL, chunksize=1)}
    res = {n: res[n] for n in ALL}
    failed = [res.pop(n)[0] for n in [*res] if len(res[n]) == 1]
    lines, bad = ['# Yosys 0.72, synth_xilinx -family xcup without -uram: MEASURED with Yosys, an ESTIMATE for Vivado',
                  f'{"":34s}{"LUT":>7s}{"in RAM":>8s}{"FF":>7s}{"BRAM36":>8s}{"URAM":>6s}   worst path in ns, wires of 0.2 0.3 0.4 ns: from -> to'], []
    for n, (v, t, *_rest) in res.items():
        lines.append(f'{n:34s}{v["LUT"]:7d}{v["LUTRAM"]:8d}{v["FF"]:7d}{v["BRAM36"]:8g}{v["URAM"]:6d}   ' + ' '.join(f'{x[0]:.2f}' for x in t) + f'  {t[0][2]} -> {t[0][3]}')
    clean, broken = top(False), top(True)
    lines.append(f'the top on the ports of AWS: {len(clean)} problems; with a zero of the old PCIM section left there: {"; ".join(broken) or "none"}')
    if clean or not any('cl_sh_pcim_awvalid' in x for x in broken):
        bad.append(f'the top: {clean[:3]}, and with the fault {broken[:3]}')
    within = lambda n: all(res[n][0][k] <= m for k, m in (MOST_FEWER if 'distributed' in ALL[n][2] else MOST).items())
    for n, (*_x, good) in CORES.items():                            # the real core comes first
        if n in res and within(n) != good:
            bad.append(f'{n}: {"over" if good else "within"} the limits')
    bad += failed
    new = res['CL 2 x 2']
    for o, core in (('CL before', 'core before'), ('CL of E2', 'core of E2')):
        old = res[o]
        lines.append(f'the 4 cores of the CL 2 x 2 against those of the {o}: {new[0]["BRAM36"] - old[0]["BRAM36"]:+g} BRAM36, {new[0]["URAM"] - old[0]["URAM"]:+d} URAM')
        if any(new[0][k] - old[0][k] != 4 * (res['core'][0][k] - res[core][0][k]) for k in MOST) or new[0]['URAM'] != 8:
            bad.append(f'the CL does not agree with its cores: {o}')
    few, cores = res['CL fewer BRAMs'], res['core, fewer BRAMs']
    lines.append(f'the CL 2 x 2 with fewer block RAMs against the CL 2 x 2: {few[0]["BRAM36"] - new[0]["BRAM36"]:+g} BRAM36, {few[0]["LUT"] + few[0]["LUTRAM"] - new[0]["LUT"] - new[0]["LUTRAM"]:+d} LUT')
    if any(few[0][k] - new[0][k] != 4 * (cores[0][k] - res['core'][0][k]) for k in MOST) or few[0]['BRAM36'] - new[0]['BRAM36'] != -2:
        bad.append('the CL with fewer block RAMs does not agree with its cores')
    say = lambda x: ' '.join(f'{a:.2f}' for a in x)
    for n, before, e2 in (('core', 'core before', 'core of E2'), ('CL 2 x 2', 'CL before', 'CL of E2'), ('core, fewer BRAMs', 'core before', 'core'), ('CL fewer BRAMs', 'CL before', 'CL 2 x 2')):
        times, real = ratios(res, n, before)
        lines.append(f'{n}: worst path {say(times[0])} times the one before, {say(ratios(res, n, e2)[0][0])} times that of the {e2}' +
                     (f' (the best of {len(times)} twins, {sum(max(t) <= SLOWER for t in times)} of them within the limit; the one with the real version number {say(real)} times the one before)' if len(times) > 1 else '') + '; from a URAM ' +
                     ', '.join(f'{x[0]:.2f} ns' for x in res[n][3].values() if x) + f' ({res[n][3][.2][2]} -> {res[n][3][.2][3]}); {res[n][2][0]} wires start at a URAM, {res[n][2][1]} end there')
        if max(times[0]) > SLOWER:
            bad.append(f'{n}: longest path {max(times[0]):.2f} times the one before')
        if not all(res[n][2]):
            bad.append(f'{n}: no path starts or ends at a URAM, so the times mean nothing')
    at_queue = lambda n: [q[0] / most for q, most in zip(res[n][5], QUEUE)]
    for n in ('core', 'core, fewer BRAMs', *(cl + t for cl in ('CL 2 x 2', 'CL fewer BRAMs') for t in TWINS)):
        lines.append(f'{n}: paths of the queue {say(x[0] for x in res[n][5])} ns, {say(at_queue(n))} times those of K1 ({res[n][5][0][2]} -> {res[n][5][0][3]})')
        if max(at_queue(n)) > SLOWER:
            bad.append(f'{n}: a path of the queue is {max(at_queue(n)):.2f} times that of K1')
    at_mailbox = lambda n: [q[0] / most for q, most in zip(res[n][6], MAILBOX_CL if n.startswith('CL') else MAILBOX)]
    for n in ('core, fewer BRAMs', *('CL fewer BRAMs' + t for t in TWINS)):
        lines.append(f'{n}: paths of the mailbox {say(x[0] for x in res[n][6])} ns, {say(at_mailbox(n))} times the yardstick ({"MAILBOX_CL" if n.startswith("CL") else "MAILBOX"}), '
                     f'{say(m[0] / w[0] for m, w in zip(res[n][6], res[n][1]))} times the worst path ({res[n][6][0][2]} -> {res[n][6][0][3]})')
    for n, all_of_it in (('core, fewer BRAMs', ['core, fewer BRAMs']), ('CL fewer BRAMs', ['CL fewer BRAMs' + t for t in TWINS])):      # as the worst path: long in all the twins
        longest = min(max(at_mailbox(x)) for x in all_of_it)
        if longest > SLOWER:
            bad.append(f'{n}: a path of the mailbox is {longest:.2f} times the yardstick')
    slow, slow_queue, slow_mailbox = SLOW
    if slow_mailbox in res:
        lines.append(f'{slow_mailbox}: paths of the mailbox {say(at_mailbox(slow_mailbox))} times; worst path of the core {say(ratios(res, slow_mailbox, "core")[1])} times')
        if min(at_mailbox(slow_mailbox)) <= SLOWER:
            bad.append(f'{slow_mailbox}: not seen')
    if slow in res:
        lines.append(f'{slow}: worst path {say(ratios(res, slow, "core before")[1])} times the one before')
        if min(ratios(res, slow, 'core before')[1]) <= SLOWER:
            bad.append(f'{slow}: not seen')
    if slow_queue in res:
        lines.append(f'{slow_queue}: paths of the queue {say(at_queue(slow_queue))} times those of K1')
        if min(at_queue(slow_queue)) <= SLOWER:
            bad.append(f'{slow_queue}: not seen')
    for o, mine in (('CL before', new), ('CL of E2', new), ('CL before', few)):          # 2: levels to the copies, that Yosys chooses: the limit of stima_yosys.py; 3: registers without a name, only counted
        if [mine[4][i] for i in (0, 1, 4)] != [res[o][4][i] for i in (0, 1, 4)] or mine[4][2][0] > max(stima.LIVELLI_COPIA, res[o][4][2][0]):
            bad.append(f'wires to all the cores: {mine[4]}, {o} {res[o][4]}')
    lines.append(f'registers that reach all the cores, and paths to the copies of their signals: {"NOT " if any("wires to all" in x for x in bad) else ""}as before and as in E2 (levels to the copies: {new[4][2][0]}, at most {stima.LIVELLI_COPIA})')
    lines.append('NOT PASSED: ' + '; '.join(bad) if bad else f'within the limits: at most {MOST["BRAM36"]} BRAM36 ({MOST_FEWER["BRAM36"]} with the mailbox in LUTs) and {MOST["URAM"]} URAM for each core, worst path at most {SLOWER} times the one before; '
                 f'the {sum(not c[4] for c in CORES.values())} cores that must be over them are, and the {len(SLOW)} slow paths made on purpose are seen')
    print('\n'.join(lines))
    if a.save:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        with open(os.path.join(HERE, 'results', 'space.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
