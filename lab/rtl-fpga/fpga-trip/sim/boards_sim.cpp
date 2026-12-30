// The boards of trip.c without an F2: the generator of AWS (cl_tst.sv, not changed) in Verilator, one for each FPGA, around one fake memory of the host.
// A write lands SIM_W cycles after it leaves its FPGA and is confirmed after SIM_ACK; a read looks at the memory after SIM_U and its answer is back after
// SIM_D more; a write of the CPU to a register arrives after SIM_C. Each is a list, one number for each FPGA ("150,170"); the last one is repeated.
// SIM_JITTER: up to so many cycles more, at random, on each landing and each answer (answers stay in order, unless SIM_REORDER=1). SIM_PAUSE: so many cycles
// of pause of the host just before 1 start in 100 (SIM_PAUSE_ONE_IN). SIM_SLOW: cycles more for every start after a wait. SIM_FAULT: none | lost (the news never lands)
// | torn (half of the line first, the rest 40 cycles later) | slverr. SIM_TRUTH: a file with the true trip of every news, in ns: from the address of the
// write on the bus of its FPGA to the first answer with the news on the bus of the reader.
#include "../boards.h"
#include "Vcl_tst.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <string>
#include <vector>

namespace {
uint64_t now = 0;
const uint64_t PA = 0x400000000ull;
std::vector<uint8_t> mem(PAGE_BYTES);
std::string fault = "none";
bool reorder = false;
uint64_t one_in = 100, host_pause = 0, slow_start = 0, last_write = 0;
uint64_t jitter = 0, rng = 12345;
FILE *truth = nullptr;
uint64_t dice(uint64_t n) { rng ^= rng << 13; rng ^= rng >> 7; rng ^= rng << 17; return n ? rng % (n + 1) : 0; }

struct Landing { uint64_t when, addr; uint8_t data[64]; uint64_t mask; };
std::deque<Landing> landings;                               // not in order between boards: scanned
struct News { bool open = false; int from = 0; uint64_t left = 0, addr = 0; uint32_t word = 0; } news;

struct Board {
  Vcl_tst *m = nullptr;
  uint64_t W, ACK, U, D, C, last_landing = 0, last_answer = 0;
  struct Aw { uint64_t addr, when; unsigned beats, done; uint32_t id; };
  struct B { uint64_t when; uint32_t id; };
  struct R { uint64_t look, back, addr; unsigned beats, done; uint32_t id; bool looked; std::vector<uint8_t> data; };
  std::deque<Aw> aw; std::deque<B> b; std::deque<R> r;
  struct Reg { uint64_t when; uint32_t off, v; };
  std::deque<Reg> regs; bool busy = false;                  // register accesses, one at a time
  size_t cur = 0; bool open_answer = false;                 // the answer on the bus: the first, or with SIM_REORDER whichever is ready first
  bool reading = false, answered = false; uint32_t answer = 0, read_off = 0;
};
std::vector<Board> boards;

uint64_t list(const char *name, size_t i, uint64_t def) {
  const char *s = getenv(name); if (!s) return def;
  std::string t(s); std::vector<uint64_t> v; size_t p = 0;
  while (true) { size_t q = t.find(',', p); v.push_back(strtoull(t.substr(p, q - p).c_str(), nullptr, 0)); if (q == std::string::npos) break; p = q + 1; }
  return i < v.size() ? v[i] : v.back();
}

void land(uint64_t when, uint64_t addr, const uint8_t *d, uint64_t mask) { Landing l{when, addr, {}, mask}; memcpy(l.data, d, 64); landings.push_back(l); }

void step() {
  for (size_t i = 0; i < landings.size();) {
    if (landings[i].when > now) { i++; continue; }
    Landing &l = landings[i];
    if (l.addr >= PA && l.addr + 64 <= PA + PAGE_BYTES) for (int k = 0; k < 64; k++) if (l.mask >> k & 1) mem[l.addr - PA + k] = l.data[k];
    landings.erase(landings.begin() + i);
  }
  for (size_t n = 0; n < boards.size(); n++) {
    Board &x = boards[n]; Vcl_tst *m = x.m;
    for (auto &q : x.r) {
      if (q.look > now) break;
      if (!q.looked) { q.looked = true; if (q.addr >= PA && q.addr + q.data.size() <= PA + PAGE_BYTES) memcpy(q.data.data(), &mem[q.addr - PA], q.data.size()); }
    }
    m->cfg_wr = 0; m->cfg_rd = 0;
    if (!x.busy) {
      if (!x.regs.empty() && x.regs.front().when <= now) { m->cfg_addr = x.regs.front().off; m->cfg_wdata = x.regs.front().v; m->cfg_wr = 1; x.busy = true; }
      else if (x.regs.empty() && x.reading) { m->cfg_addr = x.read_off; m->cfg_rd = 1; x.busy = true; }
    }
    bool err = fault == "slverr";
    m->awready = 1; m->wready = 1; m->arready = 1; m->buser = 0; m->ruser = 0;
    m->bvalid = !x.b.empty() && x.b.front().when <= now; if (m->bvalid) { m->bid = x.b.front().id; m->bresp = err ? 2 : 0; }
    if (!x.open_answer) { x.cur = 0; if (reorder) for (size_t k = 1; k < x.r.size(); k++) if (x.r[k].back < x.r[x.cur].back) x.cur = k; }
    m->rvalid = !x.r.empty() && x.r[x.cur].back <= now; m->rlast = 0;
    if (m->rvalid) { x.open_answer = true; Board::R &q = x.r[x.cur]; m->rid = q.id; m->rresp = err ? 2 : 0; m->rlast = q.done + 1 == q.beats; memcpy(&m->rdata[0], &q.data[q.done * 64], 64); }
    m->clk = 0; m->eval();
    bool ack = m->tst_cfg_ack && x.busy && !m->cfg_wr && !m->cfg_rd; uint32_t ack_data = m->tst_cfg_rdata;
    if (m->awvalid) {
      x.aw.push_back({m->awaddr, now, (unsigned)m->awlen + 1, 0, (uint32_t)m->awid});
      if (m->awlen == 0 && truth) { news.open = true; news.from = (int)n; news.left = now; news.addr = m->awaddr; }
    }
    if (m->wvalid && !x.aw.empty()) {
      Board::Aw &q = x.aw.front(); uint8_t d[64]; memcpy(d, &m->wdata[0], 64);
      uint64_t when = now + x.W + dice(jitter); if (when < x.last_landing) when = x.last_landing;
      x.last_landing = when;
      if (q.beats == 1 && fault == "torn") { land(when, q.addr, d, 0xffffffffull); land(when + 40, q.addr, d, 0xffffffff00000000ull); }
      else if (!(q.beats == 1 && fault == "lost")) land(when, q.addr + (uint64_t)q.done * 64, d, ~0ull);
      if (news.open && q.beats == 1) memcpy(&news.word, d, 4);
      if (++q.done == q.beats) { x.b.push_back({now + x.ACK, q.id}); x.aw.pop_front(); }
    }
    if (m->arvalid) {
      Board::R q{now + x.U, 0, m->araddr, (unsigned)m->arlen + 1, 0, (uint32_t)m->arid, false, {}};
      q.data.assign((size_t)q.beats * 64, 0);
      q.back = q.look + x.D + dice(jitter); if (!reorder && q.back < x.last_answer + 1) q.back = x.last_answer + 1;
      x.last_answer = q.back + q.beats - 1; x.r.push_back(std::move(q));
    }
    if (m->bvalid && m->bready) x.b.pop_front();
    if (m->rvalid && m->rready) {
      Board::R &q = x.r[x.cur];
      if (news.open && truth && q.addr == news.addr && !memcmp(q.data.data(), &news.word, 4)) { fprintf(truth, "%d %zu %lu\n", news.from, n, (unsigned long)(now - news.left) * 4); news.open = false; }
      if (++q.done == q.beats) { x.r.erase(x.r.begin() + (long)x.cur); x.open_answer = false; }
    }
    m->clk = 1; m->eval();
    if (ack) { if (!x.regs.empty()) x.regs.pop_front(); else { x.answer = ack_data; x.answered = true; x.reading = false; } x.busy = false; }
  }
  now++;
}
void steps(uint64_t n) { while (n--) step(); }
}  // namespace

