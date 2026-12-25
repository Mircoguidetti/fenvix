// How the states given to hard_states are made. State i depends only on seed, style and i.
#pragma once
#include <algorithm>
#include <map>
#include <sstream>

#include "../lr10-program/stimulus.h"
#include "chip.h"

struct Random {                                  // splitmix64
    uint64_t s;
    uint64_t operator()() { uint64_t z = (s += 0x9e3779b97f4a7c15ull); z = (z ^ z >> 30) * 0xbf58476d1ce4e5b9ull; z = (z ^ z >> 27) * 0x94d049bb133111ebull; return z ^ z >> 31; }
    uint64_t below(uint64_t n) { return (*this)() % n; }
};

// Styles:
//   uniform   every bit of registers, inputs and memories at random
//   mixed     every state and every register has its own share of ones, or a value taken from a short list: equal and small values are frequent
//   paths     mixed or uniform, then for many operations of the chip taken at random, a way is opened from the operation to a register, a memory or an
//             output: the values on the side are asked to be those that let a change pass (1 at an AND, 0 at an OR, the right side of a MUX ...), and
//             each request is followed backwards to the registers, inputs and memory words it depends on, which are set. Requests may spoil each
//             other: nothing here must be exact, because the right answers are worked out afterwards from the state as it is.
//   run:FILE  no longer at random: the cycles of a real run, one after the other from the reset, with the program FILE going in through the load port
//             as in lr10-program/stimulus.h. Then a fault seen at a state is seen in a state the chip does reach. State i needs all those before it.
// In the others no name of a register is used, except those that hold the chip in reset.
struct States {
    const Chip &c;
    std::string style;
    uint64_t seed;
    uint32_t every = 1000;                       // paths: one operation in so many is the start of a way
    std::vector<uint32_t> held;                  // the registers that keep the chip in reset for three cycles, as in lr10-all-cores/states.py
    uint32_t reset = ~0u;
    std::vector<int32_t> writable;               // identifier -> 1 for registers and inputs
    std::vector<uint32_t> first_user, user;      // who reads a value: an operation, or the marks below
    static constexpr uint32_t END = ~0u, WRITE = 1u << 31;       // a register takes it, or it is an output; or'ed with the number of a memory write
    std::vector<uint32_t> starts;                // the operations that are not constants
    std::unique_ptr<Stimulus> program;
    int budget = 0, round = 0;
    static constexpr int ROUNDS = 8;             // at most
    std::vector<uint64_t> taken;                 // bits of registers and inputs already set by a request in this state
    bool keep = false;                           // in half of the states the first request on a bit wins, in the others the last

    States(const Chip &chip, const std::string &s, uint64_t seed_) : c(chip), style(s), seed(seed_) {
        if (style.rfind("run:", 0) == 0) { program.reset(new Stimulus(style.substr(4))); return; }
        size_t colon = style.find(':');
        if (colon != std::string::npos) { every = (uint32_t)std::stoul(style.substr(colon + 1)); style.resize(colon); }
        if ((style != "uniform" && style != "mixed" && style != "paths") || !every) throw ChipError{"no such style: " + s};
        for (auto &x : c.registers) if (x.name.find("_catcher/") != std::string::npos) held.push_back(x.id);
        for (auto &x : c.inputs) if (x.name == "reset") reset = x.id;
        if (held.empty() || reset == ~0u) throw ChipError{"the registers of the reset are not there under the expected name"};
        if (style != "paths") return;
        writable.assign(c.value.size(), 0);
        for (auto &x : c.registers) writable[x.id] = 1;
        for (auto &x : c.inputs) writable[x.id] = 1;
        std::vector<std::pair<uint32_t, uint32_t>> edge;
        for (uint32_t i = 0; i < c.nodes.size(); i++) {
            const Chip::Node &n = c.nodes[i];
            if (n.op != Chip::CONST) starts.push_back(i);
            for (uint32_t j = n.op == Chip::MEMR; j < n.count; j++) edge.push_back({c.args[n.first + j], i});
        }
        for (auto &x : c.registers) edge.push_back({x.next, END});
        for (auto &x : c.outputs) edge.push_back({x.second, END});
        for (uint32_t i = 0; i < c.writes.size(); i++) for (uint32_t id : {c.writes[i].enable, c.writes[i].address, c.writes[i].data}) edge.push_back({id, WRITE | i});
        first_user.assign(c.value.size() + 1, 0);
        for (auto &x : edge) first_user[x.first + 1]++;
        for (size_t i = 0; i < c.value.size(); i++) first_user[i + 1] += first_user[i];
        user.resize(edge.size());
        std::vector<uint32_t> at(first_user.begin(), first_user.end() - 1);
        for (auto &x : edge) user[at[x.first]++] = x.second;
    }
    static void uniform(Chip &chip, uint32_t id, Random &r) {
        const Chip::Value &q = chip.value[id];
        for (uint32_t j = 0; j < q.words(); j++) chip.v[q.at + j] = r();
        chip.v[q.at + q.words() - 1] &= Chip::top(q.w);
    }
    static void put(Chip &chip, uint32_t id, uint64_t x) { const Chip::Value &q = chip.value[id]; memset(&chip.v[q.at], 0, 8 * q.words()); chip.v[q.at] = x; }

