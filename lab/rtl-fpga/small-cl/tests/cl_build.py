"""Builds small_run_sim: host/run.c and all that is under it, on the simulated FPGA of bench/cl_bench.cpp. The circuit is the one of core-v4-shell/rtl/ with the sizes of
shape.json and the header of the clock written by core-v4-shell/aws/make_clock.py for its frequency, as the synthesis does.

board(changes) builds it with something changed in our C files, for the faults: {file: [(old, new)]}.
From the command line: builds it and prints where it is. SMALL_BUILD: where to build."""
import fcntl
import functools
import hashlib
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..'))
sys.path.insert(0, ROOT)
import shape  # noqa: E402

LAB = shape.LAB
BUILD = os.path.join(os.environ.get('SMALL_BUILD', '/tmp/small-cl'), 'cl')
SDK = os.path.join(os.environ.get('AWS_FPGA', '/home/claude/ext/aws-fpga'), 'sdk', 'userspace', 'include')
AWS = os.environ.get('AWS_FPGA_CL', '/home/claude/ext/aws-fpga-f3')
lab = lambda *x: os.path.join(LAB, *x)                                       # noqa: E731
HOST = os.path.join(ROOT, 'host')
C_FILES = [os.path.join(HOST, 'run.c'), os.path.join(HOST, 'board.c'), os.path.join(HOST, 'words.c'), os.path.join(HOST, 'from-host-v4', 'aws.c'), lab('exchange-shell', 'host', 'exchange_platform.c'),
           *(lab('f2-exchange-prep', 'host', n) for n in ('mixed_platform.c', 'peers.c', 'replay.c'))]
HEADS = [*(os.path.join(HOST, n) for n in ('board.h', 'words.h', 'shape.h')), *(os.path.join(HOST, 'from-host-v4', n) for n in ('aws.h', 'fnx_v4_map.h')), lab('exchange-shell', 'host', 'exchange_platform.h'),
         *(lab('f2-exchange-prep', 'host', n) for n in ('mixed_platform.h', 'peers.h', 'replay.h')), lab('scambio-pcim', 'host', 'fnxs_host.h'), os.path.join(ROOT, 'bench', 'redirect.h')]
BENCH = [os.path.join(ROOT, 'bench', 'cl_bench.cpp'), lab('fase3', 'banco', 'piattaforma_cl.cpp')]
BENCH_HEADS = [lab('scambio-pcim', 'bench', 'memory.h'), lab('fase3', 'banco', 'piattaforma_cl.h'), lab('fase3', 'host', 'piattaforma.h')]
FLAGS = ['-O2', '-msse4.2', '-isystem', SDK]


def run(*command):
    r = subprocess.run(command, capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f'does not build: {" ".join(command[:3])}...\n{(r.stdout + r.stderr)[-3000:]}')
    return r.stdout.strip()


def key_of(files, *more):
    h = hashlib.sha256(repr(more).encode())
    for x in files:
        with open(x, 'rb') as f:
            h.update(f.read())
    return h.hexdigest()[:16]


