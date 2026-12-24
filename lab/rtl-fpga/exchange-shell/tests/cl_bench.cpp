// The registers of the phase 3 CL, seen through exchange_shell and without it: every answer must be the same. The two CLs do not start a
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
static std::mt19937 pace;                                           // the shell takes the answers when it likes; the CL alone is always taken
#define READY_a_(c) x->a_##c##ready
#define READY_b_(c) true
#define ACCESS(p) \
  static uint64_t p##access(bool write, uint32_t a, uint32_t v) { \
    if (write) { x->p##awaddr = a; x->p##wdata = v; x->p##awvalid = x->p##wvalid = 1; } else { x->p##araddr = a; x->p##arvalid = 1; } \
    for (int i = 0; i < 1000; i++) { \
      x->a_bready = pace() % 4 == 0; x->a_rready = pace() % 4 == 0; \
      x->clk = 0; x->eval(); \
      if (x->a_cl_wvalid && x->a_cl_wstrb != x->a_wstrb) return ~1ull; \
      bool aw = x->p##awready, w = x->p##wready, ar = x->p##arready, end = write ? x->p##bvalid && READY_##p(b) : x->p##rvalid && READY_##p(r); \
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
    if (write && a >= 0x40 && a < 0x80 && v == 1) v = 2;                                              // the machine is never started,
    if (write && a == 0x1C) v &= ~1u;                                                                 // not even with an indirect write
    if (write && a == 0x44) continue;
    if (a >= 0x200 && a < 0x400) {
      // of the exchange, off all the time: its identity, and the registers that read back what was written
      uint32_t reg = (a - 0x200) / 4, part = reg % 8; bool keeps = (reg >= 6 && reg <= 9) || (reg >= 32 && reg < 104 && part < 6);
      if (write && !keeps) continue;
      x->a_wstrb = write && g() % 4 == 0 ? g() % 15 : 15;                                               // a partial write does nothing
      own++; uint64_t r = a_access(write, a, v), want = reg == 0 ? 0x464E5853 : reg >= 104 ? 0 : keeps && bank.count(a) ? bank[a] : r;
      if (write) { if (x->a_wstrb == 15) bank[a] = reg == 6 ? v & 0xFFFF : v; want = 0; }
      if (r >> 34) want = 0;                                                                             // no answer at all
      if (r != want) { bad++; printf("FAIL cl: %s 0x%x of the exchange: %llx and not %llx\n", write ? "write" : "read", a, (unsigned long long)r, (unsigned long long)want); }
    } else {
      x->a_wstrb = g() % 16;                                                                             // it must reach the CL as it is
      shared++; uint64_t r = a_access(write, a, v) ^ (write ? 2 : 1ull << 32), q = b_access(write, a, v);
      nonzero += !write && (uint32_t)q != 0;
      if (r != q) { bad++; printf("FAIL cl: %s 0x%x: %llx behind exchange_shell, %llx alone\n", write ? "write" : "read", a, (unsigned long long)r, (unsigned long long)q); }
    }
  }
  printf("cl: %ld accesses to the CL (%ld reads other than 0), %ld to the exchange, %ld different\n", shared, nonzero, own, bad);
  m->final();
  return bad != 0 || nonzero < 100;
}
