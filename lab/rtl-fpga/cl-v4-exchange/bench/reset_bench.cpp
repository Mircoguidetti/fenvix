// Register 0x30 (reset of the cores only) and bit 4 of 0x08, on the bridge alone with the fake machine of core-v4-shell/banco/macchina_finta.sv,
// which shows the requests it gets and its reset. OCL accesses, PCIS writes and reads and resets of the shell, all at random and all together.
//    Vfnx_cl SEED CYCLES      rc 1 and one ERROR line at the first mistake
// Checked: 0x30 reads back what was written, only bit 0 counts, and the reset of the machine is exactly that bit or the reset of the shell;
// no request that touches something is lost in silence: if the machine is in reset in one of the RIT cycles after it, bit 4 comes on; bit 4
// never comes on without a reason; it goes off by writing 0x10 in 0x08 and nothing else does; bridge accesses all end, whatever the cores do.
#include "Vfnx_cl.h"
#include "verilated.h"
#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <random>
using U32 = unsigned;
static long t = 0;
static int error(const char *f, ...) {
  va_list a; va_start(a, f); printf("ERROR at cycle %ld: ", t); vprintf(f, a); puts(""); return 1;
}
static const int RIT = 7;

int main(int argc, char **argv) {
  if (argc != 3) return 2;
  std::mt19937_64 g(strtoull(argv[1], nullptr, 10));
  const long cycles = atol(argv[2]);
  auto r = [&](int n) { return int(g() % unsigned(n)); };
  Verilated::randReset(2); Verilated::randSeed(atoi(argv[1]) + 1);
  Vfnx_cl d;
  d.write_ahead = 0;                          // no write waits in front of the bridge: there is no crossing here
  int shell_rst = 5;
  // OCL: one access at a time
  enum { NOTHING, WRITE, READ } op = NOTHING; bool aw = false, w = false, ar = false; U32 oa = 0, od = 0; long op_from = 0;
  // PCIS: one transaction at a time
  enum { P_NONE, P_AW, P_W, P_B, P_AR, P_R } ps = P_NONE; int beats = 0; long ps_from = 0; bool open_write = false;
  bool bit = false, known = false;                    // what 0x30 must be, from the last write that was answered
  bool pending = false, pending_v = false;            // a write of 0x30 on its way
  long last_touch = -1000, last_open = -1000, last_rst = -1000;
  bool must = false, may = false;                      // bit 4: must be on / may be on, since it was last cleared
  long may_at = -1000, counted = -1;                   // `counted`: this request has already been found lost
  bool clearing = false; int pr = 50, po = 50, idle = 30;
  long resets = 0, losses = 0, clean = 0, reads30 = 0, shells = 0, accesses = 0, bursts = 0;
  // the other registers of the bridge: what they must read, when it is known. 0x10-0x18 from the last write; 0x0C (words written), 0x20 and 0x24 (word read)
  // from the last read, until something that can change them. The reset of the cores must not touch them
  U32 want[10] = {}; bool sure[10] = {}; long same = 0;
  U32 low = 0; long kept = 0; int odd = 0;             // errors 0-3 of 0x08 read on: they stay until 0x08 is written. odd: this PCIS transaction makes one
  long must_at = 0, data_from = -1000, opened = 0, last_write = -1000;
  for (t = 0; t < cycles; t++) {
    if (t % 3000 == 0) { pr = r(3) ? 5 + r(95) : 100; po = r(3) ? r(60) : 3; idle = r(4) ? r(60) : 0; }
    if (!shell_rst && r(40000) == 0) { shell_rst = 1 + r(3); shells++; }
    d.rst_n = shell_rst == 0;
    if (shell_rst) {
      shell_rst--; op = NOTHING; aw = w = ar = false; ps = P_NONE; open_write = false; bit = false; known = true; pending = false; must = may = false; clearing = false;
      low = 0; last_touch = last_open = last_rst = data_from = -1000; for (int i = 0; i < 10; i++) { sure[i] = i >= 4 && i <= 6; want[i] = 0; }
    }
    const bool alive = d.rst_n;
    if (!alive) { d.clk = 0; d.eval(); if (!(d.o_stato & 1)) return error("the reset of the shell does not reach the machine"); }
    if (alive && op == NOTHING && r(100) < po) {
      op_from = t; int q = r(20); op = WRITE; od = U32(g());
      if (q < 5) { oa = 0x30; if (r(3) == 0) od = U32(!bit); }
      else if (q < 7) { op = READ; oa = 0x30; }
      else if (q < 10) { op = READ; oa = 0x08; }
      else if (q < 11) { oa = 0x08; od = r(2) ? 0x10 : 0x0F; }
      else if (q < 12) { oa = 0x10; od = r(3) ? U32(r(1 << 20)) : 0x80000000u | U32(r(16)); }
      else if (q < 13) oa = 0x1C;
      else if (q < 14) { static const U32 kept[] = {0x0C, 0x10, 0x14, 0x18, 0x20, 0x24}; oa = kept[r(6)]; if (oa < 0x10 || oa > 0x18 || r(3)) op = READ; }
      else if (q < 16) { oa = 0x40 + 4 * U32(r(16)); if (r(2)) op = READ; }
      else { static const U32 none[] = {0x28, 0x2C, 0x34, 0x38, 0x3C, 0x31, 0x32, 0x130, 0x80000030u}; oa = none[r(9)]; if (r(2)) op = READ; }
      if (op == WRITE) aw = w = true; else ar = true;
      if (op == WRITE && oa == 0x30) { pending = true; pending_v = od & 1; }
      clearing = op == WRITE && oa == 0x08 && (od & 0x10);
    }
    if (alive && ps == P_NONE && r(100) < idle) { ps = r(2) ? P_AW : P_AR; beats = r(4) ? 1 + r(3) : 1 + r(20); ps_from = t; bursts++; odd = r(8) ? 0 : 1 + r(2); }
    d.ocl_awvalid = aw; d.ocl_wvalid = w; d.ocl_arvalid = ar; d.ocl_awaddr = d.ocl_araddr = oa; d.ocl_wdata = od; d.ocl_bready = r(4) != 0; d.ocl_rready = r(4) != 0;
    d.pcis_awvalid = ps == P_AW; d.pcis_arvalid = ps == P_AR; d.pcis_awaddr = d.pcis_araddr = U32(r(1 << 20)) & ~63u; d.pcis_awlen = d.pcis_arlen = beats - 1;
    d.pcis_awsize = d.pcis_arsize = 6; d.pcis_awburst = d.pcis_arburst = odd != 1; d.pcis_awid = d.pcis_arid = 0;
    d.pcis_wvalid = ps == P_W && r(100) < pr; d.pcis_wlast = beats == 1; d.pcis_wstrb = odd == 2 ? ~0ull << 4 : ~0ull; d.pcis_bready = r(100) < pr; d.pcis_rready = r(100) < pr;
    d.clk = 0; d.eval();
    if (alive) {
      const bool mrst = d.o_stato & 1, req = d.o_corre, we = d.o_stato & 2;
      if (known && !pending && mrst != bit) return error("0x30 is %d, the reset of the machine %d", bit, mrst);
      if (pending && mrst != bit && mrst != pending_v) return error("reset of the machine %d while 0x30 goes from %d to %d", mrst, bit, pending_v);
      if (ps == P_AW || ps == P_W || ps == P_B) last_open = t;
      const bool touches = req && (we || !(d.o_ciclo >> 31));
      if (touches) last_touch = t;
      if (mrst) {
        if (last_rst != t - 1) {
          resets++;
          // a PCIS write is open: its data may come at any time, so the bridge must warn even if nothing is lost
          if (ps == P_W && t - data_from >= 2) { if (!must) { opened++; must_at = t; } must = true; }
          if (t - last_touch > RIT + 1 && t - last_open > 1) clean++; }
        last_rst = t;
        // lost for sure: in the machine for less than RIT cycles. The bridge may also warn one cycle earlier than needed, and for an open PCIS write
        if (t - last_touch <= RIT && last_touch != counted) { counted = last_touch; if (!must) { losses++; must_at = t; } must = true; }
        if (t - last_touch <= RIT + 1 || t - last_open <= 1) { may = true; may_at = t; }
      }
      if (d.ocl_awready && aw) aw = false;
      if (d.ocl_wready && w) w = false;
      if (d.ocl_arready && ar) ar = false;
      if (d.ocl_bvalid && d.ocl_bready) {
        if (op != WRITE || aw || w) return error("answer to no write");
        if (pending) { bit = pending_v; pending = false; }
        if (oa >= 0x10 && oa <= 0x18) { want[oa / 4] = od; sure[oa / 4] = true; }
        if (oa == 0x08) low &= ~od;
        if (oa == 0x1C) sure[3] = sure[8] = sure[9] = false;
        op = NOTHING; accesses++;
        if (clearing) { must = false; may = may_at >= op_from; clearing = false; }           // lost during this access: before or after the bit went off, who knows
      }
      if (d.ocl_rvalid && d.ocl_rready) {
        if (op != READ || ar) return error("answer to no read");
        if (oa == 0x30) { reads30++; if (d.ocl_rdata != U32(bit)) return error("0x30 reads %#x, it must be %d", d.ocl_rdata, bit); }
        if (oa == 0x08) {
          const bool on = d.ocl_rdata & 0x10;
          if (d.ocl_rdata & ~0x1Fu) return error("0x08 reads %#x", d.ocl_rdata);
          if (low & ~d.ocl_rdata) return error("0x08 reads %#x, the errors %#x are gone and nobody cleared them", d.ocl_rdata, low);
          kept += low != 0; low = d.ocl_rdata & 0xF;
          if (must && !on && t - must_at > 60) return error("a request lost in the reset of the cores, and bit 4 is off");
          if (on && !may) return error("bit 4 is on for no reason");
        }
        if (oa >= 0x0C && oa <= 0x24) {
          U32 &v = want[oa / 4]; bool &s = sure[oa / 4];
          if (s) { same++; if (d.ocl_rdata != v) return error("%#x reads %#x, it must be %#x", oa, d.ocl_rdata, v); }
          v = d.ocl_rdata; s = oa != 0x0C || (t - last_write > 60 && op_from - last_write > 60);
        }
        if ((oa < 0x0C || oa > 0x24) && (oa < 0x40 || oa >= 0x80) && oa != 0x30 && oa != 0x08 && d.ocl_rdata) return error("%#x reads %#x", oa, d.ocl_rdata);
        op = NOTHING; accesses++;
      }
      if (ps == P_AW || ps == P_W || ps == P_B) { last_write = t; sure[3] = false; }
      if (ps == P_AW && d.pcis_awready) { ps = P_W; data_from = t + 1; }
      else if (ps == P_W && d.pcis_wvalid && d.pcis_wready) { if (--beats == 0) ps = P_B; }
      else if (ps == P_B && d.pcis_bvalid && d.pcis_bready) ps = P_NONE;
      else if (ps == P_AR && d.pcis_arready) ps = P_R;
      else if (ps == P_R && d.pcis_rvalid && d.pcis_rready) { if (--beats == 0) { if (!d.pcis_rlast) return error("the last beat of a read has no rlast"); ps = P_NONE; } }
      if (op != NOTHING && t - op_from > 400) return error("the OCL is stuck");
      if (ps != P_NONE && t - ps_from > 20000) return error("the PCIS is stuck");
    }
    d.clk = 1; d.eval();
  }
  if (resets < cycles / 2000 || losses < cycles / 20000 || clean < cycles / 50000 || opened < cycles / 100000 || reads30 < cycles / 5000 || same < cycles / 5000 || kept < cycles / 5000 || shells < cycles / 100000)
    return error("too little was tested: %ld %ld %ld %ld %ld", resets, losses, clean, reads30, shells);
  printf("%ld resets of the cores, %ld with something lost and %ld with an open write, all seen, %ld with nothing around, %ld reads of 0x30, %ld of registers and %ld of errors that must stay, %ld resets of the shell, %ld OCL accesses, %ld PCIS bursts\n",
         resets, losses, opened, clean, reads30, same, kept, shells, accesses, bursts);
}
