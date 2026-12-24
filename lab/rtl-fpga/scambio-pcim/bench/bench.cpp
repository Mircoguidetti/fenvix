// Bench of the exchange: 1-8 fnxs_exchange modules, fake machines (random lots and credits), the real host part (fnxs_host.h) and the
// fake memory with the referee of the bus (memory.h). Every lot and every credit must arrive once only, right, in order for each pair.
//   bench <family> <first seed> <how many> [word=value ...]      one line for every failed run, one for the summary; exits with 1 if any fails
#include "Vfnxs_exchange.h"
#include "verilated.h"
#include "../host/fnxs_host.h"
#include "memory.h"
#include <algorithm>
#include <array>
#include <memory>
#include <set>
#include <sstream>
#ifndef POS0
#define POS0 0
#endif
double sc_time_stamp() { return 0; }
using Module = Vfnxs_exchange;
static const int H = 8;
static std::map<std::string, double> options;                      // word=value, to change a family by hand
static double op(const char *n, double d) { auto i = options.find(n); return i == options.end() ? d : i->second; }

struct Conf {
  int n = 2, a = 9, max_channels = 2, lots = 30, lines = 20, q = 2;  // channels per pair, lots per channel, lines at most, copies
  int credit_delay = 200, credit_delay_min = 0, gaps = 2;          // delay at most, and at least, of a credit; gaps in tx: 0-8 out of 8
  int rx_stall = 0, rx_stall_max = 20;                              // rx_pronto: how many times out of 256 it stalls, and for how long at most
  int host_every = 20, host_pause = 0;                           // cycles between two loops of the host; a long pause, now and then
  int to_self = 1;                                               // the FPGA also sends to itself
  int restarts = 0;                                              // turn-offs in the middle of the traffic
  uint32_t cadence = 0;
  Timing t;
};
struct Lot { int channel; uint16_t run; uint32_t k; int lines; std::vector<uint32_t> d; };
struct Channel { int s, d; uint16_t ld, ls; int q, cred, left, lines = 0; uint64_t arrival = 0; };   // lines: 0 = random; arrival: of the last lot

struct Run {
  Conf c; Rng rng; Memory mem;
  std::vector<std::unique_ptr<Module>> x;
  fnxs_host h{};
  std::vector<Channel> channels;
  std::map<uint16_t, int> arrival[9], departure[9];                 // number of the lot -> channel, for the receiver and for the sender
  std::deque<Lot> expected[9][9];
  std::string bad_s;
  uint64_t motion = 0, lots_ok = 0, credits_ok = 0, host_next = 0, rereads = 0, lines_ok = 0;
  uint64_t tot_msgs = 0, tot_lines = 0, lines_to_host = 0, lines_from_host = 0;
  bool traffic = false, reread_ok = false;
  uint64_t credit_latency[9]{};                               // from when a lot arrives to when its sender has the credit, at most
  uint64_t first_tx = 0, last_tx = 0, first_rx = 0, last_rx = 0;      // for the "duration" test
  struct Machine {                                            // the fake machine of one FPGA
    bool tx = false; Lot l; int line = 0; int s = 0;
    std::map<uint16_t, Lot> arr;
    std::multimap<uint64_t, std::pair<int, uint16_t>> credits; // when, to whom, number
    bool cr = false; std::pair<int, uint16_t> cr_now;
    uint64_t stalled_until = 0; bool rx = false;
  } mac[8];
  std::multimap<uint64_t, std::pair<int, uint16_t>> host_credits;
  struct Raw { int to, lot, run, k, line; bool last; };  // lines and credits given by hand, wrong ones too (direct cases)
  std::deque<Raw> raws[8];
  bool watch[8]{}; uint32_t inp_before[8]{};
  std::deque<std::pair<int, uint16_t>> raw_credits[8];

