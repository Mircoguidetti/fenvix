// One real exchange module (fnxs_exchange, or exchange_shell with -DSHELL) and 1-7 fake FPGAs (host/peers.c), with the host part of the
// contract (fnxs_host.h) and the memory with the referee of the bus (scambio-pcim/bench/memory.h). Everybody sends random lots to everybody:
// every lot and every credit must arrive once only, right, in order for each pair.
//   peers_bench random <first seed> <how many>          one line for each failed run, one for the summary; exits with 1 if any fails
//   peers_bench case <name>                             the faults, and the registers of the fakes against those of the real module
#ifdef SHELL
#include "Vbench_top.h"
#include "ocl_driver.h"
using Module = Vbench_top;
#else
#include "Vfnxs_exchange.h"
using Module = Vfnxs_exchange;
#endif
#include "verilated.h"
#include "memory.h"
#include "peers.h"
#include <memory>
#include <set>
#include <sstream>
#ifndef POS0
#define POS0 0
#endif
double sc_time_stamp() { return 0; }
static const int H = 8;

struct Conf {
  int n = 2, real = 0, a = 9, channels = 2, lots = 25, lines = 20, copies = 2;
  int credit_delay = 200, gaps = 2, every = 20;                 // cycles a credit waits at most; holes in tx, out of 8; cycles between two loops of the program
  int slow = 0;                                                 // one fake wakes up once every so many loops
  Timing t;
};
struct Lot { int channel; uint16_t run; uint32_t k; int lines; std::vector<uint32_t> d; };
struct Channel { int s, d; uint16_t at_d, at_s; int copies, credits, left; };

struct Bench {
  Conf c; Rng rng; Memory mem; std::unique_ptr<Module> x;
  fnxs_host h{}; std::unique_ptr<peers> ps{new peers};
  std::vector<Channel> channels; std::map<uint16_t, int> at_d[9], at_s[9]; std::deque<Lot> expected[9][9];
  std::multimap<uint64_t, std::pair<int, uint16_t>> owed[9];    // credits to give back: when, to whom, number
  std::string bad_s; uint64_t motion = 0, next_loop = 0, lots_ok = 0, credits_ok = 0, loops = 0; bool traffic = false, status_read = false; uint32_t inputs_before = 0;
  bool tx = false, cr = false; Lot tx_lot; int tx_line = 0; std::pair<int, uint16_t> cr_now; std::map<uint16_t, Lot> half;                       // the machine

  Bench(const Conf &c_, uint64_t seed) : c(c_), rng(seed * 104729 + 7), mem(9 * ((size_t)2048 << c_.a) + 4096, 0x4000000000ull, rng) {
    mem.t = c.t; Verilated::randReset(2); Verilated::randSeed((int)(seed % 2000000000) + 1);
    x.reset(new Module);                     // after the seed: the registers without a reset start at random
    std::vector<int> o{0, 1, 2, 3, 4, 5, 6, 7, 8}; std::shuffle(o.begin(), o.end(), rng.g);        // the zones in random order and with holes: a wrong address is seen
    h.n = h.all = c.n; h.a = c.a; h.pos0 = POS0;
    peers_init(ps.get()); ps->pos0 = POS0;
    for (int i = 0; i < 9; i++) {
      uint64_t off = (uint64_t)o[i] * ((uint64_t)2048 << c.a); h.virt[i] = &mem.m[off]; h.phys[i] = mem.base + off;
      peers_region(ps.get(), h.phys[i], h.virt[i], fnxs_zone_bytes(c.a));
    }
    for (int f = 0; f < c.n; f++) if (f != c.real) peers_add(ps.get(), f);
    for (auto &b : mem.m) b = (uint8_t)rng.g();
    h.p.ctx = this;
    h.p.read = [](void *t, int f, unsigned r) { auto &b = *(Bench *)t; return f == b.c.real ? b.reg(r, false, 0) : peers_read(b.ps.get(), f, r); };
    h.p.write = [](void *t, int f, unsigned r, uint32_t v) { auto &b = *(Bench *)t; if (f == b.c.real) b.reg(r, true, v); else peers_write(b.ps.get(), f, r, v); };
    h.p.wait_us = [](void *t, unsigned us) { for (unsigned i = 0; i < us * 4; i++) ((Bench *)t)->step(); };       // 4 cycles per microsecond, as in scambio-pcim
    x->rst = 1; x->rx_pronto = 1;
#ifdef SHELL
    ocl_quiet(*x);
#endif
    for (int i = 0; i < 5; i++) step();
    x->rst = 0; step();
  }
  ~Bench() { x->final(); }
  void bad(const std::string &s) { if (bad_s.empty()) bad_s = "cycle " + std::to_string(mem.cycle) + ": " + s; }
  bool broken() const { return !bad_s.empty() || mem.errors; }
  std::string why() const { return bad_s + (mem.errors ? " | " + mem.first_error : ""); }

