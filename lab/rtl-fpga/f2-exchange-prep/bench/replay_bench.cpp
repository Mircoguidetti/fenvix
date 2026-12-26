// One real v4 machine with its exchange_shell, in Verilator, and the other FPGAs of the program fake: the recording of a run with all the FPGAs
// is replayed around it (host/replay.c) through the program that a real board would use (host/mixed_platform.c on top of xs_open).
// The AWS SDK is the one of exchange-shell/tests/cores_sdk.h: register accesses are OCL transactions, waits are clock cycles, the ring files are pages
// of the simulated memory. A library, driven by tests/record_replay.py, which also compares the state of the cores with the C++ model.
#include "Vcores_top.h"
#ifdef F2X_STUCK
#include "Vcores_top_f2x_stuck.h"
#endif
#include "verilated.h"
#ifdef F2X_MOVED
#include "verilated_cov.h"
#endif
#include "memory.h"
#include "mixed_platform.h"
#include "ocl_driver.h"
#include "replay.h"
#include <array>
#include <atomic>
#include <memory>
#include <stdexcept>
#include <sys/stat.h>
#include <unistd.h>
double sc_time_stamp() { return 0; }
namespace {
constexpr uint32_t REG = 0x80000000u, DEPARTURES = REG | 5u << 28;                              // the host port of the v4 core, as in real_cores.cpp
enum { G_START = 1, G_ERRORS = 3, G_DONE = 5, G_N = 7, G_MASK = 8, G_STILL = 10 };

#ifdef F2X_STUCK
struct Held { std::vector<std::pair<int, int>> bits; bool tell = false; std::vector<int> wide = std::vector<int>(1024); std::vector<std::array<uint32_t, 32>> ones = std::vector<std::array<uint32_t, 32>>(1024); };
Held held;
#endif
struct RealCores {                         // the name that cores_sdk.h expects
  static thread_local RealCores *now;
  int F = 1;                               // FPGAs that the SDK lists
  int N, R; Rng rng; Memory mem; std::unique_ptr<Vcores_top> x;
  mx_machine m{}; std::string dir; recording rec{}; replay rep{}; bool open = false, ready = false;
  std::vector<std::pair<uint32_t, uint64_t>> image, state; uint32_t run_address = 0, vcycles = 0, mask = 0, until = 0; std::vector<uint32_t> departures;
  int every, start_run = -1; bool strict = true, skip_load = false, skip_rst = false;
  int fault_round = -1, fault_wait = 0, rounds_begun = 0; peer_fault fault{}; int fault_from = -1;                    // a fault in one round, some loops after its start
  uint64_t rereads = 0, cycles_running = 0; uint32_t done = 0;                    // Vcycles that the machine has done before this round
  [[noreturn]] void bad(const std::string &s) { throw std::runtime_error("cycle " + std::to_string(mem.cycle) + ": " + s + (mem.errors ? " | " + mem.first_error : "")); }

  RealCores(int N_, int R_, uint64_t seed, const Timing &t, int every_) : N(N_), R(R_), rng(seed), mem((size_t)9 * XS_PAGE, 0x4000000000ull, rng), every(every_) {
    now = this; mem.t = t; Verilated::randReset(2); Verilated::randSeed((int)(seed % 0x7FFFFFFE) + 1);
    x.reset(new Vcores_top);                 // after the seed: the registers without a reset start at random
#ifdef F2X_STUCK
    { auto &h = x->__PVT__f2x_stuck->held; for (int i = 0; i < 1024; i++) for (int k = 0; k < 32; k++) h[i][k] = 0; for (auto &b : held.bits) h[b.first][b.second / 32] |= 1u << b.second % 32; x->__PVT__f2x_stuck->tell = held.tell; }
    strict = false;                          // from the first cycle: r_how comes after it, and a real machine has no referee
#endif
    for (auto &b : mem.m) b = (uint8_t)rng.g();
    mem.zone_of.assign(9, ~0ull);            // no ring yet: a write now goes nowhere
    x->rst = x->rst_core = 1; x->h_req = x->h_we = 0; ocl_quiet(*x);
    for (int i = 0; i < 4; i++) step();
    x->rst = x->rst_core = 0; step();
#ifdef F2X_MOVED
    for (int i = 0; i < 64; i++) step();
    VerilatedCov::zero();                    // the jump from the random value of the power-up is not a move
#endif
    char name[] = "/tmp/replay-XXXXXX"; if (!mkdtemp(name)) bad("mkdtemp");
    dir = name; std::string d = dir + "/0000:34:00.0"; mkdir(d.c_str(), 0700);
    uint8_t c[64] = {0}; FILE *o = fopen((d + "/config").c_str(), "w"); if (!o || fwrite(c, 1, 64, o) != 64 || fclose(o)) bad("config");
  }
  ~RealCores() {
    x->final();
#ifdef F2X_MOVED
    static std::atomic<int> count{0};
    VerilatedCov::write((std::string(getenv("F2X_MOVED")) + "/" + std::to_string(getpid()) + "-" + std::to_string(count++) + ".dat").c_str()); VerilatedCov::clear();
#endif
    if (ready) replay_close(&rep); recording_free(&rec); if (!dir.empty() && system(("rm -rf " + dir).c_str())) perror("rm");
  }

