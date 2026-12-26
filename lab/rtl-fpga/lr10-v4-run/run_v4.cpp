// Runs a program of the v4 engine (ISA 4, or 5 with the lane) for F FPGAs, written by export.py: every FPGA for a whole Vcycle, shared among threads,
// then the words of state go to the mailboxes. No time and no transport: with one Vcycle at a time the values do not depend on them (ISA-v4.md §2.1).
//
// Usage: run_v4 PROGRAM.run WORDS.hex --cycles N [--trace FILE] [--marks FILE] [--threads T] [--state FILE] [--save FILE] [--resume FILE] [--after K]
//               [--fault CYCLE:WORD:BIT]
//   The chip is FnxTop (lr10-program/harness.py): WORDS.hex goes in through its load port with the reset high, as in every other run (stimulus.h).
//   Stops K cycles (default 4) after test_done, or after N cycles in all (exit code 3). 1: the program did something that it may not do. 4: files.
//   --trace   the outputs at every cycle, as run_model.cpp and run_verilator.cpp write them; appended to when resuming
//   --marks   for every cycle a fingerprint of all the registers of the chip after it, and one of all the memories every 100 cycles. A word counts by
//             its name and not by its place: two programs of the same chip have the same marks. One wrong word always changes the mark
//   --state   registers, outputs and memories after the last cycle, 16-bit words in the order of the program document
//   --save / --resume   the whole machine
//   --fault   after that cycle, and before its mark, flips one bit of one word of state (its number in the order of the names), in every copy
// Every 100 cycles and at the end, every copy of a register and every mailbox has to hold the value of its master.
// Always refused: an address outside the memory, a write to a word that belongs to no memory of the chip, a read of a word with a write on its way.
// Built with -DLIBRARY it is a library for check_random.py, for any chip.
#include <algorithm>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

namespace {

enum Op : uint8_t { ADD, ADDC, SUB, SUBB, GETC, MUL, MULH, AND_, OR_, XOR_, SHL, SHR, SRA, FSHR, SLICE, SEQ, SLTU, SLTS, MUX, LUT, SET, SEND, LLD, LST, XRCV, XSEND, LANE, END };
constexpr uint32_t STRIDE = 4096;                               // registers of a core, export.py
constexpr long CHECK = 100;                                     // cycles between two checks of the copies, and two marks of the memories
struct Error { std::string text; };
struct Trouble { std::string text; };                           // files, not the program

struct Row { int32_t t, op, core, a, b, c, d, to, extra, more; };       // as in the file
struct Instruction { uint16_t core, dst, a, b, c, d, imm; uint8_t k, op; uint32_t wide() const { return (uint32_t)b << 16 | c; } };
struct Run { uint8_t op; uint32_t count, cycle; };              // instructions of one kind in one cycle
struct Store { uint32_t address, until; };
struct Write { uint32_t place, value; };                        // {carry, value}
struct Word { uint32_t place, owner, rank; };

uint64_t key(uint64_t i) {                                      // odd, different for every word of state
    uint64_t z = (i + 1) * 0x9e3779b97f4a7c15ull;
    z = (z ^ z >> 30) * 0xbf58476d1ce4e5b9ull; z = (z ^ z >> 27) * 0x94d049bb133111ebull;
    return (z ^ z >> 31) | 1;
}
std::vector<char> slurp(const std::string &name) {
    std::ifstream f(name, std::ios::binary | std::ios::ate);
    if (!f) throw Trouble{"cannot read " + name};
    std::vector<char> s((size_t)f.tellg());
    f.seekg(0); f.read(s.data(), (long)s.size());
    if (!f) throw Trouble{"cannot read " + name};
    return s;
}
uint16_t lut(uint16_t t, uint16_t a, uint16_t b, uint16_t c, uint16_t d) {          // bit i of t: the value when (d, c, b, a) = i
    auto pair = [&](int i) { return (uint16_t)((a & -(t >> (2 * i + 1) & 1)) | (~a & -(t >> (2 * i) & 1))); };
    uint16_t x = (uint16_t)((pair(0) & ~b) | (pair(1) & b)), y = (uint16_t)((pair(2) & ~b) | (pair(3) & b));
    uint16_t z = (uint16_t)((pair(4) & ~b) | (pair(5) & b)), w = (uint16_t)((pair(6) & ~b) | (pair(7) & b));
    return (uint16_t)((((x & ~c) | (y & c)) & ~d) | (((z & ~c) | (w & c)) & d));
}

struct Machine {
    long F, W, L, vcpl, isa, registers;
    std::vector<int64_t> lane, memory_of;                       // per core
    std::vector<std::vector<Instruction>> code;                 // per FPGA
    std::vector<std::vector<Run>> runs;
    std::vector<uint16_t> V, M, K, X;
    std::vector<uint8_t> C;
    std::vector<std::pair<uint32_t, uint32_t>> moves, copies, boxes;        // (mailbox, slot), (copy, master), (mailbox, master)
    std::vector<Word> words;
    std::vector<uint64_t> keys;                                 // of `words`
    struct Memory { size_t first, n; uint64_t rank; };
    std::vector<Memory> memories;
    struct Port { int which, word; uint32_t at; };
    std::vector<Port> inputs, outputs;
    std::vector<std::string> input_names, output_names;
    std::vector<int64_t> input_width, output_width;
    std::vector<std::vector<Store>> stores;                     // per core
    std::vector<uint8_t> register_changed, word_changed, owned;    // owned: words of M that belong to a memory of the chip
    std::vector<uint16_t> before;                               // of `words`
    std::vector<std::string> error;
    // the threads
    std::vector<std::thread> pool;
    std::mutex mutex;
    std::condition_variable start, finished;
    long round = 0;
    int running = 0, job = 0;
    bool closing = false;
    std::atomic<int> next{0};
    static constexpr int PARTS = 16;                            // of `words`, for the marks
    uint64_t mark[PARTS];
    std::vector<uint8_t> moved[PARTS];

