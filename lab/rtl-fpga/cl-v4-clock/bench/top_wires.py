#!/usr/bin/env python3
"""Every wire of the top around the crossing, from the netlist that Yosys makes of fnx_cl_f2: each port of u_crossing, u_clock and u_fnx, and each port
of u_exchange, must have on its other end the port it is meant for, bit by bit, and nothing else.   top_wires.py [--rtl DIR]   rc 1 if one is wrong
The programs on the whole CL cannot see all of these: the false shell never makes a response wait, its IDs may all be the same, and the queue rx of a whole CL never fills."""
import argparse
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, HERE)
import crossings  # noqa: E402

make_rtl = crossings.make_rtl
UNUSED = 'ocl_wstrb'                                                 # of the exchange: the bridge writes whole words
TOP = 'top'                                                          # a port of the top, in place of the name of an instance


def meant():
    """[((instance, port), (instance, port))]"""
    x, e, b, c = 'u_crossing', 'u_exchange', 'u_fnx', 'u_clock'
    out = [((x, 'f_rx_pronto'), (e, 'rx_pronto')), ((x, 'c_rst_core'), (b, 'o_rst_core')), ((x, 'c_write_ahead'), (b, 'write_ahead')), ((x, 'rst_c_n'), (b, 'rst_n')), ((x, 'rst_f_n'), (e, 'rst_n')),
           ((x, 'clk_f'), (TOP, 'clk_main_a0')), ((e, 'clk'), (TOP, 'clk_main_a0')), ((c, 'clk_main_a0'), (TOP, 'clk_main_a0')), ((c, 'clk_hbm_ref'), (TOP, 'clk_hbm_ref')),
           ((x, 'clk_c'), (c, 'clk_core')), ((b, 'clk'), (c, 'clk_core')), ((x, 'locked'), (c, 'locked')), ((x, 'mmcm_rst'), (c, 'mmcm_rst'))]
    for n in [*(f'ocl_{n}' for n in make_rtl.OCL), *make_rtl.LINKS]:
        out += [((x, f'f_{n}'), (e, n)), ((x, f'c_{n}'), (b, n))]
    for n in make_rtl.PCIS:
        out += [((x, f'f_{n}'), (TOP, make_rtl.shell(n))), ((x, f'c_{n}'), (b, f'pcis_{n}'))]
    return out


def judge(modules):
    m = modules['fnx_cl_f2']
    cells = {n: m['cells'][n] for n in ('u_crossing', 'u_exchange', 'u_fnx', 'u_clock')}
    bits = lambda at: m['ports'][at[1]]['bits'] if at[0] == TOP else cells[at[0]]['connections'].get(at[1])
    word = lambda at: '.'.join(at)
    bad, done = [], {('u_exchange', UNUSED)}
    pairs = meant()
    ports = {n: modules[c['type']]['ports'] for n, c in cells.items()}          # of the module: Yosys leaves out of a cell the ports that are open
    # what goes from the exchange to the shell was there before: `.*`, so the port of the top has the same name
    seen = {p for pair in pairs for p in pair}
    pairs += [(('u_exchange', p), (TOP, p)) for p in ports['u_exchange'] if ('u_exchange', p) not in seen and p != UNUSED]
    for a, b in pairs:
        done |= {a, b}
        if b[0] == TOP and b[1] not in m['ports'] or bits(a) is None or bits(b) is None:
            bad.append(f'{word(a)} is not connected to {word(b)}: one of the two ports is open, or not there')
        elif bits(a) != bits(b) or not all(isinstance(x, int) for x in bits(a)) or len(set(bits(a))) != len(bits(a)):
            bad.append(f'{word(a)} is not connected to {word(b)}')
    for n in cells:
        bad += [f'nobody has said where {n}.{p} goes' for p in ports[n] if (n, p) not in done and not (n == 'u_fnx' and p.startswith(('t_', 'o_')))]
    # the reset of the 250 side: two registers after the port
    regs = {c['connections']['Q'][0]: c['connections'] for c in m['cells'].values() if c['type'] == '$dff' and len(c['connections']['Q']) == 1}
    at = cells['u_crossing']['connections']['rst_f_n'][0]
    for _ in range(2):
        if at not in regs or regs[at]['CLK'] != m['ports']['clk_main_a0']['bits']:
            bad.append('the reset of the 250 side does not come from rst_main_n through two registers')
            break
        at = regs[at]['D'][0]
    else:
        if [at] != m['ports']['rst_main_n']['bits']:
            bad.append('the reset of the 250 side is not rst_main_n')
    return bad, len(pairs), sum(len(bits(a) or ()) for a, _b in pairs)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--rtl', default=os.path.join(crossings.ROOT, 'rtl'))
    bad, n, bits = judge(crossings.netlist(a.parse_args().rtl, flat=False))
    print('\n'.join('WRONG ' + b for b in bad) or f'{n} connections of the top around the crossing, {bits} bits: each goes where it must')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
