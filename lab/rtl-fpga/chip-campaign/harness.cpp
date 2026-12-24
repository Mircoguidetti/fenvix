// Runs one chip in Verilator under the input rules of RULES.md. Registers are read through VPI, so the same source works for every chip.
// Arguments: SEED TICKS REGISTERS.txt SAMPLE RESET_EVERY. ports.inc is written by campaign.py: drive() sets the inputs, watch() reads the outputs, show() gives both to the trace.
#include "Vt.h"
#include "verilated.h"
#include "verilated_vpi.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <memory>
#include <random>
#include <algorithm>
#include <map>
#include <set>
#include <string>
#include <vector>

static uint64_t digest = 1469598103934665603ULL;
static void mix(uint32_t v) { digest = (digest ^ v) * 1099511628211ULL; }

struct Reg { vpiHandle h; int words; std::vector<uint32_t> first, moved, real;   // real: the bits written on a clock edge
   std::string name; bool memory; };
static std::mt19937_64 rng;
static uint32_t rnd() { return static_cast<uint32_t>(rng()); }

// a valid RV32IM instruction, never one that stops the core for good (WFI, MRET outside a trap, fences are left out)
static uint32_t rv32() {
  const uint32_t rd = rnd() & 31, a = rnd() & 31, b = rnd() & 31, f = rnd() & 7, i = rnd();
  switch (rnd() % 12) {
    case 0: return i & 0xfffff000 | rd << 7 | 0x37;                                      // LUI
    case 1: return i & 0xfffff000 | rd << 7 | 0x17;                                      // AUIPC
    case 2: return (i & 0x07cff000) << 0 | rd << 7 | 0x6f;                               // JAL forward, aligned to 4
    case 3: { static const int k[] = {0, 1, 4, 5, 6, 7}; return b << 20 | a << 15 | k[rnd() % 6] << 12 | (i & 0xe) << 8 | 0x63 & 0xfffffdff; }
    case 4: { static const int k[] = {0, 1, 2, 4, 5}; return (i & 0xffc) << 20 | (i >> 12 & 1 ? a : 0) << 15 | k[rnd() % 5] << 12 | rd << 7 | 0x03; }
    case 5: return (i & 0x7f) << 25 | b << 20 | (i >> 12 & 1 ? a : 0) << 15 | (rnd() % 3) << 12 | (i >> 8 & 0x1c) << 7 | 0x23;
    case 6: { static const int k[] = {0x300, 0x304, 0x305, 0x340, 0x341, 0x342, 0xb00, 0xc00}; return k[rnd() & 7] << 20 | a << 15 | (1 + rnd() % 3) << 12 | rd << 7 | 0x73; }
    case 7: return 1u << 25 | b << 20 | a << 15 | f << 12 | rd << 7 | 0x33;              // M
    case 8: case 9: return ((f == 0 || f == 5) && (i & 1) ? 0x40000000 : 0) | b << 20 | a << 15 | f << 12 | rd << 7 | 0x33;
    default: if (f == 1) return b << 20 | a << 15 | 1 << 12 | rd << 7 | 0x13;
      if (f == 5) return (i & 1) << 30 | b << 20 | a << 15 | 5 << 12 | rd << 7 | 0x13;
      return (i & 0xfff) << 20 | a << 15 | f << 12 | rd << 7 | 0x13;
  }
}

// a valid OpenRISC (ORBIS32) instruction
static uint32_t or1k() {
  const uint32_t d = (rnd() & 31) << 21, a = (rnd() & 31) << 16, b = (rnd() & 31) << 11, i = rnd() & 0xffff;
  switch (rnd() % 14) {
    case 0: return 0x06u << 26 | d | i;                                                   // l.movhi
    case 1: return (rnd() & 1 ? 0x04u : 0x03u) << 26 | (i & 0xff);                        // l.bf, l.bnf forward
    case 2: return 0x21u << 26 | d | a | (i & 0xfffc);                                    // l.lwz
    case 3: return 0x35u << 26 | d | a | b | (i & 0x7fc);                                 // l.sw
    case 4: return (0x39u << 26) | (rnd() % 6) << 21 | a | b;                             // l.sf*
    case 5: return 0x2eu << 26 | d | a | (rnd() % 3) << 6 | (i & 31);                     // l.slli, l.srli, l.srai
    case 6: return 0x38u << 26 | d | a | b | 3u << 8 | 6u;                                // l.mul
    case 7: return 0x30u << 26 | (i & 0x3e0) << 16 | a | b | (i & 0x7ff);                 // l.mtspr
    case 8: return 0x2du << 26 | d | a | i;                                               // l.mfspr
    case 9: case 10: return 0x38u << 26 | d | a | b | (rnd() % 6);                        // l.add ... l.xor
    case 11: return 0x2bu << 26 | d | a | i;                                              // l.xori
    default: return 0x27u << 26 | d | a | i;                                              // l.addi
  }
}

