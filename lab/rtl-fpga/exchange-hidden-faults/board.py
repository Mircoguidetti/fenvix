"""The board as a program sees it: one real FPGA (here simulated, right or with one fault) and the host memory. See bench/board.cpp.

The text of the faults comes from circuit_faults.all_faults(), never from here. Folders: F2X_BUILD for what is built."""
import ctypes
import fcntl
import os
import re
import shutil
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
PREP = os.path.normpath(os.path.join(HERE, '..', 'f2-exchange-prep'))
sys.path.insert(0, os.path.join(PREP, 'tests'))
import circuit_faults  # noqa: E402
import record_replay as rr  # noqa: E402

C4, patches, rtl4, real_cores = rr.C4, rr.patches, rr.rtl4, rr.real_cores
LAB = os.path.dirname(HERE)
READ = sorted({os.path.normpath(m.__file__) for m in list(sys.modules.values()) if getattr(m, '__file__', None) and os.path.normpath(m.__file__).startswith(LAB + os.sep) and os.path.dirname(os.path.abspath(m.__file__)) != HERE})      # the programs of the other folders that make the circuit, the loading and the faults
I, L, P, U32, U64 = ctypes.c_int, ctypes.c_long, ctypes.c_void_p, ctypes.c_uint32, ctypes.c_uint64
BUILD = os.path.join(rr.BUILD, 'hidden')
FAULTS = circuit_faults.all_faults()
HIDDEN = circuit_faults.not_shown()                        # {name: group}: the 106
FUNCTIONS = {'b_new': (P, [I, I, U64, P]), 'b_free': (None, [P]), 'b_error': (ctypes.c_char_p, []), 'b_open': (I, [P, I]), 'b_page': (P, [P, I]), 'b_phys': (U64, [P, I]),
             'b_session': (I, [P]), 'b_again': (None, [P, I]), 'b_crc': (U32, [U32, P, L]), 'b_steps': (I, [P, L]), 'b_cycle': (U64, [P]), 'b_port': (I, [P, U32, I, U64, P]), 'b_posts': (I, [P, L, P, P, I]),
             'b_reg': (I, [P, I, I, U32, P]), 'b_core_reset': (I, [P, I]), 'b_load': (I, [P, L, P, P]), 'b_dump': (I, [P, L, P, P]), 'b_bus': (None, [P, I, I]), 'b_lie': (None, [P, I, I]),
             'b_referee': (I, [P, ctypes.c_char_p, I]), 'b_trace': (None, [P, I]), 'b_hash': (U64, [P]), 'b_count': (U64, [P, I])}