  uint32_t reg(unsigned r, bool we, uint32_t v) {
#ifdef SHELL
    return ocl_access(*x, 0x200 + 4 * r, we, v, [&] { step(); });
#else
    x->c_req = 1; x->c_we = we; x->c_addr = r; x->c_wd = v; step(); x->c_req = 0; return x->c_rd;
#endif
  }

  // ---------------------------------------------------------------- traffic
  bool there(int p) const { return p < c.n || p == H; }
  void new_channels() {
    channels.clear();
    for (int i = 0; i < 9; i++) { at_d[i].clear(); at_s[i].clear(); owed[i].clear(); for (auto &y : expected[i]) y.clear(); }
    tx = cr = false; half.clear();
    for (int s = 0; s < 9; s++) for (int d = 0; d < 9; d++) {
      if (!there(s) || !there(d) || (s == d && s != c.real)) continue;
      for (int i = s == d ? 1 : (int)rng.between(1, c.channels); i > 0; i--) {
        Channel k{s, d, 0, 0, (int)rng.between(1, c.copies), 0, (int)rng.between(1, c.lots)};
        do k.at_d = (uint16_t)rng.g(); while (at_d[d].count(k.at_d));
        do k.at_s = (uint16_t)rng.g(); while (at_s[s].count(k.at_s));
        k.credits = k.copies; at_d[d][k.at_d] = at_s[s][k.at_s] = (int)channels.size(); channels.push_back(k);
      }
    }
  }
  int choose(int s) {
    std::vector<int> v;
    for (size_t i = 0; i < channels.size(); i++) if (channels[i].s == s && channels[i].credits && channels[i].left) v.push_back((int)i);
    return v.empty() ? -1 : v[rng(v.size())];
  }
  Lot make(int i) {
    Lot l; l.channel = i; l.run = (uint16_t)rng.g(); l.k = (uint32_t)rng.g();
    l.lines = channels[i].s == channels[i].d ? 1 : (int)(rng.chance(1, 8) ? c.lines : rng.between(1, c.lines));
    l.d.resize(l.lines * 16); for (auto &w : l.d) w = (uint32_t)rng.g();
    return l;
  }
  void left(const Lot &l) { Channel &k = channels[l.channel]; k.credits--; k.left--; expected[k.s][k.d].push_back(l); motion = mem.cycle; }
  void arrived(int d, const Lot &l, uint16_t number) {
    auto a = at_d[d].find(number);
    if (a == at_d[d].end()) return bad("unknown lot at " + std::to_string(d));
    Channel &k = channels[a->second]; auto &q = expected[k.s][d]; std::string o = "from " + std::to_string(k.s) + " to " + std::to_string(d) + ": ";
    if (q.empty()) return bad(o + "lot never sent, or arrived twice");
    if (q.front().channel != a->second || q.front().run != l.run || q.front().k != l.k || q.front().lines != l.lines) return bad(o + "lot out of order, or wrong header");
    if (q.front().d != l.d) return bad(o + "wrong data");
    q.pop_front(); lots_ok++; motion = mem.cycle; owed[d].emplace(mem.cycle + 1 + rng(c.credit_delay + 1), std::make_pair(k.s, k.at_s));
  }
  void credit(int s, uint16_t number) {
    auto a = at_s[s].find(number);
    if (a == at_s[s].end()) return bad("unknown credit at " + std::to_string(s));
    if (++channels[a->second].credits > channels[a->second].copies) bad("one credit too many at " + std::to_string(s));
    credits_ok++; motion = mem.cycle;
  }
  bool finished() const {
    for (auto &k : channels) if (k.left || k.credits != k.copies) return false;
    for (auto &a : expected) for (auto &b : a) if (!b.empty()) return false;
    return true;
  }

