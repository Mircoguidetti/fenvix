// exchange_ocl_tap alone. A random AXI-Lite master in front (address before data, data before address, waits everywhere), a random CL
// behind, 128 registers on the exchange side. The model is one sentence of the design: accesses are done one at a time; a read goes
// after the writes that had shown up when it was taken, that cycle included, and before the later ones.
//   tap_bench <first seed> <how many>
#include "Vexchange_ocl_tap.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <deque>
#include <map>
#include <memory>
#include <random>
#include <string>
#include <vector>
double sc_time_stamp() { return 0; }
struct Write { uint32_t a, d; int strb; };
struct Read { uint32_t a; size_t before; };                     // how many writes go before it
struct Run {
  Vexchange_ocl_tap x; std::mt19937_64 g; std::string bad; uint64_t cycle = 0;
  uint32_t reg[128]{}; std::map<uint32_t, uint32_t> cl;         // contents of the exchange registers and of the CL
  std::vector<Write> w; std::vector<Read> r;                    // every access, in order
  size_t aw_shown = 0, w_shown = 0, aw_taken = 0, w_taken = 0, b_got = 0, r_got = 0, ar_shown = 0;
  size_t own_w = 0, own_r = 0, cl_w = 0, cl_r = 0;
  bool c_was = false; uint32_t c_value = 0;
  // the CL
  bool caw = false, cw = false; uint32_t caw_a = 0, cw_d = 0; int cw_s = 0; std::deque<std::pair<uint64_t, int>> cb; std::deque<std::pair<uint64_t, uint32_t>> cr;
  bool p_aw = false, p_w = false, p_ar = false, p_b = false, p_r = false; uint32_t s_aw = 0, s_w = 0, s_ar = 0, s_r = 0; int s_b = 0, s_ws = 0, s_rr = 0;
  int ready, gap, cl_delay;
  explicit Run(uint64_t seed) : g(seed) { Verilated::randReset(2); Verilated::randSeed((int)seed + 1); ready = 1 + (int)(g() % 8); gap = (int)(g() % 3); cl_delay = (int)(g() % 20); }
  ~Run() { x.final(); }
  bool one_in(int n) { return g() % n == 0; }
  void fail(const std::string &s) { if (bad.empty()) bad = "cycle " + std::to_string(cycle) + ": " + s; }
  uint32_t address() {
    static const uint32_t edge[] = {0x1FC, 0x200, 0x3FC, 0x400, 0x0, 0x7FC, 0x80000200u, 0x10200, 0x201, 0x3FF, 0x1FF, 0x600};
    if (one_in(3)) return edge[g() % 12];
    return one_in(2) ? 0x200 + 4 * (uint32_t)(g() % 128) : 4 * (uint32_t)(g() % 256);
  }
  static bool own(uint32_t a) { return a >= 0x200 && a < 0x400; }
  static uint32_t blend(uint32_t old, uint32_t v, int strb) { for (int i = 0; i < 4; i++) if (strb >> i & 1) old = (old & ~(0xFFu << 8 * i)) | (v & 0xFFu << 8 * i); return old; }
  static int answer(uint32_t a) { return (a >> 4) % 4; }        // the CL's response code must come back as it is
  static uint32_t clean(uint32_t a) { return a * 2654435761u; } // what an untouched CL register reads
  uint32_t expected(const Read &q) const {                      // after the first q.before writes
    if (own(q.a)) { uint32_t v = 0; for (size_t i = 0; i < q.before; i++) if (own(w[i].a) && w[i].a / 4 == q.a / 4 && w[i].strb == 15) v = w[i].d; return v; }
    uint32_t v = clean(q.a); for (size_t i = 0; i < q.before; i++) if (w[i].a == q.a) v = blend(v, w[i].d, w[i].strb); return v;
  }
  void step(bool writes, bool reads) {
    cycle++;
    // the master
    if (aw_shown < w.size() && !x.s_awvalid && (gap == 0 || one_in(4 * gap)) && aw_shown <= w_shown + 1) { x.s_awvalid = 1; x.s_awaddr = w[aw_shown++].a; }
    if (w_shown < w.size() && !x.s_wvalid && (gap == 0 || one_in(4 * gap)) && w_shown <= aw_shown + 1) { x.s_wvalid = 1; x.s_wdata = w[w_shown].d; x.s_wstrb = w[w_shown++].strb; }
    if (writes && w.size() - std::min(aw_shown, w_shown) < 2) w.push_back({address(), (uint32_t)g(), one_in(4) ? (int)(g() % 16) : 15});
    if (reads && !x.s_arvalid && (gap == 0 || one_in(4 * gap))) { x.s_arvalid = 1; x.s_araddr = address(); ar_shown++; }
    x.s_bready = g() % 8 < (unsigned)ready; x.s_rready = g() % 8 < (unsigned)ready;
    // the CL
    x.m_awready = !caw && g() % 8 < (unsigned)ready; x.m_wready = !cw && g() % 8 < (unsigned)ready; x.m_arready = cr.empty() && g() % 8 < (unsigned)ready;
    x.m_bvalid = !cb.empty() && cb.front().first <= cycle; x.m_bresp = x.m_bvalid ? cb.front().second : (int)(g() % 4);
    x.m_rvalid = !cr.empty() && cr.front().first <= cycle; x.m_rdata = x.m_rvalid ? clean(0) + 1 : (uint32_t)g(); x.m_rresp = 0;
    if (x.m_rvalid) { uint32_t a = cr.front().second; auto i = cl.find(a); x.m_rdata = i == cl.end() ? clean(a) : i->second; x.m_rresp = answer(a); }
    x.c_rd = c_was ? c_value : (uint32_t)g();                   // valid for one cycle only
    x.clk = 0; x.eval();
    // before the edge: handshakes and rules
    if (p_aw && (!x.m_awvalid || x.m_awaddr != s_aw)) fail("m_aw changes while it waits");
    if (p_w && (!x.m_wvalid || x.m_wdata != s_w || x.m_wstrb != s_ws)) fail("m_w changes while it waits");
    if (p_ar && (!x.m_arvalid || x.m_araddr != s_ar)) fail("m_ar changes while it waits");
    if (p_b && (!x.s_bvalid || x.s_bresp != s_b)) fail("s_b changes while it waits");
    if (p_r && (!x.s_rvalid || x.s_rdata != s_r || x.s_rresp != s_rr)) fail("s_r changes while it waits");
    p_aw = x.m_awvalid && !x.m_awready; s_aw = x.m_awaddr; p_w = x.m_wvalid && !x.m_wready; s_w = x.m_wdata; s_ws = x.m_wstrb; p_ar = x.m_arvalid && !x.m_arready; s_ar = x.m_araddr;
    p_b = x.s_bvalid && !x.s_bready; s_b = x.s_bresp; p_r = x.s_rvalid && !x.s_rready; s_r = x.s_rdata; s_rr = x.s_rresp;
    size_t shown = std::max(aw_shown, w_shown);
    bool ar = x.s_arvalid && x.s_arready, aw = x.s_awvalid && x.s_awready, wv = x.s_wvalid && x.s_wready;
    if (ar) r.push_back({x.s_araddr, shown});
    if (aw) aw_taken++;
    if (wv) w_taken++;
    c_was = false;
    if (x.c_req) {
      if (x.c_we) { own_w++; reg[x.c_addr] = x.c_wd; } else { own_r++; c_was = true; c_value = reg[x.c_addr]; }
    }
    if (x.m_awvalid && x.m_awready) { caw = true; caw_a = x.m_awaddr; if (own(caw_a)) fail("a write of ours to the CL"); }
    if (x.m_wvalid && x.m_wready) { cw = true; cw_d = x.m_wdata; cw_s = x.m_wstrb; }
    if (x.m_bvalid && x.m_bready) cb.pop_front();
    if (x.m_rvalid && x.m_rready) cr.pop_front();
    if (caw && cw && cb.empty()) { auto i = cl.find(caw_a); cl[caw_a] = blend(i == cl.end() ? clean(caw_a) : i->second, cw_d, cw_s); cb.push_back({cycle + 1 + g() % (cl_delay + 1), answer(caw_a)}); caw = cw = false; cl_w++; }
    if (x.m_arvalid && x.m_arready) { if (own(x.m_araddr)) fail("a read of ours to the CL"); cr.push_back({cycle + 1 + g() % (cl_delay + 1), x.m_araddr}); cl_r++; }
    if (x.s_bvalid && x.s_bready) {
      if (b_got >= std::min(aw_taken, w_taken)) fail("an answer to a write that is not there");
      else if (x.s_bresp != (own(w[b_got].a) ? 0 : answer(w[b_got].a))) fail("wrong BRESP");
      b_got++;
    }
    if (x.s_rvalid && x.s_rready) {
      if (r_got >= r.size()) fail("an answer to a read that is not there");
      else {
        const Read &q = r[r_got];
        if (x.s_rdata != expected(q)) fail("read of " + std::to_string(q.a) + ": " + std::to_string(x.s_rdata) + " and not " + std::to_string(expected(q)));
        if (x.s_rresp != (own(q.a) ? 0 : answer(q.a))) fail("wrong RRESP");
        if (b_got != q.before) fail("a read out of order: " + std::to_string(b_got) + " writes answered, " + std::to_string(q.before) + " go first");
      }
      r_got++;
    }
    x.clk = 1; x.eval();
    if (aw) x.s_awvalid = 0;
    if (wv) x.s_wvalid = 0;
    if (ar) x.s_arvalid = 0;
  }
  void reset() {
    x.rst = 1; x.s_awvalid = x.s_wvalid = x.s_arvalid = x.s_bready = x.s_rready = x.m_awready = x.m_wready = x.m_arready = x.m_bvalid = x.m_rvalid = 0;
    for (int i = 0; i < 3; i++) { x.clk = 0; x.eval(); if (x.s_awready || x.s_wready || x.s_arready) fail("ready during reset"); x.clk = 1; x.eval(); }
    x.rst = 0; x.clk = 0; x.eval();
  }
  void random_traffic() {
    int mix = (int)(g() % 4);                                   // 0: both, 1: only reads, 2: only writes, 3: phases
    for (int i = 0; i < 6000 && bad.empty(); i++) step(mix == 0 || mix == 2 || (mix == 3 && i / 200 % 2), mix == 0 || mix == 1 || (mix == 3 && i / 300 % 2));
    drain();
  }
  void drain() {
    ready = 8;
    for (int i = 0; i < 3000 && bad.empty() && (b_got < w.size() || r_got < ar_shown); i++) step(false, false);
    if (b_got != w.size() || r_got != ar_shown) return fail("accesses without an answer");
    size_t ow = 0, pw = 0, oread = 0, pr = 0;
    for (auto &q : w) (own(q.a) ? ow += q.strb == 15 : pw++);
    for (auto &q : r) (own(q.a) ? oread : pr)++;
    if (ow != own_w || pw != cl_w || oread != own_r || pr != cl_r) fail("an access done twice, or never");
  }
  // a write always waiting: a read must still get through, after two writes at most
  uint64_t flood() {
    uint64_t worst = 0; ready = 8; gap = 0; cl_delay = 0;
    for (int i = 0; i < 200 && bad.empty(); i++) {
      for (uint64_t k = g() % 40; k--;) step(true, false);
      size_t before = r_got; step(true, true); uint64_t t0 = cycle;
      while (r_got == before && bad.empty()) { step(true, false); if (cycle - t0 > 100) fail("a read never gets through"); }
      worst = std::max(worst, cycle - t0);
    }
    drain();
    return worst;
  }
};
int main(int argc, char **argv) {
  if (argc != 3) return 2;
  uint64_t first = strtoull(argv[1], nullptr, 0), n = strtoull(argv[2], nullptr, 0), bad = 0, w = 0, r = 0, worst = 0;
  for (uint64_t s = first; s < first + n; s++) {
    auto k = std::make_unique<Run>(s); k->reset();
    if (s % 10 == 9) worst = std::max(worst, k->flood()); else k->random_traffic();
    if (!k->bad.empty()) { bad++; printf("FAIL tap %lu: %s\n", (unsigned long)s, k->bad.c_str()); }
    w += k->w.size(); r += k->r.size();
  }
  printf("tap: %lu runs, %lu failed, %lu writes, %lu reads, worst read under a flood of writes %lu cycles\n", (unsigned long)n, (unsigned long)bad, (unsigned long)w, (unsigned long)r, (unsigned long)worst);
  return bad != 0;
}
