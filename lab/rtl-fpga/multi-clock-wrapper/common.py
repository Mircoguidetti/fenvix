"""Shared by the tests of this folder: make a wrapper, build a bench with the chip or with the wrapper, compare what a watcher saw.

The watcher (watcher()) is a module with every port of the chip as an input. Each time something changes it writes all of them, and
the last line of an instant counts, so chip and wrapper are compared at every instant where something changes, not only at the edges.
($fstrobe would say it better, but Verilator 5.054 writes it only the first time in an `always @(signals)`.)"""
import hashlib
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
G12 = os.environ.get('FNX_G12', os.path.join(HERE, '..', 'g1-g2'))      # prova_faults.py gives copies with a fault
N5 = os.path.join(HERE, '..', 'n5-clock')
ENGINE = os.path.join(HERE, '..', 'fase2', 'modello', 'motore.cpp')
TOOLS = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
PYTHON = os.path.join(TOOLS, 'venv', 'bin', 'python')
VERILATOR = os.path.join(TOOLS, 'inst', 'bin', 'verilator')
os.environ['PATH'] = ':'.join([os.path.join(TOOLS, 'inst', 'bin'), os.path.join(TOOLS, 'circt', 'bin'), os.environ['PATH']])
os.environ['LD_LIBRARY_PATH'] = os.path.join(TOOLS, 'inst', 'lib')


class TestError(Exception):
    pass


def generate(folder, top, files, clocks=(), more=(), genera=os.path.join(G12, 'genera.py')):
    """-> (exit code, output); the wrapper is in `folder`"""
    r = subprocess.run([PYTHON, '-I', genera, '--top', top, '--verilog', *files, *(x for c in clocks for x in ('--clock', c)),
                        '-o', folder, *more], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def objects(folder):
    """The C++ files of every wrapper, compiled once in `folder`."""
    os.makedirs(folder, exist_ok=True)
    include = os.path.join(TOOLS, 'inst', 'share', 'verilator', 'include', 'vltstd')
    got, sha = [], hashlib.sha256(open(ENGINE, 'rb').read()).hexdigest()
    for x in (ENGINE, os.path.join(G12, 'guscio_comune.cpp'), os.path.join(G12, 'nomi.cpp')):
        o = os.path.join(folder, os.path.basename(x)[:-4] + '.o')
        if not os.path.exists(o):
            subprocess.run(['g++', '-std=c++17', '-O2', '-c', f'-I{include}', f'-I{G12}', f'-DSORGENTE_SHA="{sha}"', x, '-o', o], check=True)
        got.append(o)
    return got


def build(folder, bench, chip=(), wrapper=None, top=None, common=None, level='-O0', options=('-Wno-fatal', '-Wno-lint', '-Wno-style')):
    """bench: files; chip: the files of the chip, or wrapper: the folder of generate() -> the program"""
    files = list(chip)
    if wrapper:
        files = [os.path.join(wrapper, f'guscio_{top}.{x}') for x in ('sv', 'cpp')] + objects(common)
    r = subprocess.run([VERILATOR, '--binary', '--timing', '-j', '2', '--x-initial', '0', '--x-assign', '0', *options, '-CFLAGS', f'-I{G12} -std=c++17 {level}',
                        '--top-module', 'tb', '-Mdir', folder, *files, *bench], capture_output=True, text=True)
    if r.returncode:
        raise TestError('the bench does not build: ' + '; '.join(x for x in (r.stdout + r.stderr).split('\n') if '%Error' in x)[:600])
    return os.path.join(folder, 'Vtb')


def watcher(name, ports):
    """ports: [(name, width)]. The benches of N5 give FILE; the file is always watch.log"""
    names = [n for n, _w in ports]
    decl = ', '.join(f'input wire [{w - 1}:0] {n}' for n, w in ports)
    return '\n'.join([f'module {name} #(parameter string FILE = "watch.log") ({decl});', '  integer fd; initial fd = $fopen("watch.log", "w");',
                      f'  always @({" or ".join(names)}) $fdisplay(fd, "%0t {" ".join(["%h"] * len(ports))}", $time, {", ".join(names)});',
                      f'  initial #1 $fdisplay(fd, "%0t {" ".join(["%h"] * len(ports))}", $time, {", ".join(names)});', 'endmodule', ''])


def seen(folder):
    """{time: the ports at the end of that instant}, in order, only the instants that end with other values than the one before. Of
    time 0 the values that it leaves, seen one time unit later: whether they count as a change there depends on the first values"""
    out = {}
    with open(os.path.join(folder, 'watch.log')) as fh:
        for x in fh:
            t, _s, v = x.rstrip('\n').partition(' ')
            if int(t):
                out[int(t)] = v
    last, kept = None, {}
    for t, v in out.items():
        if v != last:
            last = kept[t] = v
    return kept


def run(program, folder, *args):
    os.makedirs(folder, exist_ok=True)
    try:
        r = subprocess.run([program, *args], cwd=folder, capture_output=True, text=True, timeout=600)
    except subprocess.TimeoutExpired:
        raise TestError(f'{program} {args} does not end')
    return r.returncode, r.stdout + r.stderr


def stopped(output):
    """The message of the wrapper that stopped, or None, and when ([time] in Verilator's line)"""
    for x in output.split('\n'):
        if 'guscio ' in x and ('Error' in x or 'Fatal' in x):
            t = x[x.index('[') + 1:x.index(']')] if '[' in x else '0'
            return x[x.index('guscio '):], int(t.strip())
    return None, None


def difference(chip, wrapper, until=None):
    """The first instant with other values, or None. until: the instant where the wrapper stopped, not compared"""
    for t in sorted(set(chip) | set(wrapper)):
        if until is not None and t >= until:
            return None
        if chip.get(t) != wrapper.get(t):
            return f'at {t}: chip {chip.get(t)}, wrapper {wrapper.get(t)}'
    return None


def main(work):
    """work(folder) -> exit code, in a new folder given on the command line"""
    if len(sys.argv) < 2 or os.path.exists(sys.argv[1]):
        sys.exit('give a new folder')
    os.makedirs(sys.argv[1])
    sys.exit(work(os.path.abspath(sys.argv[1]), *sys.argv[2:]))
