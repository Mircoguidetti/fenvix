// How long the exchange lasts, with the latencies and rates MEASURED in 3a on one FPGA (k = 1, extra = 0), or with those ESTIMATED for 8 FPGAs
// together and the other socket (k = 1.5, extra = 101 cycles = 404 ns, conto/otto.py). A write is seen after 55 cycles: write and read back
// 343 cycles minus the read of one line 288 (corsa-21-12.txt).  bench duration <k> <extra> <file with 8 x 8 numbers of 16-bit words> <laps>
static Conf duration_conf(int n, double k, int extra) {
  Conf c; c.n = n; c.a = 11; c.gaps = 0; c.credit_delay = 0; c.to_self = 0; c.max_channels = 1; c.lots = 0;
  c.t.measured = true; c.t.k = k; c.t.extra = extra; c.t.v0 = c.t.v1 = (uint32_t)(55 * k) + extra; c.t.lw0 = c.t.lw1 = (uint32_t)(52 * k) + extra;
  c.t.ready = 8; c.t.mix = false; c.t.rate_r = 0.79 / k; c.t.rate_w = 0.894 / k;
  return c;
}
struct Lap { double total, since_last, first; bool good; std::string why; };
// one channel for every {from, to, lines}, with `copies` lots; then turn on
static void only_these(Run &k, const std::vector<std::array<int, 3>> &lots, int copies) {
  k.turn_off(); k.new_channels(); k.channels.clear();
  for (int i = 0; i < 9; i++) { k.arrival[i].clear(); k.departure[i].clear(); }
  for (auto &l : lots) {
    uint16_t num = (uint16_t)k.channels.size();
    k.arrival[l[1]][num] = k.departure[l[0]][num] = (int)num; k.channels.push_back({l[0], l[1], num, num, std::min(copies, 4), std::min(copies, 4), copies, l[2]});
  }
  k.turn_on();
}
static Lap one_lap(const Conf &c, uint64_t seed, const std::vector<std::array<int, 3>> &lots, int copies = 1) {
  Run k(c, seed); only_these(k, lots, copies);
  for (uint64_t i = 0, z = 1000 + k.rng(200); i < z; i++) k.step();       // polls already queued, at a random phase
  k.traffic = true; k.go(); k.check_end();
  return {(double)(k.last_rx - k.first_tx), (double)(k.last_rx - k.last_tx), (double)(int64_t)(k.first_rx - k.last_tx), !k.broken(), k.why()};
}
static int duration(double k, int extra, const char *file, int laps) {
  int bad = 0;
  auto row = [&](const char *what, int n, const std::vector<std::array<int, 3>> &l, int copies, double lines_per_fpga) {
    double a0 = 1e9, a1 = 0, as = 0, u0 = 1e9, u1 = 0, p0 = 1e9, p1 = 0;
    for (int s = 1; s <= laps; s++) {
      Lap g = one_lap(duration_conf(n, k, extra), s, l, copies);
      if (!g.good) { bad++; printf("FAIL %s: %s\n", what, g.why.c_str()); }
      a0 = std::min(a0, g.total); a1 = std::max(a1, g.total); as += g.total; u0 = std::min(u0, g.since_last); u1 = std::max(u1, g.since_last);
      p0 = std::min(p0, g.first); p1 = std::max(p1, g.first);
    }
    printf("%-34s total %5.0f-%5.0f (mean %5.0f)", what, a0, a1, as / laps);
    if (lines_per_fpga == 0) printf("  from the last line out: first one in %5.0f-%5.0f, last %5.0f-%5.0f", p0, p1, u0, u1);
    if (lines_per_fpga > 0) printf("  lines per cycle and per FPGA %.3f", lines_per_fpga / (as / laps));
    printf("\n"); fflush(stdout);
  };
  printf("k %.2f, extra %d cycles, %d laps\n", k, extra, laps);
  for (int n : {1, 8, 20, 64, 255}) row(("one lot of " + std::to_string(n) + " lines").c_str(), 2, {{0, 1, n}}, 1, 0);
  FILE *f = fopen(file, "r"); if (!f) return 2;
  std::vector<std::array<int, 3>> l; int w;
  for (int s = 0; s < 8; s++) for (int d = 0; d < 8; d++) { if (fscanf(f, "%d", &w) != 1) return 2; if (w) l.push_back({s, d, (w + 31) / 32}); }
  fclose(f);
  row("8 FPGAs, one cycle of the program", 8, l, 1, 0);
  std::vector<std::array<int, 3>> t; for (int s = 0; s < 8; s++) for (int d = 0; d < 8; d++) for (int j = 0; j < 4 && s != d; j++) t.push_back({s, d, 20});    // 4 lots per pair, 4 copies: the credits are not the limit
  if (laps > 3) laps = 3;
  row("rate: 8 FPGAs, 7 x 80 lots of 20", 8, t, 20, 7 * 80 * 20);
  return bad != 0;
}
