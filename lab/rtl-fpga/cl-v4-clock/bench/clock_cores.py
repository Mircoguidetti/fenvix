"""The programs of cl-v4-exchange/bench/cl_cores.py (the 271 of the exchange and the others) on the whole CL with two real clocks.

Everything comes from over there and is never written: this file changes the files of the CL, adds the second clock to the top of the bench
(cl_top.sv) and to its C++ (real_cores.cpp), and leaves programs, host, false memory, referee of the bus and model of the cores as they are.
FNXK_MHZ: frequency of the cores, or `random` (170 to 250, another one for each machine). The phase is always random, every FPGA has a clock of
its own (a few parts per million away from the others), every edge is up to 1 % early or late. FNXK_RTL: a copy of core-v4-shell/rtl/, for the
faults. FNXK_BUILD: where to build.
FNXK_MODE: `clocks` (two clocks), or for the comparison cycle by cycle `wires` (the top without the crossing) and `base` (the CL before the graft, frozen/):
in these two the simulation begins with all registers at 0, and every output of the top, at every cycle, goes into one number (v_trace)."""
import ctypes
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..'))
LAB = os.path.normpath(os.path.join(ROOT, '..'))
RTL = os.environ.get('FNXK_RTL', os.path.join(LAB, 'core-v4-shell', 'rtl'))
MODE = os.environ.get('FNXK_MODE', 'clocks')
BUILD = os.path.join(os.environ.get('FNXK_BUILD', '/tmp/cl-v4-clock'), MODE)
os.environ['XCL_BUILD'] = BUILD                                      # before cl_cores.py is imported
os.environ.setdefault('FNX4_CARTELLA', os.path.join(BUILD, 'model'))
sys.path[:0] = [os.path.join(LAB, 'cl-v4-exchange', 'bench')]
import cl_cores  # noqa: E402
import cl_patches  # noqa: E402
sys.path.insert(0, HERE)
import own_rtl  # noqa: E402

JITTER = os.path.join(HERE, 'jitter.sv')

TOP = [
    ('`ifdef DEFAULTS\n    #(.CROSSING(0))\n`else\n    #(.CROSSING(0), .NX(NX)', '`ifndef DEFAULTS\n    #(.NX(NX)'),                    # as the header says
    ('  input  logic         clk, rst_n,\n', '''  input  logic         clk, rst_n,
  input  logic         clk_core, locked,                     // what the model of the MMCM gives out
  output logic         mmcm_rst, flushing,                   // reset of the MMCM; the queues of the exchange are not open
  output logic [3:0]   goes_in, seen, goes_out,              // tx, cr, rx, cred: a row enters the queue, is there at the other end, leaves
'''),
    ('  assign held = top.tx_v && !top.tx_pronto;\n', '''  assign held = top.tx_v && !top.tx_pronto;
  assign top.u_clock.g_mmcm.u_mmcm.clk_bench = clk_core;
  assign top.u_clock.g_mmcm.u_mmcm.locked_bench = locked;
  assign mmcm_rst = top.u_clock.g_mmcm.u_mmcm.RST;
  assign flushing = top.u_crossing.g_queues.closed_c || top.u_crossing.g_queues.closed_f || !top.u_crossing.g_queues.open;
  assign goes_in = {top.x_cred_v, top.x_rx_v && top.x_rx_pronto, top.cr_v && top.cr_pronto, top.tx_v && top.tx_pronto};
  assign seen = {top.cred_v, top.rx_v, top.x_cr_v, top.x_tx_v};
  assign goes_out = {top.cred_v, top.rx_v, top.x_cr_v && top.x_cr_pronto, top.x_tx_v && top.x_tx_pronto};
  // the frequency of register 0x34 is the one the numbers of the MMCM make
  initial if (top.u_clock.g_mmcm.u_mmcm.KHZ != `FNXK_MHZ10 * 100) $error("the MMCM makes %0d kHz, the header says %0d", top.u_clock.g_mmcm.u_mmcm.KHZ, `FNXK_MHZ10 * 100);
'''),
    ('    .clk_main_a0(clk), .rst_main_n(rst_n),\n', '    .clk_main_a0(clk), .rst_main_n(rst_n), .clk_hbm_ref(1\'b0),\n'),
]