    Machine(const std::vector<char> &file, int threads) {
        size_t at = 0;
        auto array = [&](auto example) {
            using T = decltype(example);
            int64_t n;
            if (at + 8 > file.size()) throw Trouble{"the program is cut"};
            memcpy(&n, file.data() + at, 8); at += 8;
            if (n < 0 || (size_t)n > file.size() - at || n % (int64_t)sizeof(T)) throw Trouble{"the program is cut"};
            std::vector<T> x((size_t)n / sizeof(T));
            memcpy(x.data(), file.data() + at, (size_t)n); at += (size_t)n;
            return x;
        };
        auto numbers = [&] { return array(int64_t{}); };
        auto meta = numbers();
        F = meta.at(0); W = meta.at(1); L = meta.at(2); vcpl = meta.at(3); isa = meta.at(8); registers = meta.at(9);
        const size_t cores = (size_t)meta.at(4);
        lane = numbers(); memory_of = numbers();
        auto starts = numbers();
        auto rows = array(Row{});
        auto v = numbers(); V.assign(v.begin(), v.end()); C.assign(V.size(), 0);
        if (V.size() != cores * STRIDE) throw Trouble{"registers"};
        M.assign((size_t)(meta.at(5) * W), 0);
        auto k = numbers(); K.assign(k.begin(), k.end()); X.assign((size_t)meta.at(7), 0);
        auto pairs = [&](auto &to) { auto x = numbers(); for (size_t i = 0; i + 1 < x.size(); i += 2) to.push_back({(uint32_t)x[i], (uint32_t)x[i + 1]}); };
        pairs(moves);
        { auto x = numbers(); for (size_t i = 0; i < x.size(); i += 3) { words.push_back({(uint32_t)x[i], (uint32_t)x[i + 1], (uint32_t)x[i + 2]}); keys.push_back(key((uint64_t)x[i + 2])); } }
        pairs(copies); pairs(boxes);
        { auto x = numbers(); for (size_t i = 0; i < x.size(); i += 3) memories.push_back({(size_t)x[i], (size_t)x[i + 1], (uint64_t)x[i + 2]}); }
        for (auto *to : {&inputs, &outputs}) { auto x = numbers(); for (size_t i = 0; i < x.size(); i += 3) to->push_back({(int)x[i], (int)x[i + 1], (uint32_t)x[i + 2]}); }
        for (auto *to : {&input_names, &output_names}) {
            auto x = numbers();
            if (!x.empty()) to->emplace_back();
            for (int64_t c : x) if (c == '\n') to->emplace_back(); else to->back() += (char)c;
        }
        input_width = numbers(); output_width = numbers();
        if (at != file.size() || input_width.size() != input_names.size() || output_width.size() != output_names.size()) throw Trouble{"the program has another form"};
        code.resize((size_t)F); runs.resize((size_t)F); error.resize((size_t)F); stores.resize(cores);
        register_changed.assign((size_t)registers, 0); word_changed.assign(M.size(), 0); owned.assign(M.size(), 0);
        for (auto &x : memories) std::fill_n(owned.begin() + (long)x.first, x.n, 1);
        for (auto &x : moved) x.assign((size_t)registers, 0);
        for (auto &x : words) before.push_back(V[x.place]);
        for (int f = 0; f < F; f++) arrange(f, rows.data() + starts.at((size_t)f), rows.data() + starts.at((size_t)f + 1));
        for (int i = 1; i < threads; i++) pool.emplace_back([this] { serve(); });
    }
    ~Machine() {
        { std::lock_guard<std::mutex> l(mutex); closing = true; }
        start.notify_all();
        for (auto &t : pool) t.join();
    }