def once(folder, result, make):
    os.makedirs(folder, exist_ok=True)
    with open(os.path.join(folder, 'lock'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if not os.path.exists(os.path.join(folder, result)):
            make(folder)
    return os.path.join(folder, result)


@functools.cache
def circuit():
    """folder with the circuit translated by Verilator"""
    os.environ.setdefault('FNXK_BUILD', os.path.join(BUILD, 'clock'))
    sys.path.insert(0, lab('cl-v4-clock', 'bench'))
    import clock_cores as cc                                                 # the changes to the top that bring the second clock out
    rtl = os.path.join(BUILD, f'rtl-{os.getpid()}')
    shutil.rmtree(rtl, ignore_errors=True)
    shutil.copytree(lab('core-v4-shell', 'rtl'), rtl)
    run(sys.executable, lab('core-v4-shell', 'aws', 'make_clock.py'), '--mhz', str(shape.SHAPE['MHZ']), '--crossing', '1', '--out', rtl)
    os.remove(os.path.join(rtl, 'cl_timing_user.xdc'))                       # it is for Vivado
    top = os.path.join(rtl, 'cl_top.sv')
    with open(cc._top, encoding='utf-8') as f, open(top, 'w', encoding='utf-8') as o:
        o.write(cc.own_rtl.make_rtl.base.change(f.read(), cc.TOP, 'cl_top.sv'))
    files = [cc.JITTER, cc.cl_cores.STUB, *cc.own_rtl.make_rtl.cl_files(rtl), cc.cl_cores.MODELS, top]
    s = shape.SHAPE
    par = [f'-G{k}={s[k]}' for k in ('NX', 'NY', 'L', 'W', 'DP', 'DT', 'CP', 'XF', 'CN', 'NLOT', 'NAG', 'NRAC', 'NCON', 'NRIGHE', 'P')] + [f"-GSENZA_MEM=2048'h{~shape.MASK & (1 << shape.CORES) - 1:x}"]
    heads = [os.path.join(rtl, n) for n in ('fnx4_sizes.vh', 'fnxk_clock_cfg.vh')] + [lab('scambio-pcim', 'rtl', 'fnxs_crc.svh'), lab('fase3', 'f2', 'fnx_cl_f2_defines.vh')]
    include = [rtl, *(x for x in cc.cl_cores.INCLUDES if x != lab('core-v4-shell', 'rtl'))]

    def make(to):
        run('verilator', '--cc', '--build', '-j', '4', '--Mdir', to, '--prefix', 'Vfnx_cl', '--top-module', 'cl_top', '-Wno-fatal', '--timescale', '1ps/1ps', '--x-assign', 'unique', '--x-initial', 'unique',
            '-CFLAGS', '-O2', *par, *('-I' + x for x in include), *files)
    folder = os.path.join(BUILD, 'circuit-' + key_of([*files, *heads], par))
    once(folder, 'libverilated.a', make)
    shutil.rmtree(rtl)
    return folder


def board(changes=None):
    """path of small_run_sim"""
    c = circuit()
    verilated = os.path.join(run('verilator', '--getenv', 'VERILATOR_ROOT'), 'include')

    def make_bench(to):
        run('g++', '-std=c++17', '-r', *FLAGS, '-I', c, '-I', verilated, '-I', os.path.join(verilated, 'vltstd'), *('-I' + os.path.dirname(x) for x in BENCH_HEADS), *BENCH, '-o', os.path.join(to, 'part'))
        os.replace(os.path.join(to, 'part'), os.path.join(to, 'bench.o'))
    bench = once(os.path.join(BUILD, 'bench-' + key_of([*BENCH, *BENCH_HEADS, *HEADS], os.path.basename(c), FLAGS)), 'bench.o', make_bench)
    folder = os.path.join(BUILD, 'run-' + key_of([*C_FILES, *HEADS, bench], repr(changes)))

    def make(to):
        objects = []
        for x in C_FILES:
            source, name = x, os.path.basename(x)
            if changes and name in changes:                                  # a changed copy, which includes the headers from the place of the real one
                text = open(x, encoding='utf-8').read()
                for old, new in changes[name]:
                    if text.count(old) != 1:
                        raise SystemExit(f'{name}: {text.count(old)} times, not one: {old}')
                    text = text.replace(old, new)
                source = os.path.join(to, name)
                with open(source, 'w', encoding='utf-8') as f:
                    f.write(text)
            objects.append(os.path.join(to, name + '.o'))
            run('gcc', '-std=c11', '-Wall', '-Wextra', '-Werror', *FLAGS, '-iquote', os.path.dirname(x), '-include', os.path.join(ROOT, 'bench', 'redirect.h'), *(['-DBENCH_DMA'] if name == 'aws.c' else []),
                '-c', source, '-o', objects[-1])
        run('g++', *objects, bench, os.path.join(c, 'Vfnx_cl__ALL.a'), os.path.join(c, 'libverilated.a'), '-pthread', '-latomic', '-o', os.path.join(to, 'part'))
        os.replace(os.path.join(to, 'part'), os.path.join(to, 'small_run_sim'))
    return once(folder, 'small_run_sim', make)


if __name__ == '__main__':
    print(board())
