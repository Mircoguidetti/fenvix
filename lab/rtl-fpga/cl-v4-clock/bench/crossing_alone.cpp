// fnxk_crossing by itself, between a false shell with a false exchange (250 MHz side) and a false bridge with a false machine (core side).
//   crossing_alone SEED CYCLES     CYCLES of the 250 MHz side
// Every case has its own core clock (random ratio and phase, every edge a little early or late) and its own speeds for everybody. During it, at
// random: the cores are reset through 0x30, the core clock stops, the shell resets, for any time from one cycle up.
// What must be true:
//   - every row (tx, cr, rx, cred), PCIS request and beat, OCL request and answer comes out once, in order, as it went in;
//   - a row of before a reset of the cores never comes out once the machine is out of it; nothing is lost but in a reset or with the clock lost;
//   - the bit that goes with an OCL write says whether a PCIS write was waiting or not finished;
//   - AXI: what is offered to the shell does not change until it is taken; one answer for each request, reads with all their beats;
//   - with the clock lost the shell still gets every answer, and it is an error; after a reset of the shell everything works again;
//   - a clock lost before the queues have opened is never told as lost: the generator is started again until the queues open.
// The generator is the one of UG974 and UG572: once `locked` has gone it never comes back by itself, only after a reset given when the input clock is
// there. The clock is lost at any time, also just before, during and just after a reset of the shell.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <random>
#include "Vcrossing_alone.h"
#include "verilated.h"

typedef uint64_t u64;
typedef uint32_t u32;
static u64 mix(u64 x) { x += 0x9E3779B97F4A7C15ull; x = (x ^ x >> 30) * 0xBF58476D1CE4E5B9ull; x = (x ^ x >> 27) * 0x94D049BB133111EBull; return x ^ x >> 31; }
template <class T> static void wide(T &w, u64 n) { for (int i = 0; i < 16; i++) w[i] = u32(mix(n * 16 + i)); }
template <class T> static bool same(const T &w, u64 n) { for (int i = 0; i < 16; i++) if (w[i] != u32(mix(n * 16 + i))) return false; return true; }

struct Speed {                                   // always, half of the times, rarely, bursts
  int kind = 0; bool on = true;
  bool operator()(std::mt19937_64 &g) {
    if (kind == 3) { if (g() % 100 == 0) on = !on; return on; }
    return kind == 0 || g() % (kind == 1 ? 2 : 10) == 0;
  }
};
struct Cmd { bool we; u64 n; int len; };
struct Ask { bool we; u32 addr, data; bool ahead; };

