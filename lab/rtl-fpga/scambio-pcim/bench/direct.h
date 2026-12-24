// Direct cases: one per number. Each one puts the exchange in a precise situation and writes what it expects.
struct Direct : Run {
  static Conf base(int n) {
    Conf c; c.n = n; c.a = 9; c.max_channels = 1; c.lots = 20; c.lines = 20; c.t.lr0 = 100; c.t.lr1 = 300; c.t.v1 = 50; c.t.ready = 8;
    return c;
  }
  Direct(const Conf &c, uint64_t seed) : Run(c, seed) { turn_off(); new_channels(); turn_on(); }
  uint32_t errors(int f) { return reg(f, FNXS_R_ERRORS, false, 0); }
  void expect(bool v, const char *s) { if (!v) bad(s); }
  void steps(int n) { for (int i = 0; i < n && !broken(); i++) { step(); host(); } }
  void run_all() { traffic = true; go(); }
  void send_raw(int f) { for (int i = 0; i < 20000 && !(raws[f].empty() && raw_credits[f].empty()); i++) { step(); host(); } expect(raws[f].empty() && raw_credits[f].empty(), "the lines given by hand do not get in"); }
  // after an error: rule 9, with rst and loading
  void start_over() { traffic = false; turn_off(); new_channels(); turn_on(); run_all(); check_end(); }
  uint64_t *bell_at(int writer, int reader) { return (uint64_t *)(void *)(h.virt[reader] + fnxs_bell_offset(h.a) + 8 * fnxs_place(writer, reader)); }
};

