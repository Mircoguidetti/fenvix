"""Builds the whole CL with the bench of `machines/cl.cpp` as a library, for given sizes. The list of the files is that of
`cl-v4-exchange/sources.txt`, never one of ours.

The circuit has the lane if the sizes say `LANE=1`: `fnx4_sizes.vh` with that line changed, in a folder of its own, as a synthesis would (`lane-circuit/cl5.py`).

With a clock of its own for the cores (cl-v4-clock) the top of the bench gets the wires of that clock from the bench of that circuit, never from here.

HOST_V4_CIRCUIT: `lab/rtl-fpga` of another checkout, to try the circuit that is on the branch today. HOST_V4_SOURCES: another folder with our
src/ and include/, for the faults. HOST_V4_SAN=1: our C and the bench with the sanitizers."""
import ast
import fcntl
import hashlib
import importlib.util
import os
import re
import shutil
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..', '..'))
CIRCUIT = os.environ.get('HOST_V4_CIRCUIT', LAB)
CLOCK = os.path.join(CIRCUIT, 'cl-v4-clock', 'bench')
OURS = os.environ.get('HOST_V4_SOURCES', os.path.join(HERE, '..'))
MACHINES = os.path.join(HERE, '..', 'machines')                      # the bench keeps its own map also when ours has a fault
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
    top = os.path.join(CIRCUIT, 'cl-v4-exchange', 'bench', 'cl_top.sv')
    return ([*m.cl_files(), top] if not two_clocks() else [os.path.join(CLOCK, 'jitter.sv'), os.path.join(CLOCK, 'xilinx_models.sv'), *m.cl_files(), top_with_clocks(top)]), inc


def sizes_with_lane(path):
    """the file of the sizes that says that there is a lane"""
    with open(path, encoding='utf-8') as f:
        text, n = re.subn(r'^`define FNX4_LANE 0$', '`define FNX4_LANE 1', f.read(), flags=re.M)
    assert n == 1, 'fnx4_sizes.vh does not say FNX4_LANE 0'

    def make(to):
        with open(os.path.join(to, 'part'), 'w', encoding='utf-8') as f:
            f.write(text)
        os.replace(os.path.join(to, 'part'), os.path.join(to, 'fnx4_sizes.vh'))
    return once(os.path.join(BUILD, 'lane-' + hashlib.sha256(text.encode()).hexdigest()[:16]), 'fnx4_sizes.vh', make)


def two_clocks():
    return os.path.exists(CLOCK)


def top_with_clocks(top):
    """cl_top.sv with the changes that clock_cores.py makes to it: the list TOP over there, read and not run"""
    with open(os.path.join(CLOCK, 'clock_cores.py'), encoding='utf-8') as f:
        changes = next(ast.literal_eval(x.value) for x in ast.parse(f.read()).body if isinstance(x, ast.Assign) and getattr(x.targets[0], 'id', '') == 'TOP')
    with open(top, encoding='utf-8') as f:
        text = f.read()
    for old, new in changes:
        assert text.count(old) == 1, f'cl_top.sv and clock_cores.py do not go together: {old!r}'
        text = text.replace(old, new)
    folder = os.path.join(BUILD, 'top-' + hashlib.sha256(text.encode()).hexdigest()[:16])

    def make(to):
        with open(os.path.join(to, 'part'), 'w', encoding='utf-8') as f:
            f.write(text)
        os.replace(os.path.join(to, 'part'), os.path.join(to, 'cl_top.sv'))
    return once(folder, 'cl_top.sv', make)


