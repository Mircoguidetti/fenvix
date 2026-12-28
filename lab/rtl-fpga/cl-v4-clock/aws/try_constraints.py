#!/usr/bin/env python3
"""The constraints of the crossing on the netlist of Yosys, with a fake Vivado: every line must find real registers and every crossing must have a limit.
   try_constraints.py [--save]     rc 1 if they do not pass, or if one of the faults on purpose does
MEASURED on the Yosys netlist; that the real Vivado reads the same names is not known until the first synthesis, and check_crossings.tcl stops it if not."""
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(ROOT, 'bench'))
import crossings  # noqa: E402
AWS = os.path.join(crossings.make_rtl.SHELL, 'aws')
sys.path.insert(0, AWS)
import make_clock  # noqa: E402

TCLSH = shutil.which('tclsh8.6') or shutil.which('tclsh') or '/home/claude/strumenti/inst-tcl/bin/tclsh8.6'


def run(d, name, xdc, cells, mhz, asked=None, extra=''):
    """(rc, output): the fake Vivado with the MMCM at `mhz` and the check that asks for `asked`"""
    paths = {k: os.path.join(d, f'{name}.{k}') for k in ('xdc', 'cells', 'extra')}
    for k, text in (('xdc', xdc), ('cells', cells), ('extra', extra)):
        with open(paths[k], 'w', encoding='utf-8') as f:
            f.write(text)
    mult, div = make_clock.mmcm(mhz)
    r = subprocess.run([TCLSH, os.path.join(HERE, 'fake_vivado.tcl'), paths['cells'], str(float(mult)), str(float(div)), paths['xdc'], os.path.join(AWS, 'check_crossings.tcl'), str(asked or mhz),
                        *([paths['extra']] if extra else [])], capture_output=True, text=True, cwd=d)
    return r.returncode, (r.stdout + r.stderr).strip()


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--save', action='store_true')
    a = a.parse_args()
    lines, good = [], []

    def say(ok, text):
        good.append(ok)
        lines.append(('ok    ' if ok else 'WRONG ') + text)
        print(lines[-1][:400], flush=True)
    with tempfile.TemporaryDirectory(prefix='constraints-') as d:
        net = crossings.Net(crossings.netlist(crossings.make_rtl.RTL))
        found = crossings.crossings(net)
        crossings.write_cells(net, found, os.path.join(d, 'cells'))
        cells = open(os.path.join(d, 'cells'), encoding='utf-8').read()
        for mhz in ('200', '187.5', '225', '250'):
            rc, out = run(d, 'good', make_clock.xdc(mhz, 1), cells, mhz)
            say(rc == 0 and 'CROSSING OK' in out and 'CRITICAL' not in out, f'{mhz} MHz: {out}')
            rc, out = run(d, 'linked', make_clock.xdc(mhz, 1), cells, mhz, extra='set linked 1; set finished 1')
            say(rc == 0 and 'CROSSING OK' in out and 'CRITICAL' not in out, f'{mhz} MHz, inside the shell of AWS: {out}')
        xdc = make_clock.xdc('200', 1)
        rows = [x for x in xdc.splitlines() if x and x[0] != '#']
        # one line missing at a time. `locked` has no clock: without its line nothing changes, there is no limit to miss
        for i, row in enumerate(rows):
            if row.startswith('set_false_path'):
                continue
            rc, out = run(d, 'missing', xdc.replace(row, ''), cells, '200')
            say(rc == 1 and 'WRONG' in out, f'without <{re.sub(r'.get_cells -hierarchical -filter|[*]g_queues.', '', row)[:90]}...>: {out.splitlines()[0]}')
        # the run of 28/12/2026: a name that the shell has already given to a clock of its own
        for name in ('clk_core', 'clk_hbm_ref', 'clk_main_a0'):
            rc, out = run(d, 'taken', re.sub(r'(?m)^(create_generated_clock -name )\S+', r'\g<1>' + name, xdc), cells, '200', extra='set linked 1')
            say(rc == 1 and '18-870' in out and f'is called clk_out_auto, not ' in out, f'the clock of the cores called {name}, inside the shell: {out.splitlines()[-2]}')
        rc, out = run(d, 'off_linked', make_clock.xdc('250', 0), ''.join(x + '\n' for x in cells.splitlines() if 'g_queues' not in x and not x.startswith('path')).replace(' clk_core ', ' clk_main_a0 '), '250', 'off', extra='set linked 1')
        say(rc == 0 and 'CROSSING OK' in out, f'built without the crossing, inside the shell: {out.splitlines()[0]}')
        logic = ''.join(f'cell u_crossing/g_queues.u_cred/out_reg[{i}]_i_1 none 0 LUT6\n' for i in range(16))
        rc, out = run(d, 'logic', xdc, cells + logic, '200', extra='set finished 1')
        say(rc == 0 and 'CROSSING OK' in out, f'logic called after a register, on the finished circuit: {out}')
        rc, out = run(d, 'early', xdc, cells, '200', extra='set skew_slack "Slack (VIOLATED) : -3.217ns"')
        say(rc == 0 and 'CROSSING OK' in out, f'skew not met before the routing, only an estimate: {out}')
        # built without the crossing: `off`, and nothing else
        for asked, there, clock, ok in (('off', 0, 0, True), ('off', 1, 1, False), ('off', 1, 0, False), ('off', 0, 1, False), ('250', 0, 0, False)):
            kept = cells if there else ''.join(x + '\n' for x in cells.splitlines() if 'g_queues' not in x and not x.startswith('path')).replace(' clk_core ', ' clk_main_a0 ')
            rc, out = run(d, 'off', make_clock.xdc('250', clock), kept, '250', asked)
            say((rc == 0 and 'CROSSING OK' in out) if ok else (rc == 1 and 'CROSSING WRONG' in out), f'asked for {asked}, built {"with" if there else "without"} the crossing, {"with" if clock else "without"} its clock: {out.splitlines()[0]}')
        drop = lambda pattern, new: re.sub(pattern, new, cells, flags=re.M)
        for what, args in {
            'no constraints at all': dict(xdc='', cells=cells, mhz='200'),
            'the constraints of 200 MHz, the MMCM at 225': dict(xdc=xdc, cells=cells, mhz='225', asked='200'),
            'the core clock does not exist': dict(xdc=xdc, cells=cells, mhz='200', extra='set core_period 0'),
            'a set_clock_groups that hides everything': dict(xdc=xdc + 'set_clock_groups -asynchronous\n', cells=cells, mhz='200'),
            'a set_false_path on the rows': dict(xdc=xdc + 'set_false_path -to [get_cells -hierarchical -filter {NAME =~ *g_queues.u_tx/out_reg*}]\n', cells=cells, mhz='200'),
            'a wire that goes round the queues': dict(xdc=xdc, cells=cells + 'path u_crossing/g_queues.u_control/st_reg[0] u_crossing/g_queues.u_control/in_reset_reg\n', mhz='200'),
            'registers with other names': dict(xdc=xdc, cells=drop(r'/meta_reg', '/first_reg'), mhz='200'),
            'no ASYNC_REG on the first register': dict(xdc=xdc, cells=drop(r'^(cell \S+/meta_reg\S* \S+) 1$', r'\1 0'), mhz='200'),
            'no ASYNC_REG on the second': dict(xdc=xdc, cells=drop(r'^(cell \S+/settled_reg\S* \S+) 1$', r'\1 0'), mhz='200'),
            'the skew not met on the finished circuit': dict(xdc=xdc, cells=cells, mhz='200', extra='set finished 1; set skew_slack "Slack (VIOLATED) : -3.217ns"'),
            'a crossing that arrives late on the finished circuit': dict(xdc=xdc, cells=cells, mhz='200', extra='set finished 1; set path_slack -0.001'),
            **{f'late on the finished circuit, only from {c}': dict(xdc=xdc, cells=cells, mhz='200', extra=f'set finished 1; set path_slack -0.001; set late_from {c}') for c in ('clk_main_a0', 'clk_core')},
            'no report of the skew on the finished circuit': dict(xdc=xdc, cells=cells, mhz='200', extra='set finished 1; set skew_slack ""'),
            'write_xdc that writes nothing, with the file of the last stage still there': dict(xdc=xdc, cells=cells, mhz='200', extra='set write_xdc_fails 1; close [open fnxk_constraints_in_use.xdc a]'),
            'the delay limit at 400 ns': dict(xdc=xdc.replace('datapath_only 4.000', 'datapath_only 400.000'), cells=cells, mhz='200'),
            'the delay limit of the rows at 5 ns': dict(xdc=re.sub(r'(?m)^(set_max_delay -datapath_only )4.000(.*mem_reg)', r'\g<1>5.000\2', xdc), cells=cells, mhz='200'),
            'the skew limit at 400 ns': dict(xdc=xdc.replace('set_bus_skew 4.000', 'set_bus_skew 400.000'), cells=cells, mhz='200'),
            'a limit without -datapath_only': dict(xdc=xdc.replace(' -datapath_only', ''), cells=cells, mhz='200'),
        }.items():
            rc, out = run(d, 'fault', **args)
            wrong = [x for x in out.splitlines() if re.search('CROSSING (WRONG|LATE)', x)]
            say(rc == 1 and bool(wrong) and ('LATE' in wrong[0]) == ('finished' in what), f'{what}: {wrong[0] if wrong else out[-200:]}')
    lines.append(f'{"ALL PASSED" if all(good) else "NOT PASSED"}: {len(good)} cases')
    print(lines[-1])
    if a.save:
        with open(os.path.join(ROOT, 'results', 'constraints.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(not all(good))


if __name__ == '__main__':
    main()