    // Inside a cycle every core reads before anybody writes. A normal core issues one instruction in a cycle, and its registers and memory are its own:
    // the order between cores is free, so the instructions of a cycle go by kind. What goes to another core (SEND), and all that the lane writes, because
    // it issues more than one, waits for the END of the cycle.
    void arrange(int f, const Row *p, const Row *end) {
        std::vector<int> last(lane.size(), -1);
        while (p < end) {
            const Row *q = p;
            while (q < end && q->t == p->t) q++;
            std::vector<const Row *> now;
            for (const Row *x = p; x < q; x++) {
                if (!lane.at((size_t)x->core)) {
                    if (last[(size_t)x->core] == x->t) throw Error{"two instructions of core " + std::to_string(x->core) + " in cycle " + std::to_string(x->t)};
                    last[(size_t)x->core] = x->t;
                } else if (x->op == LLD || x->op == LST || x->op == XRCV) throw Error{"the lane has no memory and no mailbox"};
                now.push_back(x);
            }
            auto kind = [&](const Row *x) { return lane[(size_t)x->core] ? (int)LANE : x->op; };
            std::stable_sort(now.begin(), now.end(), [&](const Row *x, const Row *y) { return kind(x) < kind(y); });
            bool late = false;
            for (const Row *x : now) {
                Instruction y{(uint16_t)x->core, (uint16_t)x->to, (uint16_t)x->a, (uint16_t)x->b, (uint16_t)x->c, (uint16_t)x->d, (uint16_t)x->extra, (uint8_t)x->extra, (uint8_t)x->op};
                if (x->op == SLICE) y.imm = (uint16_t)((1u << x->more) - 1);
                if (x->op == XSEND || x->op == XRCV) { y.b = (uint16_t)((uint32_t)x->extra >> 16); y.c = (uint16_t)x->extra; }
                const int z = kind(x);
                late |= z == LANE || z == SEND;
                if (runs[(size_t)f].empty() || runs[(size_t)f].back().op != z || runs[(size_t)f].back().cycle != (uint32_t)x->t) runs[(size_t)f].push_back({(uint8_t)z, 0, (uint32_t)x->t});
                runs[(size_t)f].back().count++;
                code[(size_t)f].push_back(y);
            }
            if (late) runs[(size_t)f].push_back({END, 0, (uint32_t)p->t});
            p = q;
        }
    }

