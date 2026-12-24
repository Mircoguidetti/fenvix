// Memories and random programs for the two large cores whose memory is outside the chip (Snitch and BlackParrot).
// Every answer depends only on the seed and on what the chip asked, so the same seed gives the same run.
#pragma once
#include <deque>

template <class W> static uint64_t take(const W& w, int low, int width) {
  uint64_t v = 0;
  for (int i = 0; i < width; ++i) v |= uint64_t(w[(low + i) / 32] >> (low + i) % 32 & 1) << i;
  return v;
}
template <class W> static void place(W& w, int low, int width, uint64_t v) {
  for (int i = 0; i < width; ++i) { const uint32_t bit = 1u << (low + i) % 32; w[(low + i) / 32] = (v >> i & 1) ? w[(low + i) / 32] | bit : w[(low + i) / 32] & ~bit; }
}

// a whole job for Snitch's DMA, as consecutive instructions: what it does to the data on the way, from where, to where, how much. The amounts are small, or one job would last for the whole run
static std::deque<uint32_t> copy() {
  const auto lui = [](uint32_t rd, uint32_t v) { return v << 12 | rd << 7 | 0x37; };
  const auto addi = [](uint32_t rd, uint32_t rs, uint32_t v) { return v << 20 | rs << 15 | rd << 7 | 0x13; };
  const auto dma = [](uint32_t op, uint32_t rs1, uint32_t rs2, uint32_t rd) { return op << 25 | rs2 << 20 | rs1 << 15 | rd << 7 | 0x2b; };
  const uint32_t kind = rnd() % 4, mode = rnd() % 4, side = 64 >> mode, channel = 0, out = rnd() % 0x18;      // side: elements in one side of the 64 byte tile
  std::deque<uint32_t> job;
  if (kind == 0) job = {addi(28, 0, 0x08), dma(0x0a, 28, 0, 0)};                          // a plain copy
  else job = {lui(28, mode << 4), addi(28, 28, 0x50), lui(29, side), addi(29, 29, side), dma(0x0a, 28, 29, 0)};      // a matrix turned over
  const uint32_t more[] = {lui(28, 0x80000 + (rnd() & 0xff)), dma(0x00, 28, 0, 0), lui(28, 0x10000 + out), dma(0x01, 28, 0, 0)};
  job.insert(job.end(), more, more + 4);
  if (kind) { job.push_back(lui(28, 1)); job.push_back(addi(28, 28, 0u - (4096 - side * side * (1u << mode)) & 0xfff)); job.push_back(dma(0x02, 28, channel, 30)); }
  else {                                                                                  // sometimes in two dimensions
    const uint32_t rest[] = {addi(28, 0, 64 * (rnd() % 16)), addi(29, 0, 64 * (rnd() % 16)), dma(0x06, 28, 29, 0), addi(28, 0, 1 + rnd() % 8), dma(0x07, 28, 0, 0), addi(28, 0, 1 + rnd() % 512), dma(0x02, 28, channel | (rnd() & 2), 30)};
    job.insert(job.end(), rest, rest + 7);
  }
  const uint32_t wait[] = {addi(28, 0, 0), dma(0x04, 0, 2, 28), 0xfe0e1ee3};              // waits until the DMA is free (bnez x28, -4), as programs do; the cores without a DMA skip the question and find 0
  job.insert(job.end(), wait, wait + 3);
  return job;
}

