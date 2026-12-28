#!/usr/bin/env python3
"""Chooses the clock of the cores: finds the numbers of the MMCM and writes the two files that must always say the same thing,
../rtl/fnxk_clock_cfg.vh (read by the top) and cl_timing_user.xdc (read by Vivado).

   make_clock.py --mhz 200               writes both; stops if the MMCM cannot make exactly that frequency
   make_clock.py --mhz 250 --crossing 0  no generator and no queues, everything at 250 MHz
   make_clock.py --check                 rc 1 if the two files are not the ones this program writes for the same frequency
   --out DIR                             both in this folder: on the machine of AWS, and for the tests

The numbers (AMD DS923 and UG572, MMCME4): input 100 MHz, multiplier 2 to 128 and divider 1 to 128 in steps of 1/8, internal oscillator between
800 and 1,600 MHz. Whole dividers are preferred (a fractional one adds jitter), and then the fastest oscillator (less jitter)."""
import argparse
import os
import re
import sys
from fractions import Fraction as F

HERE = os.path.dirname(os.path.abspath(__file__))
INPUT, VCO = 100, (800, 1600)
LOWEST, HIGHEST = 170, 250                 # MHz. Below, the longest PCIS request gets too close to the 8 us of the shell; above, nobody has tried
QUEUES = ('u_tx', 'u_cr', 'u_rx', 'u_cred', 'u_cmd', 'u_wdata', 'u_b', 'u_rdata', 'u_ask', 'u_rsp')            # of ../rtl/fnxk_crossing.sv; cl-v4-clock/aws/try_constraints.py stops if one is missing
CLOCK = 'fnx_core_clk'                     # not a name of the shell (shell_clocks.txt): after link_design there is one clock for each name, and theirs come first. check_crossings.tcl says it again
LIMIT = 4.0                                # ns, for every crossing: one cycle of the faster clock


def mmcm(mhz):
    """(multiplier, divider) for exactly `mhz`, or SystemExit"""
    mhz = F(mhz)
    if not LOWEST <= mhz <= HIGHEST:
        raise SystemExit(f'{float(mhz):g} MHz: it must be between {LOWEST} and {HIGHEST}')
    if (mhz * 10).denominator != 1:
        raise SystemExit(f'{float(mhz):g} MHz: register 0x34 holds tenths of a MHz')
    found = []
    for d8 in range(8, 1025):
        m = mhz * F(d8, 8) / INPUT
        vco = m * INPUT
        if (m * 8).denominator == 1 and 2 <= m <= 128 and VCO[0] <= vco <= VCO[1] and (d8 == 8 or d8 >= 16):
            found.append((d8 % 8 == 0, vco, m, F(d8, 8)))
    if not found:
        raise SystemExit(f'{float(mhz):g} MHz: the MMCM cannot make it exactly')
    return max(found)[2:]


def cfg(mhz, crossing):
    m, d = mmcm(mhz)
    return f'''// Written by make_clock.py --mhz {float(F(mhz)):g} --crossing {crossing}: do not change it by hand, the constraints of Vivado say the same numbers.
`define FNXK_CROSSING {crossing}
`define FNXK_MHZ10 {int(F(mhz) * 10)}
`define FNXK_MULT {float(m):.3f}
`define FNXK_DIV {float(d):.3f}
'''


def xdc(mhz, crossing):
    m, d = mmcm(mhz)
    head = f'''# Written by make_clock.py --mhz {float(F(mhz)):g} --crossing {crossing}: do not change it by hand.
# The kit of AWS reads this file by name (synth_CL_TEMPLATE.tcl), only in the synthesis. From there on these lines are inside the checkpoint, and link_design
# executes them once more on the circuit inside the shell, after the constraints of the shell: they must hold there too.
'''
    if not crossing:
        return head + '# No crossing: the cores run on clk_main_a0, which the kit constrains by itself.\n'
    one = f'-datapath_only {LIMIT:.3f}'
    skew = '\n'.join(f'set_bus_skew {LIMIT:.3f} -from [get_cells -hierarchical -filter {{NAME =~ *g_queues.{q}/{p}/from_reg*}}] -to [get_cells -hierarchical -filter {{NAME =~ *g_queues.{q}/{p}/u_in/meta_reg*}}]'
                     for q in QUEUES for p in ('u_w', 'u_r'))
    return head + f'''
# The clock of the cores: 100 MHz * {float(m):g} / {float(d):g} = {float(F(mhz)):g} MHz
create_generated_clock -name {CLOCK} [get_pins -hierarchical -filter {{NAME =~ *u_clock/g_mmcm.u_mmcm/CLKOUT0}}]

# Everything that goes from one clock to the other is in fnxk_cross.sv, under these register names; read before the mapping, when no logic has them yet. No set_clock_groups: it would hide a wire that
# goes round them. checks: check_crossings.tcl
# registers and Gray pointers: the bits of a pointer may not be further apart than one cycle of the faster clock. One line for each pointer: Vivado
# compares all the paths of a line with each other (UG903), and two queues have nothing to do with each other
set_max_delay {one} -from [get_cells -hierarchical -filter {{NAME =~ *g_queues.*/from_reg*}}] -to [get_cells -hierarchical -filter {{NAME =~ *g_queues.*/u_in/meta_reg*}}]
{skew}
# rows of the queues: written at least three reading cycles before they are read
set_max_delay {one} -from [get_cells -hierarchical -filter {{NAME =~ *g_queues.*/mem_reg*}}] -to [get_cells -hierarchical -filter {{NAME =~ *g_queues.*/out_reg*}}]
# `locked` has no clock
set_false_path -to [get_cells -hierarchical -filter {{NAME =~ *g_queues.u_control/u_locked/meta_reg*}}]
'''


def paths(out):
    return (os.path.join(out, 'fnxk_clock_cfg.vh'), os.path.join(out, 'cl_timing_user.xdc')) if out else \
           (os.path.join(HERE, '..', 'rtl', 'fnxk_clock_cfg.vh'), os.path.join(HERE, 'cl_timing_user.xdc'))


def written(out=None):
    """(mhz, crossing) of the files that are there"""
    text = open(paths(out)[0], encoding='utf-8').read()
    return F(int(re.search(r'^`define FNXK_MHZ10 (\d+)$', text, re.M)[1]), 10), int(re.search(r'^`define FNXK_CROSSING ([01])$', text, re.M)[1])


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--mhz', type=F)
    p.add_argument('--crossing', type=int, choices=(0, 1), default=1)
    p.add_argument('--check', action='store_true')
    p.add_argument('--out')
    a = p.parse_args()
    if a.check:
        mhz, crossing = written(a.out)
        bad = [f for f, t in zip(paths(a.out), (cfg(mhz, crossing), xdc(mhz, crossing))) if open(f, encoding='utf-8').read() != t]
        print('\n'.join(f'{f} is not what make_clock.py writes for {float(mhz):g} MHz' for f in bad) or f'clock of the cores: {float(mhz):g} MHz, crossing {crossing}')
        return bool(bad)
    if a.mhz is None:
        p.error('--mhz or --check')
    if not a.crossing and a.mhz != 250:
        p.error('without the crossing the cores run at 250 MHz')
    for f, t in zip(paths(a.out), (cfg(a.mhz, a.crossing), xdc(a.mhz, a.crossing))):
        with open(f, 'w', encoding='utf-8') as o:
            o.write(t)
    return 0


if __name__ == '__main__':
    sys.exit(main())
