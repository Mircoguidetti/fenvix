// One simulated FPGA (the v4 machine with its exchange_shell) seen as a program on the board sees it: the host port of the cores, the registers of the
// exchange, the pages of the rings and of the bells, the time. It is the bench of f2-exchange-prep, included as it is, with a few functions more: here the
// bus never stands still while a command is given, except in b_load and b_dump, the long loads and reads done with the machine stopped.
// memory.h is the one of scambio-pcim with the changes of board.py (what the AWS shell answers to an address or to a burst that is wrong).
#include "../../f2-exchange-prep/bench/replay_bench.cpp"
#include <map>

namespace {
struct Trace { bool on = false; uint64_t hash = 1469598103934665603ull, words = 0; void add(uint64_t v) { hash = (hash ^ v) * 1099511628211ull; words++; } };
thread_local std::map<RealCores *, Trace> traces;
// one cycle; what comes out of the circuit goes in the trace, only where it is valid
void go(RealCores &b) {
  b.step();
  Trace &t = traces[&b]; if (!t.on) return;
  auto &x = *b.x; auto wide = [&](const uint32_t *p) { for (int i = 0; i < 16; i++) t.add(p[i]); };
  t.add(x.m_awvalid | x.m_wvalid << 1 | x.m_arvalid << 2 | x.h_ack << 3 | x.cl_ocl_rvalid << 4 | x.o_errore << 5 | x.o_stato << 6);
  if (x.m_awvalid) { t.add(x.m_awaddr); t.add(x.m_awlen); }
  if (x.m_wvalid) { wide(&x.m_wdata[0]); t.add(x.m_wstrb); t.add(x.m_wlast); }
  if (x.m_arvalid) { t.add(x.m_araddr); t.add(x.m_arlen | x.m_arid << 8); }
  if (x.h_ack) t.add(x.h_rd);
  if (x.cl_ocl_rvalid) t.add(x.cl_ocl_rdata);
}
void quiet_port(RealCores &b) { b.x->h_req = b.x->h_we = 0; }
void request(RealCores &b, uint32_t a, bool we, uint64_t d) { b.x->h_req = 1; b.x->h_we = we; b.x->h_addr = a; b.x->h_wd = d; go(b); quiet_port(b); }
}  // namespace