// one instruction of an endless RISC-V program that never leaves the memory it knows: x2 holds the data address and x3 the bits that turn
// the floating point on, x4 belongs to the trap handler of the first line. `wide` adds the 64-bit instructions.
static uint32_t program(bool wide, uint32_t data) {
  const uint32_t rd = 5 + rnd() % 27, a = rnd() & 31, b = rnd() & 31, c = rnd() & 31, f = rnd() & 7, i = rnd(), s = rnd() & 1, rm = (rnd() & 1) ? 7 : rnd() % 5;
  const uint32_t w = wide && (i & 1) ? 0x08 : 0; static const uint32_t half[] = {0, 1, 4, 5, 6, 7};
  const uint32_t fmt = wide ? s : rnd() & 3;                                              // Snitch also has 16 and 8 bit formats
  static std::deque<uint32_t> next; if (!wide && !next.empty()) { const uint32_t n = next.front(); next.pop_front(); return n; }      // the rest of a DMA job
  if (!wide && rnd() % 4 == 0) {                                                          // what only Snitch has: vectors in one register, its DMA, its streams
    static const uint32_t vector[] = {0x41, 0x42, 0x43, 0x46, 0x47, 0x48, 0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x50, 0x51, 0x52};
    if (rnd() % 8) return vector[rnd() % 14] << 25 | b << 20 | a << 15 | f << 12 | c << 7 | 0x33;
    if (rnd() % 4) { next = copy(); const uint32_t n = next.front(); next.pop_front(); return n; }
    return ((2 + rnd() % 8) << 5 | rnd() % 3) << 20 | a << 15 | 2 << 12 | 0x2b;
  }
  switch (rnd() % 24) {
    case 0: return wide ? ((rnd() % 33) * 64 - 1024) << 20 | 2 << 15 | 2 << 7 | 0x13 : data & 0xfffff000 | 2 << 7 | 0x37;
    case 1: return 6 << 12 | 3 << 7 | 0x37;
    case 2: return 0x001u << 20 | a << 15 | 1 << 12 | rd << 7 | 0x73;                          // fflags
    case 3: { static const uint32_t csr[] = {0x001, 0x002, 0x003, 0x340, 0x341, 0x342, 0xb00, 0xb02}; return rnd() & 1 ? 0x300u << 20 | 3 << 15 | 2 << 12 | 0x73 : csr[rnd() & 7] << 20 | a << 15 | (1 + rnd() % 3) << 12 | rd << 7 | 0x73; }
    case 4: return i & 0xfffff000 | rd << 7 | 0x37;
    case 5: return b << 20 | a << 15 | half[rnd() % 6] << 12 | (i & 8 | 4) << 8 | 0x63;
    case 6: return (rnd() & 1 ? 8u : 12u) << 20 | rd << 7 | 0x6f;
    case 7: case 8: return (i & 0xff) << 23 | 2 << 15 | (wide && s ? 3 : 2) << 12 | rd << 7 | 0x03;
    case 9: return (i & 0x3f) << 26 | b << 20 | 2 << 15 | (wide && s ? 3 : 2) << 12 | (i >> 6 & 3) << 10 | 0x23;
    case 10: return (i & 0xff) << 23 | 2 << 15 | (2 + s) << 12 | c << 7 | 0x07;
    case 11: return (i & 0x3f) << 26 | b << 20 | 2 << 15 | (2 + s) << 12 | (i >> 6 & 3) << 10 | 0x27;
    case 12: return 1u << 25 | b << 20 | a << 15 | (w ? (f & 3 ? 4 + (f & 3) : 0) : f) << 12 | rd << 7 | 0x33 | w;
    case 13: case 14: return ((f == 0 || f == 5) && s ? 0x40000000u : 0) | b << 20 | a << 15 | f << 12 | rd << 7 | 0x33;
    case 15: case 16: if ((f & 3) == 1) return (f == 5 ? s << 30 : 0) | b << 20 | a << 15 | f << 12 | rd << 7 | 0x13; return (i & 0xfff) << 20 | a << 15 | f << 12 | rd << 7 | 0x13;
    case 17: case 18: { static const uint32_t op[] = {0x43, 0x47, 0x4b, 0x4f}; return (i & 31) << 27 | fmt << 25 | b << 20 | a << 15 | rm << 12 | c << 7 | op[f & 3]; }
    case 19: { static const uint32_t op[] = {0x00, 0x04, 0x08, 0x0c}; return op[f & 3] << 25 | fmt << 25 | b << 20 | a << 15 | rm << 12 | c << 7 | 0x53; }
    case 20: return (f & 1 ? 0x10u << 25 | b << 20 | a << 15 | (rnd() % 3) << 12 : 0x14u << 25 | b << 20 | a << 15 | (rnd() & 1) << 12) | fmt << 25 | c << 7 | 0x53;
    case 21: return 0x68u << 25 | fmt << 25 | (rnd() % (wide ? 4 : 2)) << 20 | a << 15 | (s && !wide ? 0 : rm) << 12 | c << 7 | 0x53;
    case 22: return f & 1 ? 0x60u << 25 | fmt << 25 | (rnd() & 1) << 20 | a << 15 | rm << 12 | rd << 7 | 0x53 : (wide && s ? 0x79u : 0x78u) << 25 | a << 15 | c << 7 | 0x53;
    default: return f & 1 ? 0x2cu << 25 | s << 25 | a << 15 | rm << 12 | c << 7 | 0x53 : s ? 0x21u << 25 | a << 15 | c << 7 | 0x53 : 0x20u << 25 | 1 << 20 | a << 15 | rm << 12 | c << 7 | 0x53;
  }
}

