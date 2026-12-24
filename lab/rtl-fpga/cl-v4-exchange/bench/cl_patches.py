"""The bench of the real v4 cores (scambio-pcim/bench/real_cores.cpp, already changed by exchange-shell/tests/patches.py), moved outside the
CL: the host reaches it only through the ports of the F2 shell. OCL and PCIS go through the fake shell of phase 3 and the low-level functions of
fnx_host.c, the exchange through exchange_platform.c, the reset of the cores through register 0x30. The originals are never written."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(LAB, 'exchange-shell', 'tests'))
import patches  # noqa: E402

CL = [
    ('#include "Vcores_top.h"\nusing Vreal_cores_top = Vcores_top;\n#include "exchange_platform.h"\n#include "ocl_driver.h"\n',
     '#include "Vfnx_cl.h"\nusing Vreal_cores_top = Vfnx_cl;\n#include "exchange_platform.h"\n#include "fnx_host.h"\n#include "fnx_cl_mappa.h"\n'
     '#include "piattaforma.h"\n#include "piattaforma_cl.h"\n'),
    ('  uint64_t c_lots = 0, c_rereads = 0, c_cycles = 0;\n',
     '  uint64_t c_lots = 0, c_rereads = 0, c_cycles = 0, bus_from = 0;\n  std::vector<Vfnx_cl *> pointers; int only = -1;     // only: the FPGA whose clock runs, -1 all\n'
     '  std::vector<uint64_t> held = std::vector<uint64_t>(8);                           // cycles in which each machine waited for its exchange\n'
     '  static constexpr uint32_t RST_CORES = 0x30;\n'),
    # power-on: registers, memories and unused inputs at random, reset of the shell for a few cycles
    ('x[f]->rst = x[f]->rst_core = 1; x[f]->h_req = x[f]->h_we = 0; ocl_quiet(*x[f]); }\n    for (int i = 0; i < 4; i++) step();\n'
     '    for (auto &v : x) v->rst = v->rst_core = 0;\n    step();\n',
     '''pointers.push_back(x[f].get()); }
    shell_reset();
    finta_collega(F, pointers.data(), [](void *q, int f) { auto &b = *(RealCores *)q; if (b.only >= 0) b.alone(f); else b.step(); }, this);
    finta_opzioni(seed, 0);
    if (int e = fnxh_apri(F)) bad("fnxh_apri: " + std::to_string(e));
'''),
    ('  uint32_t ocl(int f, uint32_t address, bool write, uint32_t v) { return ocl_access(*x[f], address, write, v, [&] { step(); }); }\n',
     '''  void good(int e, const char *what) { if (e || finta_statistiche().errori_protocollo) bad(std::string(what) + ": error " + std::to_string(e) + ", " + finta_errore()); }
  uint32_t ocl(int f, uint32_t address, bool write, uint32_t v) {
    good(pf_scegli(f), "OCL"); good(write ? pf_ocl_scrivi(address, v) : pf_ocl_leggi(address, &v), "OCL"); return v;
  }
  uint32_t machine_reg(int f, int k) { uint32_t v = 0; good(fnxh_macch_leggi(f, k, &v), "machine register"); return v; }
  void no_cl_errors() { for (int f = 0; f < F; f++) if (uint32_t e = ocl(f, OCL_ERRORI, false, 0)) bad("errors of the CL " + std::to_string(e) + " in FPGA " + std::to_string(f)); }
  // the reset pin of the shell: what a loaded AFI goes through. Two registers in the top, then the CL
  void shell_reset() {
    for (auto &v : x) { v->rst_n = 0; v->ocl_awvalid = v->ocl_wvalid = v->ocl_bready = v->ocl_arvalid = v->ocl_rready = v->pcis_awvalid = v->pcis_wvalid = v->pcis_bready = v->pcis_arvalid = v->pcis_rready = 0; }
    bus_from = mem.cycle + 6;                        // until then the outputs of a CL just switched on are anything
    for (int i = 0; i < 6; i++) step();
    for (auto &v : x) v->rst_n = 1;
    for (int i = 0; i < 4; i++) step();
  }
'''),
    ('''  void write(int f, uint32_t a, uint64_t d) {
    auto &v = *x[f]; v.h_req = v.h_we = 1; v.h_addr = a; v.h_wd = d; alone(f); v.h_req = v.h_we = 0; for (int i = 0; i < 8 && !v.h_ack; i++) alone(f);
    if (!v.h_ack) bad("host port: no answer to a write");
  }
  uint64_t read(int f, uint32_t a) {
    auto &v = *x[f]; v.h_req = 1; v.h_we = 0; v.h_addr = a; alone(f); v.h_req = 0; for (int i = 0; i < 8 && !v.h_ack; i++) alone(f);
    if (!v.h_ack) bad("host port: no answer to a read");
    return v.h_rd;
  }
''', '''  // Words in order: runs of 4 or more addresses in a row with the DMA (PCIS), the others one by one with the OCL. Most of the calls move only the
  // clock of that FPGA, to save time; one in eight moves them all, with the exchange polling its bells meanwhile
  template <class G> void in_runs(int f, const uint32_t *a, long n, G g) {
    for (long i = 0, j; i < n; i = j) {
      for (j = i + 1; j < n && a[j] == a[j - 1] + 1; j++) {}
      only = rng.chance(1, 8) ? -1 : f; g(i, j - i); only = -1;
    }
  }
  void writes(int f, const uint32_t *a, const uint64_t *d, long n) {
    in_runs(f, a, n, [&](long i, long k) {
      if (k >= 4) good(fnxh_scrivi_blocco(f, a[i], d + i, (size_t)k), "DMA write"); else for (long z = i; z < i + k; z++) good(fnxh_scrivi(f, a[z], d[z]), "write");
    });
  }
  void reads(int f, const uint32_t *a, uint64_t *d, long n) {
    in_runs(f, a, n, [&](long i, long k) {
      if (k >= 4) good(fnxh_leggi_blocco(f, a[i], d + i, (size_t)k), "DMA read"); else for (long z = i; z < i + k; z++) good(fnxh_leggi(f, a[z], d + z), "read");
    });
  }
  void write(int f, uint32_t a, uint64_t d) { writes(f, &a, &d, 1); }
  uint64_t read(int f, uint32_t a) { uint64_t d = 0; reads(f, &a, &d, 1); return d; }
'''),
    # the start is a write of the host like the others: it moved to host()
    ('''      bool via = start_at[f] >= 0 && (int64_t)mem.cycle >= start_at[f];
      if (via) { v.h_req = v.h_we = 1; v.h_addr = REG | G_START; v.h_wd = run_n; start_at[f] = -1; last_start = mem.cycle; }
      v.eval();
      if (!v.rst) mem.sample(f, &v);
      v.clk = 1; v.eval();
      if (via) v.h_req = v.h_we = 0;
''', '''      v.eval();
      if (mem.cycle > bus_from) { mem.sample(f, &v); if (v.fixed_bad) bad("a signal tied to 0 moves"); held[f] += v.held; }
      v.clk = 1; v.eval();
'''),
    # AFI loaded again: the shell's reset. Otherwise register 0x30: 1, read back, 0, read back (the OCL and the PCIS have no order between them)
    ('''    for (auto &v : x) { v->rst_core = 1; v->rst = modules_too; }
    step(); step();
    for (auto &v : x) v->rst_core = v->rst = 0;
    if (modules_too) step();             // `stopped` is high again one cycle after `rst`: here the host reads without delay, on the board it does not
''', '''    if (modules_too) { shell_reset(); return; }
    for (uint32_t v : {1u, 0u}) {
      for (int f = 0; f < F; f++) ocl(f, RST_CORES, true, v);
      for (int f = 0; f < F; f++) if (ocl(f, RST_CORES, false, 0) != v) bad("register 0x30 does not read back");
      if (v && rng.chance(1, 2)) for (uint64_t i = rng(200); i; i--) step();
    }
'''),
    ('  void host() {\n', '''  void host() {
    for (int f = 0; f < F; f++) if (start_at[f] >= 0 && (int64_t)mem.cycle >= start_at[f]) {
      good(fnxh_macch_scrivi(f, M_AVVIO, run_n), "start"); start_at[f] = -1; last_start = mem.cycle;
    }
'''),
    ('ok &= start_at[f] < 0 && x[f]->o_stato == 0;\n', 'ok &= start_at[f] < 0;\n'),
    ('      if (ok) break;\n', '      for (int f = 0; ok && f < F; f++) ok = machine_reg(f, M_STATO) == 0;\n      if (ok) break;\n'),
    ('''      if (x[f]->o_j != until) bad("FPGA " + std::to_string(f) + " stopped with j = " + std::to_string(x[f]->o_j) + ", the model with " + std::to_string(until));
      if (x[f]->o_errore) bad("error set in machine " + std::to_string(f));
    }
''', '''      uint32_t j = machine_reg(f, 6), e = machine_reg(f, M_ERR);
      if (j != until) bad("FPGA " + std::to_string(f) + " stopped with j = " + std::to_string(j) + ", the model with " + std::to_string(until));
      if (e) bad("errors " + std::to_string(e) + " in machine " + std::to_string(f));
    }
    no_cl_errors();
'''),
    ('    if (!no_rst) x.rst(afi != 0);\n', '    if (!no_rst) { x.rst(afi != 0); x.no_cl_errors(); }\n'),
    ('{ for (long i = 0; i < n; i++) x.write(f, a[i], d[i]); }); }', '{ x.writes(f, a, d, n); }); }'),
    ('{ for (long i = 0; i < n; i++) d[i] = x.read(f, a[i]); }); }', '{ x.reads(f, a, d, n); }); }'),
    # test 4 (full exchange, then rule 7 of SCAMBIO.md §4): the host does not read any more; see `full` in cl_cores.py
    ('uint64_t v_count(void *b, int i)', '''// the start, then the host only waits: until every FPGA has a message ready and no room for it (register 23 grows in two readings) and the exchange
// has held its machine for 200 cycles, at most `limit` cycles; then, if asked, until every machine has stopped, with old lines still in its queue
int v_fill(void *b, int64_t limit, int until_stopped) {
  return attempt(b, [&](RealCores &x) {
    uint64_t end = x.mem.cycle + (uint64_t)limit; std::fill(x.held.begin(), x.held.end(), 0);
    for (int f = 0; f < x.F; f++) x.good(fnxh_macch_scrivi(f, M_AVVIO, x.run_n), "start");
    std::fill(x.start_at.begin(), x.start_at.end(), -1);
    for (int f = 0; f < x.F;) {
      uint32_t c = x.reg(f, 23, false, 0); for (int i = 0; i < 200; i++) x.step();
      if (x.reg(f, 23, false, 0) >= c + 200 && x.held[f] >= 200) { f++; continue; }
      if (x.mem.cycle > end) x.bad("FPGA " + std::to_string(f) + ": its ring for the host never fills up, or the machine never waits: " + std::to_string(x.held[f]) + " cycles");
    }
    for (int f = 0; until_stopped && f < x.F;) { if (x.machine_reg(f, M_STATO) == 0) f++; else if (x.mem.cycle > end) x.bad("the machines do not stop with the ring full"); }
  });
}
// off, `stopped`, reset of the cores only with register 0x30 (unless no_rst), 1 ms, rings cleared, new session; then the host serves the exchange for a while,
// before anything is loaded: nothing may arrive
int v_rule7(void *b, int no_rst, int64_t listen) {
  return attempt(b, [&](RealCores &x) {
    x.groups = nullptr;
    x.turn_off();
    if (!no_rst) { x.rst(false); for (int i = 0; i < 4000; i++) x.step(); }
    x.turn_on();
    uint64_t lots = x.c_lots;
    try { for (int64_t i = 0; i < listen; i++) { x.step(); x.host(); } } catch (std::exception &e) { x.bad(std::string("OLD TRAFFIC: ") + e.what()); }
    if (x.h.messages || x.c_lots != lots) x.bad("OLD TRAFFIC: " + std::to_string(x.h.messages) + " messages after the turn-on, nothing was started");
    x.no_cl_errors();
  });
}
uint64_t v_count(void *b, int i)'''),
]


def bench(to):
    """the sources of the bench, in `to`"""
    b = os.path.join(patches.EXCHANGE, 'bench')
    patches.write(os.path.join(to, 'bench', 'real_cores.cpp'), patches.patched(os.path.join(b, 'real_cores.cpp'), patches.CORES_HR + patches.CORES_SHELL + CL))
    patches.write(os.path.join(to, 'bench', 'memory.h'), patches.patched(os.path.join(b, 'memory.h'), []))
    patches.write(os.path.join(to, 'host', 'fnxs_host.h'), patches.patched(os.path.join(patches.EXCHANGE, 'host', 'fnxs_host.h'), []))