CLOCK = [
    ('  std::vector<Vfnx_cl *> pointers;', '''  // The second clock. Times in ps; each FPGA has its own time, because `alone` moves one of them only
  struct Clock { uint64_t shell = 4000, core = 1, stops = 0, locks = 0, lock_time = 300; double period = 4000; std::mt19937_64 g; bool runs = true, broken = false; };
  std::vector<Clock> clocks = std::vector<Clock>(8);
  unsigned mhz10 = 0;                          // what 0x34 says of the frequency
  // how long a row takes to cross, when the queue was empty: from the edge that takes it on one side to the one that finds it on the other. In
  // cl-v4-exchange they are the same edge, so this is all time in more. `side`: 0 the cores (tx and cr go out, rx and cred come in), 1 the shell
  struct Row { uint64_t in; bool alone, seen; };
  struct Way { std::deque<Row> q; uint64_t n = 0, sum = 0, worst = 0; };
  std::vector<std::array<Way, 4>> ways = std::vector<std::array<Way, 4>>(8);
  void watch(int f, int side, uint64_t now) {
    auto &v = *x[f];
    if (!v.goes_in && !v.seen && !v.flushing) return;
    for (int w = 0; w < 4; w++) {
      Way &y = ways[f][w];
      if (v.flushing) { y.q.clear(); continue; }
      if ((w < 2) == (side == 0)) { if (v.goes_in >> w & 1) y.q.push_back({now, y.q.empty(), false}); continue; }
      if (!(v.seen >> w & 1) || y.q.empty()) continue;
      Row &r = y.q.front();
      if (!r.seen) { r.seen = true; if (r.alone) { y.n++; y.sum += now - r.in; y.worst = std::max(y.worst, now - r.in); } }
      if (v.goes_out >> w & 1) y.q.pop_front();
    }
  }
  // the edges of the cores up to the next one of the shell side of FPGA f, and then the time of that one. The MMCM: in reset, or broken, it has no
  // `locked` and sooner or later no clock; `lock_time` cycles after the reset it is good again, 300, or the 100 us that a real one may take (DS923)
  void cores_until_shell(int f) {
    Clock &c = clocks[f]; auto &v = *x[f];
    if (v.mmcm_rst) { if (v.locked) c.stops = c.shell; v.locked = 0; c.broken = false; c.locks = c.shell + c.lock_time * 4000; }
    else if (!v.locked && !c.broken && c.shell > c.locks) { v.locked = 1; c.stops = 0; if (!c.runs) { c.runs = true; c.core = c.shell - 3999; } }
    if (c.stops && c.shell > c.stops) c.runs = false;
    for (; c.runs && c.core <= c.shell; c.core += (uint64_t)(c.period * (0.99 + 0.02 * (double)(c.g() >> 11) / 9007199254740992.0))) {
      watch(f, 0, c.core); v.contextp()->time(c.core); v.clk_core = 1; v.eval(); v.clk_core = 0; v.eval();
    }
    v.contextp()->time(c.shell); c.shell += 4000;
  }
  void connect_shell(uint64_t seed) {                  // again: it forgets errors and requests
    for (auto &v : x) v->pcis_awvalid = v->pcis_wvalid = v->pcis_arvalid = 0;
    finta_collega(F, pointers.data(), [](void *q, int f) { auto &b = *(RealCores *)q; if (b.only >= 0) b.alone(f); else b.step(); }, this);
    finta_opzioni(seed, 0);
  }
  void wait_ready() {
    for (int f = 0; f < F; f++) for (int i = 0;; i++) {
      uint32_t v = ocl(f, 0x34, false, 0);
      if (v == (mhz10 << 16 | 1)) break;
      if (v != mhz10 << 16 || i > 8000) bad("0x34 reads " + std::to_string(v) + " after the reset of the shell");
      for (int k = 0; k < 10; k++) step();
    }
  }
  // 1: the shell resets in the middle of everything, for 1 to 20 cycles, whatever is on its buses. 3: the same, and the clock of one FPGA is lost
  // just then; its generator comes back only if the circuit resets it, and gives it the time to lock
  // 2: the clock of one FPGA, or of all, goes away during a run; the bus stays clean, the host is told, and turns the exchange off. Then the shell resets
  void break_it(int kind) {
    auto &g = clocks[0].g;
    if (kind == 2) {
      std::vector<int> lost; int one = F > 1 && g() % 2 ? (int)(g() % F) : -1;
      for (int f = 0; f < F; f++) if (one < 0 || f == one) { lost.push_back(f); x[f]->locked = 0; clocks[f].broken = true; clocks[f].stops = clocks[f].shell + 1 + g() % 3 * (g() % 400000); }
      for (int i = 0; i < 3000; i++) step();
      for (int f : lost) {
        uint32_t s = ocl(f, 0x34, false, 0); if (s != (mhz10 << 16 | 2)) bad("clock lost, and 0x34 reads " + std::to_string(s));
        for (uint32_t a : {0u, 8u, 0x40u}) if (uint32_t v = ocl(f, a, false, 0); v != 0xBAADC1DFu) bad("clock lost, and the bridge reads " + std::to_string(v));
        if (!x[f]->mmcm_rst) bad("clock lost, and the MMCM is not in reset");
        std::vector<uint64_t> w(64, 0x1234567812345678ull);
        if (!fnxh_scrivi_bar4(f, 0, w.data(), w.size(), 100000)) bad("clock lost, and a write through BAR4 is good");
        uint64_t t = mem.cycle; int e_write = fnxh_scrivi_blocco(f, 0, w.data(), w.size()), e_read = fnxh_leggi_blocco(f, 0, w.data(), w.size());
        if (mem.cycle - t > 1000) bad("clock lost, and the DMA hangs");
        if (!e_write || !e_read) bad("clock lost, and the DMA has no error on the bus");     // the real shell does not pass it on to the host: see below
        // the false shell takes an error response for a mistake of the CL; here it is what we want, and the only thing it may complain of
        if (std::string(finta_errore()).find("resp diverso da OKAY") == std::string::npos) bad(std::string("clock lost: ") + finta_errore());
        // it gives up at the first beat of the read, 8 beats long; a real one never does. The other 7 must come, the last one marked, and nothing else
        auto &v = *x[f]; v.pcis_awvalid = v.pcis_wvalid = v.pcis_arvalid = 0; v.pcis_bready = v.pcis_rready = 1;
        for (int i = 0, beats = 1; i < 200; i++) {
          v.eval();
          if (v.pcis_bvalid || v.ocl_bvalid || v.ocl_rvalid || (v.pcis_rvalid && (++beats > 8 || v.pcis_rlast != (beats == 8) || v.pcis_rresp != 2))) bad("clock lost, and an answer nobody asked for");
          if (i == 199 && beats != 8) bad("clock lost, and the read has " + std::to_string(beats) + " beats of 8");
          step();
        }
        connect_shell(rng.g());
        // what the host must do after a DMA, before it uses the data: ask 0x34, which is answered whatever has happened
        s = ocl(f, 0x34, false, 0); if (s != (mhz10 << 16 | 2)) bad("clock lost during a DMA, and 0x34 reads " + std::to_string(s));
      }
      turn_off();                                      // the exchange has its clock: it stops, with nothing on the bus
      shell_reset();
    } else {
      int n = 1 + (int)(g() % 20);
      if (kind == 3) { int f = (int)(g() % F); x[f]->locked = 0; clocks[f].broken = true; clocks[f].lock_time = 25000; clocks[f].stops = clocks[f].shell + 1 + g() % 40000; for (uint64_t i = g() % 6; i; i--) step(); }
      mem.on = false; bus_from = mem.cycle + n + 4;       // from here on: until the reset the exchange may use the bus
      for (auto &v : x) { v->rst_n = 0; v->ocl_awvalid = v->ocl_wvalid = v->ocl_bready = v->ocl_arvalid = v->ocl_rready = v->pcis_awvalid = v->pcis_wvalid = v->pcis_bready = v->pcis_arvalid = v->pcis_rready = 0; }
      for (int i = 0; i < n + 4; i++) { if (i == n) for (auto &v : x) v->rst_n = 1; for (auto &p : mem.p) p = {}; step(); }
      for (auto &p : mem.p) p = {};
    }
    wait_ready();
    for (int i = 0; i < 3000; i++) step();             // what had left the shell gets to the memory of the host
    crash(); open_host();
    if (xs_close(&xm)) bad("xs_close");
    for (int f = 0; f < F; f++) power_cycle(f);
    open_host(); turn_on();
  }
  std::vector<Vfnx_cl *> pointers;'''),
    ('    shell_reset();\n    finta_collega(', '''    Verilated::fatalOnError(false);
    const char *mhz = getenv("FNXK_MHZ"); std::mt19937_64 g(seed * 77777 + 5);
    double f_core = !mhz ? 200 : !strcmp(mhz, "random") ? 170 + (double)(g() % 80001) / 1000 : atof(mhz);
    if (f_core < 170 || f_core > 250) bad("FNXK_MHZ");
    if (const char *t = getenv("FNXK_0X34")) mhz10 = atoi(t);
    for (int f = 0; f < F; f++) { clocks[f].g.seed(g()); clocks[f].period = 1e6 / f_core * (1 + ((double)(g() % 101) - 50) * 1e-6); clocks[f].core = 1 + g() % 6000; x[f]->clk = x[f]->clk_core = 0; x[f]->locked = 1; x[f]->eval(); }
    shell_reset();
    finta_collega('''),
    ('    auto &v = *x[f]; v.clk = 0; v.m_awready =', '    cores_until_shell(f); auto &v = *x[f]; v.clk = 0; v.m_awready ='),
    ('      auto &v = *x[f]; v.clk = 0; mem.drive(f, &v);\n', '      cores_until_shell(f); auto &v = *x[f]; v.clk = 0; mem.drive(f, &v);\n'),
    ('v.m_rvalid = 0; v.eval(); v.clk = 1; v.eval();\n', 'v.m_rvalid = 0; v.eval(); watch(f, 1, clocks[f].shell - 4000); v.clk = 1; v.eval();\n'),
    ('      if (mem.cycle > bus_from) {', '      watch(f, 1, clocks[f].shell - 4000);\n      if (mem.cycle > bus_from) {'),
    ('    Verilated::randReset(2);', '    Verilated::time(0); Verilated::randReset(2);'),
    # the queues must be open again when the host has read 0x30 back: after it, it turns the exchange on
    ('if (ocl(f, RST_CORES, false, 0) != v) bad("register 0x30 does not read back");\n',
     'if (ocl(f, RST_CORES, false, 0) != v) bad("register 0x30 does not read back"); else if (x[f]->flushing) bad("0x30 read back, and the queues are still closed");\n'),
    ('    if (mem.errors) bad("bus");\n', '    if (mem.errors) bad("bus");\n    for (auto &v : x) if (v->contextp()->gotError()) bad("an $error of the circuit or of the MMCM: see the output");\n'),
    ('  return attempt(b, [&](RealCores &x) {\n    x.groups = nullptr; std::fill(x.start_at.begin(), x.start_at.end(), -1);\n    x.crash();',
     '  return attempt(b, [&](RealCores &x) {\n    x.groups = nullptr; std::fill(x.start_at.begin(), x.start_at.end(), -1);\n'
     '    if (const char *k = getenv("FNXK_BREAK"); k && *k) { x.break_it(atoi(k)); return; }\n    x.crash();'),
    ('#include <algorithm>\n', '#include <algorithm>\n#include <array>\n#include <deque>\n#include <random>\n'),
    ('uint64_t v_count(void *b, int i)', '''void v_ways(void *b, double *out) {             // for each way: rows, ps in all, worst
  auto &x = *(RealCores *)b;
  for (int f = 0; f < x.F; f++) for (int w = 0; w < 4; w++) { auto &y = x.ways[f][w]; out[3 * w] += y.n; out[3 * w + 1] += y.sum; out[3 * w + 2] = std::max(out[3 * w + 2], (double)y.worst); }
}
uint64_t v_count(void *b, int i)'''),
]
# in all the three modes: what the DMA costs, and the longest request the shell has seen (cycles of 4 ns)
DMA = [('uint64_t v_count(void *b, int i)', '''int64_t v_dma(void *b, int bytes, int write) {
  auto &x = *(RealCores *)b; std::vector<uint64_t> w(bytes / 8, 0); uint64_t t = x.mem.cycle;
  if (attempt(b, [&](RealCores &) { if (write ? fnxh_scrivi_blocco(0, 0, w.data(), w.size()) : fnxh_leggi_blocco(0, 0, w.data(), w.size())) x.bad("DMA"); })) return -1;
  return x.mem.cycle - t;
}
int64_t v_longest() { return finta_statistiche().max_cicli; }
uint64_t v_count(void *b, int i)''')]