  Run(const Conf &c_, uint64_t seed) : c(c_), rng(seed * 7919 + 13), mem(9 * ((size_t)2048 << c_.a) + 4096, 0x4000000000ull, rng) {
    mem.t = c.t;
    Verilated::randReset(2); Verilated::randSeed((int)(seed % 2000000000) + 1);              // the registers without `rst` start at random
    // the zones, in random order and with holes: a wrong address is seen
    std::vector<int> o{0, 1, 2, 3, 4, 5, 6, 7, 8}; std::shuffle(o.begin(), o.end(), rng.g);
    h.n = h.all = c.n; h.a = c.a; h.pos0 = POS0; h.cadence = c.cadence;
    for (int i = 0; i < 9; i++) { uint64_t off = (uint64_t)o[i] * ((uint64_t)2048 << c.a); h.virt[i] = &mem.m[off]; h.phys[i] = mem.base + off; }
    for (auto &b : mem.m) b = (uint8_t)rng.g();                 // the memory is dirty at the start
    h.p.ctx = this;
    h.p.read = [](void *t, int f, unsigned r) { return ((Run *)t)->reg(f, r, false, 0); };
    h.p.write = [](void *t, int f, unsigned r, uint32_t v) { ((Run *)t)->reg(f, r, true, v); };
    h.p.wait_us = [](void *t, unsigned us) { for (unsigned i = 0; i < us * 4; i++) ((Run *)t)->step(); };   // 4 cycles per µs: 1 ms = 4,000
    for (int f = 0; f < c.n; f++) { x.emplace_back(new Module); x[f]->rst = 1; x[f]->rx_pronto = 1; }
    for (int i = 0; i < 5; i++) step();
    for (auto &m : x) m->rst = 0;
    step();
  }
  ~Run() { for (auto &m : x) m->final(); }
  void bad(const std::string &s) { if (bad_s.empty()) bad_s = "cycle " + std::to_string(mem.cycle) + ": " + s; }
  bool broken() const { return !bad_s.empty() || mem.errors; }
  std::string why() const { return bad_s.empty() ? mem.first_error : mem.errors ? bad_s + " | " + mem.first_error : bad_s; }

  uint32_t reg(int f, unsigned r, bool we, uint32_t v) {
    x[f]->c_req = 1; x[f]->c_we = we; x[f]->c_addr = r; x[f]->c_wd = v;
    step(); x[f]->c_req = 0;
    return x[f]->c_rd;
  }

  void new_channels() {                                         // machines just loaded: all the credits, nothing travelling
    channels.clear();
    for (int i = 0; i < 9; i++) { arrival[i].clear(); departure[i].clear(); for (auto &y : expected[i]) y.clear(); }
    for (auto &m : mac) m = Machine{};
    host_credits.clear();
    for (int s = 0; s < 9; s++) for (int d = 0; d < 9; d++) {
      bool vs = s < c.n || s == H, vd = d < c.n || d == H;
      if (!vs || !vd || (s == d && (s == H || !c.to_self))) continue;
      int nc = s == d ? 1 : (int)rng.between(1, c.max_channels);
      for (int i = 0; i < nc; i++) {
        Channel k{s, d, 0, 0, (int)rng.between(1, c.q), 0, (int)rng.between(0, c.lots)};
        do k.ld = (uint16_t)rng.g(); while (arrival[d].count(k.ld));
        do k.ls = (uint16_t)rng.g(); while (departure[s].count(k.ls));
        k.cred = k.q; arrival[d][k.ld] = departure[s][k.ls] = (int)channels.size(); channels.push_back(k);
      }
    }
  }
  int choose_channel(int s) {
    std::vector<int> v;
    for (size_t i = 0; i < channels.size(); i++) if (channels[i].s == s && channels[i].cred && channels[i].left) v.push_back((int)i);
    return v.empty() ? -1 : v[rng(v.size())];
  }
  Lot make_lot(int i) {
    Lot l; l.channel = i; l.run = (uint16_t)rng.g(); l.k = (uint32_t)rng.g();
    l.lines = channels[i].lines ? channels[i].lines : channels[i].s == channels[i].d ? 1 : (int)(rng.chance(1, 8) ? c.lines : rng.between(1, c.lines));
    l.d.resize(l.lines * 16); for (auto &w : l.d) w = (uint32_t)rng.g();
    channels[i].cred--; channels[i].left--;
    return l;
  }
  void arrived(int d, Lot &l, uint16_t num) {
    auto a = arrival[d].find(num);
    if (a == arrival[d].end()) return bad("unknown lot " + std::to_string(num) + " at " + std::to_string(d));
    Channel &k = channels[a->second]; auto &q = expected[k.s][d];
    std::ostringstream o; o << "from " << k.s << " to " << d << ": ";
    if (q.empty()) return bad(o.str() + "lot never sent, or arrived twice");
    Lot &e = q.front();
    if (e.channel != a->second || e.run != l.run || e.k != l.k || e.lines != l.lines) return bad(o.str() + "lot out of order or wrong header");
    if (e.d != l.d) return bad(o.str() + "wrong data");
    q.pop_front(); lots_ok++; lines_ok += l.lines; motion = k.arrival = mem.cycle;
    uint64_t t = mem.cycle + 1 + c.credit_delay_min + rng(c.credit_delay + 1);
    (d == H ? host_credits : mac[d].credits).emplace(t, std::make_pair(k.s, k.ls));
  }
  void credit(int s, uint16_t num) {
    auto a = departure[s].find(num);
    if (a == departure[s].end()) return bad("unknown credit at " + std::to_string(s));
    Channel &k = channels[a->second];
    if (++k.cred > k.q) bad("one credit too many at " + std::to_string(s));
    credits_ok++; motion = mem.cycle; credit_latency[s] = std::max(credit_latency[s], mem.cycle - k.arrival);
  }