    void take() {
        for (int i; (i = next.fetch_add(1)) < (job == 0 ? (int)F : PARTS);) if (job == 0) run(i); else watch(i);
    }
    void serve() {
        for (long seen = 0;;) {
            { std::unique_lock<std::mutex> l(mutex); start.wait(l, [&] { return closing || round != seen; }); if (closing) return; seen = round; }
            take();
            { std::lock_guard<std::mutex> l(mutex); if (--running == 0) finished.notify_one(); }
        }
    }
    void together(int what) {
        { std::lock_guard<std::mutex> l(mutex); job = what; next = 0; running = (int)pool.size(); round++; }
        start.notify_all();
        take();
        std::unique_lock<std::mutex> l(mutex);
        finished.wait(l, [&] { return running == 0; });
    }
    void watch(int part) {                                      // one part of the registers: its mark, and which ones have changed
        const size_t n = words.size(), a = n * (size_t)part / PARTS, b = n * (size_t)(part + 1) / PARTS;
        uint64_t s = 0;
        for (size_t i = a; i < b; i++) {
            const uint16_t v = V[words[i].place];
            s += (v + 1ull) * keys[i];
            if (v != before[i]) { before[i] = v; moved[part][words[i].owner] = 1; }
        }
        mark[part] = s;
    }
    uint64_t registers_mark() {
        together(1);
        uint64_t s = 0;
        for (uint64_t x : mark) s += x;
        return s;
    }
    uint64_t memories_mark() const {
        uint64_t s = 0;
        for (auto &m : memories) for (size_t i = 0; i < m.n; i++) s += (M[m.first + i] + 1ull) * key(m.rank + i);
        return s;
    }
    long changed_registers() {
        for (auto &x : moved) for (size_t i = 0; i < x.size(); i++) register_changed[i] |= x[i];
        return std::count(register_changed.begin(), register_changed.end(), 1);
    }
    bool memory_changed(const Memory &m) const { return std::count(word_changed.begin() + (long)m.first, word_changed.begin() + (long)(m.first + m.n), 0) != (long)m.n; }
    void check_copies() const {
        for (auto &x : copies) if (V[x.first] != V[x.second]) throw Error{"a copy of a register is different from its master"};
        for (auto &x : boxes) if (K[x.first] != V[x.second]) throw Error{"the mailbox of a register is different from its master"};
    }

    // a whole Vcycle; `in` and `out`: one number of 64 bits for each input and output
    void vcycle(const uint64_t *in, uint64_t *out) {
        for (auto &x : inputs) K[x.at] = (uint16_t)(in[x.which] >> 16 * x.word);
        together(0);
        for (auto &e : error) if (!e.empty()) throw Error{e};
        for (auto &x : moves) K[x.first] = X[x.second];
        std::fill(out, out + output_names.size(), 0);
        for (auto &x : outputs) out[x.which] |= (uint64_t)X[x.at] << 16 * x.word;
    }