  // ---------------------------------------------------------------- the machine attached to the real module
  void drive() {
    const int R = c.real;
    if (!tx && traffic && !rng.chance(c.gaps, 8)) { int i = choose(R); if (i >= 0) { tx_lot = make(i); left(tx_lot); tx_line = 0; tx = true; } }
    x->tx_v = tx && (x->tx_v || !rng.chance(c.gaps, 8));
    if (tx) {
      Channel &k = channels[tx_lot.channel];
      x->tx_a = k.d == H ? 255 : k.d; x->tx_lotto = k.at_d; x->tx_corsa = tx_lot.run; x->tx_k = tx_lot.k; x->tx_riga = tx_line; x->tx_ultima = tx_line + 1 == tx_lot.lines;
      memcpy(&x->tx_d, &tx_lot.d[tx_line * 16], 64);
    }
    if (!cr && !owed[R].empty() && owed[R].begin()->first <= mem.cycle) { cr = true; cr_now = owed[R].begin()->second; owed[R].erase(owed[R].begin()); }
    x->cr_v = cr;
    if (cr) { x->cr_a = cr_now.first == H ? 255 : cr_now.first; x->cr_lotto = cr_now.second; }
  }
  void sample() {
    if (x->rst) return;
    if (x->tx_v && x->tx_pronto && ++tx_line == tx_lot.lines) tx = false;
    if (x->cr_v && x->cr_pronto) cr = false;
    if (x->rx_v) {
      Lot &l = half[x->rx_lotto];
      if (x->rx_riga == 0) { l.run = x->rx_corsa; l.k = x->rx_k; l.lines = 0; l.d.clear(); }
      if (x->rx_riga != l.lines) bad("lines out of order at the real one");
      l.lines++; l.d.resize(l.lines * 16); memcpy(&l.d[(l.lines - 1) * 16], &x->rx_d, 64);
      if (x->rx_ultima) { Lot z = l; half.erase(x->rx_lotto); arrived(c.real, z, x->rx_lotto); }
    }
    if (x->cred_v) credit(c.real, x->cred_lotto);
  }
  void step() {
    mem.advance(); x->clk = 0; mem.drive(c.real, x.get()); drive(); x->eval();
    if (!x->rst) mem.sample(c.real, x.get());
    sample();
#ifndef SHELL
    if (!x->c_req) { x->c_req = 1; x->c_we = 0; x->c_addr = FNXS_R_STATUS; status_read = true; }
#else
    status_read = true;
#endif
    bool input = x->tx_v || x->cr_v;
    x->clk = 1; x->eval();
    inputs_before = inputs_before << 1 | input;
#ifndef SHELL
    mem.status(c.real, x.get(), status_read && !x->rst ? x->c_rd : 0, inputs_before & 7, status_read && !x->rst);
    if (status_read) { status_read = false; x->c_req = 0; }
#else
    mem.status(c.real, x.get(), x->rst ? 0 : x->probe, inputs_before & 7, !x->rst);
#endif
  }

  // ---------------------------------------------------------------- the program: the fakes and the host
  bool receive(int me, int from, fnxs_lot *l) { return me == H ? fnxs_receive(&h, from, l) == 1 : peers_receive(ps.get(), me, from, l) == 1; }
  bool take(int me, int from, uint16_t *n) { return me == H ? fnxs_take_credit(&h, from, n) : peers_take_credit(ps.get(), me, from, n); }
  int send(int me, const Channel &k, const Lot &l) {
    return me == H ? fnxs_send(&h, k.d, k.at_d, l.run, l.k, l.lines, l.d.data()) : peers_send(ps.get(), me, k.d, k.at_d, l.run, l.k, l.lines, l.d.data());
  }
  void program() {
    if (mem.cycle < next_loop) return;
    next_loop = mem.cycle + rng.between(1, c.every); loops++;
    static fnxs_lot l;
    for (int p = 0; p < 9; p++) {
      if (!there(p) || p == c.real || (c.slow && p != H && p == (c.real + 1) % c.n && loops % c.slow)) continue;
      for (int q = 0; q < 9; q++) {
        if (!there(q) || q == p) continue;
        for (int i = 0; i < 4 && receive(p, q, &l); i++) { Lot z; z.run = l.run; z.k = l.k; z.lines = l.lines; z.d.resize(l.lines * 16); memcpy(z.d.data(), l.d, l.lines * 64); arrived(p, z, l.lot); }
        uint16_t n; while (take(p, q, &n)) credit(p, n);
      }
      if (traffic) for (int j = 0; j < 4; j++) {
        int i = choose(p); if (i < 0) break;
        Lot z = make(i); int gone = send(p, channels[i], z);
        if (gone < 0) { bad("a lot that never goes"); break; }
        if (gone) left(z);
      }
      for (; !owed[p].empty() && owed[p].begin()->first <= mem.cycle; owed[p].erase(owed[p].begin())) {
        auto &o = owed[p].begin()->second;
        if (!(p == H ? fnxs_give_back(&h, o.first, o.second) : peers_give_back(ps.get(), p, o.first, o.second))) bad("the queue of the credits is full");
      }
      if (p == H) fnxs_flush(&h); else peers_flush(ps.get(), p);
    }
    if (h.error) bad("error of the host part " + std::to_string(h.error));
    // the referee must know which places of the rings are free again
    for (int p = 0; p < 9; p++) if (there(p) && p != c.real) {
      uint64_t v; memcpy(&v, h.virt[c.real] + fnxs_bell_offset(h.a) + 8 * (p == H ? c.real : p), 8);
      if (v >> 48 == h.session) mem.rings[c.real][p].head = ((uint32_t)(v >> 24) - POS0) & 0xFFFFFF;
    }
  }

