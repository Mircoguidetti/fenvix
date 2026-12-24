// Fake host memory, seen by several FPGAs through the PCIM, and referee of the rules of the bus (SCAMBIO.md §5).
// From phase 3a it takes the selectable latencies and the snapshot of the data at the moment of the read; in addition: many IDs, answers in
// scattered order and mixed, random `ready`, limited rate, writes that are seen late, out of order and in pieces, SLVERR.
// An error of the referee is an error of the test. The timing is the one measured in 3a only in the "duration" test.
#pragma once
#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <functional>
#include <map>
#include <random>
#include <string>
#include <vector>

struct Rng {                    // one generator only per test: same seed, same test
  std::mt19937_64 g;
  explicit Rng(uint64_t s) : g(s) {}
  uint64_t operator()(uint64_t n) { return n ? g() % n : 0; }            // 0..n-1
  uint64_t between(uint64_t a, uint64_t b) { return a + (*this)(b - a + 1); }
  bool chance(unsigned n, unsigned d) { return (*this)(d) < n; }
};

struct Timing {
  bool measured = false;         // read latency from table M1 of 3a, instead of between lr0 and lr1
  double k = 1.0; uint32_t extra = 0;    // only with `measured`: latencies times k, plus `extra` cycles (8 FPGAs together and the other socket, ESTIMATED in otto.py)
  uint32_t lr0 = 20, lr1 = 400;  // read: from the address to the first data
  uint32_t lw0 = 5, lw1 = 80;    // write response
  uint32_t v0 = 0, v1 = 0;       // how long after the last data a write is seen
  bool in_order = true;         // the writes of one FPGA are seen in the order in which they left
  bool pieces = false;            // a line is seen in pieces of 8 bytes
  bool mix = true;           // answers in scattered order and mixed between IDs
  uint32_t ready = 8;           // `ready` high in ready/8 of the cycles
  bool aw_waits_w = false;     // the shell takes a write address only when it sees its data: AXI4 allows it
  size_t reads = 32;           // how many it takes at once
  double rate_r = 1.0, rate_w = 1.0;   // lines per cycle and per FPGA
};

struct Memory {
  std::vector<uint8_t> m;
  uint64_t base;                 // address on the bus of the first byte
  uint64_t cycle = 0;
  Timing t;
  Rng &rng;
  int errors = 0;
  std::string first_error;

  struct Write { uint64_t addr; uint64_t strb; uint8_t d[64]; };
  std::multimap<uint64_t, Write> arriving;                  // when it is seen -> what
  struct Ring { uint64_t written = 0, head = 0; };          // count of lines written and freed, kept by the referee
  struct Burst { uint64_t addr; int n, done; uint64_t num; bool broken; };
  struct Read { uint64_t addr; int n, done; uint64_t snapshot, ready_at; bool broken, seen; std::vector<uint8_t> d; bool credible = false; };
  struct Beat { uint64_t strb; uint8_t d[64]; bool last; };
  struct Port {
    std::deque<Burst> aw;
    std::deque<Beat> w;                                     // data arrived before their address
    std::deque<std::pair<uint64_t, int>> b;                    // response: when, what
    std::map<int, Read> r;
    int id_now = -1;                                           // the read that is answering
    bool rv = false; double tokens_r = 0, tokens_w = 0;
    uint64_t last_seen = 0, last_b = 0, w_stalled = 0;
    // signals of the cycle before, for the rule "still until ready arrives"
    bool p_aw = false, p_w = false, p_ar = false; uint64_t s_aw = 0, s_ar = 0, s_wstrb = 0; int l_aw = 0, l_ar = 0, i_ar = 0; uint32_t s_w[16]{}; bool s_wl = false;
    uint64_t polls = 0, lines_r = 0, lines_w = 0, aw_tot = 0, ar_tot = 0, max_reads = 0;
    int spoil_w = -1, spoil_r = -1;                          // after how many writes / reads to give SLVERR (-1 never)
    uint64_t last_motion = 0;
    uint64_t aw_given[3]{}, idle_since = ~0ull;     // addresses given so far, at the cycle before and at the one before that; how many they were when the module said `idle`
  } p[8];