// the first 64 bytes: a jump over the trap handler (skip the instruction and go on), then the trap vector, the floating point and the data address
static uint32_t first(bool wide, int i) {
  static const uint32_t w[] = {0x0140006f, 0x34102273, 0x00420213, 0x34121073, 0x30200073, 0x00000217, 0xff020213, 0x30521073, 0x000061b7, 0x3001a073, 0x40080137, 0x00111113};
  return i == 10 && !wide ? 0x10000137 : i == 11 && !wide ? 0x13 : i < 12 ? w[i] : 0x13;
}

// An AXI memory behind the packed structs of the PULP typedefs. It answers in order, after a random wait. Reads give a program.
template <int ID, int ADDR, int DATA, int USER> struct Axi {
  static constexpr int AR = ID + ADDR + 29 + USER, AW = AR + 6, W = DATA + DATA / 8 + 1 + USER, B = ID + 2 + USER, R = ID + DATA + 3 + USER;
  static constexpr int REQUEST = AW + 1 + W + 1 + 1 + AR + 1 + 1, RESPONSE = 4 + B + 1 + R;
  struct Burst { uint32_t id; int left; uint64_t address; };
  std::deque<Burst> reads; std::deque<uint32_t> writes; int data = 0; bool r = false, b = false, r_taken = false, b_taken = false; uint32_t word[DATA / 32] = {};
  // before the clock edge: what will be accepted at this edge
  template <class Q> void ask(const Q& q) {
    if (take(q, 1, 1)) reads.push_back({uint32_t(take(q, 2 + AR - ID, ID)), int(take(q, 2 + USER + 21, 8)) + 1, take(q, 2 + USER + 29, ADDR)});
    r_taken = r && take(q, 0, 1); b_taken = b && take(q, 2 + AR, 1);
    if (take(q, 3 + AR, 1) && take(q, 4 + AR + USER, 1)) ++data;
    const int aw = 4 + AR + W + 1;
    if (take(q, aw - 1, 1)) { const uint32_t id = take(q, aw + AW - ID, ID); writes.push_back(id); if (take(q, aw + USER + 5, 1)) reads.push_back({id, 1, 0}); }
  }
  template <class P> void answer(P& p, bool reset, bool wide, uint32_t address) {
    if (reset) { reads.clear(); writes.clear(); data = 0; r = b = false; }
    if (r_taken && r) { r = false; if (--reads.front().left == 0) reads.pop_front(); }
    if (b_taken && b) { b = false; writes.pop_front(); --data; }
    r_taken = b_taken = false;
    if (!r && !reads.empty() && rnd() % 8) { r = true; for (int i = 0; i < DATA / 32; ++i) word[i] = !reads.front().address && i < 2 ? (i ? 0x00020067 : 0x80000237) /* jump to 0x80000000 */ : reads.front().address == 0x80000000 && i < 16 ? first(wide, i) : program(wide, address + (rnd() & 0x1f000)); }
    if (!b && !writes.empty() && data > 0 && rnd() % 8) b = true;
    for (int i = 0; i < (RESPONSE + 31) / 32; ++i) p[i] = 0;
    place(p, RESPONSE - 3, 3, 7);                                                          // always ready
    place(p, 1 + R + B, 1, b); if (b) place(p, 1 + R + USER + 2, ID, writes.front());
    place(p, R, 1, r);
    if (r) { place(p, R - ID, ID, reads.front().id); for (int i = 0; i < DATA / 32; ++i) place(p, USER + 3 + 32 * i, 32, word[i]); place(p, USER, 1, reads.front().left == 1); }
  }
};