  // ---------------------------------------------------------------- the clock
  void step() {
    mem.advance(); x->clk = 0; mem.drive(R, x.get());
    bool via = start_run >= 0;
    if (via) { x->h_req = x->h_we = 1; x->h_addr = REG | G_START; x->h_wd = start_run; start_run = -1; }
    x->eval();
    if (!x->rst) mem.sample(R, x.get());
    x->clk = 1; x->eval();
    if (via) x->h_req = x->h_we = 0;
    if (mem.errors && strict) bad("bus");
  }
  uint32_t ocl(int, uint32_t address, bool write, uint32_t v) { return ocl_access(*x, address, write, v, [&] { step(); }); }
  void alone() { x->clk = 0; x->m_awready = x->m_wready = x->m_arready = x->m_bvalid = x->m_rvalid = 0; x->eval(); x->clk = 1; x->eval(); }      // the long loads: the bus stands still
  uint64_t port(uint32_t a, bool write, uint64_t d) {
    x->h_req = 1; x->h_we = write; x->h_addr = a; x->h_wd = d; alone(); x->h_req = x->h_we = 0;
    for (int i = 0; i < 8 && !x->h_ack; i++) alone();
    if (!x->h_ack) bad("host port: no answer");
    return x->h_rd;
  }
  void referee() {                         // the referee must know which places of the rings the fakes and the host have read
    for (int p = 0; p < 9; p++) if ((p < N && p != R) || p == FNXS_HOST) {
      uint64_t v; memcpy(&v, m.host.virt[R] + fnxs_bell_offset(m.host.a) + 8 * (p == FNXS_HOST ? R : p), 8);
      if (v >> 48 == m.host.session) mem.rings[R][p].head = (uint32_t)(v >> 24) & 0xFFFFFF;
    }
  }

  // ---------------------------------------------------------------- the program on the board
  void turn_on(int a) {
    std::string lock = dir + "/lock"; mx_config c{}; c.participants = N; c.real = R; c.xs.a = a; c.xs.machine_fpgas = 1; c.xs.ring_dir = c.xs.pci_dir = dir.c_str(); c.xs.lock_path = lock.c_str();
    if (mx_open(&m, &c)) bad(std::string("mx_open: ") + m.error);
    open = true; mem.on = false;
    if (!mem.is_empty(R)) bad("stopped with something in flight");
    if (!skip_rst) { x->rst_core = 1; step(); step(); x->rst_core = 0; }                        // always, for a program that has just started (rule 8)
    mem.layout(N, m.host.a, 0, m.host.phys); mem.on = true;
    if (fnxs_turn_on(&m.host)) bad("turn-on");
  }
  void turn_off() { if (ready) { replay_close(&rep); ready = false; } open = false; if (mx_close(&m)) bad(std::string("mx_close: ") + m.error); mem.on = false; if (!mem.is_empty(R)) bad("stopped with something in flight"); }
  // the program is killed: the kernel closes its files, nobody turns off
  void crash() { if (ready) { replay_close(&rep); ready = false; } close(m.xs.lock_fd); for (int fd : m.xs.ring_fd) if (fd >= 0) close(fd); for (int fd : m.fake_fd) if (fd >= 0) close(fd); memset(&m, 0xA5, sizeof m); }