  // layout: the referee needs it to know whose address each one is
  int n = 0, a = 9; uint32_t pos0 = 0; uint64_t zone = 0;
  std::vector<uint64_t> zone_of;                               // address of the zone of every reader (9)
  Ring rings[9][9];                                             // [writer][reader]
  uint32_t bell_tail[9][9], bell_head[9][9];                  // last bell rung
  bool on = false;
  // for the direct cases: the first line written by FPGA 0 to 1 is seen after 600 cycles; the second read of lines by 1 lasts 3,000 cycles
  int late = 0, slow = 0, seen_1 = 0;
  bool aw_shut = false, w_shut = false;                    // the shell takes no write addresses, or no write data
  // SLVERR with credible data instead of 0xEE. `breaks`: does this read (FPGA, ID, address) go wrong? `lie`: changes its true data
  std::function<bool(int, int, uint64_t)> breaks; std::function<void(uint8_t *)> lie;

  Memory(size_t byte, uint64_t b, Rng &c) : m(byte), base(b), rng(c) {}

  void bad(const char *f, ...) __attribute__((format(printf, 2, 3))) {
    char s[400]; va_list v; va_start(v, f); vsnprintf(s, sizeof s, f, v); va_end(v);
    if (!errors++) first_error = "cycle " + std::to_string(cycle) + ": " + s;
  }
  void layout(int n_, int a_, uint32_t pos0_, const uint64_t phys[9]) {
    n = n_; a = a_; pos0 = pos0_; zone = (uint64_t)1024 << a; zone_of.assign(phys, phys + 9);
    for (auto &x : rings) for (auto &y : x) y = Ring{};
    for (int i = 0; i < 9; i++) for (int j = 0; j < 9; j++) bell_tail[i][j] = bell_head[i][j] = pos0;
  }
  int reader_of(uint64_t addr) const { for (int i = 0; i < 9; i++) if ((i < n || i == 8) && addr >= zone_of[i] && addr < zone_of[i] + zone) return i; return -1; }

  void apply(const Write &s) { for (int i = 0; i < 64; i++) if (s.strb >> i & 1) m[s.addr - base + i] = s.d[i]; }
  void advance() {                                              // start of the cycle: the writes that are seen from now on
    cycle++;
    while (!arriving.empty() && arriving.begin()->first <= cycle) { apply(arriving.begin()->second); arriving.erase(arriving.begin()); }
  }
  uint32_t latency(int lines) {
    if (!t.measured) return (uint32_t)rng.between(t.lr0, t.lr1);
    // M1 of 3a (corsa-21-12.txt l. 20-26): cycles for n lines, minus the n lines themselves
    static const int nn[] = {1, 2, 4, 8, 16, 32, 64}, c[] = {288, 294, 304, 315, 334, 344, 416};
    int i = 0; while (i < 6 && nn[i] < lines) i++;
    return (uint32_t)((c[i] - nn[i]) * t.k) + t.extra;
  }

  // the host writes its bell: the referee needs it to know which places are free
  void host_bell(int f, uint64_t v) { rings[f][8].head = ((uint32_t)(v >> 24) - pos0) & 0xFFFFFF; }

