// The registers of the phase 3 CL, seen through exchange_ocl_tap and without it: every answer must be the same. The two CLs do not start a
// given access on the same cycle, so the free-running registers are read only while the machine is stopped, which is its state here.
//   cl_bench <seed> <accesses>
#include "Vcl_top.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <map>
#include <memory>
#include <random>
double sc_time_stamp() { return 0; }
static Vcl_top *x;
static void step() { x->clk = 0; x->eval(); x->clk = 1; x->eval(); }
#define ACCESS(p) \
  static uint64_t p##access(bool write, uint32_t a, uint32_t v) { \
    if (write) { x->p##awaddr = a; x->p##wdata = v; x->p##awvalid = x->p##wvalid = 1; } else { x->p##araddr = a; x->p##arvalid = 1; } \
    for (int i = 0; i < 1000; i++) { \
      x->clk = 0; x->eval(); \
      bool aw = x->p##awready, w = x->p##wready, ar = x->p##arready, end = write ? x->p##bvalid : x->p##rvalid; \
      uint64_t r = write ? x->p##bresp : (uint64_t)x->p##rresp << 32 | x->p##rdata; \
      x->clk = 1; x->eval(); \
      if (aw) x->p##awvalid = 0; \
      if (w) x->p##wvalid = 0; \
      if (ar) x->p##arvalid = 0; \
      if (end) return r; \
    } \
    return ~0ull; \
  }
ACCESS(a_)
ACCESS(b_)
int main(int argc, char **argv) {
  if (argc != 3) return 2;
  std::mt19937_64 g(strtoull(argv[1], nullptr, 0)); long n = atol(argv[2]), bad = 0, own = 0, shared = 0, nonzero = 0;
  auto m = std::make_unique<Vcl_top>(); x = m.get(); std::map<uint32_t, uint32_t> bank;
  x->a_awvalid = x->a_wvalid = x->a_arvalid = x->b_awvalid = x->b_wvalid = x->b_arvalid = 0; x->rst = 1; for (int i = 0; i < 5; i++) step(); x->rst = 0; for (int i = 0; i < 20; i++) step();
  for (long i = 0; i < n && !bad; i++) {
    bool write = g() % 2; uint32_t v = (uint32_t)g(), a;
    switch (g() % 6) {
      case 0: a = 0x200 + 4 * (uint32_t)(g() % 128); break;
      case 1: { static const uint32_t e[] = {0x1FC, 0x400, 0x80, 0x7FC, 0x10000200}; a = e[g() % 5]; break; }
      case 2: a = 0x10; v = (uint32_t)(g() % 2 << 31 | g() % 16); break;                               // indirect access: an address, then the command
      case 3: a = 0x1C; v = (uint32_t)(g() % 4); break;
      default: a = 4 * (uint32_t)(g() % 32);
    }
    if (write && ((a >= 0x40 && a < 0x80) || a == 0x1C) && v == 1) v = 2;                             // the machine is never started
    if (write && a == 0x44) continue;
    if (a >= 0x200 && a < 0x400) {
      own++; uint64_t r = a_access(write, a, v);
      if (write) { bank[a] = v; if (r) bad++; } else if (bank.count(a) && r != bank[a]) bad++;
    } else {
      shared++; uint64_t r = a_access(write, a, v), q = b_access(write, a, v);
      nonzero += !write && (uint32_t)q != 0;
      if (r != q) { bad++; printf("FAIL cl: %s 0x%x: %llx behind the tap, %llx alone\n", write ? "write" : "read", a, (unsigned long long)r, (unsigned long long)q); }
    }
  }
  printf("cl: %ld accesses to the CL (%ld reads other than 0), %ld to the exchange, %ld different\n", shared, nonzero, own, bad);
  m->final();
  return bad != 0 || nonzero < 100;
}