  void drive(int f) {
    Machine &m = mac[f]; Module *v = x[f].get();
    v->rx_pronto = 1;
    if (!raws[f].empty() || !raw_credits[f].empty()) {
      v->tx_v = !raws[f].empty(); v->cr_v = !raw_credits[f].empty();
      if (v->tx_v) { const Raw &z = raws[f].front(); v->tx_a = z.to; v->tx_lotto = z.lot; v->tx_corsa = z.run; v->tx_k = z.k; v->tx_riga = z.line; v->tx_ultima = z.last; }
      if (v->cr_v) { v->cr_a = raw_credits[f].front().first; v->cr_lotto = raw_credits[f].front().second; }
      return;
    }
    if (!m.tx && traffic && !rng.chance(c.gaps, 8)) {
      int i = choose_channel(f);
      if (i >= 0) { m.l = make_lot(i); m.line = 0; m.tx = true; }
    }
    v->tx_v = m.tx && (v->tx_v || !rng.chance(c.gaps, 8));        // once high it stays high until tx_pronto
    if (m.tx) {
      Channel &k = channels[m.l.channel];
      v->tx_a = k.d == H ? 255 : k.d; v->tx_lotto = k.ld; v->tx_corsa = m.l.run; v->tx_k = m.l.k; v->tx_riga = m.line;
      v->tx_ultima = m.line + 1 == m.l.lines; memcpy(&v->tx_d, &m.l.d[m.line * 16], 64);
    }
    if (!m.cr && !m.credits.empty() && m.credits.begin()->first <= mem.cycle) { m.cr = true; m.cr_now = m.credits.begin()->second; m.credits.erase(m.credits.begin()); }
    v->cr_v = m.cr;
    if (m.cr) { v->cr_a = m.cr_now.first == H ? 255 : m.cr_now.first; v->cr_lotto = m.cr_now.second; }
    if (m.stalled_until <= mem.cycle && rng.chance(c.rx_stall, 256)) m.stalled_until = mem.cycle + rng.between(1, c.rx_stall_max);
    v->rx_pronto = m.stalled_until <= mem.cycle;
  }
  void sample(int f) {
    Machine &m = mac[f]; Module *v = x[f].get();
    if (v->rst) return;
    if (!mem.on && (v->tx_pronto || v->cr_pronto || v->rx_v || v->cred_v)) bad("while off, FPGA " + std::to_string(f) + " talks to the machine");
    if (!raws[f].empty() || !raw_credits[f].empty()) {
      if (v->tx_v && v->tx_pronto) raws[f].pop_front();
      if (v->cr_v && v->cr_pronto) raw_credits[f].pop_front();
    } else if (v->tx_v && v->tx_pronto) {
      if (m.line == 0) { const Channel &k = channels[m.l.channel]; expected[k.s][k.d].push_back(m.l); if (k.s != k.d) tot_msgs++; }
      if (channels[m.l.channel].s != channels[m.l.channel].d) tot_lines++;
      motion = mem.cycle; if (!first_tx) first_tx = mem.cycle; last_tx = mem.cycle;
      if (++m.line == m.l.lines) m.tx = false;
    }
    if (m.cr && v->cr_v && v->cr_pronto && raw_credits[f].empty()) m.cr = false;
    if (v->rx_v && v->rx_pronto) {
      if (!first_rx) first_rx = mem.cycle;
      last_rx = mem.cycle;
      Lot &l = m.arr[v->rx_lotto];
      if (v->rx_riga == 0) { if (!l.d.empty()) bad("lot started again halfway"); l.run = v->rx_corsa; l.k = v->rx_k; l.lines = 0; }
      if (v->rx_riga != l.lines || l.run != v->rx_corsa || l.k != v->rx_k) bad("lines arriving out of order at " + std::to_string(f));
      l.lines++; l.d.resize(l.lines * 16); memcpy(&l.d[(l.lines - 1) * 16], &v->rx_d, 64);
      if (v->rx_ultima) { Lot z = std::move(l); m.arr.erase(v->rx_lotto); arrived(f, z, v->rx_lotto); }
    }
    if (v->cred_v) credit(f, v->cred_lotto);
  }
  void step() {
    mem.advance();
    for (size_t f = 0; f < x.size(); f++) {
      Module *v = x[f].get();
      v->clk = 0; mem.drive((int)f, v); drive((int)f); v->eval();
      if (!v->rst) mem.sample((int)f, v);
      sample((int)f);
      if (!v->c_req) { v->c_req = 1; v->c_we = 0; v->c_addr = FNXS_R_STATUS; watch[f] = true; }    // the status is looked at on every free cycle
    }
    for (size_t f = 0; f < x.size(); f++) {
      Module *v = x[f].get(); bool inp = v->tx_v || v->cr_v;
      v->clk = 1; v->eval();
      inp_before[f] = inp_before[f] << 1 | inp;
      bool was_read = watch[f] && !v->rst; mem.status((int)f, v, was_read ? v->c_rd : 0, inp_before[f] & 7, was_read);
      if (watch[f]) { watch[f] = false; v->c_req = 0; }
    }
  }
  void host() {                                                 // one loop of the host program
    if (mem.cycle < host_next) return;
    host_next = mem.cycle + rng.between(1, c.host_every);
    if (c.host_pause && rng.chance(1, 200)) host_next += rng(c.host_pause);
    for (int f = 0; f < c.n; f++) {
      static thread_local fnxs_lot l;
      for (int i = 0; i < 4 && fnxs_receive(&h, f, &l); i++) {
        Lot z; z.run = l.run; z.k = l.k; z.lines = l.lines; z.d.resize(l.lines * 16); memcpy(z.d.data(), l.d, l.lines * 64);
        lines_to_host += l.lines; arrived(H, z, l.lot);
      }
      uint16_t n; while (fnxs_take_credit(&h, f, &n)) credit(H, n);
    }
    if (traffic) for (int j = 0; j < 4; j++) {
      int i = choose_channel(H);
      if (i < 0) break;
      Channel before = channels[i]; Lot l = make_lot(i);
      if (fnxs_send(&h, before.d, before.ld, l.run, l.k, l.lines, l.d.data()) == 1) { expected[H][before.d].push_back(l); motion = mem.cycle; lines_from_host += l.lines; }
      else channels[i] = before;
    }
    while (!host_credits.empty() && host_credits.begin()->first <= mem.cycle) {
      fnxs_give_back(&h, host_credits.begin()->second.first, host_credits.begin()->second.second); host_credits.erase(host_credits.begin());
    }
    fnxs_flush(&h);
    if (h.error) bad("error of the host " + std::to_string(h.error));
    for (int f = 0; f < c.n; f++) {
      uint64_t v; memcpy(&v, h.virt[f] + fnxs_bell_offset(h.a) + 8 * f, 8);
      if (v >> 48 == h.session) mem.host_bell(f, v);
    }
  }

