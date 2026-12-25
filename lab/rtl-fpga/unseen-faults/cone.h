// Which states can see a fault, quickly: the good program is followed once, keeping the value of every instruction; then for every fault only the
// instructions it can reach are done again. It only proposes: hard_states confirms every fault seen here in the engine, and with --check it
// also asks the engine about every state in which nothing is seen here. Included after run_model.cpp.
#pragma once
#include <cstdint>
#include <vector>

struct Cone {
    struct Step { uint8_t op, k, lo; bool sink; uint16_t imm; int32_t from[4]; };      // from: an earlier instruction, or ~place for a value before the cycle
    struct Change { size_t row; Step step; std::vector<uint32_t> reached; };
    const Programma &p;
    std::vector<Step> steps;
    std::vector<uint32_t> core;                  // of every instruction
    std::vector<std::vector<uint32_t>> stores;   // per core, in order
    std::vector<uint32_t> value, other, stamp;   // value | carry << 16; for LST the 16 bits of the data
    std::vector<uint32_t> address, other_address;      // LLD and LST; bit 31: the store is on
    std::vector<uint32_t> first_user, user;      // who reads an instruction
    uint32_t epoch = 0;
    const uint16_t *V = nullptr, *M = nullptr;
    const uint8_t *C = nullptr;
    static constexpr uint32_t ON = 1u << 31;

    explicit Cone(const Programma &program) : p(program) {
        const size_t n = p.em.size();
        steps.resize(n); core.resize(n); stores.resize(p.fc.size());
        value.assign(n, 0); other.assign(n, 0); stamp.assign(n, 0); address.assign(n, 0); other_address.assign(n, 0);
        std::vector<int32_t> last(p.fc.size() * p.R, -1);
        std::vector<std::vector<uint32_t>> loads(p.fc.size());
        std::vector<std::pair<size_t, uint32_t>> late;
        for (int t = 0; t <= p.vcpl; t++) {
            late.clear();
            for (size_t i = p.inizio[t]; i < p.inizio[t + 1]; i++) {
                const Emissione &e = p.em[i];
                steps[i] = step(e, p.tabella[e.core]);
                core[i] = (uint32_t)e.core;
                const int r[4] = {e.a, e.b, e.c, e.d};
                for (int j = 0; j < 4; j++) { size_t q = (size_t)e.core * p.R + r[j]; steps[i].from[j] = j >= operands(e.op) ? INT32_MIN : last[q] >= 0 ? last[q] : ~(int32_t)q; }
                if (e.op == SEND) late.push_back({(size_t)e.dest_i * p.R + e.rd, (uint32_t)i});      // seen by the others from the next cycle
                else if (e.op == LST) { stores[e.core].push_back((uint32_t)i); steps[i].sink = true; }
                else if (e.op == XSEND) steps[i].sink = true;
                else if (e.op != NOP) late.push_back({(size_t)e.core * p.R + e.rd, (uint32_t)i});    // one instruction of a core in a cycle
            }
            for (auto &x : late) last[x.first] = (int32_t)x.second;
        }
        auto end = [&](const Posto &q) { int32_t i = last[(size_t)q.core * p.R + q.r]; if (i >= 0) steps[i].sink = true; };
        for (auto *list : {&p.registri, &p.uscite}) for (auto &x : *list) { for (auto &q : x.parole) end(q); for (auto &c : x.copie) for (auto &q : c) end(q); }
        first_user.assign(n + 1, 0);
        auto each = [&](auto f) {
            for (size_t i = 0; i < n; i++) for (int j = 0; j < 4; j++) if (steps[i].from[j] >= 0) f((size_t)steps[i].from[j], (uint32_t)i);
            for (size_t i = 0; i < n; i++) if (steps[i].op == LLD) for (uint32_t s : stores[core[i]]) if (s < i) f(s, (uint32_t)i);
        };
        each([&](size_t a, uint32_t) { first_user[a + 1]++; });
        for (size_t i = 0; i < n; i++) first_user[i + 1] += first_user[i];
        user.resize(first_user[n]);
        std::vector<uint32_t> at(first_user.begin(), first_user.end() - 1);
        each([&](size_t a, uint32_t b) { user[at[a]++] = b; });
    }
    static int operands(int op) {
        switch (op) {
        case NOP: case SET: return 0;
        case GETC: case SHL: case SHR: case SRA: case SLICE: case LLD: case SEND: case XSEND: return 1;
        case ADDC: case SUBB: case MUX: case LST: return 3;
        case LUT: return 4;
        default: return 2;
        }
    }
    static Step step(const Emissione &e, const std::vector<uint16_t> &table) {
        uint16_t imm = e.op == SET ? (uint16_t)e.v : e.op == SLICE ? (uint16_t)((1u << e.w) - 1) : e.op == LUT ? table[e.f] : (uint16_t)e.base;
        return {(uint8_t)e.op, (uint8_t)e.k, (uint8_t)e.lo, false, imm, {INT32_MIN, INT32_MIN, INT32_MIN, INT32_MIN}};
    }
    // the same instruction changed: its operands are the registers of the good one, perhaps exchanged
    Change change(size_t row, const Emissione &bad) const {
        const Emissione &e = p.em[row];
        Change x{row, step(bad, p.tabella[bad.core]), {}};
        x.step.sink = steps[row].sink;
        const int now[4] = {bad.a, bad.b, bad.c, bad.d}, old[4] = {e.a, e.b, e.c, e.d};
        for (int j = 0; j < operands(bad.op); j++) {
            for (int i = 0; i < operands(e.op); i++) if (old[i] == now[j]) x.step.from[j] = steps[row].from[i];
            if (x.step.from[j] == INT32_MIN) throw Trouble{"the changed instruction reads another register"};
        }
        std::vector<uint8_t> in(steps.size(), 0);
        in[row] = 1;
        x.reached.push_back((uint32_t)row);
        for (size_t i = 0; i < x.reached.size(); i++) for (uint32_t u = first_user[x.reached[i]]; u < first_user[x.reached[i] + 1]; u++) if (!in[user[u]]) { in[user[u]] = 1; x.reached.push_back(user[u]); }
        std::sort(x.reached.begin(), x.reached.end());
        return x;
    }
    uint32_t good_of(int32_t i) const { return i >= 0 ? value[i] : V[~i] | (uint32_t)C[~i] << 16; }
    uint32_t now_of(int32_t i) const { return i >= 0 && stamp[i] == epoch ? other[i] : good_of(i); }