  int load(uint16_t run) {
    if (skip_load && rounds_begun) return 0;
    for (auto &w : image) port(w.first, true, w.second);
    port(run_address, true, (uint16_t)(run - 1));
    return 0;
  }
  int start(uint16_t run) {
    port(REG | G_N, true, vcycles); port(REG | G_MASK, true, mask); port(REG | G_STILL, true, 0); start_run = run; done = (uint32_t)port(REG | G_DONE, false, 0);
    fault_wait = rounds_begun++ == fault_round ? 30 : 0;
    return 0;
  }
  uint64_t clock() {
    referee();
    if (fault_wait && --fault_wait == 0) m.peers.fpga[fault_from].fault = fault;
    uint64_t n = rng.between(1, every); cycles_running += n;
    while (n--) step();
    return mem.cycle / 4;                  // 4 cycles per microsecond, as in the bench of scambio-pcim
  }
  int check() {
    for (int i = 0; i < 400000 && x->o_stato; i++) step();
    if (x->o_stato) bad("the machine does not stop");
    for (int i = 0; i < 20000; i++) { if (i % 100 == 0) { bool empty = true; for (uint32_t d : departures) empty = empty && port(d, false, 0) == 0; if (empty) break; if (i > 19000) bad("a credit has not come back to the machine"); } step(); }
    if (x->o_j != until) bad("stopped at Vcycle " + std::to_string(x->o_j) + ", the model at " + std::to_string(until));
    if (x->o_errore) bad("error set in the machine");
    if ((uint32_t)port(REG | G_DONE, false, 0) - done != until) bad("the machine has not counted " + std::to_string(until) + " Vcycles");
    uint32_t e = m.host.p.read(&m, R, FNXS_R_ERRORS); if (e) bad("errors of the exchange " + std::to_string(e));
    for (auto &w : state) { uint64_t v = port(w.first, false, 0); if (v != w.second) { char s[120]; snprintf(s, sizeof s, "state at 0x%x: machine %lx, model %lx", w.first, (unsigned long)v, (unsigned long)w.second); bad(s); } }
    return 0;
  }
};
thread_local RealCores *RealCores::now;
thread_local std::string err;
template <class G> int attempt(RealCores *b, G g) { RealCores::now = b; try { return g(*b); } catch (std::exception &e) { err = e.what(); return -1; } }
}  // namespace

