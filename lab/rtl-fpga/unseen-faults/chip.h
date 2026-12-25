// A second interpreter of FNX-IR, fast enough to follow thousands of states: reads the same text as fase1/fnxir/interprete.py and gives the same
// values (check_interpreter.py compares the two). Contract: docs/rtl-fpga/contratti/FNX-IR.md; operations: fase1/fnxir/ops.py.
// Values are little-endian arrays of 64-bit words, always below their width. What it does not know it refuses: it never guesses.
#pragma once
#include <cstdint>
#include <cstring>
#include <fstream>
#include <string>
#include <unordered_map>
#include <vector>

struct ChipError { std::string text; };

struct Chip {
    enum Op : uint8_t { CONST, AND, OR, XOR, ADD, SUB, MUL, DIVU, DIVS, MODU, MODS, SHL, SHRU, SHRS, EQ, NE, ULT, ULE, UGT, UGE, SLT, SLE, SGT, SGE, MUX,
                        EXTRACT, CONCAT, REPL, MEMR, OPS };
    static const char *name_of(int op) {
        static const char *n[OPS] = {"const", "and", "or", "xor", "add", "sub", "mul", "divu", "divs", "modu", "mods", "shl", "shru", "shrs", "eq", "ne", "ult",
                                     "ule", "ugt", "uge", "slt", "sle", "sgt", "sge", "mux", "extract", "concat", "repl", "memr"};
        return n[op];
    }
    struct Value { uint32_t at = 0, w = 0; uint32_t words() const { return (w + 63) / 64; } };       // position in v
    struct Node { uint8_t op; bool narrow; uint32_t out, first, count, integer; };                   // narrow: result and arguments within 64 bits
    struct Register { std::string name; uint32_t id, next; };
    struct Memory { std::string name; uint32_t w, depth, words; size_t at; };                        // position in m
    struct Write { uint32_t memory, enable, address, data; };
    std::vector<uint64_t> v, m;
    std::vector<Value> value;                    // by dense identifier
    std::vector<Node> nodes;                     // in the order of the file, which is topological
    std::vector<uint32_t> args;
    std::vector<int32_t> node_of;                // identifier -> node, -1 for registers and inputs
    std::vector<Register> registers;
    std::vector<Register> inputs;                // next not used
    std::vector<Memory> memories;
    std::vector<Write> writes;
    std::vector<std::pair<std::string, uint32_t>> outputs;
    std::vector<uint64_t> next_registers;        // scratch of edge()

    static uint64_t mask(uint32_t bits) { return bits >= 64 ? ~0ull : (1ull << bits) - 1; }
    static uint64_t top(uint32_t w) { return mask((w - 1) % 64 + 1); }

