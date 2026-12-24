// 1 to 8 real v4 machines, each with its exchange, the fake memory (memory.h) and the real host program (fnxs_host.h): inputs,
// outputs, stop words and credits all go through the rings. The comparison with the C++ model of the v4 core is done by real_cores.py.
#include "Vreal_cores_top.h"
#include "verilated.h"
#include "../host/fnxs_host.h"
#include "memory.h"
#include <algorithm>
#include <memory>
#include <stdexcept>
double sc_time_stamp() { return 0; }
namespace {
constexpr int H = 8;
constexpr uint32_t REG = 0x80000000u, DEPARTURES = REG | 5u << 28;
enum { G_START = 1, G_ERRORS = 3, G_N = 7, G_MASK = 8, G_STILL = 10 };
enum { STATE, INPUT, STOP, OUTPUT };
struct Lot { int type, from, to, loc_to, loc_from, entries; };
struct Group { std::vector<uint16_t> w; };

struct RealCores {
  int F; Rng rng; Memory mem; fnxs_host h{};
  std::vector<std::unique_ptr<Vreal_cores_top>> x;
  std::vector<Lot> lots; std::vector<int> inputs, travelling; int n_out = 0, Q = 1; bool stops = false;
  std::string error;
  std::map<std::pair<uint32_t, int>, std::vector<uint8_t>> received;                  // {k, lot} -> lines, of the current run
  std::map<uint32_t, int> how_many;
  uint16_t run_n = 0; uint32_t j0 = 0, next_k = 0; size_t partway = 0; int mode = 0; const uint16_t *groups = nullptr; long ng = 0, pg = 0;
  uint64_t host_next = 0; int host_every = 20;
  std::vector<int64_t> start_at;
  uint64_t c_lots = 0, c_rereads = 0, c_cycles = 0;
  [[noreturn]] void bad(const std::string &s) { throw std::runtime_error("cycle " + std::to_string(mem.cycle) + ": " + s + (mem.errors ? " | " + mem.first_error : "")); }

  RealCores(int F_, uint64_t seed, int a, const Timing &t, int every) : F(F_), rng(seed), mem(9 * ((size_t)2048 << a) + 4096, 0x4000000000ull, rng), host_every(every) {
    Verilated::randReset(2); Verilated::randSeed((int)(seed % 0x7FFFFFFE) + 1);
    mem.t = t; h.n = h.all = F; h.a = a;
    for (int i = 0; i < 9; i++) { uint64_t off = (uint64_t)i * ((uint64_t)2048 << a); h.virt[i] = &mem.m[off]; h.phys[i] = mem.base + off; }
    for (auto &b : mem.m) b = (uint8_t)rng.g();
    h.p.ctx = this;
    h.p.read = [](void *q, int f, unsigned r) { return ((RealCores *)q)->reg(f, r, false, 0); };
    h.p.write = [](void *q, int f, unsigned r, uint32_t v) { ((RealCores *)q)->reg(f, r, true, v); };
    h.p.wait_us = [](void *q, unsigned us) { for (unsigned i = 0; i < us * 4; i++) ((RealCores *)q)->step(); };
    start_at.assign(F, -1);
    for (int f = 0; f < F; f++) { x.emplace_back(new Vreal_cores_top); x[f]->rst = x[f]->rst_core = 1; }
    for (int i = 0; i < 4; i++) step();
    for (auto &v : x) v->rst = v->rst_core = 0;
    step();
  }
  ~RealCores() { for (auto &v : x) v->final(); }

  // one cycle of FPGA f alone, with the bus still: it serves the long loads through the host port
  void alone(int f) {
    auto &v = *x[f]; v.clk = 0; v.m_awready = v.m_wready = v.m_arready = v.m_bvalid = v.m_rvalid = 0; v.eval(); v.clk = 1; v.eval();
  }
  void write(int f, uint32_t a, uint64_t d) {
    auto &v = *x[f]; v.h_req = v.h_we = 1; v.h_addr = a; v.h_wd = d; alone(f); v.h_req = v.h_we = 0;
    if (!v.h_ack) bad("host port: no answer to a write");
  }
  uint64_t read(int f, uint32_t a) {
    auto &v = *x[f]; v.h_req = 1; v.h_we = 0; v.h_addr = a; alone(f); v.h_req = 0;
    if (!v.h_ack) bad("host port: no answer to a read");
    return v.h_rd;
  }
  uint32_t reg(int f, unsigned r, bool we, uint32_t v) {
    x[f]->c_req = 1; x[f]->c_we = we; x[f]->c_addr = r; x[f]->c_wd = v; step(); x[f]->c_req = 0; return x[f]->c_rd;
  }
  void step() {
    mem.advance(); c_cycles++;
    for (int f = 0; f < F; f++) {
      auto &v = *x[f]; v.clk = 0; mem.drive(f, &v);
      bool via = start_at[f] >= 0 && (int64_t)mem.cycle >= start_at[f];
      if (via) { v.h_req = v.h_we = 1; v.h_addr = REG | G_START; v.h_wd = run_n; start_at[f] = -1; }
      v.eval();
      if (!v.rst) mem.sample(f, &v);
      v.clk = 1; v.eval();
      if (via) v.h_req = v.h_we = 0;
    }
    if (mem.errors) bad("bus");
  }