# everything the top gives to the shell, cycle by cycle, in one number
OUTPUTS = ('ocl_awready', 'ocl_wready', 'ocl_bresp', 'ocl_bvalid', 'ocl_arready', 'ocl_rdata', 'ocl_rresp', 'ocl_rvalid', 'pcis_awready', 'pcis_wready', 'pcis_bid', 'pcis_bresp',
           'pcis_bvalid', 'pcis_arready', 'pcis_rid', 'pcis_rresp', 'pcis_rlast', 'pcis_rvalid', 'm_awvalid', 'm_awid', 'm_awaddr', 'm_awlen', 'm_awsize', 'm_awburst', 'm_wvalid',
           'm_wstrb', 'm_wlast', 'm_bready', 'm_arvalid', 'm_arid', 'm_araddr', 'm_arlen', 'm_arsize', 'm_arburst', 'm_rready', 'fixed_bad', 'held')
TRACE = [
    ('  std::vector<Vfnx_cl *> pointers;', '  uint64_t trace = 0;\n  void look(Vfnx_cl &v) {\n    auto a = [&](uint64_t n) { trace = (trace ^ n) * 0x9E3779B97F4A7C15ull; trace ^= trace >> 29; };\n    '
     + ' '.join(f'a(v.{n});' for n in OUTPUTS) + '\n    for (int i = 0; i < 16; i++) { a(v.pcis_rdata[i]); a(v.m_wdata[i]); }\n  }\n  std::vector<Vfnx_cl *> pointers;'),
    ('v.m_rvalid = 0; v.eval(); v.clk = 1; v.eval();\n', 'v.m_rvalid = 0; v.eval(); look(v); v.clk = 1; v.eval(); look(v);\n'),
    ('      if (mem.cycle > bus_from) {', '      look(v);\n      if (mem.cycle > bus_from) {'),
    ('Verilated::randReset(2);', 'Verilated::randReset(0);'),
    ('uint64_t v_count(void *b, int i)', 'uint64_t v_trace(void *b) { return ((RealCores *)b)->trace; }\nuint64_t v_count(void *b, int i)'),
]
BASE = [TOP[0]]                                                      # that top has no crossing at all