    struct Mix {
        uint64_t list[4];
        int ones;                                // eighths, for one-bit registers and for thin or thick values
        static uint64_t bits(Random &r, int eighths) {      // every bit is 1 with that probability
            uint64_t a = r(), b = r(), d = r(), y = 0;
            for (int i = 0; i < 3; i++) { uint64_t x = i == 0 ? d : i == 1 ? b : a; y = eighths >> i & 1 ? (x | y) : (x & y); }
            return eighths >= 8 ? ~0ull : y;
        }
        explicit Mix(Random &r) { for (auto &x : list) x = r(); list[0] = 0; list[1] = r.below(16); static const int share[8] = {1, 2, 3, 4, 4, 5, 6, 7}; ones = share[r.below(8)]; }
        uint64_t word(Random &r, uint32_t w) {
            if (w == 1) return bits(r, ones) & 1;
            switch (r.below(8)) {
            case 0: return 0;
            case 1: return ~0ull;
            case 2: return list[r.below(4)];
            case 3: return 1ull << r.below(w < 64 ? w : 64);
            case 4: return bits(r, ones);
            case 5: return r.below(16);
            default: return r();
            }
        }
    };
    static void mixed(Chip &chip, uint32_t id, Random &r, Mix &x) {
        const Chip::Value &q = chip.value[id];
        for (uint32_t j = 0; j < q.words(); j++) chip.v[q.at + j] = x.word(r, q.w);
        chip.v[q.at + q.words() - 1] &= Chip::top(q.w);
    }

    void set(Chip &chip, long i) {
        if (program) {                           // at 0 the chip is as chip.h made it: initial values, memories at zero; then as the cycle before left it
            for (auto &x : chip.inputs)
                put(chip, x.id, x.name == "reset" ? program->reset(i) : x.name == "load_en" ? program->load(i) : x.name == "load_addr" ? program->address(i) :
                                x.name == "load_data" ? program->data(i) : throw ChipError{"another input: " + x.name});
            return;
        }
        Random r{seed * 0x2545f4914f6cdd1dull ^ (uint64_t)i * 0x9e6c63d0876a9a47ull};
        r();
        Mix x(r);
        const bool even = style == "uniform" || (style == "paths" && r.below(2));
        for (auto *list : {&chip.inputs, &chip.registers}) for (auto &q : *list) if (even) uniform(chip, q.id, r); else mixed(chip, q.id, r, x);
        for (auto &d : chip.memories) for (size_t j = 0; j < (size_t)d.depth * d.words; j++) chip.m[d.at + j] = (even ? r() : x.word(r, d.w)) & ((j + 1) % d.words ? ~0ull : Chip::top(d.w));
        auto out_of_reset = [&] { for (uint32_t q : held) put(chip, q, 1); put(chip, reset, 0); };
        const bool in_reset = style != "uniform" && r.below(32) == 0;      // now and then the reset too is at random
        if (!in_reset) out_of_reset();
        if (style != "paths") return;
        keep = r.below(2);
        if (keep) taken.assign(chip.v.size(), 0);
        ways.clear();
        for (size_t n = starts.size() / every + 1; n--;) ways.push_back(way(r));
        for (int rounds = 1 + (int)r.below(ROUNDS), n = round = 0; n < rounds; round = ++n) {       // what a request spoiled, or did not know, is asked again on the values as they are now
            chip.evaluate();
            for (auto &w : ways) open(chip, r, w);
        }
        if (!in_reset) out_of_reset();
    }

private:
    struct Way { int32_t bit; std::vector<std::pair<uint32_t, uint32_t>> steps; uint64_t to; };      // the value, who reads it; first the bit asked to the start
    std::vector<Way> ways;
    // up to 64 bits of a value, from bit lo
    static uint64_t get(const Chip &chip, uint32_t id, uint32_t lo, uint32_t w) {
        const Chip::Value &q = chip.value[id];
        uint64_t x = chip.v[q.at + lo / 64] >> (lo % 64);
        if (lo % 64 && lo / 64 + 1 < q.words()) x |= chip.v[q.at + lo / 64 + 1] << (64 - lo % 64);
        return x & Chip::mask(w);
    }
    static void write(uint64_t *at, uint32_t lo, uint32_t w, uint64_t x, uint64_t care) {
        care &= Chip::mask(w);
        uint32_t s = lo % 64;
        at += lo / 64;
        at[0] = (at[0] & ~(care << s)) | (x & care) << s;
        if (s && s + w > 64) at[1] = (at[1] & ~(care >> (64 - s))) | (x & care) >> (64 - s);
    }
    bool constant(uint32_t id) const { return c.node_of[id] >= 0 && c.nodes[c.node_of[id]].op == Chip::CONST; }