  bool turn_on() {
    mem.layout(c.n, c.a, POS0, h.phys); mem.on = true;
    if (fnxs_turn_on(&h)) { bad("turn-on failed"); return false; }
    return true;
  }
  void turn_off() {
    if (fnxs_turn_off(&h)) bad("stopped never comes");
    mem.on = false;
    if (!mem.is_empty(c.real)) bad("stopped with something outstanding");
  }
  void start() { traffic = false; turn_off(); new_channels(); turn_on(); traffic = true; }
  // until everything has arrived, or for up to `enough` cycles; false if it stands still for `still` cycles
  bool go(uint64_t enough = ~0ull, uint64_t still = 300000) {
    uint64_t t0 = mem.cycle; motion = mem.cycle;
    while (!broken() && !finished() && mem.cycle - t0 < enough) { step(); program(); if (mem.cycle - motion > still) return false; }
    return true;
  }
  uint32_t errors() { return reg(FNXS_R_ERRORS, false, 0); }
  uint64_t rereads(int f) { return f == c.real ? reg(22, false, 0) : ps->fpga[f].reg[22]; }
  void check_end(uint32_t errors_wanted = 0) {
    if (broken()) return;
    for (int i = 0; i < 3000; i++) { step(); program(); }
    if (errors() != errors_wanted) bad("errors " + std::to_string(errors()) + " of the real one at the end");
    if (reg(FNXS_R_STATUS, false, 0) != 5) bad("the real one is not idle at the end");
    for (int f = 0; f < c.n; f++) if (f != c.real) {
      if (ps->fpga[f].reg[FNXS_R_ERRORS]) bad("errors " + std::to_string(ps->fpga[f].reg[FNXS_R_ERRORS]) + " of fake " + std::to_string(f));
      if (!peers_idle(ps.get(), f)) bad("a fake still has something to send");
    }
    if (ps->bad_address) bad("a fake found an address out of place");
  }
};

static Conf random_conf(uint64_t seed) {
  Rng r(seed * 31 + 5); Conf c;
  c.n = (int)r.between(2, 8); c.real = (int)r(c.n); c.a = (int)r.between(9, 10); c.channels = (int)r.between(1, 3); c.copies = (int)r.between(1, 3);
  c.lots = (int)r.between(3, 25); c.lines = std::vector<int>{1, 8, 40, 255}[r(4)]; if (c.lines == 255) c.lots = 5;
  c.credit_delay = std::vector<int>{0, 200, 3000}[r(3)]; c.gaps = (int)r(5); c.every = std::vector<int>{1, 20, 400}[r(3)];
  c.t.lr0 = 20; c.t.lr1 = (uint32_t)r.between(30, 600); c.t.v1 = std::vector<uint32_t>{0, 100, 1000}[r(3)]; c.t.in_order = r.chance(1, 2); c.t.pieces = r.chance(1, 3);
  c.t.ready = std::vector<uint32_t>{8, 4, 2}[r(3)]; if (r.chance(1, 4)) c.slow = 50;
  return c;
}