  bool turn_on() {
    mem.layout(c.n, c.a, POS0, h.phys);
    tot_msgs = tot_lines = lines_to_host = lines_from_host = 0;
    mem.on = true;
    if (fnxs_turn_on(&h)) { bad("turn-on failed"); return false; }
    return true;
  }
  void turn_off() {
    if (fnxs_turn_off(&h)) bad("stopped never comes");
    mem.on = false;
    for (int f = 0; f < c.n; f++) if (!mem.is_empty(f)) bad("stopped with something outstanding");
    if (!mem.arriving.empty()) bad("bench: a write is seen after 1 ms");
  }
  bool finished() {
    for (auto &k : channels) if (k.left || k.cred != k.q) return false;
    for (auto &a : expected) for (auto &b : a) if (!b.empty()) return false;
    return true;
  }
  // go until everything has arrived, or for up to `enough` cycles
  void go(uint64_t enough = ~0ull) {
    uint64_t until = mem.cycle + enough; if (until < enough) until = ~0ull;
    motion = mem.cycle;
    while (!broken() && mem.cycle < until && !finished()) {
      step(); host();
      if (mem.cycle - motion > 300000) {
        std::ostringstream o; o << "stuck:";
        for (int s = 0; s < 9; s++) for (int d = 0; d < 9; d++) if (!expected[s][d].empty()) o << " " << s << "->" << d << " " << expected[s][d].size();
        bad(o.str());
      }
    }
  }
  void check_end() {                                       // everything still: status, errors and counters
    if (broken()) return;
    for (int i = 0; i < 3000; i++) { step(); host(); }
    uint64_t msgs = 0, accepted = 0, lines = 0, only = 0, lines_r = 0;
    for (int f = 0; f < c.n; f++) {
      uint32_t st = reg(f, 3, false, 0), er = reg(f, 4, false, 0);
      if (st != 5) bad("status " + std::to_string(st) + " at the end of FPGA " + std::to_string(f));
      if (er) bad("errors " + std::to_string(er) + " at the end of FPGA " + std::to_string(f));
      uint32_t k[8]; for (int i = 0; i < 8; i++) k[i] = reg(f, 16 + i, false, 0);
      msgs += k[0]; lines += k[1]; only += k[2]; accepted += k[4]; lines_r += k[5]; rereads += k[6];
      if (mac[f].arr.size()) bad("half a lot at the end");
    }
    if (msgs - only != tot_msgs || lines != tot_lines) bad("counters: messages or lines sent do not add up");
    if (accepted != msgs - h.messages + h.sent || lines_r != lines - lines_to_host + lines_from_host) bad("counters: messages or lines received do not add up");
    // if the writes are seen in order, the bell always arrives after its lines: nothing to read again
    if (c.t.in_order && !c.t.pieces && !reread_ok && rereads) bad("rereads with the memory in order");
    if (!fnxs_idle(&h)) bad("the host still has credits to give back");
    // the headers left in the rings: what the contract says is "0" is 0
    for (int z = 0; z < 9; z++) if (z < c.n || z == H) for (uint64_t r = 0; r < (uint64_t)8 << c.a; r++) {
      const uint8_t *t = h.virt[z] + 64 * r; uint32_t w0; memcpy(&w0, t, 4);
      if (w0 != (FNXS_MAGIC | (uint32_t)h.session << 16)) continue;
      bool zero = t[18] == 0 && t[19] == 0;
      for (int i = 24; i < 32; i++) zero &= t[i] == 0;
      for (int i = 32 + 2 * t[17]; i < 64; i++) zero &= t[i] == 0;
      for (int i = 8; i < 16; i++) zero &= t[16] || t[i] == 0;
      if (!zero) { bad("header with bytes that had to be 0"); return; }
    }
  }
};