class Rtl:
    """in the place of cl-v4-exchange/make_rtl.py for cl_cores.py: the files of RTL, or those before the graft"""
    HEADERS = own_rtl.make_rtl.base.HEADERS
    file = staticmethod(lambda name, _rtl: os.path.join(RTL, name))
    cl_files = staticmethod(lambda _rtl: own_rtl.make_rtl.before_files() if MODE == 'base' else [JITTER, *own_rtl.make_rtl.cl_files(RTL)])


_bench = cl_patches.bench
_top = os.path.join(cl_patches.HERE, 'cl_top.sv')


def bench(to):
    """the sources of the bench, in `to`, and the top in BUILD/top"""
    _bench(to)
    change, write = own_rtl.make_rtl.base.change, cl_patches.patches.write
    cpp = os.path.join(to, 'bench', 'real_cores.cpp')
    write(cpp, change(open(cpp, encoding='utf-8').read(), DMA + (CLOCK if MODE == 'clocks' else TRACE), 'real_cores.cpp'))
    write(os.path.join(cl_patches.HERE, 'cl_top.sv'), change(open(_top, encoding='utf-8').read(), dict(clocks=TOP, wires=[], base=BASE)[MODE], 'cl_top.sv'))


cl_patches.bench = bench
cl_patches.HERE = os.path.join(BUILD, 'top')
cl_cores.make_rtl = Rtl
cl_cores.INCLUDES.insert(0, RTL)
cl_cores.real_cores.FUNCTIONS.update(v_dma=(ctypes.c_int64, [ctypes.c_void_p, ctypes.c_int, ctypes.c_int]), v_longest=(ctypes.c_int64, []))
if MODE == 'clocks':
    cl_cores.real_cores.FUNCTIONS.update(v_ways=(None, [ctypes.c_void_p, ctypes.c_void_p]))