// ------------------------------------------------------------------ the cases
#define EXPECT(x) do { if (!(x)) b.bad(std::string("expected: " #x " (line ") + std::to_string(__LINE__) + ")"); } while (0)
static Conf plain() { Conf c; c.n = 3; c.real = 1; c.t.lr0 = 100; c.t.lr1 = 300; c.t.v1 = 50; return c; }
static void arm(Bench &b, int kind, unsigned repair) { b.ps->fpga[0].fault = {kind, 1, repair}; }

static std::string run_case(const std::string &name) {
  Bench b(plain(), 77); auto &f = b.ps->fpga[0];
  b.start(); b.go(3000);
  if (name == "registers") {                                    // the same reads and writes on a fake and on the real module, off and on
    b.traffic = false; b.turn_off();
    auto both = [&](unsigned r, uint32_t v) { b.reg(r, true, v); peers_write(b.ps.get(), 0, r, v); };
    auto compare = [&](unsigned r, const char *when) {
      uint32_t x = b.reg(r, false, 0), y = peers_read(b.ps.get(), 0, r);
      if (r == 3) { x &= ~4u; y &= ~4u; }                                       // nothing to send: the fake knows at once
      if (x != y) { std::ostringstream o; o << "register " << r << " (" << when << "): real " << x << ", fake " << y; b.bad(o.str()); }
    };
    auto skipped = [](unsigned r) { return r == 2 || (r >= 16 && r < 24); };    // the command and the counters
    for (unsigned r = 0; r < 128; r++) if (!skipped(r)) both(r, (uint32_t)b.rng.g());
    for (int i = 0; i < 4000; i++) { unsigned r = (unsigned)b.rng(128); if (skipped(r)) continue; if (b.rng.chance(1, 2)) both(r, (uint32_t)b.rng.g()); compare(r, "off"); }
    b.new_channels(); b.turn_on();
    // on: everything but 2, 4 and 7 is refused and remembered in register 4. The two have different addresses: each one against itself, then register 4 together
    for (unsigned r = 0; r < 128; r++) if (!skipped(r) && r != 3) {
      uint32_t real = b.reg(r, false, 0), fake = peers_read(b.ps.get(), 0, r); both(r, r == 7 ? 48 | 64 << 16 : ~real);
      if (r != 4 && r != 7) EXPECT(b.reg(r, false, 0) == real && peers_read(b.ps.get(), 0, r) == fake && b.errors() == 1);
      compare(4, "on"); compare(7, "on"); compare(6, "on"); both(4, 1); compare(4, "on"); EXPECT(b.errors() == 0);
    }
    b.traffic = true; EXPECT(b.go()); b.check_end();
  } else if (name == "wrong-address") {                         // the host program writes an address that is not a ring: the fake does not turn on
    b.traffic = false; b.turn_off();                                                    // good registers, but one: a ring too small, a bell nowhere
    for (unsigned r : {5u, 9u}) { uint32_t was = peers_read(b.ps.get(), 0, r); peers_write(b.ps.get(), 0, r, r == 5 ? 8u << 8 : 0); peers_write(b.ps.get(), 0, 2, 1);
      EXPECT(peers_read(b.ps.get(), 0, 3) == 2); peers_write(b.ps.get(), 0, 2, 0); peers_write(b.ps.get(), 0, r, was); }
    b.ps->bad_address = 0;
    for (int what = 0; what < 3; what++) {
      b.traffic = false; b.turn_off(); b.new_channels(); uint64_t good = b.h.phys[1];
      b.h.phys[1] = what == 0 ? good + 4096 : what == 1 ? good + (1ull << 40) : 0;
      b.mem.on = true; int before = b.ps->bad_address;
      EXPECT(fnxs_turn_on(&b.h) == -1); EXPECT(b.ps->bad_address == before + 1); b.h.phys[1] = good; b.ps->bad_address = 0;
    }
    b.start(); b.go(); b.check_end();
  } else if (name == "bad-crc" || name == "old-session" || name == "bell-first") {
    int kind = name == "bad-crc" ? PEERS_BAD_CRC : name == "old-session" ? PEERS_OLD_SESSION : PEERS_BELL_FIRST;
    uint64_t before = b.rereads(1);
    arm(b, kind, 200); EXPECT(b.go()); b.check_end(); EXPECT(f.faults == 1); EXPECT(b.rereads(1) > before);        // it is put right: everything arrives
    b.start(); b.go(2000); arm(b, kind, 0); EXPECT(!b.go(~0ull, 900000)); EXPECT(f.faults == 2);                  // never: nothing passes, and error 6
    EXPECT(!b.finished()); EXPECT(b.errors() == 64);
    b.start(); EXPECT(b.go()); b.check_end();                                           // rule 9
  } else if (name == "lost-credit") {                           // one credit does not come back: seen at the end, and by the one who waits
    arm(b, PEERS_LOST_CREDIT, 0); EXPECT(!b.go(~0ull, 100000) && f.faults == 1);
    int missing = 0; for (auto &k : b.channels) { if (k.s == 1 && k.d == 0) missing += k.copies - k.credits; }
    EXPECT(missing == 1); EXPECT(b.errors() == 0);
    b.start(); EXPECT(b.go()); b.check_end();
  } else if (name == "slow") {                                  // a fake that looks once every 20,000 cycles
    b.c.every = 1; b.c.slow = 20000; b.start(); EXPECT(b.go()); b.check_end();
  } else if (name == "off-halfway") {
    for (int i = 0; i < 20 && !b.broken(); i++) { b.start(); b.go(200 + b.rng(4000)); }
    b.start(); EXPECT(b.go()); b.check_end();
  } else if (name == "fake-off") {                              // a fake that turns itself off: it neither sends nor receives, and the others see it
    peers_write(b.ps.get(), 0, 2, 0); fnxs_lot l; uint8_t d[64] = {0};
    EXPECT(peers_send(b.ps.get(), 0, 1, 1, 1, 1, 1, d) == -1 && peers_receive(b.ps.get(), 0, 1, &l) == 0 && peers_read(b.ps.get(), 0, 3) == 2);
    b.traffic = false; for (int i = 0; i < 20000; i++) b.step();
    b.start(); EXPECT(b.go()); b.check_end();
  } else if (name == "refusals") {                              // what a fake does not send
    uint8_t d[64] = {0};
    EXPECT(peers_send(b.ps.get(), 0, 5, 1, 1, 1, 1, d) == -1 && peers_read(b.ps.get(), 0, 4) == 8); peers_write(b.ps.get(), 0, 4, 8);
    EXPECT(peers_send(b.ps.get(), 0, 0, 1, 1, 1, 1, d) == -1 && peers_read(b.ps.get(), 0, 4) == 8); peers_write(b.ps.get(), 0, 4, 8);
    EXPECT(peers_send(b.ps.get(), 0, 1, 1, 1, 1, 256, d) == -1 && peers_read(b.ps.get(), 0, 4) == 16); peers_write(b.ps.get(), 0, 4, 16);
    EXPECT(peers_read(b.ps.get(), 1, 0) == 0xFFFFFFFFu && peers_read(b.ps.get(), 7, 0) == 0xFFFFFFFFu);                  // the real one is not a fake
    uint64_t *bell = (uint64_t *)(void *)(b.h.virt[0] + fnxs_bell_offset(b.h.a)) + 2, good = *bell;           // from fake 2 to fake 0: impossible bells
    *bell = (uint64_t)b.h.session << 48 | (good & 0xFFFFFF000000ull) | ((b.ps->fpga[0].way[2].head + 600) & 0xFFFFFF); fnxs_lot l;
    peers_receive(b.ps.get(), 0, 2, &l); EXPECT(peers_read(b.ps.get(), 0, 4) == 32); peers_write(b.ps.get(), 0, 4, 32);
    // a well-made message in the place of the next one: with a byte wrong, or of one lap of the ring before
    *bell = good; b.traffic = false; peers *s = b.ps.get(); while (peers_receive(s, 0, 2, &l)) {}
    uint32_t pos = b.ps->fpga[0].way[2].head & 511; EXPECT(b.ps->fpga[0].way[2].head == b.ps->fpga[2].way[0].tail && peers_send(s, 2, 0, 7, 7, 7, 1, d) == 1);
    uint8_t *ring = b.h.virt[0] + fnxs_ring_offset(b.h.a, 2), *at = ring + 64 * pos, *lot = ring + 64 * ((pos + 1) & 511), keep[64]; memcpy(keep, at, 64);
    lot[5] ^= 1; EXPECT(peers_receive(s, 0, 2, &l) == 0); lot[5] ^= 1;
    uint32_t lap; memcpy(&lap, at + 4, 4); lap = (lap & 0xFF000000u) | ((lap - 512) & 0xFFFFFF); memcpy(at + 4, &lap, 4); memset(at + 20, 0, 4);
    uint32_t crc = ~fnxs_crc(fnxs_crc(0xFFFFFFFFu, lot, 64), at, 64); memcpy(at + 20, &crc, 4);
    EXPECT(peers_receive(s, 0, 2, &l) == 0); memcpy(at, keep, 64); EXPECT(peers_receive(s, 0, 2, &l) == 1 && l.lot == 7);
    // more credits than one message holds: all of them, in order
    for (uint16_t i = 0; i < 40; i++) EXPECT(peers_give_back(s, 0, 2, (uint16_t)(300 + i)) == 1);
    peers_flush(s, 0); while (peers_receive(s, 2, 0, &l)) {}
    uint16_t c; int n = 0, right = 0; while (peers_take_credit(s, 2, 0, &c)) { n++; right = c == 300 + right ? right + 1 : right; }
    EXPECT(right == 40 && n >= 40);
    // a header with something where the contract wants 0: taken, and counted
    EXPECT(b.ps->fpga[0].odd == 0 && peers_send(s, 2, 0, 9, 7, 7, 1, d) == 1);
    at = ring + 64 * (b.ps->fpga[0].way[2].head & 511); lot = ring + 64 * ((b.ps->fpga[0].way[2].head + 1) & 511); at[24] = 1; memset(at + 20, 0, 4);
    crc = ~fnxs_crc(fnxs_crc(0xFFFFFFFFu, lot, 64), at, 64); memcpy(at + 20, &crc, 4); EXPECT(peers_receive(s, 0, 2, &l) == 1 && l.lot == 9 && b.ps->fpga[0].odd == 1);
    // nothing to send: the bell says all the same how far it has read
    peers_flush(s, 0); EXPECT(peers_send(s, 2, 0, 8, 8, 8, 1, d) == 1 && peers_receive(s, 0, 2, &l) == 1);
    for (int i = 0; i < 9; i++) peers_flush(s, 0);
    uint64_t told; memcpy(&told, b.h.virt[2] + fnxs_bell_offset(b.h.a), 8); EXPECT(((told >> 24) & 0xFFFFFF) == b.ps->fpga[0].way[2].head);
    good = *bell;
    *bell = (uint64_t)b.h.session << 48 | (uint64_t)((b.ps->fpga[0].way[2].tail + 1) & 0xFFFFFF) << 24 | (good & 0xFFFFFF);
    peers_receive(b.ps.get(), 0, 2, &l); EXPECT(peers_read(b.ps.get(), 0, 4) == 32); peers_write(b.ps.get(), 0, 4, 32); *bell = good;
    b.start(); EXPECT(b.go()); b.check_end();
  } else return "no such case";
  return b.why();
}

