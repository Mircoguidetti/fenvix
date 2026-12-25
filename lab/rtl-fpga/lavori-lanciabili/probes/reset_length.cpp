// How many cycles o_rst_core stays high for register 0x30: write 1, (read back), write 0. The host is as fast as AXI-Lite allows.
#include "Vfnx_cl.h"
#include <cstdio>
static Vfnx_cl d; static int high, now;
static void tick() { d.clk = 0; d.eval(); if (d.rst_n) high += d.o_rst_core, now = d.o_rst_core; d.clk = 1; d.eval(); }
static void put(unsigned a, unsigned v, bool wait_b) {
  d.ocl_awaddr = a; d.ocl_wdata = v; d.ocl_awvalid = d.ocl_wvalid = 1; d.ocl_bready = 1;
  bool aw = false, w = false;
  while (!(aw && w)) {
    d.clk = 0; d.eval(); bool ha = d.ocl_awvalid && d.ocl_awready, hw = d.ocl_wvalid && d.ocl_wready; tick();
    if (ha) { aw = true; d.ocl_awvalid = 0; } if (hw) { w = true; d.ocl_wvalid = 0; }
  }
  while (wait_b) { d.clk = 0; d.eval(); bool b = d.ocl_bvalid; tick(); if (b) break; }
}
static unsigned get(unsigned a) {
  d.ocl_araddr = a; d.ocl_arvalid = 1; d.ocl_rready = 1; unsigned v = 0;
  for (;;) { d.clk = 0; d.eval(); bool h = d.ocl_arvalid && d.ocl_arready, r = d.ocl_rvalid; if (r) v = d.ocl_rdata; tick(); if (h) d.ocl_arvalid = 0; if (r) return v; }
}
int main() {
  for (int kind = 0; kind < 3; kind++) {
    d.rst_n = 0; for (int i = 0; i < 40; i++) tick(); d.rst_n = 1; for (int i = 0; i < 40; i++) tick();
    high = 0; unsigned v = 9;
    put(0x30, 1, kind != 0); if (kind == 2) v = get(0x30);
    put(0x30, 0, true); for (int i = 0; i < 20; i++) tick();
    const char *name[] = {"writes back to back, no wait for the answer", "each write waits for its answer", "write, read back, write (the contract)"};
    printf("%s: %d cycles of reset%s, off at the end: %s\n", name[kind], high, kind == 2 ? (v == 1 ? ", read back 1" : ", READ BACK WRONG") : "", ::now ? "NO" : "yes");
  }
}
