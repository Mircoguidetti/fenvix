// exchange_skid alone: nothing lost, order kept, stable while it waits, one beat per cycle, s_ready high out of reset.
//   skid_bench <first seed> <how many>
#include "Vexchange_skid.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <deque>
#include <random>
double sc_time_stamp() { return 0; }
int main(int argc, char **argv) {
  if (argc != 3) return 2;
  uint64_t first = strtoull(argv[1], nullptr, 0), n = strtoull(argv[2], nullptr, 0), bad = 0, beats = 0;
  for (uint64_t s = first; s < first + n; s++) {
    std::mt19937_64 g(s); Verilated::randReset(2); Verilated::randSeed((int)s + 1);
    Vexchange_skid x; std::deque<uint16_t> q; const char *why = nullptr; bool held = false; uint16_t was = 0; uint64_t in = 0, out = 0;
    unsigned give = 1 + g() % 8, take = 1 + g() % 8; bool full_speed = s % 8 == 0; if (full_speed) give = take = 8;
    x.rst = 1; x.s_valid = 0; x.m_ready = 0;
    for (int i = 0; i < 3; i++) { x.clk = 0; x.eval(); x.clk = 1; x.eval(); }
    x.rst = 0; x.clk = 0; x.eval();
    if (!x.s_ready || x.m_valid) why = "state after reset";
    for (int c = 0; c < 5000 && !why; c++) {
      if (!x.s_valid && g() % 8 < give) { x.s_valid = 1; x.s_data = (uint16_t)g(); }
      bool r0 = x.s_ready; x.m_ready = g() % 8 < take; x.clk = 0; x.eval();
      if (x.s_ready != r0) why = "s_ready depends on m_ready in the same cycle";
      if (held && (!x.m_valid || x.m_data != was)) why = "the output changes while it waits";
      held = x.m_valid && !x.m_ready; was = x.m_data;
      bool a = x.s_valid && x.s_ready;
      if (x.m_valid && x.m_ready) { if (q.empty() || q.front() != x.m_data) { why = "a beat lost, doubled or out of order"; break; } q.pop_front(); out++; }
      if (a) { q.push_back(x.s_data); in++; }
      if (q.size() > 2) why = "more than two places";
      if (full_speed && c > 0 && !(x.m_valid && x.m_ready)) why = "a hole at full speed";
      if (full_speed && !x.s_ready) why = "s_ready drops although m_ready never does";
      x.clk = 1; x.eval();
      if (a) x.s_valid = 0;
    }
    for (int c = 0; c < 5 && !why; c++) { x.s_valid = 0; x.m_ready = 1; x.clk = 0; x.eval(); if (x.m_valid) { if (q.empty() || q.front() != x.m_data) { why = "wrong last beats"; break; } q.pop_front(); } x.clk = 1; x.eval(); }
    if (!why && !q.empty()) why = "beats never came out";
    if (why) { bad++; printf("FAIL skid %lu: %s\n", (unsigned long)s, why); }
    beats += in; x.final();
  }
  printf("skid: %lu runs, %lu failed, %lu beats\n", (unsigned long)n, (unsigned long)bad, (unsigned long)beats);
  return bad != 0;
}