extern "C" {
void *b_new(int N, int R, uint64_t seed, const double *t) { void *b = r_new(N, R, seed, t, 1); if (b) ((RealCores *)b)->strict = false; return b; }
void b_free(void *b) { traces.erase((RealCores *)b); r_free(b); }
const char *b_error() { return err.c_str(); }
// opens the board, the fakes' pages and turns the exchange on (fnxs_turn_on). The pages that nobody uses are memory too: a stray write is seen there
int b_open(void *b, int a) {
  return attempt((RealCores *)b, [&](RealCores &x) {
    x.turn_on(a);
    for (int i = x.N; i < 8; i++) x.mem.zone_of[i] = x.mem.base + (uint64_t)i * XS_PAGE;
    x.mem.n = 8; for (int i = x.N; i < 8; i++) memset(&x.mem.m[(size_t)i * XS_PAGE], 0, XS_PAGE);
    return 0; });
}
uint8_t *b_page(void *b, int reader) { auto &x = *(RealCores *)b; return reader == 8 || reader < x.N ? x.m.host.virt[reader] : &x.mem.m[(size_t)reader * XS_PAGE]; }
uint64_t b_phys(void *b, int reader) { auto &x = *(RealCores *)b; return x.mem.base + (uint64_t)(b_page(b, reader) - x.mem.m.data()); }
// the exchange has been turned on again: the referee starts again too
void b_again(void *b, int session) {
  auto &x = *(RealCores *)b; auto zones = x.mem.zone_of; int n = x.mem.n;
  x.m.host.session = (uint16_t)session; uint64_t phys[9]; for (int i = 0; i < 9; i++) phys[i] = zones[i];
  x.mem.layout(n, x.m.host.a, 0, phys);
}
int b_session(void *b) { return ((RealCores *)b)->m.host.session; }
uint32_t b_crc(uint32_t s, const uint8_t *d, long n) { return fnxs_crc(s, d, (size_t)n); }
int b_steps(void *b, long n) { return attempt((RealCores *)b, [&](RealCores &x) { x.referee(); while (n-- > 0) go(x); return 0; }); }
uint64_t b_cycle(void *b) { return ((RealCores *)b)->mem.cycle; }
// one access to the host port of the machine, with everything else going on. Three cycles in between, at least: one access at a time
int b_port(void *b, uint32_t a, int we, uint64_t d, uint64_t *out) {
  return attempt((RealCores *)b, [&](RealCores &x) {
    request(x, a, we, d);
    for (int i = 0; i < 16; i++) { if (x.x->h_ack) { *out = x.x->h_rd; return 0; } go(x); }
    x.bad("host port: no answer"); return 0; });
}
// writes that nobody waits for (posted, on the PCIe), one every `gap` cycles
int b_posts(void *b, long n, const uint32_t *a, const uint64_t *d, int gap) {
  return attempt((RealCores *)b, [&](RealCores &x) { for (long i = 0; i < n; i++) { request(x, a[i], true, d[i]); for (int k = 1; k < gap; k++) go(x); }
    for (int i = 0; i < 8; i++) go(x);     // the answers of these writes are not those of the next access
    return 0; });
}
int b_reg(void *b, int reg, int we, uint32_t v, uint32_t *out) {
  return attempt((RealCores *)b, [&](RealCores &x) { *out = ocl_access(*x.x, 0x200 + 4 * (uint32_t)reg, we, v, [&] { go(x); }); return 0; });
}
int b_core_reset(void *b, int cycles) { return attempt((RealCores *)b, [&](RealCores &x) { x.x->rst_core = 1; while (cycles-- > 0) go(x); x.x->rst_core = 0; go(x); return 0; }); }
int b_load(void *b, long n, const uint32_t *a, const uint64_t *d) { return attempt((RealCores *)b, [&](RealCores &x) {                             // one write per cycle, as the window of the shell gives them
    for (long i = 0; i < n; i++) { x.x->h_req = x.x->h_we = 1; x.x->h_addr = a[i]; x.x->h_wd = d[i]; x.alone(); }
    quiet_port(x); for (int i = 0; i < 12; i++) x.alone();
    return 0; });
}
int b_dump(void *b, long n, const uint32_t *a, uint64_t *d) { return attempt((RealCores *)b, [&](RealCores &x) { for (long i = 0; i < n; i++) d[i] = x.port(a[i], false, 0); return 0; }); }
// what only the bus can do: 0 no write address taken, 1 no write data taken, 2 longest wait of the answer to a write, 3 reads taken at once, 4 `ready` in how many cycles out of 8
void b_bus(void *b, int what, int v) {
  auto &m = ((RealCores *)b)->mem;
  if (what == 0) m.aw_shut = v; else if (what == 1) m.w_shut = v; else if (what == 2) m.t.lw0 = m.t.lw1 = (uint32_t)v; else if (what == 3) m.t.reads = (size_t)v; else if (what == 4) m.t.ready = (uint32_t)v;
}
// SLVERR with data that are right but for one bit: 0 nobody, 1 the polls, 2 the reads of lines, 3 those of them that start at a boundary of 4 KB; bit: which bit of the line, -1 none
void b_lie(void *b, int what, int bit) {
  auto &m = ((RealCores *)b)->mem;
  if (!what) { m.breaks = nullptr; return; }
  m.breaks = [what](int, int id, uint64_t a) { return what == 1 ? id >= 24 : id < 24 && (what == 2 || a % 4096 == 0); };
  m.lie = [bit](uint8_t *d) { if (bit >= 0) d[bit / 8] ^= (uint8_t)(1 << bit % 8); };
}
int b_referee(void *b, char *text, int size) { auto &m = ((RealCores *)b)->mem; snprintf(text, (size_t)size, "%s", m.first_error.c_str()); return m.errors; }
void b_trace(void *b, int on) { traces[(RealCores *)b].on = on; }
uint64_t b_hash(void *b) { return traces[(RealCores *)b].hash; }
uint64_t b_count(void *b, int what) { auto &m = ((RealCores *)b)->mem; return what == 0 ? m.p[((RealCores *)b)->R].polls : what == 1 ? m.p[((RealCores *)b)->R].lines_w : m.p[((RealCores *)b)->R].aw_tot; }
}