  // ------------------------------------------------------------------ the host program
  int new_host_after = 0;
  void turn_on() { mem.layout(F, h.a, 0, h.phys); mem.on = true; if (fnxs_turn_on(&h)) bad("turn-on"); std::fill(travelling.begin(), travelling.end(), 0); }
  void turn_off() {
    if (fnxs_turn_off(&h)) bad("stopped never comes");
    mem.on = false;
    for (int f = 0; f < F; f++) if (!mem.is_empty(f)) bad("stopped with something outstanding");
  }
  void rst(bool modules_too) {
    for (auto &v : x) { v->rst_core = 1; v->rst = modules_too; }
    step(); step();
    for (auto &v : x) v->rst_core = v->rst = 0;
    if (modules_too) step();             // `stopped` is high again one cycle after `rst`: here the host reads without delay, on the board it does not
  }
  void host() {
    if (mem.cycle < host_next) return;
    host_next = mem.cycle + rng.between(1, host_every);
    static thread_local fnxs_lot l;
    for (int f = 0; f < F; f++) {
      while (fnxs_receive(&h, f, &l)) {
        if (l.lot >= lots.size() || lots[l.lot].to >= 0 || lots[l.lot].from != f) bad("the host got a lot that is not its own");
        Lot &o = lots[l.lot];
        if ((int)l.lines != (o.entries + 31) / 32) bad("lot for the host with the wrong lines");
        if (l.run == run_n) { received[{l.k, l.lot}].assign(l.d, l.d + 64 * l.lines); how_many[l.k]++; }
        fnxs_give_back(&h, f, (uint16_t)o.loc_from); c_lots++;
      }
      uint16_t n; while (fnxs_take_credit(&h, f, &n)) if (--travelling.at(n) < 0) bad("one credit too many at the host");
    }
    while (groups && (long)(next_k - j0) < ng) {
      if (mode == 2 && next_k != j0 && n_out && outputs_of(next_k - 1) < n_out) break;
      bool complete = true;
      while (partway < inputs.size()) {
        int i = inputs[partway]; Lot &o = lots[i];
        if (travelling[i] >= Q) { complete = false; break; }
        const uint16_t *w = groups + (long)(next_k - j0) * pg; for (size_t z = 0; z < partway; z++) w += lots[inputs[z]].entries;
        std::vector<uint16_t> d((o.entries + 31) / 32 * 32, 0xDEAD); std::copy(w, w + o.entries, d.begin());
        if (fnxs_send(&h, o.to, (uint16_t)o.loc_to, run_n, next_k, (unsigned)(d.size() / 32), d.data()) != 1) { complete = false; break; }
        travelling[i]++; partway++; c_lots++;
      }
      if (!complete) break;
      partway = 0; next_k++;
    }
    fnxs_flush(&h);
    if (h.error) bad("error of the host " + std::to_string(h.error));
    for (int f = 0; f < F; f++) { uint64_t v; memcpy(&v, h.virt[f] + fnxs_bell_offset(h.a) + 8 * f, 8); if (v >> 48 == h.session) mem.host_bell(f, v); }
  }
  int outputs_of(uint32_t k) { int n = 0; for (size_t i = 0; i < lots.size(); i++) if (lots[i].type == OUTPUT) n += (int)received.count({k, (int)i}); return n; }

  // ------------------------------------------------------------------ run
  void prepare(uint32_t N, uint32_t mask, int mode_, const uint16_t *g, long n, long p, uint32_t number, int stagger, uint32_t from_j) {
    j0 = next_k = from_j; partway = 0; mode = mode_; groups = mode ? g : nullptr; ng = n; pg = p; run_n = (uint16_t)number; received.clear(); how_many.clear();
    for (int f = 0; f < F; f++) {
      write(f, REG | G_N, N); write(f, REG | G_MASK, mask); write(f, REG | G_STILL, mode == 0);
      start_at[f] = (int64_t)(mem.cycle + 1 + rng(stagger + 1));
    }
  }
  void run(uint32_t until, int64_t limit) {
    int per_k = 0; for (auto &o : lots) per_k += o.to < 0;
    uint64_t t0 = mem.cycle;
    for (;;) {
      step(); host();
      bool ok = true;
      for (int f = 0; f < F; f++) ok &= start_at[f] < 0 && x[f]->o_stato == 0;
      for (uint32_t k = until - 1; ok && k != j0 - 1; k--) { auto i = how_many.find(k); ok = per_k == 0 || (i != how_many.end() && i->second == per_k); }
      if (ok) break;
      if ((int64_t)(mem.cycle - t0) > limit) bad("machine stuck");
    }
    for (int f = 0; f < F; f++) {
      if (x[f]->o_j != until) bad("FPGA " + std::to_string(f) + " stopped with j = " + std::to_string(x[f]->o_j) + ", the model with " + std::to_string(until));
      if (x[f]->o_errore) bad("error set in machine " + std::to_string(f));
    }
    groups = nullptr;
  }
  void drain() {                                               // ISA §5.6: no copy travelling, anywhere
    for (int i = 0; i < 400; i++) {
      for (int z = 0; z < 500; z++) { step(); host(); }
      bool v = fnxs_idle(&h); for (int n : travelling) v &= n == 0;
      for (int f = 0; v && f < F; f++) for (auto &o : lots) if (v && o.from == f && read(f, DEPARTURES | (uint32_t)o.loc_from << 1)) v = false;
      if (!v) continue;
      for (int f = 0; f < F; f++) { uint32_t e = reg(f, 4, false, 0); if (e) bad("errors of the exchange " + std::to_string(e)); c_rereads += reg(f, 22, false, 0); }
      return;
    }
    bad("the transport does not empty");
  }
};
thread_local std::string err;
template <class G> int attempt(void *b, G g) { try { g(*(RealCores *)b); return 0; } catch (std::exception &e) { err = e.what(); return 1; } }
}  // namespace

