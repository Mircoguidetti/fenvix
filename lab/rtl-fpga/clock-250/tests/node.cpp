#include "Vnode.h"
#include "verilated.h"
#include <cstdio>
#include <cstdint>
#include <cstdlib>
// Each of the three inputs sees all the 2,048 numbers of a core, with each of the 8 ways to be valid or not, 6 times beside other numbers and other data
int main(int argc, char **argv) {
  Vnode t;
  uint64_t s = 1, bad = 0, cycles = 0, seen[3] = {0, 0, 0};
  auto rnd = [&] { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s; };
  auto tick = [&] { t.eval(); bad += t.bad; for (int k = 0; k < 3; k++) seen[k] += t.arrived >> k & 1; t.clk = 1; t.eval(); t.clk = 0; t.eval(); cycles++; };
  t.clk = 0; t.attivo = 0;
  for (int turn = 0; turn < 6; turn++) {
    int p = rnd() % 2048, q = rnd() % 2048;
    for (int v = 0; v < 8; v++) for (int d = 0; d < 2048; d++) {
      t.attivo = rnd() % 16 != 0;
      t.v = v; t.l_dst = d; t.ix_dst = turn == 0 ? d : (d * 5 + p) & 2047; t.iy_dst = turn == 0 ? d : (d * 9 + q) & 2047;
      t.l = rnd() & 0xFFFFFF; t.ix = rnd() & 0xFFFFFF; t.iy = rnd() & 0xFFFFFF;
      tick();
      if (cycles == 1) bad = 0;                                       // before the first clock the registers have no value
    }
  }
  printf("%llu cycles, %llu different; with a message that goes on in x %llu, in y %llu, that arrives %llu\n", (unsigned long long)cycles, (unsigned long long)bad, (unsigned long long)seen[0],
         (unsigned long long)seen[1], (unsigned long long)seen[2]);
  return bad != 0 || (atoi(argv[1]) > 1 && !seen[0]) || !seen[1] || !seen[2];
}