// TRACE=FILE writes every value of the run for `campaign.py compare`. Text, one thing for each line, only what changed is written again:
//   sample N LAST                  inputs and outputs are written at every tick, registers when tick % N is 0 and at the tick LAST, memories at LAST
//   = NUMBER KIND WIDTH NAME MASK  a signal: in, out, reg, mem. MASK (hexadecimal): the bits that are compared; the others are not registers
//   ! TEXT                         something that the trace does not hold
//   @ TICK, then NUMBER VALUE      from here on no more of the lines above
//   end
static FILE* out = nullptr; static bool listing = true; static std::vector<std::vector<uint32_t>> before; static std::vector<std::string> listed; static size_t next = 0;
static std::vector<std::string> missing;             // what the trace cannot hold: it is written in it, so that the comparison can say it
static std::string wrong; static bool now = false;   // WRONG=TICK:NAME writes that signal inverted at that tick: the test of the comparison (test_compare.py)
static void hex(const std::vector<uint32_t>& v) { for (size_t w = v.size(); w--;) fprintf(out, "%08x", v[w]); fputc('\n', out); }
static void put(const char* kind, const std::string& name, int width, std::vector<uint32_t> v, const std::vector<uint32_t>* mask = nullptr) {
  v.resize((width + 31) / 32);
  if (now && name == wrong) for (auto& x : v) x = ~x;
  if (width % 32) v.back() &= (1u << width % 32) - 1;
  if (listing) {
    std::vector<uint32_t> all(v.size(), ~0u); if (width % 32) all.back() = (1u << width % 32) - 1;
    fprintf(out, "= %zu %s %d %s ", before.size(), kind, width, name.c_str()); hex(mask ? *mask : all); before.emplace_back(); listed.push_back(name); return;
  }
  const size_t i = next++; if (i >= listed.size() || listed[i] != name) { fprintf(stderr, "trace: %s has the number of another signal\n", name.c_str()); exit(1); }
  if (v == before[i]) return;
  before[i] = v; fprintf(out, "%zu ", i); hex(v);
}
static void cannot(const char* why, const std::string& name, long bits) { fprintf(stderr, "# %s: %s %ld\n", why, name.c_str(), bits); missing.push_back(name + " " + why); }
#include "ports.inc"

static void words(vpiHandle array, std::vector<vpiHandle>& out) {
  vpiHandle it = vpi_iterate(vpiReg, array);
  while (vpiHandle h = it ? vpi_scan(it) : nullptr) { if (vpi_get(vpiType, h) == vpiRegArray) words(h, out); else out.push_back(h); }
}

static std::set<std::string> found;   // the lines of the list that some variable of the chip answered to
static std::set<std::string> names;   // module and variable, to notice a width that the list does not have
static int lost = 0;
static std::map<std::string, long> unread; static long still = 0;   // unpacked structs: VPI cannot read them, so their bits count as never moved