// ------------------------------------------------------------------ the families of random tests
// The seed of a random run also comes from the name of its family. The families had other names: the seeds, and so the runs, are still those.
static std::string seed_name(const std::string &family) {
  static const std::map<std::string, std::string> before{{"random", "caso"}, {"reorder", "ordine"}, {"far", "lontane"}, {"rxready", "rxpronto"}, {"full", "pieno"}, {"self", "mestesso"}, {"stop", "spegni"}};
  auto i = before.find(family); return i == before.end() ? family : i->second;
}
static Conf random_conf(const std::string &family, uint64_t seed) {
  Rng r(seed * 104729 + std::hash<std::string>{}(seed_name(family)) % 1000003);
  Conf c;
  c.n = (int)r.between(1, 8); c.a = (int)r.between(9, 11); if (r.chance(1, 16)) c.a = (int)r.between(12, 15);
  c.max_channels = (int)r.between(1, 3); c.lines = (int)(r.chance(1, 4) ? 255 : r.chance(1, 2) ? 40 : 4); c.q = (int)r.between(1, 4);
  c.lots = c.lines > 100 ? 8 : 30;
  c.credit_delay = r.chance(1, 3) ? 3000 : r.chance(1, 2) ? 200 : 0; c.gaps = (int)r(7);
  c.host_every = r.chance(1, 2) ? 20 : 500; c.host_pause = r.chance(1, 3) ? 20000 : 0;
  c.t.lr0 = 5 + (uint32_t)r(50); c.t.lr1 = c.t.lr0 + (uint32_t)r(r.chance(1, 3) ? 1500 : 300);
  c.t.v1 = (uint32_t)r(300); c.t.in_order = r.chance(1, 2); c.t.mix = r.chance(3, 4); c.t.pieces = r.chance(1, 3);
  c.t.ready = r.chance(1, 3) ? 8 : (uint32_t)r.between(1, 7);
  if (r.chance(1, 3)) { c.t.rate_r = 0.79; c.t.rate_w = 0.894; }
  if (r.chance(1, 4)) c.cadence = (uint32_t)r.between(1, 200) | (uint32_t)r(300) << 16;
  if (family == "reorder") { c.t.in_order = false; c.t.pieces = r.chance(1, 2); c.t.v1 = (uint32_t)r.between(500, 3000); c.lots = 10; }
  if (family == "far") {                  // rereads with old answers that arrive after the new ones
    c.t.in_order = false; c.t.v1 = 3000; c.t.lr0 = 20; c.t.lr1 = 2000; c.lines = 20; c.a = 11; c.n = (int)r.between(2, 4); c.lots = 60; c.max_channels = 3; c.q = 4;
    c.credit_delay = 0; c.gaps = 0; c.t.rate_r = c.t.rate_w = 1; c.t.ready = 8; c.t.mix = true; c.rx_stall = 40; c.rx_stall_max = 60;
  }
  if (family == "rxready") { c.rx_stall = (int)r.between(5, 120); c.rx_stall_max = (int)r.between(1, 200); }
  if (family == "full") {                    // ring of 512 lines, long lots, a slow reader
    c.a = 9; c.lines = 255; c.max_channels = 3; c.q = 4; c.lots = 10; c.credit_delay = 0; c.n = (int)r.between(1, 4); c.host_every = 3000; c.host_pause = 40000;
    c.rx_stall = 100; c.rx_stall_max = 100; c.t.ready = 8;
  }
  if (family == "self") { c.n = (int)r.between(1, 3); c.lots = 40; c.max_channels = 1; }
  if (family == "stop") { c.restarts = 3; c.n = (int)r.between(1, 5); c.lots = 40; c.host_pause = 0; if (r.chance(1, 2)) c.t.v1 = 3000; }
  c.t.aw_waits_w = r.chance(1, 4); if (r.chance(1, 8)) c.t.reads = r.between(1, 8);
#define O(field) c.field = (decltype(c.field))op(#field, (double)c.field)
  O(n); O(a); O(max_channels); O(lots); O(lines); O(q); O(credit_delay); O(gaps); O(rx_stall); O(host_every); O(host_pause); O(cadence);
  O(t.lr0); O(t.lr1); O(t.v1); O(t.in_order); O(t.pieces); O(t.mix); O(t.ready); O(t.rate_r); O(t.rate_w);
#undef O
  return c;
}