    // asks that bits lo .. lo+w-1 (w up to 64) of a value become x where care is 1; follows the request back to what can be set
    void ask(Chip &chip, Random &r, uint32_t id, uint32_t lo, uint32_t w, uint64_t x, uint64_t care) {
        care &= Chip::mask(w);
        if (!care || --budget < 0) return;
        if (writable[id]) {
            const uint32_t at = chip.value[id].at;
            if (keep) {
                uint64_t old = taken[at + lo / 64] >> (lo % 64);
                if (lo % 64 && lo % 64 + w > 64) old |= taken[at + lo / 64 + 1] << (64 - lo % 64);
                care &= ~old;
                write(&taken[at], lo, w, ~0ull, care);
            }
            write(&chip.v[at], lo, w, x, care);
            return;
        }
        if (((get(chip, id, lo, w) ^ x) & care) == 0 && (round || r.below(4))) return;      // already so, as far as is known: mostly left alone
        const Chip::Node &n = c.nodes[c.node_of[id]];
        const uint32_t *a = &c.args[n.first];
        auto now = [&](int j) { return get(chip, a[j], lo, w); };
        auto wide = [&](int j) { return c.value[a[j]].w; };
        auto whole = [&](int j, uint64_t to, uint64_t bits) { ask(chip, r, a[j], 0, std::min(64u, wide(j)), to, bits); };
        auto equal = [&](bool yes) {             // the two operands of a comparison
            int j = constant(a[0]) ? 1 : constant(a[1]) ? 0 : (int)r.below(2);
            if (!yes) { uint32_t k = (uint32_t)r.below(wide(j)); ask(chip, r, a[j], k, 1, ~get(chip, a[!j], k, 1), 1); return; }
            for (uint32_t k = 0; k < wide(j); k += 64) { uint32_t m = std::min(64u, wide(j) - k); ask(chip, r, a[j], k, m, get(chip, a[!j], k, m), ~0ull); }
        };
        switch (n.op) {
        case Chip::CONST: return;
        case Chip::AND: case Chip::OR: {
            uint64_t both = n.op == Chip::AND ? x : ~x;      // these bits need both sides, the others only one
            int j = constant(a[0]) ? 1 : constant(a[1]) ? 0 : (int)r.below(2);
            ask(chip, r, a[j], lo, w, x, care);
            ask(chip, r, a[!j], lo, w, x, care & both);
            return;
        }
        case Chip::XOR: { int j = constant(a[0]) ? 1 : constant(a[1]) ? 0 : (int)r.below(2); ask(chip, r, a[j], lo, w, x ^ now(!j), care); return; }
        case Chip::ADD: { int j = constant(a[0]) ? 1 : constant(a[1]) ? 0 : (int)r.below(2); ask(chip, r, a[j], lo, w, x - now(!j), care == Chip::mask(w) ? care : care | (care - 1)); return; }
        case Chip::SUB: if (constant(a[0]) || (!constant(a[1]) && r.below(2))) ask(chip, r, a[1], lo, w, now(0) - x, care | (care - 1)); else ask(chip, r, a[0], lo, w, x + now(1), care | (care - 1)); return;
        case Chip::EQ: equal(x & 1); return;
        case Chip::NE: equal(!(x & 1)); return;
        case Chip::ULT: case Chip::ULE: case Chip::UGT: case Chip::UGE: case Chip::SLT: case Chip::SLE: case Chip::SGT: case Chip::SGE: {
            if (wide(0) > 64) return;
            bool less = (n.op == Chip::ULT || n.op == Chip::ULE || n.op == Chip::SLT || n.op == Chip::SLE) == (x & 1);      // the first below the second
            int j = constant(a[0]) ? 1 : constant(a[1]) ? 0 : (int)r.below(2);
            uint64_t top = Chip::mask(wide(0)), flip = n.op >= Chip::SLT ? (top >> 1) + 1 : 0, other = get(chip, a[!j], 0, wide(0)) ^ flip, y;
            if ((j == 0) == less) y = other ? other - 1 - (r.below(2) ? r.below(other) : 0) : 0; else y = other < top ? other + 1 + (r.below(2) ? r.below(top - other) : 0) : top;
            if (n.op != Chip::ULT && n.op != Chip::UGT && n.op != Chip::SLT && n.op != Chip::SGT && (x & 1) && !r.below(4)) y = other;
            whole(j, y ^ flip, ~0ull);
            return;
        }
        case Chip::MUX: {
            bool side = get(chip, a[0], 0, 1);
            uint32_t other = a[side ? 2 : 1];
            if (constant(a[side ? 1 : 2]) || r.below(4) == 0 || ((get(chip, other, lo, w) ^ x) & care) == 0) { ask(chip, r, a[0], 0, 1, !side, 1); ask(chip, r, other, lo, w, x, care); }
            else { ask(chip, r, a[0], 0, 1, side, 1); ask(chip, r, a[side ? 1 : 2], lo, w, x, care); }
            return;
        }
        case Chip::EXTRACT: ask(chip, r, a[0], lo + n.integer, w, x, care); return;
        case Chip::CONCAT: {
            uint32_t at = 0;
            for (uint32_t j = n.count; j-- > 0;) {
                uint32_t wj = c.value[a[j]].w, from = std::max(at, lo), to = std::min(at + wj, lo + w);
                if (from < to) ask(chip, r, a[j], from - at, to - from, x >> (from - lo), care >> (from - lo) & Chip::mask(to - from));
                at += wj;
            }
            return;
        }
        case Chip::REPL: {
            uint32_t wj = wide(0), k = lo % wj, m = std::min(w, wj - k);
            ask(chip, r, a[0], k, m, x, care & Chip::mask(m));
            return;
        }
        case Chip::SHL: case Chip::SHRU: case Chip::SHRS: {
            uint64_t s = chip.v[c.value[a[1]].at];
            if (n.op == Chip::SHL) { if (s <= lo) ask(chip, r, a[0], (uint32_t)(lo - s), w, x, care); else if (s - lo < w) ask(chip, r, a[0], 0, (uint32_t)(w - (s - lo)), x >> (s - lo), care >> (s - lo)); else whole(1, r.below(lo + 1), ~0ull); }
            else { if (s < wide(0) && lo + s < wide(0)) { uint32_t m = (uint32_t)std::min<uint64_t>(w, wide(0) - lo - s); ask(chip, r, a[0], (uint32_t)(lo + s), m, x, care & Chip::mask(m)); } else whole(1, r.below(wide(0) - lo), ~0ull); }
            return;
        }
        case Chip::MEMR: {
            const Chip::Memory &d = c.memories[a[0]];
            uint64_t k = chip.v[c.value[a[1]].at];
            if (k >= d.depth) { k = r.below(d.depth); ask(chip, r, a[1], 0, std::min(64u, c.value[a[1]].w), k, ~0ull); }
            write(&chip.m[d.at + k * d.words], lo, w, x, care);
            return;
        }
        default: return;                         // MUL, divisions: left as they are
        }
    }
    void all(Chip &chip, Random &r, uint32_t id, uint64_t x) {      // every bit of a value to 0 or to 1
        uint32_t w = c.value[id].w;
        for (uint32_t k = 0; k < w; k += 64) ask(chip, r, id, k, std::min(64u, w - k), x, ~0ull);
    }
    // from one operation taken at random forwards to something that is looked at after the cycle
    Way way(Random &r) const {
        uint32_t id = c.nodes[starts[r.below(starts.size())]].out;
        Way x{r.below(2) ? (int32_t)r.below(c.value[id].w) : -1, {}, r()};
        for (int step = 0; step < 300; step++) {
            uint32_t from = first_user[id], many = first_user[id + 1] - from;
            uint32_t u = many ? user[from + r.below(many)] : END;
            x.steps.push_back({id, u});
            if (u & WRITE) break;                // END too
            id = c.nodes[u].out;
        }
        return x;
    }
    void open(Chip &chip, Random &r, const Way &x) {
        budget = 400;
        if (x.bit >= 0) ask(chip, r, x.steps[0].first, (uint32_t)x.bit, 1, x.to, 1);
        for (auto &[id, u] : x.steps) {
            if (u == END || budget <= 0) return;
            if (u & WRITE) {
                const Chip::Write &q = c.writes[u & ~WRITE];
                if (id != q.enable) ask(chip, r, q.enable, 0, 1, 1, 1);
                return;
            }
            const Chip::Node &n = c.nodes[u];
            const uint32_t *a = &c.args[n.first];
            switch (n.op) {
            case Chip::AND: all(chip, r, a[a[0] == id], ~0ull); break;
            case Chip::OR: all(chip, r, a[a[0] == id], 0); break;
            case Chip::MUX:
                if (a[0] == id) { if (c.value[a[1]].w <= 64 && get(chip, a[1], 0, c.value[a[1]].w) == get(chip, a[2], 0, c.value[a[2]].w)) { uint32_t k = (uint32_t)r.below(c.value[a[1]].w); int j = constant(a[1]) ? 2 : 1; ask(chip, r, a[j], k, 1, ~get(chip, a[3 - j], k, 1), 1); } }
                else ask(chip, r, a[0], 0, 1, a[1] == id, 1);
                break;
            case Chip::EQ: case Chip::NE: {      // a change of one operand counts when they are equal, or differ in one bit
                int j = a[0] == id, apart = 0;
                if (constant(a[j])) j = !j;
                uint32_t w = c.value[a[j]].w;
                for (uint32_t k = 0; k < w; k += 64) apart += __builtin_popcountll(get(chip, a[0], k, std::min(64u, w - k)) ^ get(chip, a[1], k, std::min(64u, w - k)));
                if (apart > 1 && r.below(4)) for (uint32_t k = 0; k < w; k += 64) { uint32_t m = std::min(64u, w - k); ask(chip, r, a[j], k, m, get(chip, a[!j], k, m), ~0ull); }
                break;
            }
            default: break;
            }
        }
    }
};

