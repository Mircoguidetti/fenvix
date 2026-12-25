"""Builds the whole CL with the bench of `machines/cl.cpp` as a library, for given sizes. The list of the files is that of
`cl-v4-exchange/sources.txt`, never one of ours.

HOST_V4_CIRCUIT: `lab/rtl-fpga` of another checkout, to try the circuit that is on the branch today. HOST_V4_SOURCES: another folder with our
src/, include/ and machines/, for the faults. HOST_V4_SAN=1: our C and the bench with the sanitizers."""
import fcntl
import hashlib
import importlib.util
import os
import shutil
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..', '..'))
CIRCUIT = os.environ.get('HOST_V4_CIRCUIT', LAB)
OURS = os.environ.get('HOST_V4_SOURCES', os.path.join(HERE, '..'))
BUILD = os.path.join(os.environ.get('HOST_V4_CL_BUILD', '/tmp/host-v4'), 'cl')
SAN = os.environ.get('HOST_V4_SAN') == '1'
AWS = os.environ.get('AWS_FPGA_CL', '/home/claude/ext/aws-fpga-f3')
SDK = os.path.join(os.environ.get('AWS_FPGA', '/home/claude/ext/aws-fpga'), 'sdk', 'userspace', 'include')
SIZES = ('NX', 'NY', 'L', 'W', 'DP', 'DT', 'CP', 'XF', 'CN', 'NLOT', 'NAG', 'NRAC', 'NCON', 'NRIGHE')



def run(*command):
    r = subprocess.run(command, capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(f'does not build: {" ".join(command[:3])}…\n{(r.stdout + r.stderr)[-3000:]}')
    return r.stdout.strip()


def key_of(files, *more):
    h = hashlib.sha256(repr(more).encode())
    for x in files:
        with open(x, 'rb') as f:
            h.update(f.read())
    return h.hexdigest()[:16]


def sources():
    """(files of the circuit, folders of what they include)"""
    spec = importlib.util.spec_from_file_location('make_rtl_of_the_circuit', os.path.join(CIRCUIT, 'cl-v4-exchange', 'make_rtl.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    with open(m.SOURCES, encoding='utf-8') as f:
        inc = [os.path.join(CIRCUIT, x.split()[1]) for x in f if x.startswith('inc ')]
    return [*m.cl_files(), os.path.join(CIRCUIT, 'cl-v4-exchange', 'bench', 'cl_top.sv')], inc


def once(folder, result, make):
    """`make(folder)` builds `result` there, once, also with several processes"""
    os.makedirs(folder, exist_ok=True)
    with open(os.path.join(folder, 'lock'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if not os.path.exists(os.path.join(folder, result)):
            make(folder)
    return os.path.join(folder, result)


def circuit(sizes):
    """folder with the circuit translated by Verilator; `sizes`: a value for each of SIZES, and SENZA_MEM"""
    files, inc = sources()
    shell = os.path.join(AWS, 'hdk', 'common', 'shell_stable', 'design')
    stub = os.path.join(shell, 'sh_ddr', 'sh_ddr.stub.sv')
    folders = [os.path.join(shell, 'interfaces'), os.path.join(AWS, 'hdk', 'cl', 'examples', 'CL_TEMPLATE', 'design'), *dict.fromkeys(os.path.dirname(x) for x in inc)]
    par = [*(f'-G{k}={sizes[k]}' for k in SIZES), f"-GSENZA_MEM=2048'h{sizes.get('SENZA_MEM', 0):x}"]
    folder = os.path.join(BUILD, 'circuit-' + key_of([stub, *files, *inc], par))

    def make(to):
        run('verilator', '--cc', '--build', '-j', '2', '--Mdir', to, '--top-module', 'cl_top', '--prefix', 'Vfnx_cl', '-Wno-fatal', '--x-assign', 'unique',
            '--x-initial', 'unique', *par, *('-I' + x for x in folders), '-CFLAGS', '-fPIC -O2', stub, *files)
        for x in os.listdir(to):
            if x.endswith(('.o', '.gch')):
                os.remove(os.path.join(to, x))
    once(folder, 'libverilated.a', make)
    return folder


def library(sizes):
    """path of the library: circuit, bench and our src/cl.c, src/aws.c"""
    c = circuit(sizes)
    here = lambda *x: os.path.join(OURS, *x)
    f3, exchange, host = os.path.join(LAB, 'fase3'), os.path.join(LAB, 'scambio-pcim'), os.path.join(LAB, 'exchange-shell', 'host')
    c_files = [here('src', 'cl.c'), here('src', 'aws.c'), os.path.join(host, 'exchange_platform.c')]
    cpp = [here('machines', 'cl.cpp'), os.path.join(f3, 'banco', 'piattaforma_cl.cpp')]
    others = [here('src', 'aws.h'), here('machines', 'bench_redirect.h'), *(here('include', x) for x in ('fnx_cl.h', 'fnx_port.h', 'fnx_v4_map.h')),
              os.path.join(exchange, 'bench', 'memory.h'), os.path.join(exchange, 'host', 'fnxs_host.h'), os.path.join(host, 'exchange_platform.h')]
    san = ['-O1', '-g', '-fsanitize=address,undefined', '-fno-sanitize-recover=all'] if SAN else ['-O2']
    folder = os.path.join(BUILD, 'bench-' + key_of([*c_files, *cpp, *others], os.path.basename(c), san))

    def make(to):
        verilated = os.path.join(run('verilator', '--getenv', 'VERILATOR_ROOT'), 'include')
        # our folder may be a copy: its "../../runtime-host" and "../../exchange-shell" are links there
        flags = ['-fPIC', '-msse4.2', *san, '-isystem', SDK]
        objects = []
        for x in c_files:
            objects.append(os.path.join(to, os.path.basename(x) + '.o'))
            run('gcc', '-std=c11', '-Wall', '-Wextra', '-Werror', *flags, '-include', here('machines', 'bench_redirect.h'), *(['-DBENCH_DMA'] if x.endswith('aws.c') else []),
                '-c', x, '-o', objects[-1])
        run('g++', '-std=c++17', '-shared', *flags, '-I', c, '-I', verilated, '-I', os.path.join(verilated, 'vltstd'), '-I', os.path.join(exchange, 'bench'),
            '-I', os.path.join(f3, 'host'), '-I', os.path.join(f3, 'banco'), *cpp, *objects, os.path.join(c, 'Vfnx_cl__ALL.a'), os.path.join(c, 'libverilated.a'),
            '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', os.path.join(to, 'part'))
        for x in objects:
            os.remove(x)
        os.replace(os.path.join(to, 'part'), os.path.join(to, 'libcl.so'))
    return once(folder, 'libcl.so', make)


def clean():
    shutil.rmtree(BUILD, ignore_errors=True)
