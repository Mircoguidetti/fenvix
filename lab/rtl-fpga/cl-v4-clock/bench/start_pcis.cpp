// `avvio` (the start of the machine) and register 0x30 asked through OCL while PCIS writes are under way, on two clocks (start_pcis.sv).
//   start_pcis SEED CASES
// CL.md rule 10: a start with a PCIS write taken and not finished must not leave, and turns on bit 2 of 0x08. With the crossing the write may
// still be on the 250 MHz side, where the bridge does not see it. Each case: 0 to 5 writes in a row, of 1 to 12 beats, and one OCL write at any moment.
// Judged only from what the shell and the machine see:
//   - a start that reaches the machine finds there every word of the writes the shell had shown before asking for it;
//   - with a write open from before the request to after its answer, the start does not leave, and bit 2 is on; for 0x30, bit 4 is on;
//   - with no write open in all that time the start leaves, and 0x08 stays 0; always: either it leaves or bit 2 is on, never both.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <deque>
#include <random>
#include <vector>
#include "Vstart_pcis.h"
#include "verilated.h"
typedef uint64_t u64;
typedef uint32_t u32;

int main(int argc, char **argv) {
  if (argc != 3) return 2;
  const u64 seed = strtoull(argv[1], 0, 10), cases = strtoull(argv[2], 0, 10);
  VerilatedContext ctx; ctx.fatalOnError(false); ctx.randReset(2); ctx.randSeed(int(seed) + 1);
  Vstart_pcis d(&ctx);
  std::mt19937_64 g(seed);
  auto rnd = [&](u64 n) { return g() % n; };
  u64 now = 0, next_c = 1, cycle = 0, n_case = 0; double pc = 5000;
  u64 words = 0, starts = 0, words_at_start = 0;                      // what the machine has been asked
  auto cores = [&](u64 until) {
    for (; next_c <= until; next_c += u64(pc * (0.99 + 0.02 * double(rnd(1000)) / 1000))) {
      ctx.time(next_c);
      d.eval();
      if (d.h_req && d.h_we) { if (!(d.h_addr >> 31)) words++; else if ((d.h_addr & 15) == 1) { starts++; words_at_start = words; } }
      d.clk_c = 1; d.eval(); d.clk_c = 0; d.eval();
    }
  };
  auto rise = [&] { now += 4000; cycle++; cores(now); ctx.time(now); d.clk_f = 1; d.eval(); };          // then the outputs of before are gone: look first
  d.clk_f = d.clk_c = 0; d.rst_f_n = 0; d.locked = 1; d.ocl_awvalid = d.ocl_wvalid = d.ocl_arvalid = d.awvalid = d.wvalid = 0; d.ocl_bready = d.ocl_rready = d.bready = 1; d.eval();
  for (int i = 0; i < 10; i++) { rise(); d.clk_f = 0; d.eval(); }
  d.rst_f_n = 1;
  // one OCL access with nothing else on
  auto ocl = [&](u32 a, bool we, u32 v) {
    d.ocl_awaddr = d.ocl_araddr = a; d.ocl_wdata = v; d.ocl_awvalid = d.ocl_wvalid = we; d.ocl_arvalid = !we; d.ocl_bready = d.ocl_rready = 1;
    for (int i = 0; i < 5000; i++) {
      d.eval();
      const bool aw = d.ocl_awvalid && d.ocl_awready, w = d.ocl_wvalid && d.ocl_wready, ar = d.ocl_arvalid && d.ocl_arready, end = we ? d.ocl_bvalid : d.ocl_rvalid;
      const u32 r = d.ocl_rdata;
      rise(); if (aw) d.ocl_awvalid = 0; if (w) d.ocl_wvalid = 0; if (ar) d.ocl_arvalid = 0; d.clk_f = 0; d.eval();
      if (end) return r;
    }
    printf("ERROR at case %lu: the OCL is stuck\n", n_case); exit(1);
  };
  for (int i = 0; ocl(0x34, false, 0) != (2000u << 16 | 1); i++) if (i > 200) { puts("ERROR at case 0: the cores never come up"); return 1; }
  u64 left = 0, refused = 0, resets = 0, warned = 0, must_no = 0, must_yes = 0, by_writes[6] = {}, waiting = 0;
  std::vector<char> moments(400);
  for (n_case = 0; n_case < cases; n_case++) {
    pc = rnd(5) == 0 ? 4000 : 4000 + rnd(1883);
    const int kind = rnd(5);                                            // 0-1 direct start, 2-3 indirect, 4 reset of the cores
    const int writes = rnd(6); int max_beats = 1 + rnd(12); const int slow_w = rnd(3) ? 100 : 20, slow_b = rnd(3) ? 100 : 10, gap = rnd(3) ? 0 : 1 + rnd(20);
    ocl(0x10, true, 0x80000001u);
    words = starts = 0;
    std::vector<int> beats; std::vector<u64> shown, ended; for (int i = 0; i < writes; i++) beats.push_back(1 + rnd(max_beats)); ended.assign(writes, ~0ull);
    int aw_i = 0, w_i = 0, b_i = 0, beat = 0, wait_aw = 0; u64 begin = cycle; const u64 ask_at = begin + (writes ? rnd(rnd(2) ? 40 : 400) : rnd(5));
    u64 asked = 0, answered = 0; bool ocl_on = false;
    while (!answered || b_i < writes) {
      if (cycle - begin > 20000) { printf("ERROR at case %lu: stuck, %d of %d writes\n", n_case, b_i, writes); return 1; }
      if (aw_i < writes && !d.awvalid && wait_aw-- <= 0) { d.awvalid = 1; d.awaddr = u64(rnd(1 << 10)) << 6; d.awlen = beats[aw_i] - 1; shown.push_back(cycle); }
      if (w_i < aw_i + (int)d.awvalid && !d.wvalid && rnd(100) < (u64)slow_w) { d.wvalid = 1; d.wlast = beat == beats[w_i] - 1; }
      if (cycle >= ask_at && !ocl_on) {
        ocl_on = true; asked = cycle; d.ocl_awvalid = d.ocl_wvalid = 1;
        d.ocl_awaddr = kind < 2 ? 0x44 : kind < 4 ? 0x1C : 0x30; d.ocl_wdata = 1;
        if (writes) moments[std::min<u64>(cycle - begin, 399)] = 1;
        if (d.awvalid && aw_i > b_i) waiting++;
      }
      d.bready = rnd(100) < (u64)slow_b; d.eval();
      const bool aw = d.awvalid && d.awready, w = d.wvalid && d.wready, b = d.bvalid && d.bready, oaw = d.ocl_awvalid && d.ocl_awready, ow = d.ocl_wvalid && d.ocl_wready, ob = d.ocl_bvalid && ocl_on && !answered;
      rise();
      if (aw) { d.awvalid = 0; aw_i++; wait_aw = gap; }
      if (w) { d.wvalid = 0; if (++beat == beats[w_i]) { w_i++; beat = 0; } }
      if (b) ended[b_i++] = cycle - 1;
      if (oaw) d.ocl_awvalid = 0;
      if (ow) d.ocl_wvalid = 0;
      if (ob) answered = cycle - 1;
      d.clk_f = 0; d.eval();
    }
    const u32 err = ocl(0x08, false, 0);
    bool through = false, none = true; u64 before = 0, all = 0;
    for (int i = 0; i < writes; i++) {
      all += 8 * beats[i];
      if (shown[i] < asked) before += 8 * beats[i];
      if (shown[i] < asked && ended[i] > answered) through = true;
      if (shown[i] <= answered && ended[i] >= asked) none = false;
    }
    #define BAD(...) do { printf("ERROR at case %lu (%d writes, core period %.0f ps, asked %lu cycles after the first): ", n_case, writes, pc, asked - begin); printf(__VA_ARGS__); puts(""); return 1; } while (0)
    if (d.bready = 1, words != all && kind != 4) BAD("%lu words of %lu at the machine", words, all);
    if (kind == 4) {
      resets++; warned += err >> 4 & 1;
      if (through && !(err & 0x10)) BAD("cores in reset with a PCIS write open, and bit 4 is off");
      if (none && err) BAD("cores in reset with nothing open, and 0x08 reads %#x", err);
      if (err & ~0x10u) BAD("0x08 reads %#x", err);
      ocl(0x30, true, 0); if (ocl(0x30, false, 0)) BAD("0x30 does not go back to 0");
    } else {
      if (starts > 1 || starts + (err >> 2 & 1) != 1) BAD("%lu starts at the machine, 0x08 reads %#x", starts, err);
      if (err & ~0x04u) BAD("0x08 reads %#x", err);
      if (starts && words_at_start < before) BAD("the start leaves before %lu words the shell had sent first", before - words_at_start);
      if (through && starts) BAD("the start leaves with a PCIS write open");
      if (none && !starts) BAD("refused with no write open");
      left += starts; refused += !starts; must_no += through; must_yes += none; by_writes[writes] += !starts;
    }
    ocl(0x08, true, 0x1F);
  }
  u64 seen = 0; for (char m : moments) seen += m;
  if (ctx.gotError()) { puts("ERROR at the end: an $error of the circuit"); return 1; }
  if (cases >= 5000 && (seen < 350 || must_no < cases / 20 || must_yes < cases / 20 || !warned || waiting < cases / 50)) { printf("ERROR at the end: too little was tried: %lu %lu %lu %lu %lu\n", seen, must_no, must_yes, warned, waiting); return 1; }
  printf("%lu cases, %lu cycles: %lu starts left, %lu refused (with 1-5 writes: %lu %lu %lu %lu %lu), %lu of them had to be; %lu resets of the cores, %lu with a warning; asked at %lu of the first 400 cycles, %lu times with a write still waiting at the port\n",
         cases, cycle, left, refused, by_writes[1], by_writes[2], by_writes[3], by_writes[4], by_writes[5], must_no, resets, warned, seen, waiting);
}
