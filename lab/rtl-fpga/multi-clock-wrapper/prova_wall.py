"""The wrapper adds no warning: with -Wall (where a warning stops the build) Verilator has nothing to say about it that it does not say
about the chip. And genera.py stops with an array in a block with an asynchronous reset, and with clocks whose edges take too long to repeat. Usage: python3 -I prova_wall.py NEW_FOLDER"""
import concurrent.futures as cf
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402
import prova_outputs as PO  # noqa: E402

CHIPS = os.path.join(K.HERE, 'chips')
JOBS = [('sel', os.path.join(CHIPS, 'sel.v'), ['clk=2']), ('mix', os.path.join(CHIPS, 'mix.v'), ['clk=2']),
        ('both', os.path.join(CHIPS, 'both.v'), ['clk=2'])]


def warnings(folder, file, top, ports):
    """The kinds of warnings of a bench that holds the chip (Verilator says some of them only for a signal of the bench)"""
    bench = os.path.join(folder, 'tb.sv')
    with open(bench, 'w') as fh:
        fh.write('\n'.join(['module tb;', *(f'  {"reg" if way == "input" else "wire"} [{w - 1}:0] {n}{" = 0" if way == "input" else ""};' for way, n, w in ports),
                            f'  {top} dut({", ".join(f".{n}({n})" for _way, n, _w in ports)});',
                            *(f'  always #{5 + k} {n} = ~{n};' for k, (way, n, _w) in enumerate(ports) if way == 'input'),
                            '  initial #100 $finish;', '  always @(*) $display("%h", {' + ', '.join(n for way, n, _w in ports if way == 'output') + '});', 'endmodule', '']))
    r = subprocess.run([K.VERILATOR, '--lint-only', '--timing', '-Wall', '-Wno-fatal', '--timescale', '1ns/1ns', '--top-module', 'tb', file, bench], capture_output=True, text=True)
    if '%Error' in r.stderr:
        raise K.TestError(r.stderr[-500:])
    return sorted(set(re.findall(r'%Warning-(\w+)', r.stderr)))


def one(folder, job, more):
    top, file, clocks = job
    d = os.path.join(folder, top + '-'.join(['', *more]).replace('--', ''))
    rc, out = K.generate(d, top, [file], clocks, ['--senza-confronto', *more])
    if rc:
        return f'WRONG {top}: {out[-500:]}'
    ports = PO.ports(d, top)
    chip, wrapper = (warnings(d, x, top, ports) for x in (file, os.path.join(d, f'guscio_{top}.sv')))
    return f'{"ok" if set(wrapper) <= set(chip) else "WRONG"} {top} {" ".join(more)}: chip {chip}, wrapper {wrapper}'


def main(folder):
    with cf.ThreadPoolExecutor(3) as pool:
        rows = list(pool.map(lambda x: one(folder, *x), [(j, m) for j in JOBS for m in ([], ['--backdoor'])]))
    rc, out = K.generate(os.path.join(folder, 'lost'), 'lost_reset', [os.path.join(CHIPS, 'lost_reset.v')], ['clk=2'], ['--senza-confronto'])
    stops = rc and 'the array cfg is written in a block with an asynchronous reset' in out
    rows.append(f'{"ok" if stops else "WRONG"} an array with an asynchronous reset stops')
    rc, out = K.generate(os.path.join(folder, 'far'), 'due', [os.path.join(K.N5, 'fnxir2', 'chip', 'due.v')], ['clka=10000', 'clkb=7518'], ['--senza-confronto'])
    stops = rc and 'periods with a simple ratio' in out and 'Traceback' not in out
    rows.append(f'{"ok" if stops else "WRONG"} two clocks whose edges take too long to repeat stop: {out[-420:].strip()}')
    print('\n'.join(rows))
    return int(any(x.startswith('WRONG') for x in rows))


if __name__ == '__main__':
    K.main(main)