int main(int argc, char **argv) {
  const u64 seed = strtoull(argv[1], 0, 10), want = strtoull(argv[2], 0, 10);
  VerilatedContext ctx; ctx.fatalOnError(false); ctx.randReset(2); ctx.randSeed(int(seed * 7919 % 2000000011) + 1);
  Vcrossing_alone d(&ctx);
  std::mt19937_64 g(seed);
  auto rnd = [&](u64 n) { return g() % n; };
  u64 bad = 0, t = 0, cycles = 0, cases = 0;
  u64 count_flush = 0, count_lost = 0, count_reset = 0, count_dead_ocl = 0, count_dead_pcis = 0, count_full = 0, count_ahead = 0, moved[6] = {}, dropped = 0, count_status = 0, count_silent = 0, count_glitch = 0, count_retry = 0, count_early = 0;
  #define BAD(...) do { if (bad++ < 5) { printf("case %lu, cycle %lu, core period %ld ps: ", cases, cycles, pc); printf(__VA_ARGS__); printf("\n"); } } while (0)

  while (cycles < want && !bad) {
    cases++;
    const int64_t pf = 4000, pc = rnd(6) == 0 ? 4000 : rnd(3) == 0 ? 2000 + rnd(10000) : 4000 + rnd(1900);
    u64 nf = t + 1 + rnd(pf), nc = t + 1 + rnd(pc);
    bool clock_runs = true;
    u64 clock_stops = 0, locked_at = 0;
    Speed s_tx, s_txr, s_cr, s_crr, s_rx, s_cred, s_ocl, s_oclr, s_pcis, s_w, s_br, s_rr, s_cr_aw, s_cr_w, s_cr_b, s_cr_r, s_bridge;
    for (Speed *s : {&s_tx, &s_txr, &s_cr, &s_crr, &s_rx, &s_cred, &s_ocl, &s_oclr, &s_pcis, &s_w, &s_br, &s_rr, &s_cr_aw, &s_cr_w, &s_cr_b, &s_cr_r, &s_bridge}) s->kind = rnd(4);
    // rows under way
    std::deque<u64> tx, cr, rx, cred;
    std::deque<Cmd> cmd; std::deque<u64> wbeats;                                   // taken from the shell, not yet seen by the bridge
    std::deque<Ask> ask;
    u64 n = mix(seed ^ cases) >> 20, session = n;                                  // every thing sent has its own number; `session`: first one after the last reset of the cores
    // core side state: false machine and bridge
    bool c_busy = false, c_we = false; Cmd c_cmd{}; int c_beat = 0; bool b_wait = false;
    int o_state = 0; Ask o_now{}; u32 o_answer = 0; bool o_aw = false, o_w = false;
    bool rst_core = false; int core_wait = 200; int flush_since = 0; bool flushing = false;
    // shell side state
    int ps = 0, p_waits = 0; bool p_given = false; Cmd p_cmd{}; int p_beat = 0; bool p_dead_ok = false; int p_age = 0; bool aw_waits = false, ar_waits = false; u64 p_next = 0; int p_len = 0;
    bool p_b_shown = false, p_r_shown = false; u32 p_r_first = 0; int p_r_resp = 0;
    int os = 0; Ask o_f{}; int o_age = 0, o_shy = 0; u32 o_bits = 0; bool o_dead_ok = false, o_local = false;
    std::deque<u64> answers;                                                        // of the bridge to the OCL
    u64 tx_n = 0, cr_n = 0, rx_n = 0;                                               // the row offered now
    bool c_known = false;                                                           // the core side has gone through a reset since the case began: before, it still has things of the last case
    int reset_left = 20, up_wait = 0; bool ever = false; u64 lost_since = 0;
    bool broken = false; u64 input_at = 0; int broken_wait = 0;                     // out of lock, and not reset since; when the input clock is there again
    u64 falls_at = 0, back_at = 0; bool silent = false; bool force_reset = false, never = false, ours = false, was_lost = false; int stays_lost = 0, dead_c = 0, low_c = 1000;   // the generator; see `shell: reset and lock`
    bool lost_in_reset = false, in_mmcm_reset = false, goes_on = false;
    bool was_open = false, was_closed_f = true, opened = false; int silent_wait = 0;       // `opened`: since the last reset of the shell
    int next_event = 300 + rnd(3000);

    d.rst_f_n = 0; d.locked = 0; locked_at = cycles + (rnd(8) ? rnd(200) : 5000 + rnd(3000));
    d.c_rst_core = 0; d.clk_f = d.clk_c = 0;
    d.f_awvalid = d.f_arvalid = d.f_wvalid = d.f_bready = d.f_rready = 0; d.f_ocl_awvalid = d.f_ocl_wvalid = d.f_ocl_arvalid = d.f_ocl_bready = d.f_ocl_rready = 0;
    d.c_tx_v = d.c_cr_v = d.f_rx_v = d.f_cred_v = d.f_tx_pronto = d.f_cr_pronto = 0;
    d.c_awready = d.c_arready = d.c_wready = d.c_bvalid = d.c_rvalid = 0; d.c_ocl_awready = d.c_ocl_wready = d.c_ocl_arready = d.c_ocl_bvalid = d.c_ocl_rvalid = 0;
    d.eval();
    const u64 end = cycles + 6000 + rnd(20000);
    while (cycles < end && !bad) {
      if (nf <= nc || !clock_runs) {                                              // ------------------------------ an edge of the 250 MHz side
        t = nf; ctx.time(t); cycles++;
        const bool rst = !d.rst_f_n, open = d.s_open, dead = d.s_dead, xopen = open && !d.s_closed_f;
        if (dead) p_dead_ok = o_dead_ok = true;
        // --- handshakes, with the values of before the edge
        bool tx_take = d.f_tx_v && d.f_tx_pronto && !rst, cr_take = d.f_cr_v && d.f_cr_pronto && !rst;
        if (tx_take) {
          if (tx.empty() || !same(d.f_tx_d, tx.front()) || d.f_tx_k != u32(mix(tx.front())) || d.f_tx_a != (tx.front() & 255) || d.f_tx_lotto != (tx.front() >> 8 & 0xFFFF) ||
              d.f_tx_corsa != (tx.front() >> 3 & 0xFFFF) || d.f_tx_riga != (tx.front() >> 5 & 255) || d.f_tx_ultima != (tx.front() >> 4 & 1)) BAD("tx: a row that is not the next one");
          else { tx.pop_front(); moved[0]++; }
        }
        if (cr_take) {
          if (cr.empty() || d.f_cr_a != (cr.front() & 255) || d.f_cr_lotto != (cr.front() >> 8 & 0xFFFF)) BAD("cr: a credit that is not the next one");
          else { cr.pop_front(); moved[1]++; }
        }
        bool rx_take = d.f_rx_v && d.f_rx_pronto, cred_take = d.f_cred_v;
        if (rx_take && xopen) rx.push_back(rx_n);
        if (rx_take && !xopen) dropped++;
        if (cred_take && xopen) cred.push_back(d.f_cred_lotto);
        if (d.f_rx_v && !d.f_rx_pronto && !xopen) BAD("rx waits with the queues closed: the exchange could be stuck");
        // PCIS
        bool aw = d.f_awvalid && d.f_awready, ar = d.f_arvalid && d.f_arready, w = d.f_wvalid && d.f_wready, b = d.f_bvalid && d.f_bready, r = d.f_rvalid && d.f_rready;
        if (!rst) {
          if ((aw || ar) && ps != 0) BAD("PCIS: a request taken with another in progress");
          if (aw && ar) BAD("PCIS: two requests at once");
          if (w && ps != 1) BAD("PCIS: data taken before their request");
          if (b && d.f_bresp == 0 && !p_given) BAD("PCIS: a write is said to be done, and the bridge has not said so");
          if (d.f_bvalid && ps != 2) BAD("PCIS: a write response nobody asked for");
          if (d.f_rvalid && ps != 3) BAD("PCIS: a read beat nobody asked for");
          if (p_b_shown && !d.f_bvalid) BAD("PCIS: BVALID taken back");
          if (p_r_shown && (!d.f_rvalid || d.f_rdata[0] != p_r_first || int(d.f_rresp) != p_r_resp)) BAD("PCIS: a read beat changes while it waits");
          p_b_shown = d.f_bvalid && !d.f_bready; p_r_shown = d.f_rvalid && !d.f_rready; p_r_first = d.f_rdata[0]; p_r_resp = d.f_rresp;
          if (b && (d.f_bid != (p_cmd.n & 0xFFFF) || (d.f_bresp != 0 && !(d.f_bresp == 2 && p_dead_ok)))) BAD("PCIS: wrong write response (%d)", d.f_bresp);
          if (r) {
            bool last = p_beat == p_cmd.len, good = same(d.f_rdata, p_cmd.n + 1000003 * p_beat) && d.f_rresp == 0, error = d.f_rresp == 2 && p_dead_ok && d.f_rdata[3] == ~0u;
            if (d.f_rid != (p_cmd.n & 0xFFFF) || d.f_rlast != last || !(good || error)) BAD("PCIS: wrong read beat %d of %d (resp %d)", p_beat, p_cmd.len + 1, d.f_rresp);
            if (error) count_dead_pcis++;
          }
          if (b && d.f_bresp) count_dead_pcis++;
        }
        // OCL
        bool oa = d.f_ocl_awvalid && d.f_ocl_awready, ow = d.f_ocl_wvalid && d.f_ocl_wready, orr = d.f_ocl_arvalid && d.f_ocl_arready;
        if ((oa || orr) && !o_local && open) {                                    // also in the first cycle of a reset
          Ask a{o_f.we, o_f.addr, o_f.data, d.f_awvalid || ps == 1 || ps == 2};
          ask.push_back(a); count_ahead += a.ahead && a.we;
        }
        if (oa || orr) { answers.clear(); o_bits = d.s_lost * 2 + d.s_open; }
        o_shy = !rst && os == 1 && o_local && !oa && !orr ? o_shy + 1 : 0;
        if (o_shy > 3) BAD("OCL: 0x34 does not answer at once");
        if (oa != ow) BAD("OCL: address and data not taken together");
        bool o_end = (d.f_ocl_bvalid && d.f_ocl_bready) || (d.f_ocl_rvalid && d.f_ocl_rready);
        if (o_end && !rst) {
          if (os != 2 || bool(d.f_ocl_bvalid) != o_f.we) BAD("OCL: an answer nobody asked for");
          else if (o_local) {
            if (!o_f.we && ((d.f_ocl_rdata >> 16) != 2000 || (d.f_ocl_rdata & 0xFFFF) != o_bits || d.f_ocl_rresp)) BAD("OCL: 0x34 reads %08x", d.f_ocl_rdata);
            count_status++;
          } else if (!answers.empty() && (o_f.we ? d.f_ocl_bresp : d.f_ocl_rresp) == answers.front() >> 32 && (o_f.we || d.f_ocl_rdata == u32(answers.front()))) answers.pop_front();
          else if (o_dead_ok && (o_f.we ? d.f_ocl_bresp : d.f_ocl_rresp) == 0 && (o_f.we || d.f_ocl_rdata == 0xBAADC1DFu)) count_dead_ocl++;
          else BAD("OCL: read %08x, %s", d.f_ocl_rdata, answers.empty() ? "and the bridge had not answered" : "not what the bridge answered");
          moved[5]++;
        }
        // --- the edge
        d.clk_f = 1; d.eval(); d.clk_f = 0;
        // --- new state
        if (tx_take || rst) d.f_tx_pronto = s_txr(g); else if (!d.f_tx_v) d.f_tx_pronto = s_txr(g);
        d.f_cr_pronto = s_crr(g);
        if (!d.f_rx_v || rx_take) { d.f_rx_v = !rst && s_rx(g); if (d.f_rx_v) { u64 v = rx_n = n++; wide(d.f_rx_d, v); d.f_rx_k = u32(mix(v)); d.f_rx_lotto = v >> 8; d.f_rx_corsa = v >> 3; d.f_rx_riga = v >> 5; d.f_rx_ultima = v >> 4 & 1; } }
        // at most 448 credits under way: the core never has more of them
        d.f_cred_v = !rst && cred.size() < 448 && s_cred(g); if (d.f_cred_v) d.f_cred_lotto = u32(n++);
        if (rst) { if (w && open && !p_dead_ok) wbeats.push_back(p_cmd.n + 7 * p_beat); ps = 0; os = 0; aw_waits = ar_waits = false; p_b_shown = p_r_shown = false; d.f_awvalid = d.f_arvalid = d.f_wvalid = 0; d.f_ocl_awvalid = d.f_ocl_wvalid = d.f_ocl_arvalid = 0; answers.clear(); }
        else {
          // PCIS master: addresses wait until taken; data of a write often after its address, at times before
          if (aw || ar) { p_given = false; p_cmd = Cmd{aw, aw ? p_next : p_next + 1, p_len}; ps = aw ? 1 : 3; p_beat = 0; p_age = 0; p_dead_ok = dead; if (open) cmd.push_back(p_cmd); if (aw) aw_waits = false; else ar_waits = false; }
          else if (w) { if (open && !p_dead_ok) wbeats.push_back(p_cmd.n + 7 * p_beat); if (p_beat++ == p_cmd.len) ps = 2; p_age = 0; }
          else if (b) { ps = 0; moved[4]++; }
          else if (r) { p_age = 0; if (p_beat++ == p_cmd.len) { ps = 0; moved[4]++; } }
          if (ps) p_age++;
          if (!aw_waits && !ar_waits && s_pcis(g)) { p_next = (n += 2) - 2; p_len = rnd(4) ? rnd(3) : rnd(40); aw_waits = rnd(3) != 0; ar_waits = rnd(3) == 0; }
          d.f_awvalid = aw_waits; d.f_arvalid = ar_waits;
          d.f_awid = p_next; d.f_awaddr = mix(p_next); d.f_awlen = p_len; d.f_awsize = 6; d.f_awburst = 1;
          d.f_arid = p_next + 1; d.f_araddr = mix(p_next + 1); d.f_arlen = p_len; d.f_arsize = 6; d.f_arburst = 1;
          if (ps == 1) { if (w || !d.f_wvalid) d.f_wvalid = s_w(g); }
          else if (!aw_waits) d.f_wvalid = 0;
          else if (!d.f_wvalid && rnd(4) == 0) d.f_wvalid = 1;
          if (ps != 1 && d.f_wvalid) { wide(d.f_wdata, p_next); d.f_wstrb = mix(p_next); d.f_wlast = p_len == 0; }
          if (ps == 1) { wide(d.f_wdata, p_cmd.n + 7 * p_beat); d.f_wstrb = mix(p_cmd.n + p_beat); d.f_wlast = p_beat == p_cmd.len; }
          d.f_bready = s_br(g); d.f_rready = s_rr(g);
          p_waits = ps == 0 && (aw_waits || ar_waits) ? p_waits + 1 : 0;
          if (p_waits > 4000) BAD("PCIS: a request not taken for 4000 cycles (%s)", dead ? "clock lost" : "clock there");
          if (p_age > 4000) BAD("PCIS: no answer for 4000 cycles (%s)", dead ? "clock lost" : "clock there");
          // OCL master: like exchange_ocl_tap, address and data together, one at a time
          if (os == 1 && (oa || orr)) { os = 2; d.f_ocl_awvalid = d.f_ocl_wvalid = d.f_ocl_arvalid = 0; o_dead_ok = dead; o_age = 0; }
          else if (os == 2 && o_end) os = 0;
          if (os == 0 && s_ocl(g)) {
            os = 1; o_age = 0; o_local = rnd(12) == 0; o_f = Ask{rnd(2) == 0, o_local ? 0x34u : u32(mix(n)) & 0xFF00FFC0u, u32(mix(n + 1)), false}; n += 2;
            d.f_ocl_awvalid = d.f_ocl_wvalid = o_f.we; d.f_ocl_arvalid = !o_f.we; d.f_ocl_awaddr = o_f.we ? o_f.addr : 0x5550; d.f_ocl_araddr = o_f.we ? 0x5550 : o_f.addr; d.f_ocl_wdata = o_f.data;
          }
          if (os) o_age++;
          if (o_age > 4000) BAD("OCL: no answer for 4000 cycles");
          d.f_ocl_bready = d.f_ocl_rready = s_oclr(g);
        }
        // shell: reset and lock
        if (rst) { if (--reset_left <= 0) { d.rst_f_n = 1; up_wait = 0; if (rnd(3) == 0) { next_event = 1 + rnd(400); force_reset = true; } }
                   else if (d.locked && !d.mmcm_rst && rnd(reset_left < 5 ? 10 : 60) == 0) { d.locked = 0; broken = true; input_at = cycles + (rnd(2) ? 0 : rnd(6000)); clock_stops = t + 1 + rnd(20000); lost_in_reset = true; count_lost++; } }     // again, while it starts
        // the generator: in reset `locked` falls after 0 to 3 cycles and the clock may stop; it is good again some time after the reset, sometimes a long
        // time. `silent`: `locked` is high, and the clock is not there or stops while the two sides are talking for the first time
        if (!d.mmcm_rst) in_mmcm_reset = false;
        if (d.mmcm_rst) {
          if (!in_mmcm_reset) { in_mmcm_reset = true; goes_on = rnd(2); }       // the clock may go on for all the reset, however long
          if (d.locked && !falls_at) falls_at = cycles + 1 + rnd(4);
          if (d.locked && cycles >= falls_at) { d.locked = 0; ours = true; }
          if (!d.locked) falls_at = 0;
          if (broken && cycles >= input_at) { if (lost_in_reset) count_retry++; broken = lost_in_reset = false; }
          // a stop with `locked` high belongs to that `locked`, not to the one that comes after this reset
          back_at = 0; if (silent) clock_stops = 0; silent = false; clock_runs = clock_runs && (goes_on || rnd(2)); locked_at = cycles + (rnd(40) ? 50 + rnd(300) : 5000 + rnd(3000)); lost_since = 0;
        } else if (!d.locked && !lost_since && !broken && cycles > locked_at) {
          d.locked = 1; ours = false; if (!clock_runs) { clock_runs = true; nc = t + 1 + rnd(pc); }
          if (rnd(6) == 0) { silent = true; clock_stops = t + 1 + rnd(250) * pc; count_silent++; }
        }
        // lost while the two sides are talking for the first time
        if (!rst && d.rst_f_n && d.locked && !d.mmcm_rst && !d.s_open && !d.s_dead && !silent && rnd(2000) == 0) { d.locked = 0; broken = never = true; input_at = cycles + (rnd(2) ? 0 : rnd(6000)); clock_stops = t + 1 + rnd(20000); count_early++; }
        if (back_at && cycles >= back_at) { d.locked = 1; ours = false; back_at = 0; lost_since = 0; }
        if (silent && d.s_open) { silent = never = false; clock_stops = 0; if (!clock_runs) { clock_runs = true; nc = t + 1 + rnd(pc); } }     // too late: from here on `locked` must say it
        if (clock_stops && t > clock_stops) { clock_runs = false; clock_stops = 0; never = never || silent; }
        if (d.s_lost && !was_lost && ours) BAD("the reset of the generator, asked by this circuit, is taken for a lost clock");
        was_lost = d.s_lost;
        opened = !rst && d.rst_f_n && (opened || d.s_open);
        if (d.s_lost && !opened && d.rst_f_n) BAD("a clock lost near the reset of the shell, or while starting, is taken for one lost while running: nobody would start it again");
        if (rst || !d.rst_f_n) stays_lost = 0;
        else if (d.s_dead && was_open) stays_lost = 1;
        else if (stays_lost && !d.s_dead) BAD("a lost clock is taken as good again without a reset of the shell");
        d.eval();
        // the queues: closed now?
        const bool xnow = d.s_open && !d.s_closed_f;
        if (!xnow && was_open && !was_closed_f) {                                // to the exchange nothing more; the machine may still get what is there,
          tx.clear(); cr.clear();                                                 // unless it is the machine that has closed (0x30)
          if (d.s_open) { rx.clear(); cred.clear(); }
        }
        was_open = d.s_open; was_closed_f = d.s_closed_f;
        if (d.s_closed_f && d.s_open && !flushing) BAD("the 250 side closes without a reset of the cores");
        broken_wait = broken && !rst && d.rst_f_n && !stays_lost && !d.s_lost && cycles > input_at ? broken_wait + 1 : 0;
        if (broken_wait > 4096 + 100) BAD("the generator is out of lock and nobody resets it");
        // from when the generator is good, whatever has happened before
        up_wait = d.rst_f_n && !d.s_open && !stays_lost && !silent && !broken && d.locked && !d.mmcm_rst ? up_wait + 1 : 0;
        if (up_wait > 3000) BAD("still not open 3000 cycles after the generator is ready");
        ever |= d.s_open;
        silent_wait = silent && d.locked && !clock_runs && !rst && d.rst_f_n && !d.mmcm_rst ? silent_wait + 1 : 0;
        if (silent_wait > 2500) BAD("no clock with `locked` high, and nobody resets the generator");
        // something happens
        if (d.rst_f_n && (ever || never) && --next_event <= 0) {
          next_event = 500 + rnd(4000);
          int what = force_reset ? 0 : rnd(4); force_reset = false;
          if (what == 0) { d.rst_f_n = 0; reset_left = 1 + rnd(20); count_reset++; lost_since = 0; never = false; }
          else if (what == 1 && d.s_open && d.locked && rnd(3) == 0) {              // `locked` low for some cycles only; perhaps the shell resets just then
            d.locked = 0; count_glitch++; next_event = rnd(2) ? 1 + rnd(12) : 1500;
            if (rnd(2)) back_at = cycles + 1 + rnd(8); else { broken = lost_in_reset = true; input_at = cycles + (rnd(2) ? 0 : rnd(6000)); clock_stops = t + 1 + rnd(20000); }     // or for good
            if (next_event < 20) force_reset = true;
          } else if (what == 1 && d.s_open && d.locked) { d.locked = 0; broken = true; input_at = cycles + (rnd(2) ? 0 : rnd(6000)); lost_since = cycles; count_lost++; clock_stops = t + 1 + rnd(5) * rnd(20000); next_event = 1500; }
          else if (lost_since && cycles - lost_since > 1000) { d.rst_f_n = 0; reset_left = 1 + rnd(20); count_reset++; lost_since = 0; never = false; locked_at = cycles + 200; }
          d.eval();
        }
        if (ctx.gotError()) BAD("an $error of the circuit");
        nf = t + pf;
      } else {                                                                    // ------------------------------ an edge of the core side
        t = nc; ctx.time(t);
        const bool rst = !d.rst_c_n;
        const bool closed = d.s_closed_c, in_rst = rst || d.c_rst_core;
        dead_c = d.s_dead ? dead_c + 1 : 0;
        if (dead_c > 40 && !rst) BAD("the cores run while the 250 side has given them up");
        if (rst) low_c++; else { if (low_c && low_c < 64) BAD("a reset of the cores of %d cycles", low_c); low_c = 0; }
        bool tx_put = d.c_tx_v && d.c_tx_pronto && !rst, cr_put = d.c_cr_v && d.c_cr_pronto && !rst;
        count_full += d.c_tx_v && d.s_waits;
        if (tx_put) tx.push_back(tx_n);
        if (cr_put) cr.push_back(cr_n);
        if (closed && (d.c_rx_v || d.c_cred_v)) BAD("a row to the machine while the queues are closed");
        if (d.c_rx_v && !rst && c_known) {
          if (rx.empty() || !same(d.c_rx_d, rx.front()) || d.c_rx_k != u32(mix(rx.front())) || d.c_rx_lotto != (rx.front() >> 8 & 0xFFFF) || d.c_rx_corsa != (rx.front() >> 3 & 0xFFFF) ||
              d.c_rx_riga != (rx.front() >> 5 & 255) || d.c_rx_ultima != (rx.front() >> 4 & 1)) BAD("rx: a row that is not the next one");
          else { if (rx.front() < session && !in_rst) BAD("rx: a row of before the reset of the cores"); rx.pop_front(); moved[2]++; }
        }
        if (d.c_cred_v && !rst && c_known) {
          if (cred.empty() || d.c_cred_lotto != u32(cred.front() & 0xFFFF)) BAD("cred: a credit that is not the next one");
          else { cred.pop_front(); moved[3]++; }
        }
        // false bridge, PCIS
        bool aw = d.c_awvalid && d.c_awready, ar = d.c_arvalid && d.c_arready, w = d.c_wvalid && d.c_wready, b = d.c_bvalid && d.c_bready, r = d.c_rvalid && d.c_rready;
        if (!rst && c_known) {
          if (aw || ar) {
            u64 a = aw ? d.c_awaddr : d.c_araddr; int id = aw ? d.c_awid : d.c_arid, len = aw ? d.c_awlen : d.c_arlen, sb = aw ? d.c_awsize * 4 + d.c_awburst : d.c_arsize * 4 + d.c_arburst;
            if (cmd.empty() || cmd.front().we != aw || a != mix(cmd.front().n) || id != int(cmd.front().n & 0xFFFF) || len != cmd.front().len || sb != 25) BAD("PCIS: the bridge gets a request that is not the next one");
          }
          if (w && (wbeats.empty() || !same(d.c_wdata, wbeats.front()) || bool(d.c_wlast) != (c_beat == c_cmd.len))) BAD("PCIS: the bridge gets data that are not the next ones");
          if (w && !wbeats.empty() && d.c_wstrb != mix(c_cmd.n + c_beat)) BAD("PCIS: wrong strobes");
        }
        // false bridge, OCL
        bool oa = d.c_ocl_awvalid && d.c_ocl_awready, ow = d.c_ocl_wvalid && d.c_ocl_wready, orr = d.c_ocl_arvalid && d.c_ocl_arready;
        bool o_end = (d.c_ocl_bvalid && d.c_ocl_bready) || (d.c_ocl_rvalid && d.c_ocl_rready);
        if (closed && (oa || ow || orr)) BAD("OCL: the bridge gets a request while the queues are emptied");
        if (!rst && c_known) {
          if (oa || orr) {
            if (o_state) BAD("OCL: the bridge gets a request with another in progress");
            if (ask.empty() || ask.front().we != oa || (oa ? d.c_ocl_awaddr : d.c_ocl_araddr) != ask.front().addr || (oa && bool(d.c_write_ahead) != ask.front().ahead))
              BAD("OCL: the bridge gets a request that is not the next one%s", !ask.empty() && oa && ask.front().addr == d.c_ocl_awaddr ? " (write_ahead)" : "");
          }
          if ((oa && o_aw) || (ow && o_w) || (orr && o_state == 2)) BAD("OCL: the bridge gets the same request twice");
          if (ow && (ask.empty() || d.c_ocl_wdata != ask.front().data)) BAD("OCL: wrong data to the bridge");
          if (o_aw && !o_end && !ask.empty() && bool(d.c_write_ahead) != ask.front().ahead) BAD("OCL: write_ahead changes before the answer");
        }
        d.clk_c = 1; d.eval(); d.clk_c = 0;
        const bool rst2 = !d.rst_c_n;
        c_known |= rst;
        if (rst && !d.s_open) { tx.clear(); cr.clear(); rx.clear(); cred.clear(); ask.clear(); cmd.clear(); wbeats.clear(); }     // until then the bridge may still get what was asked before: the next one, once
        if (rst) { c_busy = b_wait = o_aw = o_w = false; o_state = 0; d.c_bvalid = d.c_rvalid = d.c_ocl_bvalid = d.c_ocl_rvalid = 0; d.c_tx_v = d.c_cr_v = 0; rst_core = false; d.c_rst_core = 0; flushing = false; core_wait = 100 + rnd(1500); }
        else {
          // machine: sends unless in reset
          if (!d.c_tx_v || tx_put || d.c_rst_core) { d.c_tx_v = !d.c_rst_core && s_tx(g); if (d.c_tx_v) { u64 v = tx_n = n++; wide(d.c_tx_d, v); d.c_tx_k = u32(mix(v)); d.c_tx_a = v; d.c_tx_lotto = v >> 8; d.c_tx_corsa = v >> 3; d.c_tx_riga = v >> 5; d.c_tx_ultima = v >> 4 & 1; } }
          if (!d.c_cr_v || cr_put || d.c_rst_core) { d.c_cr_v = !d.c_rst_core && s_cr(g); if (d.c_cr_v) { cr_n = n++; d.c_cr_a = cr_n; d.c_cr_lotto = cr_n >> 8; } }
          // bridge, PCIS: one at a time
          if (aw || ar) { c_busy = true; c_we = aw; c_beat = 0; b_wait = false; c_cmd = cmd.empty() ? Cmd{aw, 0, 0} : cmd.front(); if (!cmd.empty()) cmd.pop_front(); }
          if (w) { if (!wbeats.empty()) wbeats.pop_front(); if (c_beat++ == c_cmd.len) b_wait = true; }
          if (b) { p_given = true; d.c_bvalid = 0; c_busy = b_wait = false; }
          if (r) { d.c_rvalid = 0; if (c_beat++ == c_cmd.len) c_busy = false; }
          if (c_busy && c_we && b_wait && !d.c_bvalid && s_cr_b(g)) { d.c_bvalid = 1; d.c_bid = c_cmd.n; d.c_bresp = 0; }
          if (c_busy && !c_we && !d.c_rvalid && s_cr_r(g)) { d.c_rvalid = 1; d.c_rid = c_cmd.n; d.c_rresp = 0; wide(d.c_rdata, c_cmd.n + 1000003 * c_beat); d.c_rlast = c_beat == c_cmd.len; }
          bool ready = !c_busy && s_cr_aw(g); d.c_awready = ready && rnd(4); d.c_arready = ready && rnd(4);
          d.c_wready = c_busy && c_we && !b_wait && s_cr_w(g);
          // bridge, OCL
          if (oa) { o_aw = true; o_now = ask.empty() ? Ask{} : ask.front(); }
          if (ow) o_w = true;
          if ((oa && o_w) || (ow && o_aw)) { o_state = 1; }
          if (orr) { o_state = 2; o_now = ask.empty() ? Ask{} : ask.front(); }
          if (o_end) { d.c_ocl_bvalid = d.c_ocl_rvalid = 0; o_aw = o_w = false; o_state = 0; if (!ask.empty()) ask.pop_front(); }
          if (o_state == 1 && !d.c_ocl_bvalid && s_bridge(g)) { d.c_ocl_bvalid = 1; d.c_ocl_bresp = rnd(4); answers.push_back(u64(d.c_ocl_bresp) << 32); }
          if (o_state == 2 && !d.c_ocl_rvalid && s_bridge(g)) { d.c_ocl_rvalid = 1; d.c_ocl_rresp = rnd(4); d.c_ocl_rdata = o_answer = u32(mix(o_now.addr ^ n)); answers.push_back(u64(d.c_ocl_rresp) << 32 | o_answer); }
          d.c_ocl_awready = rnd(2); d.c_ocl_wready = rnd(2); d.c_ocl_arready = rnd(2);         // it would take a second one too
          // reset of the cores: a level, as the host writes it
          if (--core_wait <= 0) {
            d.c_rst_core = !d.c_rst_core;
            if (d.c_rst_core) { session = n; flushing = true; flush_since = 0; count_flush++; core_wait = 1 + rnd(3) * rnd(60); } else core_wait = 200 + rnd(3000);
          }
          if (flushing && ++flush_since > 60 && !d.c_rst_core && !d.s_closed_c && !d.s_closed_f) flushing = false;
          if (flush_since > 200 + int(20 * pf / pc) && d.s_closed_c && flushing) BAD("the queues are still closed %d cycles after the reset of the cores", flush_since);
        }
        d.eval(); (void)rst2;
        nc = t + pc + int64_t(rnd(pc / 20 + 1)) - pc / 40;
      }
    }
  }
  printf("crossing_alone seed %lu: %lu cycles, %lu cases, rows tx %lu cr %lu rx %lu cred %lu, PCIS %lu, OCL %lu; resets of the cores %lu, clock lost %lu, `locked` low for a moment %lu, no clock with `locked` high %lu, shell resets %lu, generator started again after a loss near one %lu, clock lost during a start %lu; "
         "answered with the clock lost: OCL %lu, PCIS %lu; tx queue full %lu, writes ahead %lu, 0x34 %lu; wrong %lu\n",
         seed, cycles, cases, moved[0], moved[1], moved[2], moved[3], moved[4], moved[5], count_flush, count_lost, count_glitch, count_silent, count_reset, count_retry, count_early, count_dead_ocl, count_dead_pcis, count_full, count_ahead, count_status, bad);
  if (want >= 1000000 && (!count_flush || !count_lost || !count_reset || !count_dead_ocl || !count_dead_pcis || !count_full || !count_ahead || !count_status || !count_silent || !count_glitch || !count_retry || !count_early)) { printf("something never happened\n"); return 1; }
  return bad != 0;
}