struct Outcome { bool good; std::string why; uint64_t cycles, lots, credits, rereads; };

static Outcome random_run(const std::string &family, uint64_t seed) {
  Conf c = random_conf(family, seed);
  Run k(c, seed);
  k.turn_off(); k.new_channels();
  if (k.turn_on()) {
    if (family == "self") {               // the `active` bit of the FPGA itself set by hand, while off: it must change nothing
      for (int f = 0; f < c.n; f++) k.reg(f, 2, true, 0);
      k.turn_off();
      for (int f = 0; f < c.n; f++) { k.reg(f, 32 + 8 * f + 6, true, 1); fnxs_reg64(&k.h, f, 32 + 8 * f + 4, k.h.phys[f] + fnxs_bell_offset(c.a)); }
      k.mem.on = true;
      for (int f = 0; f < c.n; f++) k.reg(f, 2, true, 1);
    }
    k.traffic = true;
    for (int i = 0; i < c.restarts && !k.broken(); i++) {
      k.go(k.rng.between(100, 20000));
      k.traffic = false;
      k.turn_off();
      if (k.rng.chance(1, 2)) {               // AFI loaded again: the registers start from 0 and the session repeats
        for (auto &v : k.x) v->rst = 1;
        k.step(); k.step();
        for (auto &v : k.x) v->rst = 0;
        k.step();                         // `stopped` is high again one cycle after `rst`: here the host reads without delay, on the board it does not
      }
      if (k.rng.chance(1, 2)) { fnxs_host z = k.h; memset(&k.h, 0, sizeof k.h); k.h.p = z.p; k.h.n = z.n; k.h.all = z.all; k.h.a = z.a; k.h.pos0 = z.pos0; k.h.cadence = z.cadence;
        memcpy(k.h.virt, z.virt, sizeof z.virt); memcpy(k.h.phys, z.phys, sizeof z.phys); }     // a new host program
      k.new_channels();                    // rst and loading of the cores
      if (!k.turn_on()) break;
      k.traffic = true;
    }
    k.go();
    k.check_end();
  }
  return {!k.broken(), k.why(), k.mem.cycle, k.lots_ok, k.credits_ok, k.rereads};
}