# what the AWS shell does with a wrong address or a wrong length (AWS_Shell_Interface_Specification.md, AXI4 Error Handling): SLVERR, and nothing reaches the memory
SHELL_ANSWERS = [
    ('broken = q.spoil_w == 0;', 'broken = q.spoil_w == 0 || l < 0;'),
    ('broken = q.spoil_r == 0 || cr;', 'broken = q.spoil_r == 0 || cr || reader_of(addr) < 0;'),
    ('if (x.last != (w.done + 1 == w.n)) bad(', 'if (x.last != (w.done + 1 == w.n)) w.broken = true, bad('),
    # AWS_Shell_ERRATA.md: "Address must match DoubleWord(DW) address of the transaction". That a wrong one is refused is a guess: it is not written
    ('if (strb != 0xFFull << (w.addr & 63)) bad(', 'if (strb != 0xFFull << (w.addr & 63)) w.broken = true, bad('),
]
# with CROSSING = 1 (core-v4-shell/rtl/fnxk_crossing.sv) the lines go through two queues, and the machine has a slower clock: here the same queues, and a machine that takes and
# gives lines in 4 cycles out of 5 (200 MHz against 250; small-cl has 210) or in 1 out of 2 (125 MHz). Without them `rx_pronto` never falls
FIELDS = 'lotto, {0}corsa, {0}k, {0}riga, {0}ultima, {0}d'
SLOWER_CORES = [
    ('.tx_v, .tx_pronto,', '.tx_v, .tx_pronto(tx_room && tick),'),
    ("  bench_top shell (.rx_pronto(1'b1),", """  logic f_rx_v, f_rx_pronto, f_rx_ultima, f_tx_v, f_tx_pronto, f_tx_ultima, q_v, tx_room, tick;
  logic [15:0] f_rx_lotto, f_rx_corsa, f_tx_lotto, f_tx_corsa;
  logic [31:0] f_rx_k, f_tx_k;
  logic [7:0] f_rx_riga, f_tx_riga, f_tx_a;
  logic [511:0] f_rx_d, f_tx_d;
  logic [2:0] fifth;
  always_ff @(posedge clk) fifth <= rst || fifth == 3'd4 ? '0 : fifth + 3'd1;
  assign tick = fifth != 3'd0;
  assign rx_v = q_v && tick;
  assign tx_pronto = 1'b0;
  fnxk_fifo #(.W(585)) rx_queue (.w_clk(clk), .w_clr(rst_core), .w_valid(f_rx_v && !rst_core), .w_ready(f_rx_pronto), .r_clk(clk), .r_clr(rst_core), .r_open(1'b1), .r_valid(q_v), .r_ready(tick),
    .w_data({f_rx_""" + FIELDS.format('f_rx_') + """}), .r_data({rx_""" + FIELDS.format('rx_') + """}));
  fnxk_fifo #(.W(593)) tx_queue (.w_clk(clk), .w_clr(rst_core), .w_valid(tx_v && tick), .w_ready(tx_room), .r_clk(clk), .r_clr(rst_core), .r_open(1'b1), .r_valid(f_tx_v), .r_ready(f_tx_pronto),
    .w_data({tx_a, tx_""" + FIELDS.format('tx_') + """}), .r_data({f_tx_a, f_tx_""" + FIELDS.format('f_tx_') + """}));
  bench_top shell (.rx_pronto(f_rx_pronto || rst_core), """ + ', '.join(f'.{d}_{n}(f_{d}_{n})' for d, w in (('rx', 'v lotto corsa k riga ultima d'), ('tx', 'v pronto a lotto corsa k riga ultima d')) for n in w.split()) + ','),
]
SPEEDS = {'4/5': {}, '1/2': {"fifth == 3'd4": "fifth == 3'd1"}}          # clock of the cores / clock of the exchange
SLOW_ACCESS = 120                                                      # cycles that a read of a register takes to go, and as many to come back: with a real board and its driver it is about 1 us
_LIB = {}
CXX = ['g++', '-std=c++17', '-O2', '-msse4.2', '-shared', '-fPIC']


def sources(fault, folder, crossing=None):
    r4 = rtl4
    out = [os.path.join(r4.RTL, 'fnx4.vlt'), *r4.FUORI, *(os.path.join(r4.RTL, n) for n in r4.NOSTRI), *(os.path.join(real_cores.RTL, n) for n in ('fnxs_exchange.sv', 'fnxs_send.sv', 'fnxs_receive.sv')),
           *(os.path.join(rr.cores.RTL, n) for n in rr.cores.OURS), *(os.path.join(rr.SHELL_TESTS, n) for n in ('bench_top.sv', 'cores_top.sv'))]
    if crossing:
        top = os.path.join(folder, 'crossing-' + crossing.replace('/', '-'), 'cores_top.sv')
        text = patches.patched(out[-1], SLOWER_CORES)
        for old, new in SPEEDS[crossing].items():
            assert text.count(old) == 1
            text = text.replace(old, new)
        patches.write(top, text)
        out[-1:] = [os.path.join(os.path.dirname(HERE), 'core-v4-shell', 'rtl', 'fnxk_cross.sv'), top]
    if fault:
        path, *change = FAULTS[fault]
        i = next(i for i, x in enumerate(out) if os.path.basename(x) == os.path.basename(path))
        text = patches.patched(out[i], list(zip(change[::2], change[1::2])))
        out[i] = os.path.join(folder, 'broken-' + re.sub('[^a-z0-9]+', '-', fault.lower()) + '-' + real_cores.motore4.sha(out[i])[:8], os.path.basename(path))
        patches.write(out[i], text)
    return out


def bench_files():
    """what is compiled around the circuit"""
    c_files = [os.path.join(rr.cores.HOST, 'exchange_platform.c'), *(os.path.join(rr.HOST, n + '.c') for n in ('mixed_platform', 'peers', 'replay'))]
    return c_files, [os.path.join(HERE, 'bench', 'board.cpp'), os.path.join(PREP, 'bench', 'replay_bench.cpp'), *c_files, *(x[:-1] + 'h' for x in c_files), os.path.join(patches.EXCHANGE, 'host', 'fnxs_host.h'),
                     *(os.path.join(rr.SHELL_TESTS, n) for n in ('cores_sdk.h', 'ocl_driver.h', 'cores_redirect.h'))]