static Outcome direct(int num) {
  Conf c = Direct::base(num == 1 || num == 5 ? 1 : 3);
  if (num == 7) c.t.v1 = 0;
  std::unique_ptr<Direct> p(new Direct(c, 1000 + num)); Direct &k = *p;
  auto raw = [&](int f, int a, int lot, int line, bool last, int kk = 5) { k.raws[f].push_back({a, lot, 7, kk, line, last}); };
  switch (num) {
    case 1: {                              // registers: values read back, writes forbidden while on, turn-on before `stopped`
      k.expect(k.reg(0, 0, false, 0) == FNXS_IDENTITY && k.reg(0, 1, false, 0) == 1, "identity or version");
      k.expect(k.reg(0, 2, false, 0) == 1 && k.reg(0, 6, false, 0) == k.h.session, "on or session");
      k.expect(k.reg(0, 32 + 64, false, 0) == (uint32_t)k.h.phys[H] && k.reg(0, 32 + 65, false, 0) == (uint32_t)(k.h.phys[H] >> 32), "address read back");
      for (int r : {0, 1, 3, 5, 6, 8, 9, 16, 32, 96, 102}) {
        uint32_t before = k.reg(0, r, false, 0);
        k.reg(0, r, true, ~before);
        k.expect(k.errors(0) == 1, "written while on: error 0 missing"); k.expect(k.reg(0, r, false, 0) == before || r == 3 || r == 16, "written while on: it changed");
        k.reg(0, 4, true, 1); k.expect(k.errors(0) == 0, "bit 0 does not clear");
      }
      k.reg(0, 7, true, 100 | 30 << 16); k.expect(k.errors(0) == 0 && k.reg(0, 7, false, 0) == (100 | 30 << 16), "register 7 can be written while on too");
      k.traffic = true; k.go(2000);
      k.reg(0, 2, true, 0); k.expect(!(k.reg(0, 3, false, 0) & 2), "bench: something must be outstanding");
      k.reg(0, 2, true, 1); k.expect(k.errors(0) & 1, "turned on before stopped: error 0 missing");
      k.expect(k.reg(0, 2, false, 0) == 0, "turned on before stopped");
      k.start_over();
      break;
    }
    case 2:                                // a lost write: error 1, then 6 because the reader reads again forever; rule 9 puts it right
      k.traffic = true; k.go(3000); k.mem.p[0].spoil_w = 0;
      for (int i = 0; i < 3000; i++) { k.step(); k.host(); }
      k.expect(k.errors(0) & 2, "BRESP: error 1 missing");
      k.start_over();
      break;
    case 3:                                // a read gone wrong: error 2, it is read again and everything arrives
      k.traffic = true; k.go(2000); k.mem.p[1].spoil_r = 3; k.go();
      k.expect(k.errors(1) == 4, "RRESP: error 2 missing, or there are others");
      k.start_over();
      break;
    case 4:                                // lines and credits for somebody who is not there: error 3, discarded, the rest goes on
      for (int a : {5, 9, 200}) {
        raw(0, a, 1, 0, false); raw(0, a, 1, 1, true); k.send_raw(0); k.steps(20);
        k.expect(k.errors(0) == 8, "line for somebody who is not there: error 3 missing"); k.reg(0, 4, true, 8);
        k.raw_credits[0].push_back({a, 3}); k.send_raw(0); k.steps(20);
        k.expect(k.errors(0) == 8, "credit for somebody who is not there: error 3 missing"); k.reg(0, 4, true, 8);
      }
      k.run_all(); k.check_end();
      break;
    case 5: case 6: {                      // badly made lots: error 4, they are discarded whole, those after them arrive
      int a = num == 5 ? 255 : 1;
      auto one = [&](const char *s) { k.send_raw(0); k.steps(30); k.expect(k.errors(0) == 16, s); k.reg(0, 4, true, 16); };
      raw(0, a, 1, 0, false); raw(0, a, 1, 2, true); one("line skipped");
      raw(0, a, 1, 0, false); raw(0, a, 1, 2, false); raw(0, a, 1, 3, false); raw(0, a, 1, 4, true); one("line skipped, and then the right ones");
      raw(0, a, 1, 1, false); raw(0, a, 1, 2, true); one("lot that does not start from 0");
      raw(0, a, 1, 0, false); raw(0, a, 2, 1, false); raw(0, a, 1, 1, false); raw(0, a, 2, 2, true); one("two lots mixed");
      raw(0, a, 1, 0, false); raw(0, a, 1, 1, true, 6); one("k changed halfway");
      raw(0, a, 1, 0, false); raw(0, a, 2, 1, true); one("lot number changed halfway");
      raw(0, a, 1, 0, false); k.raws[0].push_back({a, 1, 8, 5, 1, true}); one("run changed halfway");
      raw(0, a, 1, 0, false); raw(0, 255 + 1 - a, 1, 1, true); one("destination changed halfway");
      raw(0, a, 1, 0, false); raw(0, 0, 1, 1, true); one("it ends in a lot for itself");
      for (int i = 0; i < 256; i++) raw(0, a, 1, i, i == 255);
      one("lot of 256 lines");
      k.run_all(); k.check_end();
      break;
    }
    case 7: {                              // impossible bells: error 5, ignored, and the traffic does not notice
      uint64_t s = (uint64_t)k.h.session << 48;
      for (int i = 0; i < 2; i++) {
        uint64_t v = i ? s | (uint64_t)((POS0 + 3) & 0xFFFFFF) << 24 | POS0 : s | (uint64_t)POS0 << 24 | ((POS0 + 513) & 0xFFFFFF);
        k.mem.host_bell(1, s | (uint64_t)POS0 << 24);
        *k.bell_at(0, 1) = v; k.steps(450);
        k.expect(k.errors(1) & 32, i ? "impossible head: error 5 missing" : "impossible tail: error 5 missing");
        *k.bell_at(0, 1) = 0; k.steps(450); k.reg(1, 4, true, 32);
      }
      *k.bell_at(0, 1) = (uint64_t)(k.h.session + 1) << 48 | ((POS0 + 9) & 0xFFFFFF);   // wrong session: nothing
      k.steps(450); k.expect(k.errors(1) == 0, "a bell of another session counts");
      k.run_all(); k.check_end();
      break;
    }
    case 8: {                              // the bell says to read, but the lines are never there: error 6, after 2-3 ms
      *k.bell_at(0, 1) = (uint64_t)k.h.session << 48 | (uint64_t)POS0 << 24 | ((POS0 + 2) & 0xFFFFFF);
      uint64_t t0 = k.mem.cycle; uint32_t e = 0;
      while (!(e & 64) && k.mem.cycle - t0 < 900000) { for (int i = 0; i < 2000; i++) { k.step(); *k.bell_at(0, 1) = (uint64_t)k.h.session << 48 | (uint64_t)POS0 << 24 | ((POS0 + 2) & 0xFFFFFF); } e = k.errors(1); }
      uint64_t t = k.mem.cycle - t0;
      k.expect(e == 64 && t > 2 << 18 && t < (3 << 18) + 5000, "error 6: missing, or not between 2 and 3 times 2^18 cycles");
      k.start_over();
      break;
    }
    case 9: case 10: {                     // the last bell is lost (or an old one covers it), then silence: the repetition puts it right
      int d = num == 9 ? 1 : H;
      for (auto &z : k.channels) z.left = z.s == 0 && z.d == d;
      k.traffic = true;
      uint64_t t0 = k.mem.cycle; bool removed = false;
      while (!k.finished() && k.mem.cycle - t0 < 20000 && !k.broken()) {
        k.step(); k.host();
        uint64_t bell_address = k.h.phys[d] + fnxs_bell_offset(k.h.a);
        if (!removed) for (auto i = k.mem.arriving.begin(); i != k.mem.arriving.end(); ++i) if (i->second.addr == bell_address && k.mem.rings[0][d].written) { k.mem.arriving.erase(i); removed = true; break; }
      }
      k.expect(removed, "bench: the bell was not seen"); k.expect(k.finished(), "the lost bell is not repeated");
      break;
    }
    case 11: case 12: {                    // an old answer arrives after new lines on the same place of the buffer
      // FPGA 1 receives from 0: the first message is not seen at once, so it fails; the second read of the span takes 3,000 cycles.
      for (auto &z : k.channels) z.left = z.s == 0 && z.d == 1 ? 40 : 0;
      for (auto &z : k.channels) z.cred = z.q = 4;
      k.c.credit_delay = 0; k.c.gaps = 0; k.c.lines = num == 11 ? 255 : 60; k.c.rx_stall = 60; k.c.rx_stall_max = 60; k.mem.t.lr0 = k.mem.t.lr1 = 20; k.mem.t.v1 = 0;
      k.mem.slow = 1; k.mem.late = 1;
      k.reread_ok = true; k.run_all(); k.check_end();
      k.expect(k.mem.slow == 0 && k.mem.late == 0 && k.rereads > 0, "bench: the case did not come up");
      break;
    }
    case 13: {                             // credits: 16 together, the same number several times, alone, and the wait of register 7
      for (int i = 0; i < 100; i++) k.raw_credits[0].push_back({1, 77});
      Channel z{1, 0, 0, 77, 200, 0, 0, 0}; k.departure[1].clear(); k.channels.assign(1, z); k.departure[1][77] = 0; k.arrival[0].clear();
      k.traffic = false; k.send_raw(0); k.steps(4000);
      k.expect(k.channels[0].cred == 100, "credits lost or doubled");
      uint32_t only = k.reg(0, 18, false, 0); k.expect(only >= 7 && only <= 40, "credits-only messages: too many or too few");
      break;
    }
    case 14: {                             // CRC-32C: the known value, with and without the instruction of the processor; the table of the RTL is tested by every run
      const char *s = "123456789"; k.expect(~fnxs_crc(0xFFFFFFFFu, s, 9) == 0xE3069283u, "CRC-32C of the known value");
      uint8_t b[64]; for (int g = 0; g < 200; g++) {
        for (auto &y : b) y = (uint8_t)k.rng.g();
        uint32_t a = fnxs_crc(0xFFFFFFFFu, b, 64), d = 0xFFFFFFFFu; for (uint8_t y : b) d = fnxs_crc(d, &y, 1);   // one byte at a time it does not use the instruction
        k.expect(a == d, "CRC: the two ways do not give the same value");
      }
      break;
    }
    case 15: {                             // latency: a lot of 8 lines with the measured timing arrives within 640 cycles (design §4: 640-740 ESTIMATED)
      Lap g = one_lap(duration_conf(2, 1, 0), 5, {{0, 1, 8}});
      k.expect(g.good && g.since_last < 640, "a lot alone takes too long");
      break;
    }
    case 16: {                             // `head` is given back every quarter of a ring even if there is nothing else to say (here the credits come back very late)
      std::vector<std::array<int, 3>> l; for (int i = 0; i < 40; i++) l.push_back({1, 0, 20});
      Conf d = duration_conf(8, 1, 0); d.a = 9; d.credit_delay_min = 60000;
      Lap g = one_lap(d, 5, l, 4);        // 160 lots, 3,360 lines in a ring of 512: without it, one would wait for the repetition (4,096 cycles)
      k.expect(g.good, g.why.c_str()); k.expect(g.total < 14000, ("slow flow with the small ring: " + std::to_string(g.total)).c_str());
      break;
    }
    case 17:                               // many lines for itself with a machine that stalls: the short queue does not overflow
      for (auto &z : k.channels) { z.left = z.s == 0 && z.d == 0 ? 300 : 0; z.q = z.cred = 64; }
      k.c.rx_stall = 60; k.c.rx_stall_max = 80; k.c.gaps = 0; k.c.credit_delay = 0;
      k.run_all(); k.check_end();
      break;
    case 18:                               // many lots of one line and a receiver almost always stalled: the queue of ready lots (64) fills up before the buffer
      for (auto &z : k.channels) { z.left = z.s == 0 && z.d == 1 ? 900 : 0; z.q = z.cred = 900; }
      k.c.lines = 1; k.c.rx_stall = 200; k.c.rx_stall_max = 300; k.c.gaps = 0; k.c.credit_delay = 0;
      k.run_all(); k.check_end();
      break;
    case 19: {                             // a CL that does not answer: the shell gives 0xFFFFFFFF, which is neither `stopped` nor `on`
      auto read = k.h.p.read; auto wait = k.h.p.wait_us;
      k.h.p.read = [](void *t, int f, unsigned r) { return f == 1 && r == FNXS_R_STATUS ? 0xFFFFFFFFu : ((Run *)t)->reg(f, r, false, 0); };
      k.h.p.wait_us = [](void *, unsigned) {};
      k.expect(fnxs_turn_off(&k.h) == -1, "an FPGA that does not answer passes for stopped");
      k.expect(fnxs_turn_on(&k.h) == -1, "an FPGA that does not answer passes for on");
      k.h.p.read = read; k.expect(fnxs_turn_off(&k.h) == 0, "it does not stop");
      k.h.p.read = [](void *t, int f, unsigned r) { uint32_t v = ((Run *)t)->reg(f, r, false, 0); return f == 1 && r == FNXS_R_ID ? v + 1 : v; };
      k.expect(fnxs_turn_on(&k.h) == -1 && !(k.reg(0, 2, false, 0) & 1), "it turns on with another identity");
      k.h.p.read = [](void *t, int f, unsigned r) { uint32_t v = ((Run *)t)->reg(f, r, false, 0); return f == 1 && r == FNXS_R_VERSION ? v + 1 : v; };
      k.expect(fnxs_turn_on(&k.h) == -1 && !(k.reg(0, 2, false, 0) & 1), "it turns on with another version");
      k.h.p.read = read; k.h.p.wait_us = wait;
      auto write = k.h.p.write;          // one that does not hear the command stays stopped: they are not all on
      k.h.p.write = [](void *t, int f, unsigned r, uint32_t v) { if (f != 1 || r != FNXS_R_COMMAND) ((Run *)t)->reg(f, r, true, v); };
      k.mem.layout(3, k.h.a, POS0, k.h.phys); k.mem.on = true;
      k.expect(fnxs_turn_on(&k.h) == -1 && (k.reg(0, 2, false, 0) & 1), "an FPGA that does not turn on passes for on");
      k.h.p.write = write;
      k.start_over();
      break;
    }
    case 20:                               // turned off with an address that the shell has not taken yet and nothing else outstanding: it is not stopped
      k.mem.aw_shut = true; k.traffic = true; k.steps(1000); k.traffic = false;
      k.reg(0, 2, true, 0); k.steps(3000);
      k.expect(!(k.reg(0, 3, false, 0) & 2), "stopped with a write address waiting");
      k.mem.aw_shut = false; k.steps(1000); k.expect(k.reg(0, 3, false, 0) == 2, "it does not stop");
      k.start_over();
      break;
    case 21:                               // the session goes up at every turn-on, the same in all of them: one more than the highest, and after 0xFFFF it goes back to 1
      for (int g = 0; g < 3; g++) {
        uint32_t before = k.h.session; k.turn_off(); k.new_channels();
        if (g == 1) { k.reg(1, 6, true, 700); before = 700; }
        if (g == 2) { k.reg(2, 6, true, 0xFFFF); before = 0; }
        k.turn_on();
        for (int f = 0; f < 3; f++) k.expect(k.reg(f, 6, false, 0) == before + 1 && k.h.session == before + 1, "session");
      }
      k.run_all(); k.check_end();
      break;
    case 22: {                             // register 7: how often a poll, how long a credit waits
      Channel z{1, 0, 0, 77, 200, 0, 0, 0}; k.departure[1].clear(); k.channels.assign(1, z); k.departure[1][77] = 0;
      for (int w : {0, 300, 5000}) {
        k.reg(0, 7, true, 48 | (uint32_t)w << 16); uint32_t p = k.reg(0, 18, false, 0); uint64_t t0 = k.mem.cycle;
        k.raw_credits[0].push_back({1, 77}); while (k.reg(0, 18, false, 0) == p && k.mem.cycle - t0 < 9000) {}
        int t = (int)(k.mem.cycle - t0) - w; k.expect(t >= 0 && t < 40, "wait of a credit"); k.steps(3000);
      }
      for (int every : {48, 200, 1000}) {
        k.reg(0, 7, true, every | 64 << 16); k.steps(1500); uint64_t p = k.mem.p[0].polls; k.steps(every * 20); int s = (int)(k.mem.p[0].polls - p);
        k.expect(s >= 19 && s <= 21, "cadence of the polls");
      }
      break;
    }
    case 23: {                             // messages with the right CRC and one wrong field, and bells of the other session or impossible: neither the FPGA nor the host takes them
      auto header = [&](uint8_t *t, int from, int bad) {         // `bad`: 1 magic, 2 session, 3 sender, 4 credits, 5 lines past the tail, 0 right
        memset(t, 0, 128); uint32_t w0 = (bad == 1 ? 0x5847u : FNXS_MAGIC) | (uint32_t)(k.h.session + (bad == 2)) << 16, w1 = POS0 | (uint32_t)(from + (bad == 3)) << 24;
        memcpy(t, &w0, 4); memcpy(t + 4, &w1, 4); t[16] = bad == 5; t[17] = bad == 4 ? 17 : 0;
        uint32_t s = 0xFFFFFFFFu; if (bad == 5) s = fnxs_crc(s, t + 64, 64); s = ~fnxs_crc(s, t, 64); memcpy(t + 20, &s, 4);
      };
      uint64_t s = (uint64_t)k.h.session << 48, one = s | (uint64_t)POS0 << 24 | ((POS0 + 1) & 0xFFFFFF);
      fnxs_lot l; uint8_t *rings = k.h.virt[H]; uint64_t *bell = k.bell_at(0, H);
      for (uint64_t v : std::initializer_list<uint64_t>{one + (1ull << 48), one + 512, s | (uint64_t)((POS0 + 3) & 0xFFFFFF) << 24 | POS0}) {
        header(rings, 0, 0); *bell = v; k.expect(!fnxs_receive(&k.h, 0, &l) && !k.h.messages && k.h.f[0].peer_tail == POS0 && k.h.f[0].head_to == POS0, "the host believes a wrong bell");
        k.expect(k.h.error == (v >> 48 == k.h.session), "error of the host for an impossible bell"); k.h.error = 0;
      }
      for (int m : {1, 2, 3, 4, 5, 0}) {
        header(rings, 0, m); *bell = one; int r = fnxs_receive(&k.h, 0, &l);
        k.expect(r == 0 && k.h.messages == (m == 0), m ? "the host takes a wrong message" : "bench: the right message does not pass");
      }
      rings = k.h.virt[1]; bell = k.bell_at(0, 1);
      for (int m : {1, 2, 3, 4, 0}) {
        header(rings, 0, m); for (int i = 0; i < 2000; i++) { *bell = one; k.step(); }
        k.expect(k.reg(1, 20, false, 0) == (m == 0), m ? "the FPGA takes a wrong message" : "bench: the right message does not pass");
      }
      k.expect(k.reg(1, 22, false, 0) > 4, "bench: no reread");
      k.start_over();
      break;
    }
    case 24: {                             // one reread, then everything arrives and silence for more than 3 x 2^18 cycles: no error 6. Meanwhile one bell every 512 cycles
      for (auto &z : k.channels) z.left = z.s == 0 && z.d == 1 ? 20 : 0;
      k.mem.late = 1; k.reread_ok = true; k.run_all(); k.steps(20000);
      uint32_t p = k.reg(0, 19, false, 0); uint64_t t0 = k.mem.cycle; k.steps(850000);
      int d = (int)(k.reg(0, 19, false, 0) - p) - (int)((k.mem.cycle - t0) / 512);
      k.expect(d >= -1 && d <= 1, "one bell every 512 cycles"); k.expect(k.errors(1) == 0, "error 6 without a reason");
      k.check_end(); k.expect(k.rereads > 0, "bench: no reread");
      break;
    }
    case 25: {                             // register 23: a lot ready and the ring full, every cycle counts
      for (int j = 0; j < 3; j++) for (int i = 0; i < 200; i++) raw(0, 255, j, i, i == 199);
      for (int i = 0; i < 3000; i++) k.step();                  // the host does not read
      uint32_t p = k.reg(0, 23, false, 0); for (int i = 0; i < 5000; i++) k.step();
      int d = (int)(k.reg(0, 23, false, 0) - p); k.expect(d >= 5000 && d <= 5002, ("cycles without room: " + std::to_string(d)).c_str());
      k.start_over(); k.expect(k.reg(0, 23, false, 0) < 5000, "bench: register 23 not cleared");
      break;
    }
    case 26: {                             // the credits alone get their turn even with the channel always full of lots for somebody else
      for (int n : {8, 9, 10, 15}) {
        Conf d = Direct::base(3); d.a = 11; d.credit_delay = 0; d.gaps = 0; d.t.lr0 = d.t.lr1 = 50; d.t.v1 = 0;
        Run z(d, 5); std::vector<std::array<int, 3>> l(24, {0, 1, n}); l.push_back({2, 0, 1}); only_these(z, l, 60);
        z.channels.back().q = z.channels.back().cred = 1; z.traffic = true; z.go(); z.check_end();
        k.expect(!z.broken(), z.why().c_str()); k.expect(z.credit_latency[2] < 420, ("a credit alone waits " + std::to_string(z.credit_latency[2]) + " cycles").c_str());
      }
      break;
    }
    case 27:                               // a new program with fewer FPGAs than the one before: they are all turned off; without `all` it does not say "stopped"
      k.h.n = 2; k.expect(fnxs_turn_off(&k.h) == 0 && k.reg(2, 3, false, 0) == 2, "an FPGA that is not used stays on");
      { auto read = k.h.p.read; auto wait = k.h.p.wait_us; k.h.p.wait_us = [](void *, unsigned) {};
        k.h.p.read = [](void *t, int f, unsigned r) { return f == 2 ? 0xFFFFFFFFu : ((Run *)t)->reg(f, r, false, 0); };
        k.expect(fnxs_turn_off(&k.h) == -1, "an FPGA that is not used and does not stop passes"); k.h.p.read = read; k.h.p.wait_us = wait; }
      k.h.all = 0; k.expect(fnxs_turn_off(&k.h) == -1, "a forgotten `all` passes");
      k.h.n = k.h.all = 3; k.start_over();
      break;
    case 28: {                             // the host: more than 255 lines do not go, and the one after does
      static uint8_t d[256 * 64]; k.expect(fnxs_send(&k.h, 1, 1, 1, 1, 256, d) == -1 && k.h.error == 4 && k.h.f[1].tail == POS0, "the host sends 256 lines");
      k.h.error = 0; k.run_all(); k.check_end();
      break;
    }
    case 29: {                             // `head` is given back every quarter of a ring, not later
      Conf d = duration_conf(2, 1, 0); d.a = 9; d.credit_delay_min = 60000; Run z(d, 5); only_these(z, std::vector<std::array<int, 3>>(20, {0, 1, 20}), 4);
      z.traffic = true; int worst = 0;
      while (!z.broken() && z.lots_ok < 80) { z.step(); z.host(); worst = std::max(worst, (int)(z.lots_ok * 21 - z.mem.rings[0][1].head)); if (z.mem.cycle > 200000) z.bad("slow"); }
      k.expect(!z.broken(), z.why().c_str()); k.expect(worst < 128 + 21 + 40, ("lines read and not told: " + std::to_string(worst)).c_str());
      break;
    }
    case 30: {                             // the same for the host
      Conf d = duration_conf(1, 1, 0); d.a = 9; d.credit_delay_min = 60000;
      Run z(d, 5); only_these(z, std::vector<std::array<int, 3>>(20, {0, H, 20}), 4);
      z.traffic = true; uint64_t t0 = z.mem.cycle; while (!z.broken() && z.lots_ok < 80 && z.mem.cycle - t0 < 50000) { z.step(); z.host(); }
      k.expect(!z.broken(), z.why().c_str()); k.expect(z.mem.cycle - t0 < 6000, ("towards the host, slow flow with the small ring: " + std::to_string(z.mem.cycle - t0)).c_str());
      break;
    }
    case 31:                               // `idle` also waits for the lines for itself that the machine has not taken yet
      k.mac[0].stalled_until = ~0ull; for (int i = 0; i < 6; i++) raw(0, 0, 1, i, i == 5);
      k.send_raw(0); k.steps(200); k.expect(k.reg(0, 3, false, 0) == 1, "`idle` with lines queued for itself");
      k.start_over();
      break;
    case 32: {                             // very slow responses: at most 32 outstanding writes (the referee checks it)
      Conf d = Direct::base(3); d.t.lw0 = d.t.lw1 = 3000; d.credit_delay = 0;
      Lap g = one_lap(d, 5, std::vector<std::array<int, 3>>(40, {0, 1, 1}), 4); k.expect(g.good, g.why.c_str());
      break;
    }
    case 33: {                             // a shell that takes the address only when it sees the data,
      Conf d = Direct::base(3); d.t.aw_waits_w = true; d.t.ready = 4;
      Run z(d, 5); z.turn_off(); z.new_channels(); z.turn_on(); z.traffic = true; z.go(); z.check_end(); k.expect(!z.broken(), z.why().c_str());
      break;
    }
    case 34: case 36: {                    // one credit for 1 and one for 2, from 0, in two awkward cases
      k.channels.clear(); for (int i = 0; i < 9; i++) { k.arrival[i].clear(); k.departure[i].clear(); }
      k.channels.push_back({1, 0, 0, 111, 9, 0, 0, 0}); k.departure[1][111] = 0; k.channels.push_back({2, 0, 0, 222, 9, 0, 0, 0}); k.departure[2][222] = 1;
      if (num == 34) {                     // 0 turns off with W still and the two messages queued: each one arrives where it must
        k.mem.w_shut = true; k.raw_credits[0].push_back({1, 111}); k.raw_credits[0].push_back({2, 222}); k.send_raw(0); k.steps(300);
        k.reg(0, 2, true, 0); k.steps(20); k.mem.w_shut = false; k.steps(4000);
        k.expect(k.reg(0, 3, false, 0) == 2 && k.channels[0].cred == 1 && k.channels[1].cred == 1, "turned off with messages queued");
      } else {                             // machine 1 takes no lines, the ring from 0 to 1 is full: the credit for 2 goes all the same, the one for 1 does not
        k.mac[1].stalled_until = ~0ull; for (int j = 0; j < 14; j++) for (int i = 0; i < 127; i++) raw(0, 1, j, i, i == 126);
        for (int i = 0; i < 6000; i++) k.step();
        k.raws[0].clear(); k.raw_credits[0].push_back({1, 111}); k.raw_credits[0].push_back({2, 222}); for (int i = 0; i < 6000; i++) k.step();
        k.expect(k.channels[0].cred == 0, "bench: the ring is not full"); k.expect(k.channels[1].cred == 1, "a full ring stops the credits for the others");
      }
      k.start_over();
      break;
    }
    case 35:                               // a shell that takes very few reads at once: slow, but everything arrives
      for (int n : {1, 3, 6}) for (int every : {1, 48}) {
        Conf d = duration_conf(2, 1, 0); d.t.reads = n; d.cadence = every | 64 << 16;
        Lap g = one_lap(d, 5, {{0, 1, 20}, {1, 0, 20}, {0, H, 5}}, 10); k.expect(g.good, g.why.c_str());
      }
      break;
    case 37:                               // `idle` halfway through a lot is not true, not even if the machine stops there
      k.steps(1000); raw(0, 1, 1, 0, false); k.send_raw(0); k.steps(500); k.expect(k.reg(0, 3, false, 0) == 1, "`idle` halfway through a lot");
      k.start_over();
      break;
    case 38: {                             // more than 1,024 credits each way: the queues of the host wrap around
      Conf d = Direct::base(1); d.max_channels = 4; d.lots = 1; d.lines = 2; d.q = 4; d.to_self = 0; d.credit_delay = 20; Run z(d, 5); z.turn_off(); z.new_channels();
      for (auto &y : z.channels) y.left = 2500;
      z.turn_on(); z.traffic = true; z.go(); z.check_end(); k.expect(!z.broken(), z.why().c_str());
      break;
    }
    case 39: {                             // the host does not turn on if an FPGA is not stopped or if its own numbers are wrong, and touches nothing
      k.traffic = true; k.go(2000); uint16_t s = k.h.session;
      k.expect(fnxs_turn_on(&k.h) == -1 && k.h.session == s && k.errors(0) == 0, "it turns on again without turning off");
      k.run_all(); k.check_end(); k.traffic = false; k.turn_off();
      for (int a : {8, 16}) { k.h.a = a; k.expect(fnxs_turn_on(&k.h) == -1, "a wrong `a` passes"); }
      k.h.a = 9;
      for (int n : {0, 4, 9}) { k.h.n = n; k.expect(fnxs_turn_on(&k.h) == -1, "a wrong `n` passes"); }
      k.h.n = 3; k.mem.on = true; k.reg(2, 2, true, 1); k.h.n = 2; k.expect(fnxs_turn_on(&k.h) == -1, "it turns on with an FPGA of the machine still on");
      k.h.n = 3; k.expect(k.h.session == s, "it touched something"); k.start_over();
      break;
    }
    case 40:                               // a new program with fewer FPGAs: nobody writes any more to those of before
      k.traffic = true; k.go(2000); k.traffic = false; k.turn_off(); k.h.n = k.c.n = 2; k.new_channels(); k.turn_on(); k.run_all(); k.check_end();
      break;
    case 41: {                             // the two queues of the host full (1,024 credits): error bit 1, nothing is lost
      for (int i = 0; i < FNXS_CREDIT_QUEUE; i++) k.expect(fnxs_give_back(&k.h, 0, (uint16_t)i) == 1, "the queue to give back fills up too early");
      k.expect(!k.h.error && !fnxs_give_back(&k.h, 0, 9) && k.h.error == 2, "one credit too many to give back passes");
      k.h.f[0].rr = k.h.f[0].rw; k.h.error = 0;
      for (int i = 0; i < 1100; i++) k.raw_credits[0].push_back({255, (uint16_t)i});
      fnxs_lot l; uint16_t c1; int seen = 0; uint64_t t0 = k.mem.cycle;
      while (!k.h.error && k.mem.cycle - t0 < 40000) { k.step(); fnxs_receive(&k.h, 0, &l); }
      k.expect(k.h.error == 2 && k.h.f[0].aw - k.h.f[0].ar <= FNXS_CREDIT_QUEUE && k.h.f[0].aw > FNXS_CREDIT_QUEUE - 16, "queue of the credits got back full: the error is missing");
      k.h.error = 0;
      while (seen < 1100 && k.mem.cycle - t0 < 80000 && !k.broken()) {
        while (fnxs_take_credit(&k.h, 0, &c1)) k.expect(c1 == seen++, "a credit lost or out of order");
        k.step(); fnxs_receive(&k.h, 0, &l);
      }
      k.expect(seen == 1100, "credits lost with the queue full"); k.start_over();
      break;
    }
    case 42: {                             // the reader goes round the participants: six send all the time, 7 one lot at a time and it does not wait for them to finish
      Run z(duration_conf(8, 1, 0), 1); std::vector<std::array<int, 3>> l;
      for (int f = 0; f < 6; f++) for (int j = 0; j < 8; j++) l.push_back({f, 6, 20});
      l.push_back({7, 6, 1}); only_these(z, l, 60); for (auto &y : z.channels) y.q = y.cred = 8;
      z.channels.back().q = z.channels.back().cred = 1; z.traffic = true; uint64_t u = z.mem.cycle, worst = 0, before = 0; int seen = 0;
      while (!z.broken() && seen < 6 && worst < 20000) {
        z.step(); z.host(); worst = std::max(worst, z.mem.cycle - u);
        if (z.channels.back().arrival != before) { before = z.channels.back().arrival; u = z.mem.cycle; seen++; }
      }
      k.expect(!z.broken(), z.why().c_str()); k.expect(worst < 20000, "a sender waits for the others to finish");
      break;
    }
    case 43: {                             // SLVERR with credible data: they are discarded all the same. A header, a line, a poll
      int broken_n = 0;
      for (int what : {0, 1}) {
        Run z(Direct::base(2), 5); only_these(z, {{0, 1, 100}}, 1); uint64_t start = z.h.phys[1] + fnxs_ring_offset(z.h.a, 0);
        bool done = false; z.reread_ok = true;
        // the credit goes back to 0 in a message of one line only; the lines from 64 on arrive in a read without a header
        z.mem.breaks = [&](int f, int id, uint64_t addr) { bool v = !done && id < 24 && (what ? f == 1 && addr >= start + 4096 && addr < start + 32768 : f == 0); done |= v; return v; };
        int f = what; z.traffic = true; z.go(); uint32_t e = z.reg(f, 4, false, 0), ri = z.reg(f, 22, false, 0); z.reg(f, 4, true, e); z.check_end(); broken_n += done;
        k.expect(!z.broken(), z.why().c_str()); k.expect(ri == 1 && e == 4, what ? "a line with SLVERR passes" : "a header with SLVERR passes");
      }
      // the ring from 0 to 1 is full and 1 is stalled; a poll with SLVERR tells 0 that 1 has read everything: if it believes it, it writes over
      k.mac[1].stalled_until = ~0ull; for (int j = 0; j < 20; j++) for (int i = 0; i < 127; i++) raw(0, 1, j, i, i == 126);
      for (int i = 0; i < 8000; i++) k.step();
      bool done = false; k.mem.breaks = [&](int f, int id, uint64_t) { bool v = !done && f == 0 && id >= 24; done |= v; return v; };
      k.mem.lie = [&](uint8_t *d) { uint64_t v; memcpy(&v, d + 8, 8); v = (v & ~(0xFFFFFFull << 24)) | ((k.mem.rings[0][1].written + POS0) & 0xFFFFFF) << 24; memcpy(d + 8, &v, 8); };
      for (int i = 0; i < 4000; i++) k.step();
      k.expect(broken_n + done == 3 && k.errors(0) == 4, "bench: the case did not come up"); k.mem.breaks = nullptr; k.mem.lie = nullptr;
      k.raws[0].clear(); k.start_over();
      break;
    }
    default: k.bad("no such case");
  }
  return {!k.broken(), k.why(), k.mem.cycle, k.lots_ok, k.credits_ok, k.rereads};
}