  template <class M> void drive(int f, M *x) {                 // inputs of the module, before the edge
    Port &q = p[f];
    x->m_awready = !aw_shut && (!t.aw_waits_w || x->m_wvalid || !q.w.empty()) && rng.chance(t.ready, 8);
    q.tokens_w = std::min(q.tokens_w + t.rate_w, 4.0);
    x->m_wready = !w_shut && q.tokens_w >= 1.0 && rng.chance(t.ready, 8);
    x->m_arready = q.r.size() < t.reads && rng.chance(t.ready, 8);
    x->m_bvalid = 0; x->m_bresp = 0; x->m_bid = 0;
    if (!q.b.empty() && q.b.front().first <= cycle) { x->m_bvalid = 1; x->m_bresp = q.b.front().second; }
    q.tokens_r = std::min(q.tokens_r + t.rate_r, 4.0);
    q.rv = false; x->m_rvalid = 0; x->m_rlast = 0;
    for (auto &l : q.r) if (!l.second.seen && l.second.snapshot <= cycle) {
      l.second.seen = true; l.second.d.assign(l.second.n * 64, 0xEE);
      if (!l.second.broken || l.second.credible) memcpy(l.second.d.data(), &m[l.second.addr - base], l.second.d.size());
      if (l.second.credible && lie) lie(l.second.d.data());
    }
    if (q.tokens_r < 1.0) return;
    if (q.id_now < 0 || t.mix) {
      std::vector<int> v; uint64_t earliest = ~0ull; int who = -1;
      for (auto &l : q.r) if (l.second.ready_at <= cycle) { v.push_back(l.first); if (l.second.ready_at < earliest) { earliest = l.second.ready_at; who = l.first; } }
      if (v.empty()) return;
      if (!t.mix) q.id_now = who;
      else if (q.id_now < 0 || q.r[q.id_now].ready_at > cycle || rng.chance(1, 4)) q.id_now = v[rng(v.size())];
    }
    Read &l = q.r[q.id_now];
    q.rv = true; x->m_rvalid = 1; x->m_rid = q.id_now; x->m_rresp = l.broken ? 2 : 0; x->m_rlast = l.done + 1 == l.n;
    memcpy(&x->m_rdata, &l.d[l.done * 64], 64);
  }

