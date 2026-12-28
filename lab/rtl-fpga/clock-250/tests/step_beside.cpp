// The two steps of step_beside.py side by side: the machine around them is made here, at random. rc 1 at the first cycle in which an output is different.
#include "Vtop.h"
#include "Vtop___024root.h"
#include "Vtop__Dpi.h"
#include "verilated.h"
#include "svdpi.h"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <random>
#include <vector>
#include "show.h"
typedef unsigned long long u64;
static Vtop *d;
static std::mt19937 g;
static u64 cycles, starts, ends, broken, chaos_runs, periods, stops, agenda[6];
static unsigned R(unsigned n) { return g() % n; }
#define OLD(x) d->rootp->top__DOT__u_old__DOT__##x
static void quiet() {
  d->avvio = 0; d->j_we = 0; d->ag_we = 0; d->pronto_v = 0; d->partito_v = 0; d->cred_v = 0; d->ferm_v = 0; d->rst = 0;
}
static void tick(bool look) {
  d->clk = 0; d->v_l = R(64); d->eval();
  if (look && !is_same()) { printf("cycle %llu, run %llu:", cycles, starts); show(d); printf("\n"); exit(1); }
  d->clk = 1; d->eval(); cycles++;
}
int main(int, char **v) {
  g.seed(atoi(v[1]));
  int runs = atoi(v[2]);
  d = new Vtop; svSetScope(svGetScopeFromName("TOP.top"));
  quiet(); d->n_agenda = 0; d->q_max = 1; d->vcpl = 5; d->n_vcycle = 1; d->maschera = 0; d->fermi = 0; d->ha_fermata = 0; d->n_stato = 0; d->racc_vuota = 1; d->cons_ferma = 1;
  d->rst = 1; for (int i = 0; i < 5; i++) tick(false); quiet();
  std::vector<unsigned> e;
  for (int run = 0; run < runs; run++) {
    // a new program, or the one of before
    if (run == 0 || R(3)) {
      const int kind = R(6), n = kind == 0 ? 0 : kind == 1 ? 1 : kind == 2 ? 2 : kind == 3 ? 3 : kind == 4 ? 256 : 4 + R(60);
      agenda[kind]++;
      const int vcpl = R(8) == 0 ? 1 + R(3) : n + 1 + R(R(2) ? 20 : 300), lots = 1 + R(R(2) ? 3 : 64);
      std::vector<unsigned> at;
      for (int i = 0; i < n; i++) at.push_back(R(vcpl));
      std::sort(at.begin(), at.end());
      e.clear();
      for (int i = 0; i < n; i++) e.push_back(at[i] | (i && R(3) == 0 ? (e[i - 1] >> 16 & 63) : R(lots)) << 16 | R(2) << 22 | (R(4) == 0) << 23);
      const bool last_first = R(2);                       // the last thing written before the start is entry 0
      for (int k = 0; k < n; k++) { const int i = last_first ? n - 1 - k : k; d->ag_we = 1; d->ag_wa = i; d->ag_wd = e[i]; tick(true); }
      quiet();
      d->vcpl = vcpl; d->n_agenda = n; d->q_max = R(5) ? 1 + R(4) : R(8); d->fermi = R(2); d->n_stato = R(3);
    }
    d->n_vcycle = R(20) ? 1 + R(6) : 0; d->ha_fermata = R(2); d->maschera = R(3) ? 0 : 1u << R(16);
    if (R(4) == 0) { d->j_we = 1; d->j_wd = g(); tick(true); quiet(); }
    for (int i = R(2) ? 0 : R(4); i > 0; i--) tick(true);
    const bool chaos = R(10) == 0; chaos_runs += chaos;
    d->avvio = 1; tick(true); quiet(); starts++;
    const int fast = 1 + R(4);
    const long most = 200 + R(3000), cut = R(6) == 0 ? R(400) : -1;
    long c = 0;
    int ferm = OLD(j) & 1;
    unsigned was = d->a_j;
    for (; c < most; c++) {
      quiet();
      if (R(fast) == 0) {
        const int l = e.empty() ? R(64) : (e[R(e.size())] >> 16 & 63);
        if (chaos || OLD(pronti)[l] < 6) { d->pronto_v = 1; d->pronto_l = l; d->pronto_stato = d->n_stato && R(4) == 0; }
      }
      const int p = e.empty() ? R(64) : (e[R(e.size())] >> 16 & 63), q = e.empty() ? R(64) : (e[R(e.size())] >> 16 & 63);
      if (R(fast) == 0 && (chaos || OLD(occupati)[p] > OLD(viaggio)[p])) { d->partito_v = 1; d->partito_l = p; }
      if (R(fast) == 0 && (chaos || OLD(viaggio)[q] > 0)) { d->cred_v = 1; d->cred_l = q; }
      if (d->ha_fermata && R(3) == 0 && !(OLD(f_v) >> ferm & 1)) { d->ferm_v = 1; d->ferm_k0 = ferm; d->ferm_w = R(4) ? 0 : g(); ferm ^= 1; }
      d->racc_vuota = R(3) == 0; d->cons_ferma = R(3) == 0;
      if (R(d->a_stato == 3 ? 3 : 50) == 0) d->avvio = 1;                        // a start that comes while the engine works does nothing, whenever it comes
      if (d->a_stato == 0) break;
      if (c == cut) break;
      periods += d->a_j != was; was = d->a_j;
      tick(true);
    }
    quiet();
    if (d->a_stato == 0) { ends++; stops += OLD(f_ferma) != 0; }
    else { broken++; d->rst = 1; for (int i = 1 + R(3); i > 0; i--) tick(true); quiet(); }
  }
  printf("%llu cycles, %llu runs, %llu to the end, %llu broken off by a reset, %llu Vcycles, %llu runs with a stop word, %llu without sense; agendas of 0, 1, 2, 3, 256, other: %llu %llu %llu %llu %llu %llu: the same\n",
         cycles, starts, ends, broken, periods, stops, chaos_runs, agenda[0], agenda[1], agenda[2], agenda[3], agenda[4], agenda[5]);
  return 0;
}