    void run(int f) {
        uint16_t *const V0 = V.data();
        uint8_t *const C0 = C.data();
        const uint32_t size = (uint32_t)W, stages = (uint32_t)L;
        std::vector<Write> late;
        std::vector<uint32_t> used;                             // cores with stores
        const Instruction *x = code[(size_t)f].data();
        auto refuse = [&](const Run &r, uint32_t address, const char *what) {
            error[(size_t)f] = "FPGA " + std::to_string(f) + " core " + std::to_string(x->core) + " cycle " + std::to_string(r.cycle) + ": " + what + ", " +
                               std::to_string(address);
        };
#define EACH(...) for (const Instruction *end = x + r.count; x < end; x++) { \
            uint16_t *V = V0 + (size_t)x->core * STRIDE; uint8_t *C = C0 + (size_t)x->core * STRIDE; (void)V; (void)C; __VA_ARGS__ } break;
#define SIMPLE(value) EACH({ const uint16_t y = (uint16_t)(value); V[x->dst] = y; C[x->dst] = 0; })
#define CARRY(value) EACH({ const uint32_t y = (uint32_t)(value); V[x->dst] = (uint16_t)y; C[x->dst] = (uint8_t)(y >> 16 & 1); })
        for (const Run &r : runs[(size_t)f]) {
            switch (r.op) {
            case SET: SIMPLE(x->imm)
            case ADD: CARRY(V[x->a] + V[x->b])
            case ADDC: CARRY(V[x->a] + V[x->b] + C[x->c])
            case SUB: CARRY(V[x->a] - V[x->b])
            case SUBB: CARRY(V[x->a] - V[x->b] - C[x->c])
            case GETC: SIMPLE(C[x->a])
            case MUL: SIMPLE((uint32_t)V[x->a] * V[x->b])
            case MULH: SIMPLE((uint32_t)V[x->a] * V[x->b] >> 16)
            case AND_: SIMPLE(V[x->a] & V[x->b])
            case OR_: SIMPLE(V[x->a] | V[x->b])
            case XOR_: SIMPLE(V[x->a] ^ V[x->b])
            case SHL: SIMPLE(V[x->a] << x->k)
            case SHR: SIMPLE(V[x->a] >> x->k)
            case SRA: SIMPLE((int16_t)V[x->a] >> x->k)
            case FSHR: SIMPLE(((uint32_t)V[x->b] << 16 | V[x->a]) >> x->k)
            case SLICE: SIMPLE(V[x->a] >> x->k & x->imm)
            case SEQ: SIMPLE(V[x->a] == V[x->b])
            case SLTU: SIMPLE(V[x->a] < V[x->b])
            case SLTS: SIMPLE((int16_t)V[x->a] < (int16_t)V[x->b])
            case MUX: SIMPLE(V[x->c] & 1 ? V[x->a] : V[x->b])
            case LUT: SIMPLE(lut(x->imm, V[x->a], V[x->b], V[x->c], V[x->d]))
            case XRCV: SIMPLE(K[x->wide()])
            case XSEND: EACH({ X[x->wide()] = V[x->a]; })
            case SEND: EACH({ late.push_back({(uint32_t)x->imm * STRIDE + x->dst, V[x->a]}); })
            case LLD: EACH({
                const uint32_t address = (uint32_t)x->imm + V[x->a];
                bool busy = false;
                for (auto &s : stores[x->core]) busy |= s.address == address && r.cycle < s.until;
                if (address >= size || busy) { refuse(r, address, busy ? "reads a word with a write on its way" : "outside the memory"); return; }
                V[x->dst] = M[(size_t)(memory_of[x->core] * W) + address]; C[x->dst] = 0;
            })
            case LST: EACH({
                const uint32_t address = (uint32_t)x->imm + V[x->a];
                if (address >= size) { refuse(r, address, "outside the memory"); return; }
                auto &q = stores[x->core];
                if (q.empty()) used.push_back(x->core);
                q.push_back({address, r.cycle + stages});
                if (V[x->c] & 1) {
                    const size_t j = (size_t)(memory_of[x->core] * W) + address;
                    if (!owned[j]) { refuse(r, address, "writes a word of no memory"); return; }
                    if (M[j] != V[x->b]) { M[j] = V[x->b]; word_changed[j] = 1; }
                }
            })
            case LANE: EACH({ late.push_back(one(*x, V, C)); })
            case END:
                for (auto &w : late) if (w.place != UINT32_MAX) { V0[w.place] = (uint16_t)w.value; C0[w.place] = (uint8_t)(w.value >> 16); }
                late.clear();
                break;
            }
        }
#undef SIMPLE
#undef CARRY
#undef EACH
        for (uint32_t c : used) stores[c].clear();              // no write is on its way past the end of a Vcycle (ISA-v4.md §2.2)
    }
    // one instruction of the lane: what it will write at the end of the cycle
    Write one(const Instruction &x, const uint16_t *V, const uint8_t *C) {
        const uint32_t a = V[x.a], b = V[x.b], c = V[x.c];
        uint32_t y = 0;
        switch (x.op) {
        case SET: y = x.imm; break;
        case ADD: y = (a + b) & 0x1FFFF; break;
        case ADDC: y = (a + b + C[x.c]) & 0x1FFFF; break;
        case SUB: y = (a - b) & 0x1FFFF; break;
        case SUBB: y = (a - b - C[x.c]) & 0x1FFFF; break;
        case GETC: y = C[x.a]; break;
        case MUL: y = a * b & 0xFFFF; break;
        case MULH: y = a * b >> 16; break;
        case AND_: y = a & b; break;
        case OR_: y = a | b; break;
        case XOR_: y = a ^ b; break;
        case SHL: y = a << x.k & 0xFFFF; break;
        case SHR: y = a >> x.k; break;
        case SRA: y = (uint16_t)((int16_t)a >> x.k); break;
        case FSHR: y = (b << 16 | a) >> x.k & 0xFFFF; break;
        case SLICE: y = a >> x.k & x.imm; break;
        case SEQ: y = a == b; break;
        case SLTU: y = a < b; break;
        case SLTS: y = (int16_t)a < (int16_t)b; break;
        case MUX: y = c & 1 ? a : b; break;
        case LUT: y = lut(x.imm, (uint16_t)a, (uint16_t)b, (uint16_t)c, V[x.d]); break;
        case SEND: return {(uint32_t)x.imm * STRIDE + x.dst, a};
        case XSEND: X[x.wide()] = (uint16_t)a; return {UINT32_MAX, 0};
        }
        return {(uint32_t)x.core * STRIDE + x.dst, y};
    }
    // a word of state in all its places: `rank` is its number in the order of the names
    void flip(uint32_t rank, uint16_t bits) {
        for (auto &x : words) if (x.rank == rank) {
            V[x.place] ^= bits;
            for (auto &y : copies) if (y.second == x.place) V[y.first] ^= bits;
            for (auto &y : boxes) if (y.second == x.place) K[y.first] ^= bits;
            return;
        }
        throw Trouble{"no such word of state"};
    }
};

}  // namespace