def library(conf, W, lim, fault=None, crossing=None):
    par = dict({k: conf[k] for k in ('NX', 'NY', 'L', 'DP')}, W=W, HR=1, **{rtl4.PARAMETRI[k]: v for k, v in lim.items() if k in rtl4.PARAMETRI})
    os.makedirs(BUILD, exist_ok=True)
    memory = os.path.join(BUILD, 'include', 'memory.h')
    exchange_bench = os.path.join(patches.EXCHANGE, 'bench')
    patches.write(memory, patches.patched(os.path.join(exchange_bench, 'memory.h'), rr.SPY_MEMORY[1:2] + SHELL_ANSWERS))
    source = sources(fault, BUILD, crossing)
    c_files, others = bench_files()
    bench, others = others[0], [*others, memory]
    tail = '-' + '-'.join(f'{k}{v}' for k, v in par.items())
    model = os.path.join(BUILD, 'model-' + real_cores.motore4.sha(*source, os.path.join(real_cores.RTL, 'fnxs_crc.svh')) + tail)
    key = model + real_cores.motore4.sha(*others)
    if key in _LIB:
        return _LIB[key]
    obj, lib = os.path.join(model, 'obj'), os.path.join(model, 'libboard-' + real_cores.motore4.sha(*others) + '.so')
    os.makedirs(model, exist_ok=True)
    with open(os.path.join(model, 'lock'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if not os.path.exists(os.path.join(obj, 'done')):
            shutil.rmtree(obj, ignore_errors=True)
            rtl4._esegui(['verilator', '--cc', '--build', '-j', '2', '--Mdir', obj, '--top-module', 'cores_top', '-Wno-fatal', '--x-assign', 'unique', '--x-initial', 'unique',
                          *(f'-G{k}={v}' if k != 'SENZA_MEM' else f"-G{k}=2048'h{v:x}" for k, v in par.items()), f'-I{real_cores.RTL}', '-CFLAGS', '-fPIC -O2', *source])
            open(os.path.join(obj, 'done'), 'w').close()
        if not os.path.exists(lib):
            inc, objects, tmp = os.path.join(rtl4._esegui(['verilator', '--getenv', 'VERILATOR_ROOT']), 'include'), [], lib + '.d'
            os.makedirs(tmp, exist_ok=True)
            for c in c_files:
                objects.append(os.path.join(tmp, os.path.basename(c)[:-1] + 'o'))
                rtl4._esegui(['gcc', '-std=c11', '-O2', '-msse4.2', '-fPIC', '-I', rr.cores.SDK, '-include', os.path.join(rr.SHELL_TESTS, 'cores_redirect.h'), '-c', c, '-o', objects[-1]])
            rtl4._esegui([*CXX, '-I', os.path.dirname(memory), '-I', obj, '-I', inc, '-I', os.path.join(inc, 'vltstd'), '-I', rr.SHELL_TESTS, '-I', rr.HOST, '-I', exchange_bench, '-I', rr.cores.SDK, bench, *objects,
                          os.path.join(obj, 'Vcores_top__ALL.a'), os.path.join(obj, 'libverilated.a'), '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', lib + '.tmp'])
            os.replace(lib + '.tmp', lib)
    _LIB[key] = real_cores.motore4.tipi(ctypes.CDLL(lib), FUNCTIONS)
    return _LIB[key]


class BoardFailure(Exception):
    """the simulated board cannot go on: this is not a result"""


# registers of the exchange (SCAMBIO.md §5) and of the machine
COMMAND, STATUS, ERRORS, NUMBER, SESSION, CADENCE, BELL = 2, 3, 4, 5, 6, 7, 8
SENT, LINES, CREDITS_ONLY, BELLS, RECEIVED, LINES_IN, REREADS, NO_ROOM = range(16, 24)
ON, STOPPED, IDLE = 1, 2, 4
HOST = 8
REG = lambda n: C4.a_macchina(C4.Z_REG, n)                 # noqa: E731
M_START, M_STATE, M_ERR, M_T, M_DONE, M_J, M_N, M_MASK, M_RUN, M_STILL, M_WORD = 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11


def word(field):
    return 32 + 8 * field


class Board:
    """conf: the shape of the circuit; real: the number of the real FPGA among n; times: those of the bus (real_cores.random_times)"""

    def __init__(self, conf, W, lim, n, real, seed, times, a=11, fault=None, crossing=None, slow=False):
        self.slow = SLOW_ACCESS if slow else 0
        self.v, self.b, self.n, self.real, self.a = library(conf, W, lim, fault, crossing), None, n, real, a
        self.b = self.v.b_new(n, real, seed, (ctypes.c_double * 7)(*times))
        if not self.b:
            raise BoardFailure(self.v.b_error().decode())
        self.ok(self.v.b_open(self.b, a))
        self.pages = {r: np.ctypeslib.as_array(ctypes.cast(self.v.b_page(self.b, r), ctypes.POINTER(ctypes.c_uint8)), (2 << 20,)) for r in range(9)}
        self.phys = {r: self.v.b_phys(self.b, r) for r in range(9)}
        self.spare = list(range(n, 8))
        self.session = self.v.b_session(self.b)
        self._out, self._out32 = U64(), U32()

    def close(self):
        if self.b:
            self.pages = None
            self.v.b_free(self.b)
            self.b = None

    __del__ = close

    def ok(self, r):
        if r:
            raise BoardFailure(self.v.b_error().decode('utf-8', 'replace'))

    cycle = property(lambda self: self.v.b_cycle(self.b))

    def wait(self, cycles):
        self.ok(self.v.b_steps(self.b, cycles))

    def get(self, a):
        self.wait(self.slow)
        self.ok(self.v.b_port(self.b, a, 0, 0, ctypes.byref(self._out)))
        self.wait(self.slow)
        return self._out.value

    def put(self, a, v):
        self.ok(self.v.b_port(self.b, a, 1, v, ctypes.byref(self._out)))

    def posts(self, pairs, gap):
        self.ok(self.v.b_posts(self.b, len(pairs), (U32 * len(pairs))(*[a for a, _ in pairs]), (U64 * len(pairs))(*[d for _, d in pairs]), gap))

    def reg(self, r):
        self.wait(self.slow)
        self.ok(self.v.b_reg(self.b, r, 0, 0, ctypes.byref(self._out32)))
        self.wait(self.slow)
        return self._out32.value

    def set_reg(self, r, v):
        self.ok(self.v.b_reg(self.b, r, 1, v, ctypes.byref(self._out32)))

    def reset_cores(self, cycles=2):
        self.ok(self.v.b_core_reset(self.b, cycles))

    def load(self, pairs):
        self.ok(self.v.b_load(self.b, len(pairs), (U32 * len(pairs))(*[a for a, _ in pairs]), (U64 * len(pairs))(*[d for _, d in pairs])))

    def dump(self, addresses):
        d = (U64 * len(addresses))()
        self.ok(self.v.b_dump(self.b, len(addresses), (U32 * len(addresses))(*addresses), d))
        return list(d)

    def bus(self, **k):
        for name, v in k.items():
            self.v.b_bus(self.b, ('aw_shut', 'w_shut', 'answer', 'reads', 'ready').index(name), v)

    def lie(self, what, bit=-1):
        """SLVERR on good data: 'polls', 'lines', 'lines at 4 KB' or None"""
        self.v.b_lie(self.b, (None, 'polls', 'lines', 'lines at 4 KB').index(what), bit)

    def crc(self, s, data):
        return self.v.b_crc(s, bytes(data), len(data))

    def referee(self):
        t = ctypes.create_string_buffer(500)
        return self.v.b_referee(self.b, t, 500), t.value.decode()

    def trace(self):
        """a number that depends on everything that has come out of the circuit, cycle by cycle"""
        return self.v.b_hash(self.b)

    # ---- the exchange off and on again without the cores knowing (rule 8 of the contract says to reset them too)
    def off(self, wait=True):
        self.set_reg(COMMAND, 0)
        for _ in range(20000 if wait else 0):
            if self.reg(STATUS) & ~IDLE == STOPPED:
                return
            self.wait(20)
        if wait:
            raise BoardFailure('the exchange does not stop')

    def on(self, session=None):
        """as fnxs_turn_on, with the memory cleared, but only for the real one"""
        session = session or self.reg(SESSION) % 0xFFFF + 1
        for r in (*range(self.n), HOST):
            self.pages[r][:8 * (64 << self.a) + 64] = 0
        self.session = session
        self.v.b_again(self.b, session)
        self.set_reg(SESSION, session)
        self.set_reg(COMMAND, 1)