    explicit Chip(const std::string &file) {
        std::ifstream in(file, std::ios::binary);
        if (!in) throw ChipError{"cannot read " + file};
        std::unordered_map<std::string, int> code;
        for (int i = 0; i < OPS; i++) code[name_of(i)] = i;
        std::unordered_map<uint64_t, uint32_t> dense, memory;
        std::string line;
        std::vector<std::string> x;
        auto fresh = [&](const std::string &t, uint32_t w) {
            if (w < 1) throw ChipError{"width 0"};
            uint32_t i = (uint32_t)value.size();
            if (!dense.emplace(number(t), i).second) throw ChipError{t + " defined twice"};
            value.push_back({(uint32_t)v.size(), w});
            node_of.push_back(-1);
            v.resize(v.size() + (w + 63) / 64, 0);
            return i;
        };
        auto find = [&](const std::string &t) {
            auto it = dense.find(number(t));
            if (it == dense.end()) throw ChipError{t + " used before it is defined"};
            return it->second;
        };
        std::unordered_map<uint32_t, uint32_t> register_of;
        bool head = false;
        while (std::getline(in, line)) {
            x.clear();
            for (size_t i = 0; i < line.size();) {
                while (i < line.size() && isspace((unsigned char)line[i])) i++;
                size_t j = i;
                while (j < line.size() && !isspace((unsigned char)line[j])) j++;
                if (j > i) x.push_back(line.substr(i, j - i));
                i = j;
            }
            for (size_t i = 0; i < x.size(); i++) if (x[i].rfind("//", 0) == 0) { x.resize(i); break; }
            if (x.empty()) continue;
            if (!head) { if (x.size() != 2 || x[0] != "fnxir" || x[1] != "0") throw ChipError{"not FNX-IR 0"}; head = true; continue; }
            if (x[0] == "modulo" || x[0] == "clock") continue;
            if (x[0] == "in") { need(x, 4); uint32_t w = (uint32_t)std::stoul(x[3]); inputs.push_back({x[2], fresh(x[1], w), 0}); continue; }
            if (x[0] == "reg") {
                if (x.size() != 5 && x.size() != 6) throw ChipError{line};
                uint32_t i = fresh(x[1], (uint32_t)std::stoul(x[3]));
                decimal(x[4], i);
                register_of[i] = (uint32_t)registers.size();
                registers.push_back({x[2], i, ~0u});
                continue;
            }
            if (x[0] == "mem") {
                need(x, 6);
                uint32_t w = (uint32_t)std::stoul(x[3]), depth = (uint32_t)std::stoul(x[4]);
                memory[number(x[1])] = (uint32_t)memories.size();
                memories.push_back({x[2], w, depth, (w + 63) / 64, m.size()});
                m.resize(m.size() + (size_t)depth * ((w + 63) / 64), 0);
                continue;
            }
            if (x[0] == "next") {
                need(x, 3);
                auto it = register_of.find(find(x[1]));
                uint32_t to = find(x[2]);
                if (it == register_of.end() || registers[it->second].next != ~0u || value[to].w != value[registers[it->second].id].w) throw ChipError{line};
                registers[it->second].next = to;
                continue;
            }
            if (x[0] == "memw") {
                need(x, 5);
                writes.push_back({memory.at(number(x[1])), find(x[2]), find(x[3]), find(x[4])});
                const Write &q = writes.back();
                if (value[q.enable].w != 1 || value[q.address].w > 64 || value[q.data].w != memories[q.memory].w) throw ChipError{line};
                continue;
            }
            if (x[0] == "out") { need(x, 3); outputs.push_back({x[1], find(x[2])}); continue; }
            if (x[0][0] != '%' || x.size() < 4 || x[1] != "=" || !code.count(x[2])) throw ChipError{"line not known: " + line};
            Node n{};
            n.op = (uint8_t)code[x[2]];
            uint32_t w = (uint32_t)std::stoul(x[3]);
            n.first = (uint32_t)args.size();
            n.narrow = w <= 64;
            std::string integer;
            for (size_t i = 4; i < x.size(); i++) {
                if (x[i][0] == '#') { if (!integer.empty()) throw ChipError{line}; integer = x[i].substr(1); continue; }
                if (n.op == MEMR && args.size() == n.first) { args.push_back(memory.at(number(x[i]))); continue; }
                args.push_back(find(x[i]));
                n.narrow &= value[args.back()].w <= 64;
            }
            n.count = (uint32_t)args.size() - n.first;
            n.out = fresh(x[0], w);
            node_of[n.out] = (int32_t)nodes.size();
            if (n.op == CONST) decimal(integer, n.out); else if (n.op == EXTRACT) n.integer = (uint32_t)std::stoul(integer);
            check(n, line);
            nodes.push_back(n);
        }
        for (auto &r : registers) if (r.next == ~0u) throw ChipError{"register without next: " + r.name};
        if (!head) throw ChipError{"empty file"};
    }

    void evaluate() { for (const Node &n : nodes) if (n.op != CONST) { if (n.narrow) one(n); else wide(n); } }

