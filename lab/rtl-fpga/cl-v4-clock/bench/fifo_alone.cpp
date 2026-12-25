// The queue by itself against a counter: rows are numbered, so one lost, doubled or out of order is the wrong number.
//   fifo_alone SEED CYCLES     CYCLES: edges of the faster clock, over many cases. Every case: periods from 1 to 20 ns, random phase, every edge up
//   to 3 % early or late, each side fast, slow or in bursts; now and then both sides are cleared and start again.
// Prints how often the queues were full and empty: a run in which they never were is a failure.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <random>
#include "Vfifo_alone.h"
#include "verilated.h"

int main(int argc, char **argv) {
  uint64_t seed = strtoull(argv[1], 0, 10), want = strtoull(argv[2], 0, 10), done = 0, cases = 0, bad = 0;
  VerilatedContext ctx;
  ctx.randReset(2); ctx.randSeed(int(seed * 7919 % 2000000011) + 1);
  Vfifo_alone d(&ctx);
  std::mt19937_64 g(seed);
  auto rnd = [&](uint64_t n) { return g() % n; };
  uint64_t t = 0, full[2] = {}, empty[2] = {}, moved[2] = {}, clears = 0, wrapped = 0;
  while (done < want && !bad) {
    cases++;
    int64_t pw = 1000 + rnd(19000), pr = rnd(4) == 0 ? pw : 1000 + rnd(19000);   // equal periods too, with any phase
    if (rnd(3) == 0) { pw = 4000; pr = 4000 + rnd(1900); if (rnd(2)) std::swap(pw, pr); }  // the ones of the circuit
    uint64_t nw = t + 1 + rnd(pw), nr = t + 1 + rnd(pr);
    int kw = rnd(4), kr = rnd(4), sw = 1, sr = 1;                                 // 0 always, 1 half, 2 rare, 3 bursts
    auto wants = [&](int kind, int &state) {
      if (kind == 3) { if (rnd(200) == 0) state = !state; return state != 0; }
      return kind == 0 || rnd(kind == 1 ? 2 : 12) == 0;
    };
    // clear both sides, as fnxk_control does: first close, then clear, and let everything settle
    clears++;
    d.a_wv = d.b_wv = 0; d.r_open = 0; d.w_clr = d.r_clr = 1; d.w_clk = d.r_clk = 0; d.eval();
    uint64_t sent[2] = {rnd(1u << 31), rnd(65536)}, got[2] = {sent[0], sent[1]}, start[2] = {sent[0], sent[1]};
    int settle_w = 8, settle_r = 8;
    for (uint64_t n = 2000 + rnd(60000), i = 0; i < n && !bad; i++) {
      bool w = nw <= nr;                                                          // same instant: one after the other, the jitter covers both orders
      t = w ? nw : nr;
      ctx.time(t);
      if (w) {
        bool aw = d.a_wv && d.a_wr && !d.w_clr, bw = d.b_wv && d.b_wr && !d.w_clr;
        full[0] += !d.a_wr; full[1] += !d.b_wr;
        d.w_clk = 1; d.eval(); d.w_clk = 0;
        if (aw) sent[0]++;
        if (bw) sent[1]++;
        if (settle_w && --settle_w == 0) d.w_clr = 0;
        bool go = !settle_w && !settle_r;
        if (!d.a_wv || aw) d.a_wv = go && wants(kw, sw);
        if (!d.b_wv || bw) d.b_wv = go && wants(kw, sw);
        d.a_wd = uint32_t(sent[0]) * 2654435761u; d.b_wd = uint16_t(sent[1] * 40503u);
        d.eval();
        nw = t + pw + int64_t(rnd(pw * 6 / 100 + 1)) - pw * 3 / 100;
        done += pw <= pr;
      } else {
        bool on = !d.r_clr;
        if (on && d.a_rv && d.a_rr) { if (d.a_rd != uint32_t(got[0]) * 2654435761u || got[0] == sent[0]) { bad++; printf("queue of 32: row %lu wrong (periods %ld and %ld ps, case %lu)\n", got[0] - start[0], pw, pr, cases); } got[0]++; }
        if (on && d.b_rv && d.b_rr) { if (d.b_rd != uint16_t(got[1] * 40503u) || got[1] == sent[1]) { bad++; printf("queue of 512: row %lu wrong (periods %ld and %ld ps, case %lu)\n", got[1] - start[1], pw, pr, cases); } got[1]++; }
        empty[0] += on && !d.a_rv; empty[1] += on && !d.b_rv;
        d.r_clk = 1; d.eval(); d.r_clk = 0;
        if (settle_r && !settle_w && --settle_r == 0) { d.r_clr = 0; d.r_open = 1; }
        d.a_rr = wants(kr, sr); d.b_rr = wants(kr, sr);
        d.eval();
        nr = t + pr + int64_t(rnd(pr * 6 / 100 + 1)) - pr * 3 / 100;
        done += pr < pw;
      }
    }
    // everything written must come out
    d.a_wv = d.b_wv = 0; d.a_rr = d.b_rr = 1; d.eval();
    for (int reads = 0; reads < 600 && !bad;) {
      bool w = nw <= nr; t = w ? nw : nr; ctx.time(t);
      if (w) { d.w_clk = 1; d.eval(); d.w_clk = 0; d.eval(); nw = t + pw; }
      else {
        reads++;
        if (d.a_rv) { bad += d.a_rd != uint32_t(got[0]) * 2654435761u; got[0]++; }
        if (d.b_rv) { bad += d.b_rd != uint16_t(got[1] * 40503u); got[1]++; }
        d.r_clk = 1; d.eval(); d.r_clk = 0; d.eval(); nr = t + pr;
      }
    }
    if (got[0] != sent[0] || got[1] != sent[1]) { bad++; printf("rows not come out: %ld of the queue of 32, %ld of the one of 512 (case %lu)\n", long(sent[0] - got[0]), long(sent[1] - got[1]), cases); }
    for (int q = 0; q < 2; q++) { moved[q] += got[q] - start[q]; wrapped += got[q] - start[q] > (q ? 1024u : 64u); }
  }
  printf("fifo_alone seed %lu: %lu cycles of the faster clock, %lu cases, rows %lu and %lu, full %lu and %lu, empty %lu and %lu, wrong %lu\n",
         seed, done, cases, moved[0], moved[1], full[0], full[1], empty[0], empty[1], bad);
  if (!full[0] || !full[1] || !empty[0] || !empty[1] || !wrapped) { printf("the run did not fill or empty the queues\n"); return 1; }
  return bad != 0;
}