extern "C" {
void *v_new(int F, uint64_t seed, int a, const double *t, int every) {
  Timing q; q.lr0 = (uint32_t)t[0]; q.lr1 = (uint32_t)t[1]; q.v1 = (uint32_t)t[2]; q.in_order = t[3] != 0; q.pieces = t[4] != 0; q.ready = (uint32_t)t[5]; q.measured = t[6] != 0;
  if (q.measured) { q.rate_r = 0.79; q.rate_w = 0.894; q.lw0 = q.lw1 = 52; }
  try { return new RealCores(F, seed, a, q, every); } catch (std::exception &e) { err = e.what(); return nullptr; }
}
const char *v_error() { return err.c_str(); }
void v_free(void *b) { delete (RealCores *)b; }
void v_lots(void *b, int n, const int *v, int Q) {
  auto &x = *(RealCores *)b; x.Q = Q; x.lots.clear(); x.inputs.clear(); x.n_out = 0;
  for (int i = 0; i < n; i++, v += 6) { x.lots.push_back({v[0], v[1], v[2], v[3], v[4], v[5]}); if (v[0] == INPUT) x.inputs.push_back(i); x.n_out += v[0] == OUTPUT; }
  x.travelling.assign(n, 0);
}
int v_writes(void *b, int f, const uint32_t *a, const uint64_t *d, long n) { return attempt(b, [&](RealCores &x) { for (long i = 0; i < n; i++) x.write(f, a[i], d[i]); }); }
int v_read(void *b, int f, uint32_t a, uint64_t *d) { return attempt(b, [&](RealCores &x) { *d = x.read(f, a); }); }
int v_read_many(void *b, int f, const uint32_t *a, uint64_t *d, long n) { return attempt(b, [&](RealCores &x) { for (long i = 0; i < n; i++) d[i] = x.read(f, a[i]); }); }
int v_turn_on(void *b) { return attempt(b, [&](RealCores &x) { x.turn_off(); x.turn_on(); }); }
int v_prepare(void *b, uint32_t N, uint32_t mask, int mode, const uint16_t *g, long ng, long pg, uint32_t number, int stagger, uint32_t j0) {
  return attempt(b, [&](RealCores &x) { x.prepare(N, mask, mode, g, ng, pg, number, stagger, j0); }); }
int v_run(void *b, uint32_t until, int64_t limit) { return attempt(b, [&](RealCores &x) { x.run(until, limit); }); }
int v_output(void *b, uint32_t k, int lot, uint16_t *w) {
  auto &x = *(RealCores *)b; auto i = x.received.find({k, lot}); if (i == x.received.end()) return 1;
  memcpy(w, i->second.data(), 2 * (size_t)x.lots[lot].entries); return 0;
}
int v_pass(void *b, int64_t n) { return attempt(b, [&](RealCores &x) { for (int64_t i = 0; i < n; i++) { x.step(); x.host(); } }); }
int v_drain(void *b) { return attempt(b, [&](RealCores &x) { x.drain(); }); }
// the host program crashes: all its state is lost. The new one turns off, gives rst to the cores (and loads the AFI again, if asked) and turns on.
// `no_rst`: the fault of rule 8, it must make the test fail
int v_crash(void *b, int afi, int no_rst) {
  return attempt(b, [&](RealCores &x) {
    fnxs_host z = x.h; memset(&x.h, 0, sizeof x.h); x.h.p = z.p; x.h.n = z.n; x.h.all = z.all; x.h.a = z.a; memcpy(x.h.virt, z.virt, sizeof z.virt); memcpy(x.h.phys, z.phys, sizeof z.phys);
    x.groups = nullptr; std::fill(x.start_at.begin(), x.start_at.end(), -1);
    x.turn_off(); if (!no_rst) x.rst(afi != 0); x.turn_on();
  });
}
uint64_t v_count(void *b, int i) { auto &x = *(RealCores *)b; return i == 0 ? x.c_cycles : i == 1 ? x.c_lots : x.c_rereads; }
}