else:
    cl_cores.real_cores.FUNCTIONS.update(v_trace=(ctypes.c_uint64, [ctypes.c_void_p]))


def broken(kind):
    """a run cut in the middle by break_it(kind), then everything loaded again and right: programs and comparison are those of `crashes`"""
    def case(seed):
        os.environ['FNXK_BREAK'] = str(3 if kind == 1 and seed % 5 == 0 else kind)
        try:
            c = cl_cores.prove4.caso_ricarica(seed, cl_cores.real_cores.CONF[seed % 2])
        finally:
            os.environ['FNXK_BREAK'] = ''
        return c
    return case


OWN = [('shell reset', 40), ('clock lost', 40)]                      # 1 (and 3 once every five) and 2 of break_it
cl_cores.REST.update({'shell reset': broken(1), 'clock lost': broken(2)})
CASES = cl_cores.CASES + OWN


def one(job):
    if MODE == 'clocks':
        os.environ['FNXK_0X34'] = str(int(own_rtl.frequency(RTL) * 10))
        return cl_cores.one(job)
    # the number of each machine, when it is thrown away
    traces, free = [], cl_cores.real_cores.Machine.__del__

    def note(m):
        if m.b:
            traces.append((m.v.v_trace(m.b), m.v.v_count(m.b, 0)))
        free(m)
    cl_cores.real_cores.Machine.__del__ = note
    try:
        out = cl_cores.one(job)
        import gc
        gc.collect()
    finally:
        cl_cores.real_cores.Machine.__del__ = free
    return (*out[:4], ' '.join(f'{t:016x}/{c}' for t, c in traces))
