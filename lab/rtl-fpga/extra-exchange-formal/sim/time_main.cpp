// Runs send_tb or recv_tb (time_tb.sv) many times, every time a new model from the reset with random values in what has no reset.
// Usage: Vtime SEED RUNS CYCLES. A broken assert or assume stops it.
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <memory>
#include "verilated.h"
#include TOP_H
int main(int, char** argv) {
  const long seed = std::atol(argv[1]), runs = std::atol(argv[2]), cycles = std::atol(argv[3]);
  VerilatedContext ctx;
  ctx.randReset(2);
  ctx.randSeed(int(seed));
  long hard = 0;
  unsigned last = 0;
  for (long r = 0; r < runs; r++) {
    auto t = std::make_unique<TOP>(&ctx);
    for (long c = 0; c < cycles; c++) {
      t->clk = 0; t->eval();
      t->clk = 1; t->eval();
    }
    hard += t->hard;
    last = std::max(last, unsigned(t->last));
    t->final();
  }
  std::printf("%ld runs, %ld of the hardest kind, the slowest finished at cycle %u\n", runs, hard, last);
}