#include "duration.h"
#include "direct.h"

int main(int argc, char **argv) {
  if (argc == 6 && !strcmp(argv[1], "duration")) return duration(atof(argv[2]), atoi(argv[3]), argv[4], atoi(argv[5]));
  if (argc < 4) { fprintf(stderr, "usage: bench <family> <first seed> <how many> [word=value ...]\n"); return 2; }
  for (int i = 4; i < argc; i++) { std::string s = argv[i]; size_t p = s.find('='); if (p == std::string::npos) return 2; options[s.substr(0, p)] = atof(s.c_str() + p + 1); }
  std::string family = argv[1]; uint64_t s0 = strtoull(argv[2], nullptr, 0), n = strtoull(argv[3], nullptr, 0), bad = 0, cycles = 0, lots = 0, credits = 0, rr = 0;
  for (uint64_t s = s0; s < s0 + n; s++) {
    Outcome e = family == "direct" ? direct((int)s) : random_run(family, s);
    if (!e.good) { bad++; printf("FAIL %s %lu: %s\n", family.c_str(), (unsigned long)s, e.why.c_str()); fflush(stdout); }
    cycles += e.cycles; lots += e.lots; credits += e.credits; rr += e.rereads;
  }
  printf("%s %lu-%lu: %lu runs, %lu wrong, %lu cycles, %lu lots, %lu credits, %lu rereads\n", family.c_str(), (unsigned long)s0, (unsigned long)(s0 + n - 1),
         (unsigned long)n, (unsigned long)bad, (unsigned long)cycles, (unsigned long)lots, (unsigned long)credits, (unsigned long)rr);
  return bad != 0;
}