    // the registers take their next value and the memories what was written, in the order of the file; an address outside is ignored
    void edge() {
        size_t size = 0;
        for (auto &r : registers) size += value[r.id].words();
        next_registers.resize(size);
        size_t i = 0;
        for (auto &r : registers) for (uint32_t j = 0; j < value[r.id].words(); j++) next_registers[i++] = v[value[r.next].at + j];
        i = 0;
        for (auto &q : writes) {
            const Memory &d = memories[q.memory];
            uint64_t address = v[value[q.address].at];
            if (v[value[q.enable].at] && address < d.depth) memcpy(&m[d.at + address * d.words], &v[value[q.data].at], 8 * d.words);
        }
        for (auto &r : registers) for (uint32_t j = 0; j < value[r.id].words(); j++) v[value[r.id].at + j] = next_registers[i++];
    }

private:
    static uint64_t number(const std::string &t) {
        if (t.size() < 2 || t[0] != '%' || t.find_first_not_of("0123456789", 1) != std::string::npos) throw ChipError{"%ID expected: " + t};
        return std::stoull(t.substr(1));
    }
    static void need(const std::vector<std::string> &x, size_t n) { if (x.size() != n) throw ChipError{"fields of " + x[0]}; }
    void decimal(const std::string &t, uint32_t id) {
        if (t.empty() || t.find_first_not_of("0123456789") != std::string::npos) throw ChipError{"number expected: " + t};
        const Value &q = value[id];
        for (char c : t) {
            unsigned __int128 carry = (unsigned)(c - '0');
            for (uint32_t j = 0; j < q.words(); j++) { carry += (unsigned __int128)v[q.at + j] * 10; v[q.at + j] = (uint64_t)carry; carry >>= 64; }
        }
        v[q.at + q.words() - 1] &= top(q.w);
    }
    void check(const Node &n, const std::string &line) const {
        static const int count[OPS] = {0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 1, -1, 1, 2};
        auto w = [&](uint32_t i) { return value[args[n.first + i]].w; };
        uint32_t out = value[n.out].w;
        bool ok = count[n.op] < 0 ? n.count > 0 : (int)n.count == count[n.op];
        if (ok) switch (n.op) {
            case AND: case OR: case XOR: case ADD: case SUB: ok = w(0) == out && w(1) == out; break;
            case MUL: ok = w(0) == out && w(1) == out && out <= 128; break;
            case DIVU: case DIVS: case MODU: case MODS: ok = w(0) == out && w(1) == out && n.narrow; break;
            case SHL: case SHRU: case SHRS: ok = w(0) == out; break;
            case EQ: case NE: case ULT: case ULE: case UGT: case UGE: ok = w(0) == w(1) && out == 1; break;
            case SLT: case SLE: case SGT: case SGE: ok = w(0) == w(1) && out == 1; break;
            case MUX: ok = w(0) == 1 && w(1) == out && w(2) == out; break;
            case EXTRACT: ok = (uint64_t)n.integer + out <= w(0); break;
            case CONCAT: { uint64_t s = 0; for (uint32_t i = 0; i < n.count; i++) s += w(i); ok = s == out; break; }
            case REPL: ok = out % w(0) == 0; break;
            case MEMR: ok = memories[args[n.first]].w == out && w(1) <= 64; break;
            default: break;
        }
        if (!ok) throw ChipError{"operation not handled here: " + line};
    }
    static int64_t sign(uint64_t x, uint32_t w) { return w >= 64 ? (int64_t)x : (int64_t)(x << (64 - w)) >> (64 - w); }

