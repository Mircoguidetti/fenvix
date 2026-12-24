"""The 271 programs of scambio-pcim on real v4 cores, configured as in the CL (HR = 1, DT = 2: core-v4-shell/rtl/fnx4_per_cl.sv).
shell = False: as over there, only the core changes. shell = True: through exchange_shell, with the real host program (exchange_platform.c)."""
import ctypes
import fcntl
import os
import shutil
import sys

import patches

sys.path.insert(0, os.path.join(patches.EXCHANGE, 'bench'))
import real_cores  # noqa: E402  (scambio-pcim/bench/real_cores.py, used from outside: only `library` and the configurations are replaced)

SHELL = False
RTL = os.environ.get('XS_RTL', os.path.join(patches.ROOT, 'rtl'))
HOST = os.environ.get('XS_HOST', os.path.join(patches.ROOT, 'host'))
SDK = os.path.join(os.environ.get('AWS_FPGA', '/home/claude/ext/aws-fpga'), 'sdk', 'userspace', 'include')
OURS = ('exchange_shell.sv', 'exchange_ocl_tap.sv', 'exchange_skid.sv')
real_cores.CONF = [dict(c, DT=2) for c in real_cores.CONF]
_LIB = {}


def library(conf, W, lim):
    r4 = real_cores.rtl4
    par = dict({k: conf[k] for k in ('NX', 'NY', 'L', 'DP')}, W=W, HR=1, **{r4.PARAMETRI[k]: v for k, v in lim.items() if k in r4.PARAMETRI})
    assert par['DT'] == 2
    copy = os.path.join(real_cores.BUILD, 'cores-source-' + ('shell' if SHELL else 'plain'))
    os.makedirs(real_cores.BUILD, exist_ok=True)
    with open(copy + '.lock', 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        patches.cores_bench(copy, SHELL)
    top = 'cores_top' if SHELL else 'real_cores_top'
    source = [os.path.join(r4.RTL, 'fnx4.vlt'), *r4.FUORI, *(os.path.join(r4.RTL, n) for n in r4.NOSTRI),
              *(os.path.join(real_cores.RTL, n) for n in ('fnxs_exchange.sv', 'fnxs_send.sv', 'fnxs_receive.sv'))]
    source += [*(os.path.join(RTL, n) for n in OURS), *(os.path.join(patches.HERE, n) for n in ('bench_top.sv', 'cores_top.sv'))] if SHELL \
        else [os.path.join(copy, 'bench', 'real_cores_top.sv')]
    others = [os.path.join(real_cores.RTL, 'fnxs_crc.svh'), *(os.path.join(copy, *n) for n in (('bench', 'real_cores.cpp'), ('bench', 'memory.h'), ('host', 'fnxs_host.h')))]
    if SHELL:
        others += [*(os.path.join(patches.HERE, n) for n in ('cores_sdk.h', 'ocl_driver.h')), *(os.path.join(HOST, 'exchange_platform.' + e) for e in 'hc')]
    key = top + '-' + real_cores.motore4.sha(*source, *others) + '-' + '-'.join(f'{k}{v}' for k, v in par.items())
    if key in _LIB:
        return _LIB[key]
    folder = os.path.join(real_cores.BUILD, key)
    os.makedirs(folder, exist_ok=True)
    lib = os.path.join(folder, 'libcores.so')
    with open(os.path.join(folder, 'lock'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if not os.path.exists(lib):
            obj = os.path.join(folder, 'obj')
            r4._esegui(['verilator', '--cc', '--build', '-j', '2', '--Mdir', obj, '--top-module', top, '-Wno-fatal', '--x-assign', 'unique',
                        '--x-initial', 'unique', *(f'-G{k}={v}' if k != 'SENZA_MEM' else f"-G{k}=2048'h{v:x}" for k, v in par.items()),
                        f'-I{real_cores.RTL}', '-CFLAGS', '-fPIC -O2', *source])
            inc = os.path.join(r4._esegui(['verilator', '--getenv', 'VERILATOR_ROOT']), 'include')
            host = []
            if SHELL:
                host = [os.path.join(folder, 'platform.o')]
                r4._esegui(['gcc', '-std=c11', '-O2', '-fPIC', '-Wall', '-Wextra', '-Werror', '-I', SDK, '-include', os.path.join(patches.HERE, 'cores_redirect.h'),
                            '-c', os.path.join(HOST, 'exchange_platform.c'), '-o', host[0]])
            r4._esegui(['g++', '-std=c++17', '-O2', '-msse4.2', '-shared', '-fPIC', '-I', obj, '-I', inc, '-I', os.path.join(inc, 'vltstd'), '-I', patches.HERE,
                        '-I', HOST, '-I', SDK, os.path.join(copy, 'bench', 'real_cores.cpp'), *host, os.path.join(obj, f'V{top}__ALL.a'),
                        os.path.join(obj, 'libverilated.a'), '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', lib + '.tmp'])
            os.replace(lib + '.tmp', lib)
            shutil.rmtree(obj, ignore_errors=True)
    _LIB[key] = real_cores.motore4.tipi(ctypes.CDLL(lib), real_cores.FUNCTIONS)
    return _LIB[key]


real_cores.library = library


def one(job):
    """(shell, group, seed) -> (group, seed, counts, error)"""
    global SHELL
    SHELL, group, seed = job
    real_cores.NO_RST = group == 'no rst'                    # the fault of rule 8: every case must fail
    if real_cores.NO_RST:
        try:
            real_cores.run_case('crashes', seed)
        except Exception as e:                                  # noqa: BLE001
            other = any(w in str(e) for w in ('xs_', 'OCL', 'bus master', 'config', 'in flight'))        # failed, but not for that fault
            return group, seed, dict(programmi=1), f'wrong failure: {e}' if other else None
        return group, seed, {}, 'the fault "no core reset after a crash" goes unseen'
    try:
        return group, seed, real_cores.run_case(group, seed), None
    except Exception as e:                                      # noqa: BLE001
        return group, seed, {}, f'{type(e).__name__}: {e}'