int main(int argc, char **argv) {
  std::string what = argc > 1 ? argv[1] : "";
  if (what == "case" && argc == 3) { std::string e = run_case(argv[2]); printf("%s %s %s\n", e.empty() ? "ok" : "FAIL", argv[2], e.c_str()); return !e.empty(); }
  if (what != "random" || argc != 4) { fprintf(stderr, "see the top of peers_bench.cpp\n"); return 2; }
  uint64_t first = strtoull(argv[2], nullptr, 10), many = strtoull(argv[3], nullptr, 10), failed = 0, lots = 0, credits = 0, rereads = 0, by_n[9]{};
  for (uint64_t s = first; s < first + many; s++) {
    Conf c = random_conf(s); Bench b(c, s);
    b.start(); if (s % 3 == 0) { b.go(500 + b.rng(6000)); b.start(); }        // one in three is turned off halfway
    if (!b.go() && !b.broken()) b.bad("stands still");
    b.check_end();
    if (b.broken()) { failed++; printf("FAIL seed %lu (n %d, real %d): %s\n", (unsigned long)s, c.n, c.real, b.why().c_str()); }
    lots += b.lots_ok; credits += b.credits_ok; by_n[c.n]++;
    for (int f = 0; f < c.n; f++) rereads += b.rereads(f);
  }
  printf("%lu runs, %lu failed, %lu lots, %lu credits, %lu rereads; runs with 2-8 FPGAs:", (unsigned long)many, (unsigned long)failed, (unsigned long)lots, (unsigned long)credits, (unsigned long)rereads);
  for (int n = 2; n < 9; n++) printf(" %lu", (unsigned long)by_n[n]);
  printf("\n");
  return failed != 0;
}