    void one(const Node &n) {
        const uint32_t *a = &args[n.first];
        uint64_t &y = v[value[n.out].at];
        uint32_t w = value[n.out].w;
        if (n.op == MEMR) { const Memory &d = memories[a[0]]; uint64_t i = v[value[a[1]].at]; y = i < d.depth ? m[d.at + i] : 0; return; }
        uint64_t p = v[value[a[0]].at], q = n.count > 1 ? v[value[a[1]].at] : 0;
        uint32_t wa = value[a[0]].w;
        switch (n.op) {
        case AND: y = p & q; break;
        case OR: y = p | q; break;
        case XOR: y = p ^ q; break;
        case ADD: y = (p + q) & mask(w); break;
        case SUB: y = (p - q) & mask(w); break;
        case MUL: y = (p * q) & mask(w); break;
        case DIVU: y = q ? p / q : 0; break;
        case MODU: y = q ? p % q : 0; break;
        case DIVS: case MODS: {
            if (!q || ((w == 32 || w == 64) && p == 1ull << (w - 1) && q == mask(w))) { y = 0; break; }
            __int128 i = sign(p, w), j = sign(q, w);
            y = (uint64_t)(n.op == DIVS ? i / j : i % j) & mask(w);
            break;
        }
        case SHL: y = q < w ? (p << q) & mask(w) : 0; break;
        case SHRU: y = q < w ? p >> q : 0; break;
        case SHRS: y = (uint64_t)(sign(p, w) >> (q < w ? q : w - 1)) & mask(w); break;
        case EQ: y = p == q; break;
        case NE: y = p != q; break;
        case ULT: y = p < q; break;
        case ULE: y = p <= q; break;
        case UGT: y = p > q; break;
        case UGE: y = p >= q; break;
        case SLT: y = sign(p, wa) < sign(q, wa); break;
        case SLE: y = sign(p, wa) <= sign(q, wa); break;
        case SGT: y = sign(p, wa) > sign(q, wa); break;
        case SGE: y = sign(p, wa) >= sign(q, wa); break;
        case MUX: y = p ? q : v[value[a[2]].at]; break;
        case EXTRACT: y = (p >> n.integer) & mask(w); break;
        case CONCAT: { uint64_t s = p; for (uint32_t i = 1; i < n.count; i++) s = s << value[a[i]].w | v[value[a[i]].at]; y = s; break; }
        case REPL: { uint64_t s = p; for (uint32_t i = wa; i < w; i += wa) s = s << wa | p; y = s; break; }
        default: throw ChipError{"narrow operation"};
        }
    }
    static void place(uint64_t *y, uint32_t words, uint32_t at, const uint64_t *x, uint32_t w) {       // y |= x << at, x below 2^w
        for (uint32_t j = 0; j < (w + 63) / 64; j++) {
            uint32_t i = at / 64 + j, s = at % 64;
            if (i < words) y[i] |= x[j] << s;
            if (s && i + 1 < words) y[i + 1] |= x[j] >> (64 - s);
        }
    }
    void wide(const Node &n) {
        const uint32_t *a = &args[n.first];
        const Value out = value[n.out];
        uint64_t *y = &v[out.at];
        const uint32_t k = out.words();
        if (n.op == MEMR) {
            const Memory &d = memories[a[0]];
            uint64_t i = v[value[a[1]].at];
            if (i < d.depth) memcpy(y, &m[d.at + i * d.words], 8 * k); else memset(y, 0, 8 * k);
            return;
        }
        const uint64_t *p = &v[value[a[0]].at], *q = n.count > 1 ? &v[value[a[1]].at] : nullptr;
        const uint32_t wa = value[a[0]].w, ka = value[a[0]].words();
        auto amount = [&] { for (uint32_t j = 1; j < value[a[1]].words(); j++) if (q[j]) return ~0ull; return (unsigned long long)q[0]; };      // of a shift
        switch (n.op) {
        case AND: for (uint32_t j = 0; j < k; j++) y[j] = p[j] & q[j]; break;
        case OR: for (uint32_t j = 0; j < k; j++) y[j] = p[j] | q[j]; break;
        case XOR: for (uint32_t j = 0; j < k; j++) y[j] = p[j] ^ q[j]; break;
        case ADD: { unsigned __int128 c = 0; for (uint32_t j = 0; j < k; j++) { c += (unsigned __int128)p[j] + q[j]; y[j] = (uint64_t)c; c >>= 64; } y[k - 1] &= top(out.w); break; }
        case SUB: { uint64_t b = 0; for (uint32_t j = 0; j < k; j++) { unsigned __int128 d = (unsigned __int128)p[j] - q[j] - b; y[j] = (uint64_t)d; b = (uint64_t)(d >> 64) & 1; } y[k - 1] &= top(out.w); break; }
        case MUL: {                              // up to 128 bits
            unsigned __int128 s = (unsigned __int128)p[0] * q[0];
            uint64_t high = (uint64_t)(s >> 64) + p[0] * q[1] + p[1] * q[0];
            y[0] = (uint64_t)s; y[1] = high & top(out.w); break;
        }
        case SHL: { uint64_t s = amount(); memset(y, 0, 8 * k);
            if (s < out.w) { for (uint32_t j = 0; j < k; j++) { uint64_t i = j + s / 64; if (i < k) y[i] |= p[j] << (s % 64); if (s % 64 && i + 1 < k) y[i + 1] |= p[j] >> (64 - s % 64); } y[k - 1] &= top(out.w); }
            break; }
        case SHRU: case SHRS: {
            uint64_t s = amount();
            bool negative = n.op == SHRS && (p[k - 1] >> ((out.w - 1) % 64) & 1);
            if (s > out.w) s = out.w;
            for (uint32_t j = 0; j < k; j++) { uint64_t i = j + s / 64; y[j] = i < k ? p[i] >> (s % 64) : 0; if (s % 64 && i + 1 < k) y[j] |= p[i + 1] << (64 - s % 64); }
            if (negative) for (uint32_t b = (uint32_t)(out.w - s); b < out.w;) { if (b % 64 == 0 && b + 64 <= out.w) { y[b / 64] = ~0ull; b += 64; } else { y[b / 64] |= 1ull << (b % 64); b++; } }
            break;
        }
        case EQ: case NE: y[0] = (memcmp(p, q, 8 * ka) == 0) == (n.op == EQ); break;
        case ULT: case ULE: case UGT: case UGE: {
            int c = 0;
            for (uint32_t j = ka; j-- > 0 && !c;) c = p[j] < q[j] ? -1 : p[j] > q[j];
            y[0] = n.op == ULT ? c < 0 : n.op == ULE ? c <= 0 : n.op == UGT ? c > 0 : c >= 0;
            break;
        }
        case SLT: case SLE: case SGT: case SGE: {
            bool np = p[ka - 1] >> ((wa - 1) % 64) & 1, nq = q[ka - 1] >> ((wa - 1) % 64) & 1;
            int c = np != nq ? (np ? -1 : 1) : 0;
            for (uint32_t j = ka; j-- > 0 && !c;) c = p[j] < q[j] ? -1 : p[j] > q[j];
            y[0] = n.op == SLT ? c < 0 : n.op == SLE ? c <= 0 : n.op == SGT ? c > 0 : c >= 0;
            break;
        }
        case MUX: memcpy(y, p[0] ? q : &v[value[a[2]].at], 8 * k); break;
        case EXTRACT: {
            uint32_t s = n.integer % 64, i = n.integer / 64;
            for (uint32_t j = 0; j < k; j++) { y[j] = p[i + j] >> s; if (s && i + j + 1 < ka) y[j] |= p[i + j + 1] << (64 - s); }
            y[k - 1] &= top(out.w); break;
        }
        case CONCAT: { memset(y, 0, 8 * k); uint32_t at = 0; for (uint32_t i = n.count; i-- > 0;) { place(y, k, at, &v[value[a[i]].at], value[a[i]].w); at += value[a[i]].w; } break; }
        case REPL: { memset(y, 0, 8 * k); for (uint32_t at = 0; at < out.w; at += wa) place(y, k, at, p, wa); break; }
        default: throw ChipError{"wide operation"};
        }
    }
};