  template <class M> void sample(int f, M *x) {              // after eval, before the edge: handshakes and rules
    Port &q = p[f];
    if (!x->m_rready || !x->m_bready) bad("FPGA %d: RREADY or BREADY low", f);
    if (q.p_aw && (!x->m_awvalid || x->m_awaddr != q.s_aw || x->m_awlen != q.l_aw)) bad("FPGA %d: AW changes while it waits", f);
    if (q.p_ar && (!x->m_arvalid || x->m_araddr != q.s_ar || x->m_arlen != q.l_ar || x->m_arid != q.i_ar)) bad("FPGA %d: AR changes while it waits", f);
    if (q.p_w && (!x->m_wvalid || x->m_wstrb != q.s_wstrb || (bool)x->m_wlast != q.s_wl || memcmp(&x->m_wdata, q.s_w, 64))) bad("FPGA %d: W changes while it waits", f);
    q.p_aw = x->m_awvalid && !x->m_awready; q.s_aw = x->m_awaddr; q.l_aw = x->m_awlen;
    q.p_ar = x->m_arvalid && !x->m_arready; q.s_ar = x->m_araddr; q.l_ar = x->m_arlen; q.i_ar = x->m_arid;
    q.p_w = x->m_wvalid && !x->m_wready; q.s_wstrb = x->m_wstrb; q.s_wl = x->m_wlast; memcpy(q.s_w, &x->m_wdata, 64);
    if (x->m_awvalid || x->m_wvalid || x->m_arvalid) q.last_motion = cycle;

    // the data may pass before their address, but not leave before it rises
    if (x->m_wvalid && x->m_wready) {
      q.tokens_w -= 1.0; q.lines_w++; q.w_stalled = 0;
      if (q.aw.empty() && !x->m_awvalid) bad("FPGA %d: write data without an address", f);
      Beat z; z.strb = x->m_wstrb; z.last = x->m_wlast; memcpy(z.d, &x->m_wdata, 64); q.w.push_back(z);
    } else if (!q.aw.empty() && !x->m_wvalid) { if (++q.w_stalled > 16) { bad("FPGA %d: WVALID missing for 16 cycles", f); q.w_stalled = 0; } }
    if (x->m_awvalid && x->m_awready) {
      q.aw_tot++;
      int len = x->m_awlen + 1; uint64_t addr = x->m_awaddr;
      if (x->m_awsize != 6 || x->m_awburst != 1) bad("FPGA %d: wrong AWSIZE or AWBURST", f);
      if (x->m_awid != 0) bad("FPGA %d: different AWID", f);
      if ((addr & 63) && len != 1) bad("FPGA %d: burst not aligned", f);
      if ((addr & ~63ull) / 4096 != ((addr & ~63ull) + 64 * len - 1) / 4096) bad("FPGA %d: write across 4 KB", f);
      int l = reader_of(addr);
      if (l < 0 || (addr & ~63ull) + 64 * len > zone_of[l] + zone) bad("FPGA %d: write out of place at 0x%lx", f, (unsigned long)addr);
      if (!on) bad("FPGA %d: write with the modules stopped", f);
      bool broken = q.spoil_w == 0; if (q.spoil_w >= 0) q.spoil_w--;
      q.aw.push_back({addr, len, 0, q.aw_tot, broken});
      if (q.aw.size() + q.b.size() > 32) bad("FPGA %d: more than 32 outstanding writes", f);
    }
    while (!q.w.empty() && !q.aw.empty()) { data_beat(f, q, q.w.front()); q.w.pop_front(); }
    if (x->m_bvalid) q.b.pop_front();
    q.aw_given[2] = q.aw_given[1]; q.aw_given[1] = q.aw_given[0]; q.aw_given[0] = q.aw_tot + (x->m_awvalid && !x->m_awready);

    if (x->m_arvalid && x->m_arready) {
      q.ar_tot++; q.polls += x->m_arid >= 24;
      int len = x->m_arlen + 1; uint64_t addr = x->m_araddr;
      if (x->m_arsize != 6 || x->m_arburst != 1) bad("FPGA %d: wrong ARSIZE or ARBURST", f);
      if (addr & 63) bad("FPGA %d: read not aligned", f);
      if (addr / 4096 != (addr + 64 * len - 1) / 4096) bad("FPGA %d: read across 4 KB", f);
      if (q.r.count(x->m_arid)) bad("FPGA %d: ARID %d already outstanding", f, (int)x->m_arid);
      if (reader_of(addr) != f || reader_of(addr + 64 * len - 1) != f) bad("FPGA %d: read out of place at 0x%lx", f, (unsigned long)addr);
      if (!on) bad("FPGA %d: read with the modules stopped", f);
      uint32_t lr = latency(len);
      if (slow && f == 1 && addr - zone_of[1] < 8 * ((uint64_t)64 << a) && ++seen_1 == 2) { lr = 3000; slow = 0; }
      bool cr = breaks && breaks(f, x->m_arid, addr), broken = q.spoil_r == 0 || cr; if (q.spoil_r >= 0) q.spoil_r--;
      q.r[x->m_arid] = {addr, len, 0, cycle + 1 + (t.measured ? lr / 2 : rng(lr)), cycle + lr, broken, false, {}, cr};
      if (q.r.size() > 32) bad("FPGA %d: more than 32 outstanding reads", f);
      q.max_reads = std::max<uint64_t>(q.max_reads, q.r.size());
    }
    if (q.rv) {                                                // RREADY is always high
      q.tokens_r -= 1.0; q.lines_r++;
      Read &l = q.r[q.id_now];
      if (++l.done == l.n) { q.r.erase(q.id_now); q.id_now = -1; }
    }
  }