// states written by somebody else: "state", then "reg NAME HEX", "in NAME HEX", "mem NAME INDEX HEX"; the rest is zero
struct Loaded {
    std::vector<std::vector<std::pair<size_t, uint64_t>>> v, m;      // position, word
    Loaded(const Chip &c, const std::string &file) {
        std::ifstream in(file);
        if (!in) throw ChipError{"cannot read " + file};
        std::map<std::string, uint32_t> reg, input;
        std::map<std::string, const Chip::Memory *> mem;
        for (auto &x : c.registers) reg[x.name] = x.id;
        for (auto &x : c.inputs) input[x.name] = x.id;
        for (auto &x : c.memories) mem[x.name] = &x;
        for (std::string l; std::getline(in, l);) {
            std::istringstream s(l);
            std::string kind, name, hex;
            if (!(s >> kind) || kind == "#") continue;
            if (kind == "state") { v.emplace_back(); m.emplace_back(); continue; }
            uint64_t index = 0;
            s >> name;
            if (kind == "mem") s >> index;
            if (v.empty() || !(s >> hex) || hex.find_first_not_of("0123456789abcdef") != std::string::npos) throw ChipError{"state not understood: " + l};
            size_t at; uint32_t w;
            if (kind == "mem") { const Chip::Memory *d = mem.at(name); if (index >= d->depth) throw ChipError{"outside the memory: " + l}; at = d->at + index * d->words; w = d->w; }
            else { const Chip::Value &q = c.value[(kind == "reg" ? reg : input).at(name)]; at = q.at; w = q.w; }
            for (uint32_t j = 0; hex.size(); j++) {
                size_t n = std::min<size_t>(16, hex.size());
                uint64_t x = std::stoull(hex.substr(hex.size() - n), nullptr, 16);
                hex.resize(hex.size() - n);
                if (j >= (w + 63) / 64 ? x != 0 : (j == (w + 63) / 64 - 1 && x > Chip::top(w))) throw ChipError{"wider than its place: " + l};
                if (j < (w + 63) / 64) (kind == "mem" ? m : v).back().push_back({at + j, x});
            }
        }
        if (v.empty()) throw ChipError{"no state in " + file};
    }
    size_t size() const { return v.size(); }
    void set(Chip &c, size_t i) {
        for (auto &x : c.inputs) States::put(c, x.id, 0);
        for (auto &x : c.registers) States::put(c, x.id, 0);
        std::fill(c.m.begin(), c.m.end(), 0);
        for (auto &x : v.at(i)) c.v[x.first] = x.second;
        for (auto &x : m.at(i)) c.m[x.first] = x.second;
    }
};