extern "C" {
#ifdef F2X_STUCK
// tests/stuck.py: the bits of the registers that the next circuit holds at 0; and, if asked, how wide the registers that are written are, and which bits are ever 1
int f2x_tell(int id, int width, const svBitVecVal *v) { int &w = held.wide.at(id); w = w && w != width ? -1 : width; for (int i = 0; i * 32 < width; i++) held.ones.at(id)[i] |= v[i]; return 0; }
void r_hold(int id, int bit) { if (id < 0) held = Held(); else held.bits.push_back({id, bit}); }
void r_tell(int on) { held.tell = on; }
int r_wide(int id) { return held.wide.at(id); }
int r_one(int id, int bit) { return held.ones.at(id)[bit / 32] >> bit % 32 & 1; }
#endif
void *r_new(int N, int R, uint64_t seed, const double *t, int every) {
  Timing q; q.lr0 = (uint32_t)t[0]; q.lr1 = (uint32_t)t[1]; q.v1 = (uint32_t)t[2]; q.in_order = t[3] != 0; q.pieces = t[4] != 0; q.ready = (uint32_t)t[5]; q.measured = t[6] != 0;
  if (q.measured) { q.rate_r = 0.79; q.rate_w = 0.894; q.lw0 = q.lw1 = 52; }
  try { return new RealCores(N, R, seed, q, every); } catch (std::exception &e) { err = e.what(); return nullptr; }
}
const char *r_error() { return err.c_str(); }
void r_free(void *b) { RealCores::now = (RealCores *)b; delete (RealCores *)b; }
int r_open(void *b, int a) { return attempt((RealCores *)b, [&](RealCores &x) { x.turn_on(a); return 0; }); }
int r_close(void *b) { return attempt((RealCores *)b, [&](RealCores &x) { x.turn_off(); return 0; }); }
int r_crash(void *b) { return attempt((RealCores *)b, [&](RealCores &x) { x.crash(); return 0; }); }
int r_recording(void *b, const char *path) {
  return attempt((RealCores *)b, [&](RealCores &x) { char e[300]; recording_free(&x.rec); if (recording_load(&x.rec, path, e, sizeof e)) x.bad(e); return 0; });
}
// what the owner of the board knows: the image of the cores, where the run number goes, the counters that must be back to 0, the state at the end
int r_image(void *b, long n, const uint32_t *a, const uint64_t *d, uint32_t run_address, int nd, uint32_t vcycles, uint32_t mask, uint32_t until, long m, const uint32_t *sa, const uint64_t *sv) {
  auto &x = *(RealCores *)b; x.image.clear(); x.state.clear(); x.departures.clear();
  for (long i = 0; i < n; i++) x.image.push_back({a[i], d[i]});
  for (long i = 0; i < m; i++) x.state.push_back({sa[i], sv[i]});
  for (int i = 0; i < nd; i++) x.departures.push_back(DEPARTURES | (uint32_t)i << 1);
  x.run_address = run_address; x.vcycles = vcycles; x.mask = mask; x.until = until; return 0;
}
// how: 0 slow[p] = v, 1 fault of kind p from fake q in round v (repaired after w loops), 2 the run number of the fakes, 3 no loading after the first round,
// 4 no rst of the cores when the program starts, 5 the referee of the bus says nothing: on a real machine there is none
void r_how(void *b, int how, int p, int q, int v, int w) {
  auto &x = *(RealCores *)b;
  if (how == 0) x.rep.slow[p] = (unsigned)v;
  if (how == 1) { x.fault = {p, x.R, (unsigned)w}; x.fault_from = q; x.fault_round = v; }
  if (how == 2) x.rep.run_offset = v;
  if (how == 3) x.skip_load = v;
  if (how == 4) x.skip_rst = v;
  if (how == 5) x.strict = !v;
}
int r_replay_open(void *b) {
  return attempt((RealCores *)b, [&](RealCores &x) {
    if (x.ready) replay_close(&x.rep);
    x.ready = replay_open(&x.rep, &x.rec, &x.m.peers, &x.m.host, x.R) == 0;
    if (!x.ready) x.bad(x.rep.error);
    x.rounds_begun = 0; x.fault_round = -1; x.skip_load = false; return 0; });
}
// rounds gone well; fewer than asked: see r_error. A run is given up when nothing moves for 20 ms, more than the longest Vcycle
long r_many(void *b, long rounds, int first_run) {
  replay_board o{b, [](void *c, uint16_t r) { return attempt((RealCores *)c, [&](RealCores &x) { return x.load(r); }); }, [](void *c, uint16_t r) { return attempt((RealCores *)c, [&](RealCores &x) { return x.start(r); }); },
                 [](void *c) { return attempt((RealCores *)c, [&](RealCores &x) { return x.check(); }); }, nullptr};
  // an error of the bus stops the round
  o.now_us = [](void *c) -> uint64_t { uint64_t t = 0; if (attempt((RealCores *)c, [&](RealCores &x) { t = x.clock(); return 0; })) return ~0ull; return t; };
  RealCores &x = *(RealCores *)b; RealCores::now = &x; err.clear(); x.rounds_begun = 0; x.rep.error[0] = 0;
  long n = replay_many(&x.rep, &o, (uint32_t)rounds, (uint16_t)first_run, 20000);
  if (n != rounds) { err = std::string(x.rep.error) + (err.empty() ? "" : " | " + err); try { uint32_t e = x.m.host.p.read(&x.m, x.R, FNXS_R_ERRORS); err += " | register 4 of the real one: " + std::to_string(e); } catch (std::exception &) {} }
  return n;
}
int r_half(void *b, int run, long cycles) {            // a round left halfway
  return attempt((RealCores *)b, [&](RealCores &x) { x.load((uint16_t)run); replay_begin(&x.rep, (uint16_t)run); x.start((uint16_t)run); uint64_t t0 = x.mem.cycle;
    while (x.mem.cycle - t0 < (uint64_t)cycles) { if (replay_step(&x.rep) < 0) x.bad(x.rep.error); x.clock(); } return 0; });
}
uint64_t r_count(void *b, int i) {
  auto &x = *(RealCores *)b;
  switch (i) {
    case 0: return x.cycles_running; case 1: return x.rep.lots_checked; case 2: return x.rep.words_checked; case 3: return x.rep.lots_sent;
    case 4: return x.rec.bytes; case 5: return x.rec.h.words; case 6: return x.rec.h.messages; case 7: return x.rec.h.vcycles;
    case 9: return replay_rereads(&x.rep);
    default: { uint64_t n = 0; for (auto &f : x.m.peers.fpga) if (f.present) n += f.faults; return n; }
  }
}
}
#include "cores_sdk.h"