def once(folder, result, make):
    """`make(folder)` builds `result` there, once, also with several processes"""
    os.makedirs(folder, exist_ok=True)
    with open(os.path.join(folder, 'lock'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if not os.path.exists(os.path.join(folder, result)):
            make(folder)
    return os.path.join(folder, result)


def verilator(sizes):
    """(files, those that they include, sizes, options) for Verilator; `sizes`: a value for each of SIZES, and SENZA_MEM; LANE"""
    files, inc = sources()
    if sizes.get('LANE'):                                           # the first folder where it is looked for
        inc = [x for k in (0, 1) for x in ([sizes_with_lane(y) for y in inc if y.endswith('/fnx4_sizes.vh')] if not k else [y for y in inc if not y.endswith('/fnx4_sizes.vh')])]
        assert inc[0].endswith('/fnx4_sizes.vh')
    shell = os.path.join(AWS, 'hdk', 'common', 'shell_stable', 'design')
    stub = os.path.join(shell, 'sh_ddr', 'sh_ddr.stub.sv')
    folders = [os.path.join(shell, 'interfaces'), os.path.join(AWS, 'hdk', 'cl', 'examples', 'CL_TEMPLATE', 'design'), *dict.fromkeys(os.path.dirname(x) for x in inc)]
    par = [*(f'-G{k}={sizes[k]}' for k in SIZES), f"-GSENZA_MEM=2048'h{sizes.get('SENZA_MEM', 0):x}"]
    return [stub, *files], inc, par, ['--top-module', 'cl_top', '-Wno-fatal', *par, *('-I' + x for x in folders)]


def can_be_built(sizes):
    files, _inc, _par, options = verilator(sizes)
    r = subprocess.run(['verilator', '--lint-only', *options, *files], capture_output=True, text=True)
    refused = 'misure impossibili' in r.stderr                      # the text of fnx4_macchina.sv, that with these options is only a warning
    if r.returncode and not refused:
        raise RuntimeError(r.stderr[-2000:])
    return not refused


def circuit(sizes):
    """folder with the circuit translated by Verilator"""
    files, inc, par, options = verilator(sizes)
    folder = os.path.join(BUILD, 'circuit-' + key_of([*files, *inc], par))

    def make(to):
        run('verilator', '--cc', '--build', '-j', '2', '--Mdir', to, '--prefix', 'Vfnx_cl', '--x-assign', 'unique', '--x-initial', 'unique', '-CFLAGS', '-fPIC -O2',
            *options, *files)
        for x in os.listdir(to):
            if x.endswith(('.o', '.gch')):
                os.remove(os.path.join(to, x))
    once(folder, 'libverilated.a', make)
    return folder


def library(sizes):
    """path of the library: circuit, bench and our src/cl.c, src/aws.c"""
    c = circuit(sizes)
    here = lambda *x: os.path.join(OURS, *x)
    f3, exchange, host = os.path.join(LAB, 'fase3'), os.path.join(LAB, 'scambio-pcim'), here('..', 'exchange-shell', 'host')
    c_files = [here('src', 'cl.c'), here('src', 'aws.c'), os.path.join(host, 'exchange_platform.c')]          # and what it includes, from beside our folder
    c_heads = [here('src', 'aws.h'), *(here('include', x) for x in ('fnx_cl.h', 'fnx_port.h', 'fnx_v4_map.h'))]
    cpp = [os.path.join(MACHINES, 'cl.cpp'), os.path.join(f3, 'banco', 'piattaforma_cl.cpp')]
    both = [os.path.join(MACHINES, 'bench_redirect.h')]
    c_heads += [here('..', 'scambio-pcim', 'host', 'fnxs_host.h'), os.path.join(host, 'exchange_platform.h')]
    heads = [os.path.join(exchange, 'bench', 'memory.h'), *(os.path.join(MACHINES, '..', 'include', x) for x in ('fnx_cl.h', 'fnx_port.h', 'fnx_v4_map.h')),
             os.path.join(exchange, 'host', 'fnxs_host.h'), os.path.join(LAB, 'exchange-shell', 'host', 'exchange_platform.h')]
    c_heads += [here('..', 'runtime-host', 'include', x) for x in ('fnx_rt.h', 'fnx_backend.h')]
    heads += [*(os.path.join(LAB, 'runtime-host', 'include', x) for x in ('fnx_rt.h', 'fnx_backend.h')), os.path.join(f3, 'banco', 'piattaforma_cl.h'), os.path.join(f3, 'host', 'piattaforma.h')]
    # our folder may be a copy: its "../../runtime-host" and "../../exchange-shell" are links there
    flags = ['-fPIC', '-msse4.2', *(['-O1', '-g', '-fsanitize=address,undefined', '-fno-sanitize-recover=all'] if SAN else ['-O2']), *(['-DTWO_CLOCKS'] if two_clocks() else []), '-isystem', SDK]
    bench = os.path.join(BUILD, 'bench-' + key_of([*cpp, *heads, *both], os.path.basename(c), flags))
    folder = os.path.join(BUILD, 'library-' + key_of([*c_files, *c_heads, *both], os.path.basename(bench)))

    def look(compiler, files, *options):
        """the lists above are those that the names of the folders are made of: whatever else is included would change, and nobody would see it"""
        listed = {os.path.realpath(x) for x in (*c_files, *c_heads, *cpp, *heads, *both)}
        said = run(compiler, '-MM', *flags, *options, *files).replace('\\\n', ' ').split()
        missing = [x for x in map(os.path.realpath, said) if not x.endswith(':') and x.startswith((os.path.realpath(LAB) + '/', os.path.realpath(here('..')) + '/')) and x not in listed]
        assert not missing, f'included, and not in the lists: {missing}'

    def make_bench(to):
        verilated = os.path.join(run('verilator', '--getenv', 'VERILATOR_ROOT'), 'include')
        folders = ['-std=c++17', '-I', c, '-I', verilated, '-I', os.path.join(verilated, 'vltstd'), '-I', os.path.join(exchange, 'bench'),
                   '-I', os.path.join(f3, 'host'), '-I', os.path.join(f3, 'banco')]
        look('g++', cpp, *folders)
        run('g++', '-r', *flags, *folders, *cpp, '-o', os.path.join(to, 'part'))
        os.replace(os.path.join(to, 'part'), os.path.join(to, 'bench.o'))

    def make(to):
        objects = []
        look('gcc', c_files, '-include', both[0])
        for x in c_files:
            objects.append(os.path.join(to, os.path.basename(x) + '.o'))
            run('gcc', '-std=c11', '-Wall', '-Wextra', '-Werror', *flags, '-include', both[0], *(['-DBENCH_DMA'] if x.endswith('aws.c') else []), '-c', x, '-o', objects[-1])
        run('g++', '-shared', *flags, once(bench, 'bench.o', make_bench), *objects, os.path.join(c, 'Vfnx_cl__ALL.a'), os.path.join(c, 'libverilated.a'),
            '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', os.path.join(to, 'part'))
        for x in objects:
            os.remove(x)
        os.replace(os.path.join(to, 'part'), os.path.join(to, 'libcl.so'))
    return once(folder, 'libcl.so', make)


def clean():
    shutil.rmtree(BUILD, ignore_errors=True)
