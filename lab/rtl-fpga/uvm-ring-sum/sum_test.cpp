// The sums of the rings with random traffic, good and forbidden: pk_logic in Verilator, clocked, read by the real pk_attach.cpp at random stops.
//   no false alarm    at every stop the sums must be equal, whatever goes by on the channels
//   faults            at some stops the same state is read again with a fault in what is read; it must stop, or change nothing of what UVM gets
// Usage: sum_test MODE SEED CYCLES FAULTS          MODE 0 good messages only, 1 a wrong bit now and then, 2 often, 3 as 1 with buses that do not take answers,
//                                               4 stories, one for each SEED: a chip that uses numbers again too early, until a place is written again before its answer is recorded
//        sum_test vector < the lines VECTOR and VECTORBUS of check_sum.py
// Exit 0: no false alarm, no fault missed. FAULTS: how many faults to try (0: none).
#define TAPS_TEST                       // pk_attach.cpp without its socket
#include "pk_attach.cpp"
#include "shadow.h"
#include <memory>
#include <random>
extern "C" int pk_next(int *, int *, int *, int *, int *, int *, int *, int *, int *, int *, svBitVecVal *, svBitVecVal *, long long *, svBitVecVal *);
extern "C" void pk_need(int, int *, int *);
extern "C" void pk_give_ready(int, long long);
extern "C" void pk_give_delay(int, int);
extern "C" void pk_run(int, svBit);