extern "C" {
int bd_open(int n) {
  if (getenv("SIM_FAULT")) fault = getenv("SIM_FAULT");
  jitter = list("SIM_JITTER", 0, 0); reorder = list("SIM_REORDER", 0, 0); host_pause = list("SIM_PAUSE", 0, 0); one_in = list("SIM_PAUSE_ONE_IN", 0, 100); slow_start = list("SIM_SLOW", 0, 0);
  if (getenv("SIM_TRUTH")) truth = fopen(getenv("SIM_TRUTH"), "w");
  boards.resize((size_t)n);
  for (size_t i = 0; i < boards.size(); i++) {
    Board &x = boards[i];
    x.W = list("SIM_W", i, 140); x.ACK = list("SIM_ACK", i, 50); x.U = list("SIM_U", i, 140); x.D = list("SIM_D", i, 140); x.C = list("SIM_C", i, 100);
    x.m = new Vcl_tst; x.m->rst_n = 0; x.m->cfg_wr = x.m->cfg_rd = 0;
  }
  steps(20); for (auto &x : boards) x.m->rst_n = 1; steps(20);
  return 0;
}
void bd_close(void) { for (auto &x : boards) { x.m->final(); delete x.m; } boards.clear(); if (truth) fclose(truth); }
const char *bd_name(void) { return "simulated"; }
int bd_write(int b, uint32_t off, uint32_t v) {
  if (host_pause && off == 0x08 && v && dice(one_in - 1) == 0) steps(host_pause);
  if (slow_start && off == 0x08 && v && now - last_write > 100) steps(slow_start);
  last_write = now;
  boards[b].regs.push_back({now + boards[b].C, off, v}); steps(2); return 0;
}
int bd_read(int b, uint32_t off, uint32_t *v) {
  Board &x = boards[b]; steps(x.C); x.read_off = off; x.answered = false; x.reading = true;
  for (int i = 0; i < 100000; i++) { step(); if (x.answered) { steps(x.C); *v = x.answer; return 0; } }
  return 1;
}
int bd_page(volatile uint8_t **va, uint64_t *pa) { *va = mem.data(); *pa = PA; return 0; }
void bd_flush(volatile void *) {}
double bd_ns(void) { return (double)now * 4.0; }
void bd_push(void) {}
void bd_pause(void) { steps(5); }
}