    template <bool FAULTY> uint32_t compute(size_t i, const Step &s, uint32_t &where) {
        auto g = [&](int j) { return FAULTY ? now_of(s.from[j]) : good_of(s.from[j]); };
        auto r = [&](int j) { return g(j) & 0xffff; };
        switch (s.op) {
        case NOP: return 0;
        case SET: return s.imm;
        case ADD: return r(0) + r(1);
        case ADDC: return r(0) + r(1) + (g(2) >> 16);
        case SUB: return (r(0) - r(1)) & 0x1ffff;            // below zero: bit 16 is on
        case SUBB: return (r(0) - r(1) - (g(2) >> 16)) & 0x1ffff;
        case GETC: return g(0) >> 16;
        case MUL: return (r(0) * r(1)) & 0xffff;
        case MULH: return (r(0) * r(1)) >> 16;
        case AND_: return r(0) & r(1);
        case OR_: return r(0) | r(1);
        case XOR_: return r(0) ^ r(1);
        case SHL: return (r(0) << s.k) & 0xffff;
        case SHR: return r(0) >> s.k;
        case SRA: return (uint16_t)((int16_t)r(0) >> s.k);
        case FSHR: return ((r(1) << 16 | r(0)) >> s.k) & 0xffff;
        case SLICE: return (r(0) >> s.lo) & s.imm;
        case SEQ: return r(0) == r(1);
        case SLTU: return r(0) < r(1);
        case SLTS: return (int16_t)r(0) < (int16_t)r(1);
        case MUX: return g(2) & 1 ? r(0) : r(1);
        case LUT: return Fast::lut(s.imm, (uint16_t)r(0), (uint16_t)r(1), (uint16_t)r(2), (uint16_t)r(3));
        case SEND: case XSEND: return r(0);
        case LST: where = (r(0) + s.imm) | (g(2) & 1 ? ON : 0); return r(1);
        case LLD: {
            where = r(0) + s.imm;
            if (where >= (uint32_t)p.W) return 0;            // refused: see fault()
            uint32_t got = M[(size_t)core[i] * p.W + where];
            for (uint32_t q : stores[core[i]]) {
                if (q >= i) break;
                bool now = FAULTY && stamp[q] == epoch;
                if ((now ? other_address[q] : address[q]) == (where | ON)) got = now ? other[q] : value[q];
            }
            return got;
        }
        default: throw Trouble{"operation unknown to cone.h"};
        }
    }
    void good(const uint16_t *v, const uint8_t *c, const uint16_t *m) {
        V = v; C = c; M = m;
        for (size_t i = 0; i < steps.size(); i++) value[i] = compute<false>(i, steps[i], address[i]);
    }
    // true: something that is looked at after the cycle would differ. differs: the changed instruction itself gives another value
    bool fault(const Change &x, bool &differs) {
        if (!++epoch) { std::fill(stamp.begin(), stamp.end(), 0); epoch = 1; }
        differs = false;
        for (uint32_t i : x.reached) {
            const Step &s = i == x.row ? x.step : steps[i];
            if (i != x.row) {
                bool touched = s.op == LLD;
                for (int j = 0; j < 4 && !touched; j++) touched = s.from[j] >= 0 && stamp[s.from[j]] == epoch;
                if (!touched) continue;
            }
            uint32_t where = 0, y = compute<true>(i, s, where);
            if ((s.op == LLD || s.op == LST) && (where & ~ON) >= (uint32_t)p.W) return true;
            if (y == value[i] && (s.op != LST || where == address[i])) { if (i == x.row) return false; continue; }
            if (s.op == LST && !(where & ON) && !(address[i] & ON)) continue;                  // off in both
            stamp[i] = epoch; other[i] = y; other_address[i] = where;
            if (i == x.row) differs = true;
            if (s.sink) return true;
        }
        return false;
    }
};