#ifdef LIBRARY
extern "C" {
static std::string said;
Machine *run_new(const char *file, int threads) {
    try { return new Machine(slurp(file), threads); }
    catch (Error &e) { said = e.text; } catch (Trouble &e) { said = e.text; } catch (std::exception &e) { said = e.what(); }
    return nullptr;
}
const char *run_said() { return said.c_str(); }
void run_free(Machine *m) { delete m; }
int run_vcycle(Machine *m, const uint64_t *in, uint64_t *out) { try { m->vcycle(in, out); m->check_copies(); return 0; } catch (Error &e) { said = e.text; return 1; } }
long run_state(Machine *m, uint16_t *to) {                      // registers and memories, in the order of the document; `to` null: how many words
    long n = 0;
    for (auto &x : m->words) { if (to) to[n] = m->V[x.place]; n++; }
    for (auto &y : m->memories) for (size_t i = 0; i < y.n; i++) { if (to) to[n] = m->M[y.first + i]; n++; }
    return n;
}
void run_put(Machine *m, const uint16_t *from) {                // the registers, in all their places
    std::map<uint32_t, uint16_t> now;
    for (auto &x : m->words) { m->V[x.place] = now[x.place] = *from++; m->C[x.place] = 0; }
    for (auto &x : m->copies) { m->V[x.first] = now.at(x.second); m->C[x.first] = 0; }
    for (auto &x : m->boxes) m->K[x.first] = now.at(x.second);
}
uint64_t run_mark(Machine *m, int memories) { return memories ? m->memories_mark() : m->registers_mark(); }
}
#else
#include "../lr10-program/stimulus.h"