static void collect(vpiHandle scope, const std::map<std::string, std::vector<uint32_t>>& want, std::vector<Reg>& regs, std::set<std::string>& seen, const std::string& above) {
  if (!seen.insert(vpi_get_str(vpiFullName, scope)).second) return;
  // a generate block has no module of its own: its variables belong to the module above
  const char* def = vpi_get(vpiType, scope) == vpiModule ? vpi_get_str(vpiDefName, scope) : nullptr;
  const std::string module = def && *def ? def : above;
  vpiHandle it = vpi_iterate(vpiReg, scope);
  while (vpiHandle h = it ? vpi_scan(it) : nullptr) {
    const bool array = vpi_get(vpiType, h) == vpiRegArray;
    const auto real = want.find(module + " " + vpi_get_str(vpiName, h) + " " + std::to_string(array ? 0 : vpi_get(vpiSize, h)));
    if (real != want.end()) found.insert(real->first);
    if (real == want.end()) {
      const auto hidden = unread.find(module + " " + vpi_get_str(vpiName, h));
      if (hidden != unread.end()) { cannot("not readable, counted as never moved", vpi_get_str(vpiFullName, h), hidden->second); still += hidden->second; found.insert(hidden->first); continue; }
      if (names.count(module + " " + vpi_get_str(vpiName, h))) { cannot("another width", vpi_get_str(vpiFullName, h), vpi_get(vpiSize, h)); ++lost; }
      continue;
    }
    if (!array && std::all_of(real->second.begin(), real->second.end(), [](uint32_t x) { return !x; })) continue;   // a plain wire at this width
    if (!array) {   // a value that VPI refuses is named and makes the chip not ready
      s_vpi_value v; v.format = vpiVectorVal; vpi_get_value(h, &v); s_vpi_error_info e;
      if (vpi_chk_error(&e)) { cannot("not read", vpi_get_str(vpiFullName, h), 0); ++lost; continue; }
    }
    Reg r; r.h = h; r.memory = array; r.real = real->second; r.words = r.memory ? 0 : (vpi_get(vpiSize, h) + 31) / 32; r.name = vpi_get_str(vpiFullName, h);
    r.first.assign(r.words, 0); r.moved.assign(r.words, 0); regs.push_back(r);
  }
  for (int kind : {vpiModule, vpiInternalScope}) {
    vpiHandle inner = vpi_iterate(kind, scope);
    while (vpiHandle h = inner ? vpi_scan(inner) : nullptr) collect(h, want, regs, seen, module);
  }
}