namespace {
std::mt19937_64 dice;
bool one_in(uint64_t n) { return dice() % n == 0; }
uint64_t low(int n) { return n >= 64 ? ~0ull : (1ull << n) - 1; }

// ---- a core: fields of tile_tl_t (tile_port.py), the first one at the top
struct Field { char channel; const char *name; int width; };
const Field FIELDS[] = {
    {'a', "valid", 1}, {'a', "ready", 1}, {'a', "opcode", 3}, {'a', "param", 3}, {'a', "size", 4}, {'a', "source", 2}, {'a', "address", 32}, {'a', "mask", 8}, {'a', "data", 64}, {'a', "corrupt", 1},
    {'b', "valid", 1}, {'b', "ready", 1}, {'b', "opcode", 3}, {'b', "param", 2}, {'b', "size", 4}, {'b', "source", 2}, {'b', "address", 32}, {'b', "mask", 8}, {'b', "data", 64}, {'b', "corrupt", 1},
    {'c', "valid", 1}, {'c', "ready", 1}, {'c', "opcode", 3}, {'c', "param", 3}, {'c', "size", 4}, {'c', "source", 2}, {'c', "address", 32}, {'c', "data", 64}, {'c', "corrupt", 1},
    {'d', "valid", 1}, {'d', "ready", 1}, {'d', "opcode", 3}, {'d', "param", 2}, {'d', "size", 4}, {'d', "source", 2}, {'d', "sink", 3}, {'d', "denied", 1}, {'d', "data", 64}, {'d', "corrupt", 1},
    {'e', "valid", 1}, {'e', "ready", 1}, {'e', "sink", 3}};
struct Beat { uint64_t valid = 0, ready = 0, opcode = 0, param = 0, size = 0, source = 0, address = 0, mask = 0, data = 0, corrupt = 0, sink = 0, denied = 0; };
uint64_t &field(Beat &b, const std::string &n) {
    return n == "valid" ? b.valid : n == "ready" ? b.ready : n == "opcode" ? b.opcode : n == "param" ? b.param : n == "size" ? b.size : n == "source" ? b.source : n == "address" ? b.address
         : n == "mask" ? b.mask : n == "data" ? b.data : n == "corrupt" ? b.corrupt : n == "sink" ? b.sink : b.denied;
}
struct Core {
    Seen port;
    struct Open { bool on = false; Beat m; } a[4], c[4], probe[8], sink[8];
    struct Going { bool on = false; Beat m; int left = 0; } going[4];           // a, b, c, d
    static int beats(const Beat &m, bool data) { return data && m.size > 3 ? 1 << (m.size - 3) : 1; }
    void drive(int dirt) {
        auto start = [&](int ch, Beat m, bool data) { going[ch] = {true, m, beats(m, data)}; };
        auto address = [&](uint64_t size) { return (0x80000000u | (dice() & 0x1ffff)) & ~low((int)size); };
        const int s = (int)(dice() % 4), t = (int)(dice() % 8);
        const bool forbidden = dirt && one_in(40);
        Beat m;
        if (!going[0].on && !a[s].on && one_in(3)) {                            // Get, PutFull, AcquireBlock
            m.source = (uint64_t)s; m.opcode = one_in(3) ? 6 : one_in(3) ? 0 : 4; m.size = m.opcode == 6 ? 6 : dice() % 7; m.address = address(m.size);
            start(0, m, m.opcode == 0);
        }
        if (!going[1].on && !probe[t].on && one_in(12)) {
            m = {}; m.opcode = 6; m.param = dice() % 3; m.size = 6; m.address = address(6);
            bool twice = false;
            for (auto &p : probe) twice |= p.on && p.m.address == m.address;
            if (!twice) start(1, m, false);
        }
        if (!going[2].on && one_in(3)) {
            m = {}; m.size = forbidden ? 7 + dice() % 3 : 6;
            if (probe[t].on && one_in(2)) { m.opcode = 4 + dice() % 2; m.param = 5; m.address = probe[t].m.address; m.source = dice() % 4; start(2, m, m.opcode & 1); }
            else if (!c[s].on) { m.opcode = 6 + dice() % 2; m.param = dice() % 6; m.address = address(6); m.source = (uint64_t)s; start(2, m, m.opcode & 1); }
        }
        if (!going[3].on && one_in(2)) {
            const int r = (int)(dice() % 4);
            m = {}; m.source = (uint64_t)r;
            if (c[r].on && one_in(2)) { m.opcode = 6; m.size = c[r].m.size; start(3, m, false); }
            else if (a[r].on && (a[r].m.opcode != 6 || !sink[t].on)) {
                const Beat &q = a[r].m;
                m.size = forbidden ? 7 + dice() % 3 : q.size; m.sink = (uint64_t)t; m.opcode = q.opcode == 6 ? 5 : q.opcode == 4 ? 1 : 0;
                start(3, m, m.opcode != 0);
            }
        }
        Beat now[5];
        for (int ch = 0; ch < 4; ch++) if (going[ch].on) { now[ch] = going[ch].m; now[ch].valid = !one_in(4); }
        for (int i = 0; i < 8; i++) if (sink[i].on && one_in(4)) { now[4].valid = 1; now[4].sink = (uint64_t)i; }
        for (auto &b : now) { b.ready = !one_in(4); b.data = one_in(6) ? 0 : one_in(6) ? 1ull << dice() % 64 : dice(); }
        for (int ch = 0; ch < 5; ch++) if (now[ch].valid && now[ch].ready) {    // what a good core remembers
            const Beat &b = now[ch];
            const bool first = ch < 4 && going[ch].left == beats(going[ch].m, ch == 0 ? b.opcode == 0 : ch == 2 ? b.opcode & 1 : ch == 3 && (b.opcode == 1 || b.opcode == 5));
            const bool last = ch < 4 && --going[ch].left == 0;
            if (ch == 0 && first) a[b.source] = {true, b};
            if (ch == 1) probe[std::find_if(probe, probe + 7, [](Open &p) { return !p.on; }) - probe] = {true, b};
            if (ch == 2 && first && b.opcode > 5) c[b.source] = {true, b};
            if (ch == 2 && last && b.opcode < 6) for (auto &p : probe) if (p.on && p.m.address == b.address) p.on = false;
            if (ch == 3 && first && b.opcode == 6) c[b.source].on = false;
            if (ch == 3 && first && b.opcode == 5) sink[b.sink] = {true, b};
            if (ch == 3 && last && b.opcode != 6) a[b.source].on = false;
            if (ch == 4) sink[b.sink].on = false;
            if (last) going[ch].on = false;
        }
        if (dirt && one_in((uint64_t)dirt)) {                                   // a wrong bit, not in the data
            const Field *f;
            do f = &FIELDS[dice() % std::size(FIELDS)]; while (f->width == 64);
            field(now[f->channel - 'a'], f->name) ^= 1ull << dice() % (uint64_t)f->width;
        }
        if (dirt && one_in(3000)) *this = [&] { Core k; k.port = port; return k; }();
        uint32_t w[14] = {};
        int at = 435;
        for (auto &f : FIELDS) { const uint64_t x = field(now[f.channel - 'a'], f.name); for (int i = f.width - 1; i >= 0; i--) { at--; w[at / 32] |= (uint32_t)(x >> i & 1) << at % 32; } }
        for (int i = 0; i < 14; i++) port.put(0, i, w[i]);
    }
};

// ---- a bus: requests of the chip; the logic answers
struct Bus {
    std::map<std::string, Seen> s;
    bool on = false;
    Beat m;
    int left = 0, deaf = 0;
    bool busy = true;                   // mmio stops the chip at every answer: with little traffic there the rings of the cores can fill
    uint64_t see(const std::string &n) { return s[n].word(0, 0) | (uint64_t)s[n].word(0, 1) << 32; }
    void put(const std::string &n, uint64_t x) { s[n].put(0, 0, (uint32_t)x); s[n].put(0, 1, (uint32_t)(x >> 32)); }
    // MODE 4, stories. The first ones are fixed: number 0 is used again while it is open, so the checks of the answers lag behind the answers; then the chip sends requests until a place is
    // written again before its own answer is recorded. 1: the new request is left halfway. 2: it ends in the same cycle in which the answer is recorded.
    // 3: the new request is late as well, and is covered in its turn. 4: more answers than places between two stops. From 5 on, odd: the same idea
    // with everything drawn: how many requests, which number is used again, the lengths, how many answers are taken, and the two channels as they come at the end. Even: the chip now takes
    // few answers and sends requests until almost no place is left, now takes some, with numbers used again and lengths of every kind.
    // From 3000 on: 64 requests without an answer once, so an error 11 and no place covered; then only good traffic, with long times between the stops, for the pointers of some stops before.
    int sent = 0, beat = 0;
    long after = 0, hold = 0, goal = 0, wait = 0, again = 0, slow = 0, answers = 0, step = 0;
    bool drain = false;
    void story(long which) {
        const uint64_t dp = see("dp");
        answers += ((long)dp - answers) & 127;
        Beat b;
        b.opcode = 4; b.address = 0x80000000u; b.mask = 0xff; b.data = 0x1111u * (uint64_t)(sent + 1) + (uint64_t)beat;
        if (which == 1) {
            const bool third = dp >= 3 && (after || sent == 4), all = sent == 65;
            if (third) after++;
            if (all) b.opcode = 0;
            b.size = all || sent == 1 ? 6 : sent == 2 ? 5 : 3; b.source = sent == 2 ? 0 : (uint64_t)sent % 16;
            b.valid = sent < 4 || (after && sent < 65) || (all && beat < 3); b.ready = (sent >= 4 && !after) || (all && beat >= 3);
        } else if (which == 2) {
            after++;
            b.size = sent == 1 || sent == 9 ? 6 : 3; b.source = sent == 9 ? 0 : sent < 10 ? (uint64_t)sent : sent < 65 ? 9 + (uint64_t)sent % 6 : 15;
            if (sent < 10) b.valid = 1;
            else if (sent < 65) { b.ready = dp < 9; b.valid = dp >= 9; }
            else { if (!hold) hold = after; const bool now = after > hold + 1200 && see("d_valid") && see("a_ready"); b.valid = now && sent == 65; b.ready = now || sent > 65; }
        } else if (which == 3) {                // two laps, in steps: up to request SEND[step], answers up to HOLD[step], and then a pause
            static const long SEND[] = {10, 10, 66, 66, 66, 73, 73, 73, 129, 129}, HOLD[] = {0, 4, 4, 4, 60, 60, 60, 68, 68, 74}, PAUSE[] = {0, 0, 0, 1200, 0, 0, 0, 0, 1200, 0};
            const long over = answers - (long)see("d_valid"), n = sent;
            after++;
            if (step < 9 && n >= SEND[step] && over >= HOLD[step] && after > PAUSE[step] && (step != 8 || beat >= 3)) { step++; after = 0; }
            const bool part = n == 129;
            b.opcode = part ? 0 : 4; b.size = n == 1 || n == 9 || n == 65 || n == 72 || part ? 6 : 3;
            b.source = (uint64_t)(n == 0 || n == 9 ? 0 : n == 1 ? 5 : n == 64 || n == 72 ? 11 : n == 65 ? 10 : n < 5 ? n : n < 9 ? n + 1 : 12 + n % 4);
            b.valid = part ? step >= 8 && beat < 3 : n < SEND[step]; b.ready = over < HOLD[step]; b.data = dice();
        } else if (which == 4) {                // 128 requests and no answer taken, so the logic takes the full table for an empty one; then a request and an answer in every cycle
            b.size = 3; b.source = (uint64_t)sent % 16;
            if (sent >= 128) after++;
            b.ready = after > 0; b.valid = sent < 128 || (after > 12 && sent < 200); b.data = dice();
        } else if (which >= 3000) {
            const bool flood = sent < 64;
            if (!on) {
                int f = -1;
                for (int i = 0; i < 16 && f < 0; i++) if (!(see("o_v") >> ((sent + i) & 15) & 1)) f = (sent + i) & 15;
                if (flood) f = sent % 16; else if (after < 400) { after++; f = -1; } else if (which % 2 && !one_in(6)) f = -1;
                if (f >= 0) { m = {}; m.address = 0x80000000u; m.opcode = 4; m.size = 3; m.source = (uint64_t)f; on = true; }
            }
            b = m; b.mask = 0xff; b.data = dice(); b.valid = on; b.ready = !flood;
            if (b.valid && see("a_ready")) { on = false; sent++; }
        } else if (which % 2) {
            if (!goal || sent >= slow + 67) {                                   // the late answer is the one of request slow; when its story is over, another one begins
                again = sent + (long)(dice() % 4); slow = again + 1 + (long)one_in(4); goal = slow + 3 + (long)(dice() % 8); hold = slow + 2 + (long)(dice() % (uint64_t)(goal - slow - 1));
            }
            if (!on) {
                m = {}; m.address = 0x80000000u; m.opcode = sent > slow + 62 && one_in(2) ? 0 : 4;
                m.size = sent == slow || sent == goal - 1 || sent > slow + 62 ? 3 + dice() % 4 : 3;
                m.source = sent == goal - 1 ? (uint64_t)(again % 16) : one_in(20) ? dice() % 16 : (uint64_t)sent % 16;
                on = true; left = m.opcode == 0 && m.size > 3 ? 1 << (m.size - 3) : 1;
            }
            const bool full = sent >= slow + 64;                                      // sent: how many requests are over
            b = m; b.mask = 0xff; b.data = dice();
            b.valid = on && (sent < goal || (answers >= hold && (!full || one_in(3)))); b.ready = full ? one_in(3) : sent >= goal && answers < hold;
            if (b.valid && see("a_ready") && --left == 0) { on = false; sent++; }
        } else {
            const uint64_t held = (see("ap") - see("free_to")) & 127;
            if (drain ? (long)held <= goal || --wait < 0 : (long)held >= goal) { drain = !drain; goal = drain ? (long)held - 1 - (long)(dice() % (one_in(2) ? 4 : 50)) : 52 + (long)(dice() % 12); wait = 300; }
            if (!on && (drain ? one_in(6) : !one_in(10))) {
                m = {}; m.source = sent < 16 && !one_in(6) ? (uint64_t)sent : dice() % 16; m.opcode = one_in(3) ? 0 : 4; m.size = one_in(2) ? 3 : 3 + dice() % 4; m.address = address_of((int)m.size);
                on = true; left = m.opcode == 0 && m.size > 3 ? 1 << (m.size - 3) : 1;
            }
            b = m; b.mask = 0xff; b.data = dice(); b.valid = on && !one_in(5); b.ready = drain ? !one_in(5) : one_in(30);
            if (b.valid && see("a_ready") && --left == 0) { on = false; sent++; }
        }
        for (const char *f : {"valid", "opcode", "param", "size", "source", "address", "mask", "data", "corrupt"}) put(std::string("a_") + f, field(b, f));
        put("d_ready", b.ready);
        if (which < 5 && b.valid && see("a_ready")) { if (sent == (which == 1 ? 65 : which == 3 ? 129 : -1)) beat++; else sent++; }
    }
    static uint64_t address_of(int size) { return (0x80000000u | (dice() & 0x1ffff)) & ~low(size); }
    void drive(int dirt, bool flood) {
        if (!on && (busy ? !one_in(3) : one_in(400))) {
            const uint64_t src = dice() % 16;
            if (!(see("o_v") >> src & 1) || (flood && deaf) || (dirt && one_in(200))) {
                m = {}; m.source = src; m.opcode = one_in(3) ? 4 : dice() % 2; m.size = dirt && one_in(30) ? 7 : dice() % 7;
                m.address = (0x80000000u | (dice() & 0x1ffff)) & ~(dirt && one_in(30) ? 0 : low((int)m.size));
                on = true; left = m.opcode < 2 && m.size > 3 ? 1 << (m.size - 3) : 1;
            }
        }
        if (flood && !deaf && one_in(3000)) deaf = 1500;
        if (deaf) deaf--;
        Beat b = m;
        b.valid = on && !one_in(4); b.ready = !deaf && !one_in(4); b.data = one_in(6) ? 0 : dice();
        b.mask = m.size >= 3 ? 0xff : ((1u << (1u << m.size)) - 1) << (m.address & 7 & ~low((int)m.size)) & 0xff;
        if (m.opcode == 1 && on) b.mask &= dice();
        if (b.valid && see("a_ready") && --left == 0) on = false;
        if (dirt && one_in((uint64_t)dirt)) { const char *f[] = {"valid", "opcode", "param", "size", "source", "address", "mask", "corrupt"}; const int w[] = {1, 3, 3, 3, 4, 32, 8, 1}; const int i = (int)(dice() % 8); field(b, f[i]) ^= 1ull << dice() % (uint64_t)w[i]; }
        for (const char *f : {"valid", "opcode", "param", "size", "source", "address", "mask", "data", "corrupt"}) put(std::string("a_") + f, field(b, f));
        put("d_ready", b.ready);
    }
};

std::string packets() {                 // everything UVM would get
    std::string all;
    int v[10], kind;
    for (;;) {
        svBitVecVal data[16] = {}, mask[2] = {}, text[10] = {};
        long long err = 0;
        std::fill(v, v + 10, 0);
        if (!(kind = pk_next(v, v + 1, v + 2, v + 3, v + 4, v + 5, v + 6, v + 7, v + 8, v + 9, data, mask, &err, text))) return all;
        all.append((char *)&kind, sizeof kind).append((char *)v, sizeof v).append((char *)data, sizeof data).append((char *)mask, sizeof mask).append((char *)&err, sizeof err).append((char *)text, sizeof text);
    }
}

// ---- faults in what is read. A packet: where its words are in the answer to a READ
struct Packet { uint32_t ring, slot; size_t at, words; int cycle_at; bool bus, data_unsummed; };     // cycle_at: first bit of the cycle
enum Fault { BIT, BITS2, APART, BURST, WORD, WORDS, SHIFT, PACKETS, REPEAT, OTHER, OTHER_NOW, LAP, LAP_NOW, SUM, MORE, FEWER, WHOLE_RING, OLD, KINDS };
const char *KIND[KINDS] = {"one wrong bit", "two wrong bits", "a wrong bit in each of two packets of a ring", "wrong bits within 64 in a row", "a wrong word", "two words of a packet change places", "every word takes the next one", "two packets of a ring change places",
    "a packet twice", "a packet of another ring", "a packet of another ring, with the right cycle", "a packet of the lap before", "a packet of the lap before, with the right cycle", "the sum itself, one bit", "pointer one more", "pointer one less", "a whole ring of another core, records, pointer and sum", "the pointers of a bus of some stops before"};
std::map<std::pair<uint32_t, uint32_t>, std::vector<uint32_t>> lap;         // ring and slot: what was read there last
std::vector<Packet> find(const Message &q, const Message &a) {
    std::vector<Packet> v;
    size_t at = 0;
    for (size_t i = 0; i < q.words.size(); i += 2) {
        const Name &n = A.names[q.words[i]];
        auto ends = [&](const char *e) { return n.name.size() > strlen(e) && !n.name.compare(n.name.size() - strlen(e), std::string::npos, e); };
        if (ends("c_head") || ends("d_head")) { v.push_back({q.words[i], q.words[i + 1], at, 3 + 16, 50, false, false}); v.back().data_unsummed = a.words[at + 2] >> 18 & 1; }
        if (ends("event_q")) { v.push_back({q.words[i], q.words[i + 1], at, 2 + 3 + 24, 6, true, false}); const uint32_t h = a.words[at + 3]; v.back().data_unsummed = (h >> 10 & 7) < 2 && (h >> 4 & 7) == 7; }
        at += (size_t)(n.width + 31) / 32;
    }
    return v;
}
void set_bits(uint32_t *w, int at, int n, uint32_t x) { for (int i = 0; i < n; i++) { uint32_t &y = w[(at + i) / 32]; y = (y & ~(1u << (at + i) % 32)) | (x >> i & 1) << (at + i) % 32; } }
bool strike(Fault k, const Message &q, Message &a, bool &unsummed) {         // false: not possible here. unsummed: the words of the message are not in the sum
    const auto v = find(q, a);
    if (v.empty()) return false;
    const Packet &p = v[dice() % v.size()];
    uint32_t *w = &a.words[p.at];
    unsummed = p.data_unsummed;
    auto word = [&](size_t j) { return p.bus ? w + 5 + 3 * j : w + 3 + 2 * j; };
    auto put = [&](const Packet &to, const std::vector<uint32_t> &from, bool now) {
        uint32_t *d = &a.words[to.at];
        const uint32_t cycle = (uint32_t)bits(d, to.cycle_at, 32), slot = d[0] & 63;
        std::copy(from.begin(), from.end(), d);
        if (now) { set_bits(d, to.cycle_at, 32, cycle); if (to.bus) set_bits(d, 0, 6, slot); }
    };
    auto copy_of = [&](const Packet &x) { return std::vector<uint32_t>(a.words.begin() + (long)x.at, a.words.begin() + (long)(x.at + x.words)); };
    auto real_bit = [&] {                                                   // a bit that exists in one of the memories
        for (;;) {
            const size_t b = dice() % (32 * p.words);
            if (p.bus ? (b < 38 || (b >= 64 && b < 152) || (b >= 160 && (b - 160) % 96 < 72)) : (b < 83 || b >= 96)) return b;
        }
    };
    switch (k) {
    case BIT: { const size_t b = real_bit(); w[b / 32] ^= 1u << b % 32; return true; }
    case BITS2: { const size_t b = real_bit(); size_t c; do c = real_bit(); while (c == b); w[b / 32] ^= 1u << b % 32; w[c / 32] ^= 1u << c % 32; return true; }
    case APART: {                                                           // half of the times, on a bus, where they would cancel if the ring moved on by only 128 bits for each request
        const Packet *x = nullptr;
        for (auto &y : v) if (y.ring == p.ring && y.at > p.at) { x = &y; break; }
        if (!x) return false;
        uint32_t *z = &a.words[x->at];
        unsummed |= x->data_unsummed;
        auto words_of = [](const uint32_t *h) { return __builtin_popcount(h[3] >> 13 & 255); };
        auto bank_of = [&](const uint32_t *h, int back) { return ((h[2] >> 3 & 7) + (uint32_t)(words_of(h) - 1 - back)) & 7; };
        if (p.bus && one_in(2)) {
            const int back = (int)(dice() % 8), bit = (int)(dice() % 64), place = 72 * back + bit + 128;
            if (back >= words_of(w) || place / 72 >= words_of(z)) return false;
            w[5 + 3 * bank_of(w, back) + (uint32_t)bit / 32] ^= 1u << bit % 32;
            z[5 + 3 * bank_of(z, place / 72) + (uint32_t)(place % 72) / 32] ^= 1u << place % 72 % 32;
            return true;
        }
        const size_t b = real_bit(), c = real_bit();
        w[b / 32] ^= 1u << b % 32; z[c / 32] ^= 1u << c % 32; return true; }
    case BURST: {
        const bool head = one_in(2);
        uint32_t *x = head ? (p.bus ? w + 2 : w) : word(dice() % 8);
        const int width = head ? (p.bus ? 88 : 83) : p.bus ? 72 : 64, n = 2 + (int)(dice() % 63), at = (int)(dice() % (uint64_t)(width - n + 1));
        const uint64_t e = dice() | 1 | 1ull << (n - 1);
        for (int i = 0; i < n; i++) x[(at + i) / 32] ^= (uint32_t)(e >> i & 1) << (at + i) % 32;
        return true; }
    case WORD: { uint32_t *x = word(dice() % 8); x[0] = (uint32_t)dice(); x[1] = (uint32_t)dice(); return true; }
    case WORDS: { const size_t i = dice() % 8, j = (i + 1 + dice() % 7) % 8; std::swap_ranges(word(i), word(i) + (p.bus ? 3 : 2), word(j)); return true; }
    case SHIFT: for (size_t j = 0; j < 7; j++) std::copy_n(word(j + 1), p.bus ? 3 : 2, word(j)); return true;
    case PACKETS: case REPEAT: {
        std::vector<Packet> same;
        for (auto &x : v) if (x.ring == p.ring && x.at != p.at) same.push_back(x);
        if (same.empty()) return false;
        const Packet &x = same[dice() % same.size()];
        const auto mine = copy_of(p), other = copy_of(x);
        put(p, other, false); if (k == PACKETS) put(x, mine, false);
        unsummed |= x.data_unsummed; return true; }
    case OTHER: case OTHER_NOW: {
        std::vector<Packet> others;
        for (auto &x : v) if (x.ring != p.ring && x.bus == p.bus) others.push_back(x);
        if (others.empty()) return false;
        const Packet &x = others[dice() % others.size()];
        put(p, copy_of(x), k == OTHER_NOW); unsummed |= x.data_unsummed; return true; }
    case LAP: case LAP_NOW: { auto it = lap.find({p.ring, p.slot}); if (it == lap.end()) return false; put(p, it->second, k == LAP_NOW); return true; }
    default: return false;
    }
}
}  // namespace