namespace {
uint64_t fingerprint(const std::vector<char> &s) {
    uint64_t h = 0xcbf29ce484222325ull;
    for (char c : s) h = (h ^ (unsigned char)c) * 0x100000001b3ull;
    return h;
}
struct Saved { uint64_t program, words; int64_t cycle, done_at, v, m, k, registers; };
template <class T> void put(std::ofstream &o, const std::vector<T> &x) { o.write((const char *)x.data(), (long)(x.size() * sizeof(T))); }
template <class T> void get(std::ifstream &i, std::vector<T> &x) { i.read((char *)x.data(), (long)(x.size() * sizeof(T))); }
int usage() { fprintf(stderr, "usage: see the top of run_v4.cpp\n"); return 2; }
}  // namespace

int main(int argc, char **argv) {
    if (argc < 3) return usage();
    std::map<std::string, std::string> opt = {{"--cycles", ""}, {"--trace", ""}, {"--marks", ""}, {"--threads", "4"}, {"--state", ""}, {"--save", ""}, {"--resume", ""},
                                              {"--after", "4"}, {"--fault", ""}};
    for (int i = 3; i < argc; i += 2) {
        if (!opt.count(argv[i]) || i + 1 == argc) return usage();
        opt[argv[i]] = argv[i + 1];
    }
    const long limit = atol(opt["--cycles"].c_str()), after = atol(opt["--after"].c_str());
    const int threads = atoi(opt["--threads"].c_str());
    if (limit < 1 || after < 0 || threads < 1) return usage();
    long fault_cycle = -1; unsigned fault_word = 0, fault_bit = 0;
    if (!opt["--fault"].empty() && (sscanf(opt["--fault"].c_str(), "%ld:%u:%u", &fault_cycle, &fault_word, &fault_bit) != 3 || fault_bit > 15)) return usage();
    const auto clock0 = std::chrono::steady_clock::now();
    auto seconds = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - clock0).count(); };
    long cycle = 0, done_at = -1;
    try {
        Stimulus stimulus(argv[2]);
        std::vector<char> file = slurp(argv[1]);
        Saved id{fingerprint(file), fingerprint(slurp(argv[2])), 0, -1, 0, 0, 0, 0};
        Machine m(file, threads);
        std::vector<char>().swap(file);
        id.v = (int64_t)m.V.size(); id.m = (int64_t)m.M.size(); id.k = (int64_t)m.K.size(); id.registers = m.registers;
        if (m.input_names != std::vector<std::string>{"reset", "load_en", "load_addr", "load_data"}) throw Trouble{"other inputs than those of FnxTop"};
        const size_t done = (size_t)(std::find(m.output_names.begin(), m.output_names.end(), "test_done") - m.output_names.begin());
        if (done == m.output_names.size()) throw Trouble{"no output test_done"};
        for (int64_t w : m.output_width) if (w > 64) throw Trouble{"an output of more than 64 bits"};
        if (!opt["--resume"].empty()) {
            std::ifstream s(opt["--resume"], std::ios::binary);
            Saved old{};
            s.read((char *)&old, sizeof old);
            if (!s || old.program != id.program || old.words != id.words || old.v != id.v || old.m != id.m || old.k != id.k || old.registers != id.registers)
                throw Trouble{"the saved machine belongs to another program"};
            get(s, m.V); get(s, m.C); get(s, m.M); get(s, m.K); get(s, m.register_changed); get(s, m.word_changed);
            if (!s || s.peek() != EOF) throw Trouble{"the saved machine has the wrong length"};
            cycle = old.cycle; done_at = old.done_at;
            if (cycle >= limit || (done_at >= 0 && cycle > done_at + after)) throw Trouble{"the saved machine is already at the end: there is no cycle to run"};
            for (size_t i = 0; i < m.words.size(); i++) m.before[i] = m.V[m.words[i].place];
        }
        FILE *trace = nullptr, *marks = nullptr;
        for (auto x : {std::make_pair(&trace, "--trace"), std::make_pair(&marks, "--marks")})
            if (!opt[x.second].empty() && !(*x.first = fopen(opt[x.second].c_str(), cycle ? "a" : "w"))) throw Trouble{std::string("cannot write ") + x.second};
        if (trace && !cycle) { fputs("cycle reset", trace); for (auto &n : m.output_names) fprintf(trace, " %s", n.c_str()); fputc('\n', trace); }
        printf("loaded in %.1f s: isa %ld, %ld cycles, %ld FPGAs, %zu cores, %ld registers, %zu memories; %zu words to load; from cycle %ld\n", seconds(), m.isa, m.vcpl, m.F,
               m.lane.size(), m.registers, m.memories.size(), stimulus.words.size(), cycle);
        fflush(stdout);
        const double begin = seconds();
        const long first = cycle;
        std::vector<uint64_t> out(m.output_names.size());
        while (cycle < limit && (done_at < 0 || cycle <= done_at + after)) {
            const uint64_t in[] = {stimulus.reset(cycle), stimulus.load(cycle), stimulus.address(cycle), stimulus.data(cycle)};
            m.vcycle(in, out.data());
            if (cycle == fault_cycle) m.flip(fault_word, (uint16_t)(1u << fault_bit));
            if (trace) {
                fprintf(trace, "%ld %d", cycle, (int)stimulus.reset(cycle));
                for (size_t i = 0; i < out.size(); i++) fprintf(trace, " %0*llx", (int)(m.output_width[i] + 3) / 4, (unsigned long long)out[i]);
                fputc('\n', trace);
            }
            const uint64_t mark = m.registers_mark();
            if (marks) fprintf(marks, "%ld %016llx", cycle, (unsigned long long)mark);
            if (marks && cycle % CHECK == 0) fprintf(marks, " %016llx", (unsigned long long)m.memories_mark());
            if (marks) fputc('\n', marks);
            if (cycle % CHECK == 0) m.check_copies();
            if (out[done] && done_at < 0) { done_at = cycle; printf("test_done at cycle %ld (%ld after the reset fell)\n", cycle, cycle - stimulus.reset_cycles); }
            cycle++;
        }
        m.check_copies();
        for (FILE *x : {trace, marks}) if (x && (ferror(x) | fclose(x))) throw Trouble{"the trace was not written"};
        const double time = seconds() - begin;
        long memories = 0;
        for (auto &x : m.memories) memories += m.memory_changed(x);
        printf("%ld cycles in %.1f s, %.1f per second; registers changed %ld of %ld, memories changed %ld of %zu\n", cycle - first, time, (double)(cycle - first) / time, m.changed_registers(),
               m.registers, memories, m.memories.size());
        if (!opt["--state"].empty()) {
            std::vector<uint16_t> s;
            for (auto &x : m.words) s.push_back(m.V[x.place]);
            for (size_t i = 0; i < out.size(); i++) for (int j = 0; 16 * j < m.output_width[i]; j++) s.push_back((uint16_t)(out[i] >> 16 * j));
            for (auto &x : m.memories) s.insert(s.end(), m.M.begin() + (long)x.first, m.M.begin() + (long)(x.first + x.n));
            std::ofstream o(opt["--state"], std::ios::binary);
            put(o, s);
            if (!o.flush()) throw Trouble{"the state was not written"};
        }
        if (!opt["--save"].empty()) {
            std::ofstream o(opt["--save"], std::ios::binary);
            id.cycle = cycle; id.done_at = done_at;
            o.write((const char *)&id, sizeof id);
            put(o, m.V); put(o, m.C); put(o, m.M); put(o, m.K); put(o, m.register_changed); put(o, m.word_changed);
            if (!o.flush()) throw Trouble{"the machine was not saved"};
        }
    } catch (Trouble &e) {
        printf("TROUBLE at cycle %ld, the run was not made: %s\n", cycle, e.text.c_str());
        return 4;
    } catch (Error &e) {
        printf("STOPPED at cycle %ld: %s\n", cycle, e.text.c_str());
        return 1;
    }
    return done_at >= 0 && cycle > done_at + after ? 0 : 3;
}
#endif
