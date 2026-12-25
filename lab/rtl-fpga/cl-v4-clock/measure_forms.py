#!/usr/bin/env python3
"""Where the border between the two clocks goes (docs/rtl-fpga/cl-v4-clock/PIANO.md §1).   measure_forms.py [--save]
A: exchange at 250 MHz, bridge and cores slow. B: everything slow, border at the ports of the shell. Measured here, with the bench of
exchange-shell/ from outside: how long a whole round of exchange takes if the exchange runs slower too, while PCIe and host do not. The delays of
that bench are in cycles, so with a slow clock the same nanoseconds are fewer cycles. And with Yosys the longest path of the exchange, against the
one of the core: A asks 250 MHz of the exchange. The passages between the clocks are not in it: measure_crossing.py."""
import argparse
import concurrent.futures
import multiprocessing
import os
import re
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
sys.dont_write_bytecode = True
BUILD = os.path.join(os.environ.get('FNXK_BUILD', '/tmp/cl-v4-clock'), 'forms')
os.environ['XS_BUILD'] = BUILD
sys.path[:0] = [os.path.join(LAB, 'exchange-shell'), os.path.join(LAB, 'exchange-shell', 'tests'), os.path.join(LAB, 'scambio-pcim')]
MHZ = (250, 225, 200, 187.5)


def rounds():
    """[(delays, MHz, ns)]: mean of the total of a round"""
    import all_tests
    import run_tests as rt
    os.makedirs(BUILD, exist_ok=True)
    pairs = os.path.join(BUILD, 'lr10.txt')
    with open(pairs, 'w', encoding='utf-8') as f:
        f.write('\n'.join(x.split(' ', 1)[1].strip() for x in open(all_tests.LR10, encoding='utf-8') if x.startswith('coppie_da_')))
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        exe = rt.exchange_bench(pool)['n']
        jobs = [(name, k, x, mhz) for name, k, x in (('delays of one FPGA', 1, 0), ('ESTIMATED for eight FPGAs', 1.5, 101)) for mhz in MHZ]
        res = list(pool.map(lambda j: rt.run([exe, 'duration', str(j[1] * j[3] / 250), str(round(j[2] * j[3] / 250)), pairs, '10']), jobs))
    out = []
    for (name, _k, _x, mhz), (rc, text) in zip(jobs, res):
        means = [int(m) for m in re.findall(r'(?m)^[^\n]*FPGA[^\n]*?\s+total\s+\d+-\s*\d+ \(mean\s+(\d+)\)', text)]
        assert not rc and means, text[-800:]
        out.append((name, mhz, [m * 1000 / mhz for m in means]))
    return out


def path(name):
    sys.path[:0] = [os.path.join(LAB, 'cl-v4-exchange')]
    import space
    stima, tempi = space.stima, space.tempi
    d = tempfile.mkdtemp(prefix='forms-')
    try:
        if name == 'fnx4_core':
            stima.sintetizza(d, space.NEW, name, '')
        else:
            files = [f for f in space.make_rtl.cl_files(space.RTL) if re.search(r'exchange_|fnxs_', os.path.basename(f))]
            for f in [*files, os.path.join(LAB, 'scambio-pcim', 'rtl', 'fnxs_crc.svh')]:
                shutil.copy(f, d)
            stima.yosys(d, f'read_slang --threads 1 --top {name} {" ".join(os.path.basename(f) for f in files)}; write_rtlil a.il')
            stima.yosys(d, f'read_rtlil a.il; synth_xilinx -flatten -family xcup -top {name}; write_json b.json')
        r = tempi.rete(os.path.join(d, 'b.json'), name)
        return name, [tempi.peggiori(r, w)[''][0] for w in tempi.FILI]
    finally:
        shutil.rmtree(d, ignore_errors=True)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--save', action='store_true')
    a = a.parse_args()
    with multiprocessing.get_context('fork').Pool(2) as pool:
        paths = pool.map_async(path, ['exchange_shell', 'fnx4_core'])
        lines = ['# A round of exchange with the exchange itself on the clock of the cores (form B, without its queues): MEASURED in Verilator']
        first = {}
        for name, mhz, ns in rounds():
            first.setdefault(name, ns)
            lines.append(f'{name:26s} {mhz:5g} MHz: ' + ', '.join(f'{what} {x:.0f} ns ({100 * (x / y - 1):+.1f} %)' for what, x, y in zip(('one cycle of the program,', 'and 80 x 7 lots in a row,'), ns, first[name])))
        p = dict(paths.get())
    lines.append('longest path of the exchange and of one core, ns, with wires of 0.2 0.3 0.4 ns (Yosys, an ESTIMATE for Vivado): '
                 + '; '.join(f'{n} ' + ' '.join(f'{x:.2f}' for x in v) for n, v in p.items()) + '; ratio ' + ' '.join(f'{x / y:.2f}' for x, y in zip(p['exchange_shell'], p['fnx4_core'])))
    print('\n'.join(lines))
    if a.save:
        with open(os.path.join(HERE, 'results', 'forms.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')


if __name__ == '__main__':
    main()