// The outside of BlackParrot: configuration writes that start the core, the main memory behind the level 2 cache, and a device that answers every request.
struct Parrot {
  int step = 0, wait = 40; int beat = 0; bool offered = false, sent = false, reading[2] = {}, given[2] = {}, asked = false, back = false; int left[2] = {}; uint32_t word[2][4] = {}, header[3] = {}, reply[4] = {}; bool taken = false, line[2] = {}, got[2] = {};
  template <class T> void ask(const T* t) {
    sent = t->mem_fwd_ready_and_o; taken = back && t->mem_rev_ready_and_o;
    for (int k = 0; k < 2; ++k) {
      line[k] = !left[k] && (t->dma_pkt_v_o >> k & 1); got[k] = left[k] && (reading[k] ? given[k] && (t->dma_data_ready_and_o >> k & 1) : t->dma_data_v_o >> k & 1);
      if (line[k]) { reading[k] = !take(t->dma_pkt_o, 39 * k + 38, 1); left[k] = -4; }
    }
    asked = !back && t->mem_fwd_v_o; if (asked) for (int i = 0; i < 3; ++i) header[i] = t->mem_fwd_header_o[i];
  }
  template <class T> void answer(T* t, bool reset) {
    static const uint64_t setup[][2] = {{0x200010, 0x80000000}, {0x200208, 1}, {0x200408, 1}, {0x200608, 1}, {0x200008, 0}};
    if (reset) *this = Parrot();
    else {
      if (offered && sent) ++step;
      if (wait) --wait;                                                                  // the chip takes some cycles to leave its reset
      if (taken) back = false;
      if (asked) { back = true; for (uint32_t& x : reply) x = program(true, 0); }
      for (int k = 0; k < 2; ++k) {
        if (left[k] < 0) { left[k] = 4; given[k] = false; }
        else if (got[k]) { --left[k]; given[k] = false; }
        if (left[k] && reading[k] && !given[k] && rnd() % 8) { given[k] = true; for (uint32_t& x : word[k]) { x = beat < 16 ? first(true, beat) : program(true, 0); ++beat; } }                   // the first line read is the first one of the program
      }
    }
    asked = taken = sent = false; got[0] = got[1] = false;
    t->mem_fwd_v_i = offered = !reset && !wait && step < 5; const int n = step < 5 ? step : 4;
    for (int i = 0; i < 3; ++i) t->mem_fwd_header_i[i] = 0;
    for (int i = 0; i < 4; ++i) t->mem_fwd_data_i[i] = i & 1 ? 0 : uint32_t(setup[n][1]);
    place(t->mem_fwd_header_i, 0, 4, 1); place(t->mem_fwd_header_i, 8, 40, setup[n][0]); place(t->mem_fwd_header_i, 48, 3, 3);
    t->mem_rev_ready_and_i = 1; t->mem_fwd_ready_and_i = !back; t->mem_rev_v_i = back;
    for (int i = 0; i < 3; ++i) t->mem_rev_header_i[i] = header[i];
    for (int i = 0; i < 4; ++i) t->mem_rev_data_i[i] = reply[i];
    t->dma_pkt_ready_and_i = (left[0] ? 0 : 1) | (left[1] ? 0 : 2);
    t->dma_data_v_i = (left[0] && reading[0] && given[0] ? 1 : 0) | (left[1] && reading[1] && given[1] ? 2 : 0);
    t->dma_data_ready_and_i = (left[0] && !reading[0] ? 1 : 0) | (left[1] && !reading[1] ? 2 : 0);
    for (int k = 0; k < 2; ++k) for (int i = 0; i < 4; ++i) t->dma_data_i[4 * k + i] = word[k][i];
  }
};