int main(int argc, char** argv) {
  const int seed = atoi(argv[1]), ticks = atoi(argv[2]), sample = atoi(argv[4]), every = atoi(argv[5]);
  rng.seed(seed);
  auto context = std::make_unique<VerilatedContext>(); context->randReset(0); context->fatalOnError(false); context->fatalOnVpiError(false); context->assertOn(false);
  auto top = std::make_unique<Vt>(context.get(), "TOP");
  std::map<std::string, std::vector<uint32_t>> want;   // "MODULE NAME WIDTH" -> the real bits, 32 at a time from the lowest
  { std::ifstream f(argv[3]); std::string m, v, w, x;
    while (f >> m >> v >> w >> x) {
      if (w[0] == '-') { unread[m + " " + v] = -std::stol(w); continue; }
      std::vector<uint32_t> bits; for (long i = x.size(); i > 0; i -= 8) bits.push_back(std::stoul(x.substr(std::max(0L, i - 8), std::min(8L, i)), nullptr, 16));
      bits.resize((std::stoi(w) + 31) / 32); want[m + " " + v + " " + w] = bits; names.insert(m + " " + v); } }
  if (const char* path = getenv("TRACE")) { out = fopen(path, "w"); if (!out) { perror(path); return 1; } }
  if (const char* w = getenv("WRONG")) wrong = strchr(w, ':') + 1;
  std::vector<Reg> regs; std::set<std::string> seen;
  const auto value = [](vpiHandle h, int words, const std::vector<uint32_t>* real) {
    s_vpi_value v; v.format = vpiVectorVal; vpi_get_value(h, &v); std::vector<uint32_t> x(words);
    for (int w = 0; w < words; ++w) x[w] = v.value.vector[w].aval & (real ? (*real)[w] : ~0u);
    return x;
  };
  const auto registers = [&](bool memories) {
    for (auto& r : regs) {
      if (!r.memory) { put("reg", r.name, vpi_get(vpiSize, r.h), value(r.h, r.words, &r.real), &r.real); continue; }
      std::vector<vpiHandle> all; if (memories) words(r.h, all);
      for (vpiHandle h : all) { const int size = vpi_get(vpiSize, h); put("mem", vpi_get_str(vpiFullName, h), size, value(h, (size + 31) / 32, nullptr)); }
    }
  };
  const auto traced = [&](int t) {      // the memories only at the end: they are listed last, so that the numbers of the others do not change
    if (listing) {
      fprintf(out, "sample %d %d\n", sample, ticks - 1);
      std::stable_partition(regs.begin(), regs.end(), [](const Reg& r) { return !r.memory; }); show(top.get()); registers(true); listing = false;
      for (const auto& m : missing) fprintf(out, "! %s\n", m.c_str());
    }
    now = !wrong.empty() && t == atoi(getenv("WRONG"));
    fprintf(out, "@ %d\n", t); next = 0; show(top.get()); if (t % sample == 0 || t == ticks - 1) registers(t == ticks - 1);
  };
  int again = 0; bool started = false;
  for (int t = 0; t < ticks; ++t) {
    bool reset = seed == 2 ? t >= 8 && t < 20 : t < 12;
    if (t >= 20 && t % 2 == 0 && !again && rnd() % (every / 2) == 0) again = 4;   // on even ticks, because the inputs change only there
    if (again) { reset = true; --again; }
    drive(top.get(), t, seed, reset);
    top->eval(); context->timeInc(1);
    if (!started) {
      vpiHandle it = vpi_iterate(vpiModule, nullptr);
      while (vpiHandle h = it ? vpi_scan(it) : nullptr) collect(h, want, regs, seen, "");
      started = true;
      for (auto& w : want) if (!found.count(w.first) && (w.second.empty() || std::any_of(w.second.begin(), w.second.end(), [](uint32_t x) { return x; }))) { cannot("in the list but not in the chip", w.first, 0); ++lost; }
      for (auto& w : unread) if (!found.count(w.first)) { cannot("in the list but not in the chip", w.first, 0); ++lost; }
    }
    watch(top.get(), t);
    if (out) traced(t);
    if (t % sample && t != ticks - 1) continue;
    for (auto& r : regs) {
      if (r.memory) continue;
      s_vpi_value v; v.format = vpiVectorVal; vpi_get_value(r.h, &v);
      for (int w = 0; w < r.words; ++w) { const uint32_t x = v.value.vector[w].aval; if (!t) r.first[w] = x; r.moved[w] |= (x ^ r.first[w]) & r.real[w]; mix(x); }
    }
  }
  long bits = still, moved = 0, memories = 0, membits = 0, memmoved = 0;
  for (auto& r : regs) {
    if (r.memory) {
      ++memories; std::vector<vpiHandle> all; words(r.h, all);
      for (vpiHandle h : all) {
        s_vpi_value v; v.format = vpiVectorVal; vpi_get_value(h, &v); const int size = vpi_get(vpiSize, h); membits += size;
        bool any = false; for (int w = 0; w < (size + 31) / 32; ++w) { mix(v.value.vector[w].aval); any |= v.value.vector[w].aval != 0; }
        if (any) memmoved += size;
      }
      continue;
    }
    int size = 0, here = 0;
    for (uint32_t m : r.moved) here += __builtin_popcount(m);
    for (uint32_t m : r.real) size += __builtin_popcount(m);
    bits += size; moved += here;
    if (getenv("DUMP")) { s_vpi_value v; v.format = vpiHexStrVal; vpi_get_value(r.h, &v); fprintf(stderr, "= %s %s\n", r.name.c_str(), v.value.str); }   // to see where a chip stopped
    if (here * 2 < size) fprintf(stderr, "%s %d/%d\n", r.name.c_str(), here, size);
  }
  printf("{\"seed\": %d, \"ticks\": %d, \"registers\": %zu, \"bits\": %ld, \"moved\": %ld, \"memories\": %ld, \"memory_bits\": %ld, \"memory_words_used_bits\": %ld, \"lost\": %d, \"digest\": \"%016llx\"}\n",
         seed, ticks, regs.size() - memories, bits, moved, memories, membits, memmoved, lost, static_cast<unsigned long long>(digest));
  if (out) { fputs("end\n", out); if (ferror(out) | fclose(out)) { perror("trace"); return 1; } }
  top->final();
}