  void data_beat(int f, Port &q, const Beat &x) {
    Burst &w = q.aw.front();
    uint64_t line = (w.addr & ~63ull) + 64 * (uint64_t)w.done, strb = x.strb;
    Write s; s.addr = line; s.strb = strb; memcpy(s.d, x.d, 64);
    int l = reader_of(line);
    if (l >= 0) {
      uint64_t off = line - zone_of[l], ab = (uint64_t)64 << a;
      if (off >= 8 * ab) {                                     // a bell
        int place = (int)(w.addr & 63) / 8;
        if (off != 8 * ab || (w.addr & 7)) bad("FPGA %d: bell out of place", f);
        if (strb != 0xFFull << (w.addr & 63)) bad("FPGA %d: AWADDR 0x%lx is not the first byte written (WSTRB %016lx)", f, (unsigned long)w.addr, (unsigned long)strb);
        if (l == f) bad("FPGA %d: rings itself", f);
        if (place != f) bad("FPGA %d: rings in place %d", f, place);
        uint64_t v; memcpy(&v, s.d + 8 * place, 8);
        uint32_t tail = v & 0xFFFFFF, head_now = v >> 24 & 0xFFFFFF;
        if (((tail - pos0) & 0xFFFFFF) != (rings[f][l].written & 0xFFFFFF)) bad("FPGA %d: bell for %d with tail %u and %lu lines written", f, l, tail, (unsigned long)rings[f][l].written);
        if (((head_now - bell_head[f][l]) & 0xFFFFFF) >> 23) bad("FPGA %d: head goes back", f);
        if (tail != bell_tail[f][l] && w.num > q.idle_since) bad("FPGA %d: said `idle`, and then rings something new", f);
        bell_tail[f][l] = tail; bell_head[f][l] = head_now; rings[l][f].head = (head_now - pos0) & 0xFFFFFF;
      } else {                                                 // a line of a ring: always the next one, and in a place already read
        int place = (int)(off / ab);
        if (place != f || l == f) bad("FPGA %d: writes in ring %d of %d", f, place, l);
        else {
          if (w.num > q.idle_since) bad("FPGA %d: said `idle`, and then writes a line", f);
          Ring &z = rings[f][l];
          if (strb != ~0ull) bad("FPGA %d: WSTRB not full", f);
          if (off % ab / 64 != ((pos0 + z.written) & ((1u << a) - 1))) bad("FPGA %d: line out of order in the ring of %d", f, l);
          z.written++;
          uint32_t used = (uint32_t)(z.written - z.head) & 0xFFFFFF;
          if (used > (1u << a)) bad("FPGA %d: line on a place not yet read by %d", f, l);
        }
      }
    }
    if (x.last != (w.done + 1 == w.n)) bad("FPGA %d: wrong WLAST", f);
    if (!w.broken && l >= 0) {
      uint64_t q0 = cycle + 1 + rng.between(t.v0, t.v1);
      if (t.in_order) q0 = q.last_seen = std::max(q.last_seen, q0);
      if (t.pieces) for (int i = 0; i < 8; i++) {
        Write z = s; z.strb = strb & 0xFFull << (8 * i);
        if (z.strb) arriving.emplace(cycle + 1 + rng.between(t.v0, t.v1), z);
      } else {
        if (late && f == 0 && l == 1 && line - zone_of[1] < 8 * ((uint64_t)64 << a)) { q0 += 600; late = 0; }
        arriving.emplace(q0, s);
      }
    }
    if (++w.done == w.n) {
      uint64_t q1 = q.last_b = std::max(q.last_b, cycle + 1 + rng.between(t.lw0, t.lw1));
      q.b.push_back({q1, w.broken ? 2 : 0});
      q.aw.pop_front();
    }
  }
  // what the status register says, read at every cycle: `idle` tells of two cycles ago. `input`: since then the machine has given something
  template <class M> void status(int f, M *x, uint32_t st, bool input, bool was_read) {
    if (was_read && !(st & 1) && (x->rx_v || x->cred_v || x->tx_pronto)) bad("FPGA %d: talks to the machine while off", f);
    if (st & 2 && (!is_empty(f) || x->m_awvalid || x->m_wvalid || x->m_arvalid)) bad("FPGA %d: says `stopped` with something outstanding", f);
    if (input) p[f].idle_since = ~0ull;
    else if (st & 4 && p[f].idle_since == ~0ull) p[f].idle_since = p[f].aw_given[2];
  }
  bool is_empty(int f) const { return p[f].aw.empty() && p[f].w.empty() && p[f].b.empty() && p[f].r.empty(); }
};
