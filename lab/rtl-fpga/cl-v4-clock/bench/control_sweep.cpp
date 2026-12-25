// The clock of the cores lost at every cycle around a reset of the shell: all the cases, not some at random.   control_sweep PART PARTS
// Every combination of: reset of 1, 2, 3, 5, 9 or 20 cycles; clock lost from 12 cycles before it begins to 200 after it ends (the start takes less);
// the clock stops with `locked`, 300 cycles later, or 40 before; four core clocks. Arrivals a cycle early or late, as in the other benches.
// The generator is the one of the guides: it comes back only after a reset of its own. What must be true, in every case:
//   - the queues open, and stay open: a clock that can come back is never left off;
//     (told as lost, the generator stays in reset until the shell resets);
//   - `lost` is said if and only if the queues were open, after the last reset of the shell, when the clock went away. One exception, counted apart:
//     the clock that goes away in the last 4 cycles before they open. `locked` takes as long to get to the 250 side, so they open, and then it is lost;
//   - the core side is never out of reset for the 250 side when it has not been in it for 64 cycles; every reset of the generator is 8 cycles long.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include "Vcontrol_sweep.h"
#include "verilated.h"

int main(int argc, char **argv) {
  if (argc != 3) return 2;
  const int part = atoi(argv[1]), parts = atoi(argv[2]);
  VerilatedContext ctx; ctx.randReset(2); ctx.randSeed(part + 1);
  Vcontrol_sweep d(&ctx);
  long cases = 0, again = 0, told = 0, early = 0, cycles = 0; int bad = 0, number = 0;
  for (int pc : {4000, 4444, 5000, 5882}) for (int length : {1, 2, 3, 5, 9, 20}) for (int stop : {0, 300, -40}) for (int at = -12; at <= length + 200; at++) {
    if (number++ % parts != part) continue;
    cases++;
    const char *wrong = nullptr;
    uint64_t f = 4000, c = f + 1 + number * 7919 % pc;
    long t = 0, before = again, lock_at = -1, stop_at = -1, fall_at = -1, good_at = -1, reset_at = -1, open_at = -1;      // in cycles of the 250 side; `reset_at`: when the shell resets
    int pulse = 0, low = 1000; bool runs = true, was_lost = false, opened = false, open_then = false, fell = false;
    d.rst_f = 1; d.locked = 1; d.clk_f = d.clk_c = 0; d.eval();
    for (; t < 6000 && !wrong; ) {
      if (runs && c < f) {
        ctx.time(c); d.clk_c = 1; d.eval(); d.clk_c = 0; d.eval(); c += pc;
        if (d.rst_c) low++; else { if (low && low < 64) wrong = "a short reset of the cores"; low = 0; }
        continue;
      }
      ctx.time(f); d.clk_f = 1; d.eval(); d.clk_f = 0; f += 4000; t++; cycles++;
      if (t == 5) d.rst_f = 0;
      if (reset_at < 0 && d.open && t > 10) { reset_at = t + 60; fall_at = reset_at + at; stop_at = fall_at + stop; }
      if (reset_at >= 0) {
        d.rst_f = t >= reset_at && t < reset_at + length;
        if (t == fall_at) { d.locked = 0; fell = true; open_then = d.open && t < reset_at; if (t >= reset_at + length) open_then = d.open; }
        if (t == stop_at) runs = false;
        if (t == reset_at) opened = false;
      }
      // the generator
      if (d.mmcm_rst) { pulse++; if (fell || stop_at < t) { d.locked = 0; lock_at = t + 100; if (stop_at > t) stop_at = -1; } }
      else { if (pulse && pulse < 8) wrong = "a reset of the generator of less than 8 cycles"; pulse = 0; if (lock_at >= 0 && t >= lock_at) { d.locked = 1; lock_at = -1; again++; if (!runs) { runs = true; c = f + 1; } } }
      d.eval();
      if (d.open && t >= reset_at + length && !opened) { opened = true; open_at = t; }
      if (reset_at >= 0 && t > reset_at + length + 1) {
        if (d.lost && !opened) wrong = "told as lost, and the queues had not opened: nobody would start the clock again";
        was_lost |= d.lost;
      }
      if (d.open && good_at < 0 && fell && t > fall_at + 8 && t > reset_at + length) good_at = t;
      if (good_at >= 0 && !d.open) wrong = "the queues close again";
    }
    // the clock went away with the queues open after the reset: that is lost, and stays so; in every other case they are open at the end
    const bool after = fall_at >= reset_at + length && open_then;
    const bool just_before = was_lost && opened && !after && fall_at < open_at && fall_at >= open_at - 4;
    early += just_before;
    if (!wrong && after != was_lost && !just_before) wrong = after ? "lost with the queues open, and not told" : "told as lost";
    if (!wrong && !was_lost && !d.open) wrong = "the queues never open";
    if (!wrong && !was_lost && again == before) wrong = "the generator never started again";
    told += was_lost;
    if (wrong && bad++ < 5) printf("case %d, reset of %d cycles, clock lost %d after its beginning, stopped %d later, core period %d ps: %s\n", number, length, at, stop, pc, wrong);
  }
  printf("control_sweep part %d of %d: %ld cases, %ld cycles; generator started again %ld times, told as lost %ld times, of which %ld with the clock gone in the 4 cycles before the queues opened; wrong %d\n", part, parts, cases, cycles, again, told, early, bad);
  return bad || !again || !told;
}