int main(int argc, char **argv) {
    if (argc == 2 && std::string(argv[1]) == "vector") {
        auto numbers = [](const char *name, size_t n) {
            char what[16] = "";
            std::vector<uint64_t> v(n);
            bool good = scanf("%15s", what) == 1 && std::string(what) == name;
            for (auto &x : v) { unsigned long long y = 0; good &= scanf("%llx", &y) == 1; x = y; }
            return good ? v : std::vector<uint64_t>{};
        };
        const auto b = numbers("VECTORBUS", 21), v = numbers("VECTOR", 12);
        bool good = b.size() && v.size();
        if (good) {
            const uint32_t h[3] = {(uint32_t)v[1], (uint32_t)(v[1] >> 32), (uint32_t)v[2]}, e[2] = {(uint32_t)b[1], (uint32_t)(b[1] >> 32)}, g[3] = {(uint32_t)b[2], (uint32_t)(b[2] >> 32), (uint32_t)b[3]};
            uint32_t d[16], w[24];
            for (int i = 0; i < 16; i++) d[i] = (uint32_t)(v[3 + i / 2] >> 32 * (i % 2));
            for (int i = 0; i < 8; i++) { w[3 * i] = (uint32_t)b[4 + 2 * i]; w[3 * i + 1] = (uint32_t)(b[4 + 2 * i] >> 32); w[3 * i + 2] = (uint32_t)b[5 + 2 * i]; }
            good = ring_sum::tile_record(v[0], h, d) == v[11] && v[0] == ring_sum::start(9, 1) && ring_sum::bus_record(b[0], e, g, w) == b[20];
        }
        printf("%s: ring_sum.h and check_sum.py, a record of a core and one of a bus\n", good ? "SAME" : "DIFFERENT");
        return !good;
    }
    if (argc != 5) { fprintf(stderr, "usage: see sum_test.cpp\n"); return 2; }
    const int mode = atoi(argv[1]), dirt = mode == 0 ? 0 : mode == 2 ? 10 : 400;
    const long cycles = atol(argv[3]);
    long faults = atol(argv[4]);
    dice.seed((uint64_t)atol(argv[2]) * 4 + (uint64_t)mode);
    std::unique_ptr<Shadow> s(shadow_new());
    std::vector<Seen> at;
    auto top = [&](const std::string &n) { Seen x = s->find(n); if (!x.data) { fprintf(stderr, "no %s\n", n.c_str()); exit(2); } return x; };
    Core cores[NTILES];
    Bus buses[2];
    for (int k = 0; k < NTILES; k++) cores[k].port = top("t" + std::to_string(k));
    for (int b = 0; b < 2; b++) {
        const std::string n = b ? "mmio_" : "mem_";
        for (const char *f : {"a_valid", "a_opcode", "a_param", "a_size", "a_source", "a_address", "a_mask", "a_data", "a_corrupt", "d_ready", "a_ready"}) buses[b].s[f] = top(n + f);
        for (const char *f : {"ap", "dp", "free_to", "d_valid"}) buses[b].s[f] = top(std::string(b ? "u_logic/u_mmio/" : "u_logic/u_mem/") + f);
        buses[b].s["o_v"] = top(b ? "u_logic/u_mmio/o_v" : "u_logic/u_mem/o_v");
    }
    buses[1].busy = mode > 1;
    const Seen stop = top("stop"), ack = top("ack");
    const Seen half[] = {top("u_logic/t0/c_beat"), top("u_logic/t0/d_beat"), top("u_logic/u_mem/a_left"), top("u_logic/u_mem/d_left")}, same[] = {top("u_logic/u_mem/d_done"), top("u_logic/u_mem/d_now"), top("u_logic/u_mem/d_first")};
    const Seen over = top("u_logic/t0/c_over"), c_last = top("u_logic/t0/c_last"), long_put = top("u_logic/u_mem/e_sum/over"), long_last = top("u_logic/u_mem/e_sum/last");
    // Which places were written again after the request that went into the ring, or while it did: counted here beat by beat, to judge the reader and the bit `mixed` of the logic
    struct Truth { Seen fa, a_done, ap, d_done, slot, now, first, mixed; uint32_t writes[SLOTS] = {}, whole[SLOTS] = {}; std::vector<std::pair<uint32_t, uint32_t>> used; } truth[2];
    for (int b = 0; b < 2; b++) {
        const std::string n = b ? "u_logic/u_mmio/" : "u_logic/u_mem/";
        Truth &t = truth[b];
        t.fa = top(n + "fa"); t.a_done = top(n + "a_done"); t.ap = top(n + "ap"); t.d_done = top(n + "d_done"); t.slot = top(n + "n_slot"); t.now = top(n + "d_now"); t.first = top(n + "d_first"); t.mixed = top(n + "mixed");
    }
    auto rewritten = [&](int b) { for (auto &u : truth[b].used) if (truth[b].writes[u.first] != u.second) return true; return false; };
    long halves[4] = {}, at_once = 0, longs = 0, long_puts = 0, errors = 0, places = 0;
    std::vector<std::vector<uint32_t>> past;                                 // the status of the last stops
    std::function<void(const Message &, Message &)> spoil;
    auto get = [&](Message &q) {
        Message a;
        A.trips++;
        a.head.kind = q.head.kind;
        if (q.head.kind == HELLO) for (auto &n : A.names) {
            const bool port = n.what == "stop" || n.what == "pulse" || n.what == "input";
            at.push_back(port && n.name != "reset" && n.name != "agents" && n.name != "limit" && n.name != "draining" ? Seen{} : top(n.name));
            a.words.push_back(port ? (uint32_t)n.width : (uint32_t)at.back().bits); a.words.push_back(port ? 0 : (uint32_t)at.back().depth);
        } else if (q.head.kind == RUN) {
            const size_t inputs = A.inputs.size();
            size_t i = 0;
            for (size_t l = 0; l < A.names.size(); l++) if (A.names[l].what == "input") { if (at[l].data) at[l].put(0, 0, q.words[4 + i]); i++; }
            for (size_t w = 4 + inputs; w < q.words.size(); w += 4) { at[q.words[w]].put((int)q.words[w + 1], 0, q.words[w + 2]); at[q.words[w]].put((int)q.words[w + 1], 1, q.words[w + 3]); }
            bool stopped = false;
            for (uint32_t c = 0; c < q.words[0] && !stopped; c++) {
                ack.put(0, 0, c == 0 && q.words[2]);
                if (mode == 4) { if (!A.inputs[0]) buses[0].story(atol(argv[2])); }
                else if (!A.inputs[0]) { for (auto &x : cores) x.drive(dirt); for (auto &x : buses) x.drive(dirt, mode == 3); }     // nothing goes by during the reset
                s->settle();
                at_once += same[0].word(0, 0) && same[1].word(0, 0) && same[2].word(0, 0);
                longs += over.word(0, 0) && c_last.word(0, 0); long_puts += long_put.word(0, 0) && long_last.word(0, 0);
                for (auto &t : truth) {
                    const uint32_t in = t.ap.word(0, 0) % SLOTS, out = t.slot.word(0, 0);
                    if (c == 0 && q.words[2]) t.used.clear();
                    if (t.d_done.word(0, 0)) t.used.push_back({out, t.now.word(0, 0) && t.first.word(0, 0) ? t.writes[in] + 1 : t.whole[out]});
                    if (t.fa.word(0, 0)) t.writes[in]++;
                    if (t.a_done.word(0, 0)) t.whole[in] = t.writes[in];
                }
                s->edge();
                stopped = q.words[1] && stop.word(0, 0);
            }
            a.words.push_back(stopped);
            for (size_t l = 0; l < A.names.size(); l++) if (A.names[l].what == "status") for (int j = 0; 32 * j < at[l].bits; j++) a.words.push_back(at[l].word(0, j));
            a.head.cycles = at[A.line.at("u_logic/now")].word(0, 0) - 1u;
            for (int h = 0; h < 4; h++) halves[h] += half[h].word(0, 0) != 0;
        } else {
            for (size_t i = 0; i < q.words.size(); i += 2) for (int j = 0; 32 * j < at[q.words[i]].bits; j++) a.words.push_back(at[q.words[i]].word((int)q.words[i + 1], j));
            if (spoil) spoil(q, a);
        }
        return a;
    };
    uint64_t wrong_name[NTILES][2][NTILES];                                  // the sum of ring r of core u for a reader that thinks it is core t
    for (int u = 0; u < NTILES; u++) for (int r = 0; r < 2; r++) for (int t = 0; t < NTILES; t++) wrong_name[u][r][t] = ring_sum::start(t + 2, r);
    struct Count { long tried, harmless, seen, said, without, expected, missed; } count[KINDS] = {};
    long full = 0, bad = 0, doubts = 0;
    uint64_t kinds[2] = {};
    int c, d, k, open_n[130] = {};
    svLogicVecVal stats[650] = {};
    try {
        A.ask = get;
        A.start(NTILES + 2, NTILES, 0x7fffffff, 0x7fffffff, -1);
        pk_run(0x7fffffff, 0);
        A.inputs[2] = 0x7fffffff;
        A.run(20, false, false);
        A.cycle = (uint32_t)A.now_of("u_logic/now") - 1; A.inputs[0] = 0;
        while (A.cycle < cycles) {
            for (int b = 0; b < 2; b++) {
                int w, x;
                pk_need(b, &w, &x);
                while (w-- > 0) pk_give_ready(b, (long long)(mode >= 3 ? ~0ull : dice() | dice()));
                while (x-- > 0) pk_give_delay(b, one_in(3) ? 0 : (int)(dice() % 30));
            }
            A.every = mode == 4 && (atol(argv[2]) == 4 || atol(argv[2]) >= 3000) ? 0 : one_in(4) ? -8 : one_in(3) ? -1000 : -60;
            const auto agents_before = A.agent;
            std::map<std::pair<uint32_t, uint32_t>, std::vector<uint32_t>> fresh;
            std::vector<Packet> news;                                       // records of the cores, in order
            std::vector<uint32_t> said;
            spoil = [&](const Message &q, Message &a) { for (auto &p : find(q, a)) { fresh[{p.ring, p.slot}] = {a.words.begin() + (long)p.at, a.words.begin() + (long)(p.at + p.words)}; if (!p.bus) news.push_back(p), said.insert(said.end(), a.words.begin() + (long)p.at, a.words.begin() + (long)(p.at + p.words)); } };
            const uint64_t full0 = A.why[FULL];
            A.stop(&c, &d, &k, open_n, stats);                              // Broken: a false alarm
            full += A.why[FULL] != full0;
            for (int b = 0; b < 2; b++) if (rewritten(b) != (bool)truth[b].mixed.word(0, 0)) { printf("BIT mixed is %u at cycle %u and it should not be\n", truth[b].mixed.word(0, 0), A.cycle); bad = 1; }
            for (int a = 0; a < A.agents; a++) {
                const uint64_t e = A.now_of(a == 0 ? "u_logic/u_mem/err" : a == 1 ? "u_logic/u_mmio/err" : "u_logic/t" + std::to_string(a - 2) + "/err");
                errors += e != 0; kinds[a > 1] |= e;
            }
            spoil = nullptr;
            bool lost = false;
            for (int b = 0; b < 2; b++) lost |= A.agent[(size_t)b].lost_places;
            for (size_t b = 0; b < 2; b++) doubts += A.agent[b].lost_places && !agents_before[b].lost_places;
            places = lost ? places + 1 : places;
            // a bus may be left without checks only if a place was covered, or if there were more answers than places
            for (int b = 0; b < 2; b++) if (A.agent[(size_t)b].lost_places && !agents_before[(size_t)b].lost_places && !rewritten(b) && truth[b].used.size() <= SLOTS) { printf("BIT bus %d given up at cycle %u and no place was covered\n", b, A.cycle); bad = 1; }
            if (faults > 0 && !lost && A.stops > 20) {
                const std::string want = packets();
                const auto agents_after = A.agent;
                const auto status = A.status;
                for (int n = 0; n < 6 && faults > 0; n++) {
                    const Fault kind = mode == 4 && atol(argv[2]) >= 3000 ? OLD : (Fault)(dice() % KINDS);
                    const auto from = dice;
                    bool struck = false, unsummed = false, thrown[2], changed = false, said = false, excused = false;
                    for (int sums = 0; sums < 2; sums++) {                  // the same fault, first without the sums of the rings
                        dice = from; A.agent = agents_before; A.ring_sums = sums; struck = unsummed = false;
                        if (kind == WHOLE_RING) {                                 // the names in the questions change places, so the answers do too; from the start on, as a reader that takes one ring for the other all the time
                            const size_t t = 2 + dice() % NTILES, u = 2 + (t - 2 + 1 + dice() % (NTILES - 1)) % NTILES, r = dice() % 2;
                            const std::string x = "u_logic/t" + std::to_string(t - 2) + (r ? "/d_" : "/c_"), y = "u_logic/t" + std::to_string(u - 2) + (r ? "/d_" : "/c_");
                            // the reader has read ring u since the reset with the name of ring t: its sum differs from the one of ring u by the two names, moved on by the records
                            auto &mine = A.agent[t], &other = A.agent[u];
                            mine.seen[r] = other.seen[r]; mine.last[r] = other.last[r]; mine.sum[r] = wrong_name[u - 2][r][t - 2];
                            const size_t p = A.status_at[A.line.at(x + "wp")], p2 = A.status_at[A.line.at(y + "wp")], q0 = A.status_at[A.line.at(x + "sum/sum")], q2 = A.status_at[A.line.at(y + "sum/sum")];
                            A.status[p] = A.status[p2]; A.status[q0] = A.status[q2]; A.status[q0 + 1] = A.status[q2 + 1];
                            struck = true;
                            const uint32_t h = A.line.at(x + "head"), h2 = A.line.at(y + "head"), w = A.line.at(x + "data"), w2 = A.line.at(y + "data");
                            spoil = [&, h, h2, w, w2](const Message &q, Message &a) {
                                size_t i = 0;
                                for (size_t k = 0; k < q.words.size(); k += 2) {
                                    const uint32_t l = q.words[k], from = l == h ? h2 : l == w ? w2 : l;
                                    for (int j = 0; 32 * j < at[l].bits; j++, i++) if (from != l) a.words[i] = at[from].word((int)q.words[k + 1], j);
                                }
                            };
                        } else if (kind == OLD) {
                            const std::string x = dice() % 2 ? "u_logic/u_mmio/" : "u_logic/u_mem/";
                            const auto &was = past[dice() % past.size()];
                            const size_t e = A.status_at[A.line.at(x + "ep")], v = A.status_at[A.line.at(x + "e_sum/sum")];
                            // The sum too, or only the pointers. Pointers and sum of the stop just before are all right together: the answers come one stop later. That is for the sum of the whole message.
                            const bool all = dice() % 2 && was[e] != agents_before[x == "u_logic/u_mmio/"].seen[0] % (2 * SLOTS);
                            struck = A.status[e] != was[e];
                            for (const char *p : {"ep", "ap", "dp", "d_valid"}) { const size_t w = A.status_at[A.line.at(x + p)]; A.status[w] = was[w]; }
                            if (all) for (size_t w = v; w < v + 2; w++) A.status[w] = was[w];
                        } else if (kind >= SUM) {
                            std::vector<size_t> w;
                            for (size_t l = 0; l < A.names.size(); l++) {
                                const std::string &x = A.names[l].name, e = x.substr(x.rfind('/') + 1);
                                if (kind == SUM ? e == "sum" : e == "c_wp" || e == "d_wp" || e == "ep") w.push_back(l);
                            }
                            const size_t l = w[dice() % w.size()], x = A.status_at[l];
                            if (kind == SUM) A.status[x + dice() % 2] ^= 1u << dice() % 32; else A.status[x] = (A.status[x] + (kind == MORE ? 1 : ~0u)) & (uint32_t)low(A.names[l].width);
                            struck = true;
                        } else spoil = [&](const Message &q, Message &a) { if (!struck) { const Message was = a; struck = strike(kind, q, a, unsummed);
                            for (auto &p : find(q, was)) { const size_t h = p.at + (p.bus ? 5 : 3); if (!std::equal(was.words.begin() + (long)p.at, was.words.begin() + (long)h, a.words.begin() + (long)p.at)) unsummed = false; } } };
                        thrown[sums] = false;
                        pk_stop_begins((int)A.cycle);
                        try { A.collect(open_n, stats); } catch (Broken &) { thrown[sums] = true; }
                        for (size_t b = 0; b < 2; b++) if (!thrown[sums] && A.agent[b].lost_places) { said = true; excused = rewritten((int)b); }     // only where it is so without the fault too
                        if (!thrown[sums]) changed = packets() != want;
                        spoil = nullptr; A.status = status;
                    }
                    A.agent = agents_after;
                    if (!struck) continue;
                    faults--;
                    Count &x = count[kind];
                    x.tried++;
                    x.without += thrown[0];
                    if (thrown[1]) x.seen++; else if (said && excused) x.said++; else if (said) { x.missed++; bad = 1; } else if (kind == SUM) { x.missed++; bad = 1; } else if (!changed) x.harmless++; else if (unsummed) x.expected++; else { x.missed++; bad = 1; }
                }
            }
            for (size_t i = 0; i < news.size(); i++) {
                const std::string &n = A.names[news[i].ring].name;
                const int u = std::stoi(n.substr(9)), r = n[n.size() - 6] == 'd';
                for (int t = 0; t < NTILES; t++) wrong_name[u][r][t] = ring_sum::tile_record(wrong_name[u][r][t], &said[19 * i], &said[19 * i + 3]);
            }
            past.push_back(A.status); if (past.size() > 4) past.erase(past.begin());
            for (auto &f : fresh) lap[f.first] = f.second;      // now what was read is one lap old for the next one
        }
    } catch (Broken &x) { printf("FALSE ALARM at cycle %u: %s\n", A.cycle, x.text.c_str()); bad = 1; }
    if (mode == 4 && atol(argv[2]) < 5 && doubts != 1) bad = 1;                                   // the story did not happen
    if (A.cycle < cycles || !A.compared || cycles < 1) bad = 1;              // nothing tried is not a good run
    printf("%s mode %d seed %s: %u cycles, %llu stops, %llu records summed, %llu sums compared | in the traffic: %ld stops with an error, %ld messages of a core and %ld of a bus too long, %ld answers in the cycle of the request, "
           "%ld stops with a full ring, stops halfway through a message C %ld D %ld, request %ld, answer %ld, %ld stops with a bus not checked any more, %ld buses given up, kinds of error: buses %llx, cores %llx\n", bad ? "BAD" : "GOOD", mode, argv[2], A.cycle, (unsigned long long)A.stops,
           (unsigned long long)A.summed, (unsigned long long)A.compared, errors, longs, long_puts, at_once, full, halves[0], halves[1], halves[2], halves[3], places, doubts, (unsigned long long)kinds[0], (unsigned long long)kinds[1]);
    if (atol(argv[4])) for (int i = 0; i < KINDS; i++) printf("  FAULT %s | tried %ld | seen %ld | said, where the chip covered a place %ld | seen without the sums %ld | nothing changes for UVM %ld | in a message too long, not summed %ld | MISSED %ld\n",
        KIND[i], count[i].tried, count[i].seen, count[i].said, count[i].without, count[i].harmless, count[i].expected, count[i].missed);
    return (int)bad;
}
