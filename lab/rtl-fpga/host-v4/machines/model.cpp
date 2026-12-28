// The machines of the tests that need numbers: the C++ model of the ISA (core-v4/modello/motore4.cpp) behind the port of include/fnx_port.h.
//
// Each FPGA goes on by itself, at its own pace: it stops at the appointments of its agenda until the batch or the credit is there. A batch
// enters the mailboxes as soon as the copy that it fills is free (ISA §5.2), which may be a cycle before it is needed. Batches and credits travel with random delays, in order only inside a batch. What the circuit refuses is refused here too. The words of
// the loader that are not state are compared, when a run starts, with those of core-v4/modello/carica4.py, given by the test; the state is
// the one written through the port, and before that it is random. So a word that the loader forgets shows up.
//
// Time is simulated: it passes only when somebody calls the port.
#include "../../core-v4/modello/motore4.cpp"
#include <cstdio>
#include <random>
#include <unordered_map>
#include "../include/fnx_port.h"
#include "../include/fnx_v4_map.h"

namespace {

constexpr int PREPARING = 1;                                        // the state between V4_STOPPED and V4_RUNNING
enum Trouble { NONE, LOST, TWICE, OLD_RUN, NO_SUCH_BATCH, ROWS, FAR, EXTRA_CREDIT, ERROR_BIT, TRANSPORT, PAST_THE_END, STOP_WORD, CREDIT_ELSEWHERE, ERROR_AT_THE_END };

struct Message { uint64_t at; uint16_t lot, run; uint32_t k; std::vector<uint16_t> d; int batch; };
struct Credit { uint64_t at; int batch; };
struct Segment { int t; std::vector<Istruzione> ist; std::vector<int> needs, begins, leaves; };        // up to the next appointment
struct Chip {
    int state = V4_STOPPED;
    uint64_t start_at = 0;                                      // when the order to start is carried out; 0: no order
    uint16_t next_run = 0;
    uint64_t reg[32] = {};
    uint32_t errors = 0, j = 0, done = 0;
    uint32_t left = 0;                                          // periods that nobody has collected, modulo 8 (rel in fnx4_raccolta.sv)
    int64_t total = 0;                                          // cycles since the program is there
    size_t segment = 0;
    std::vector<uint32_t> got;                                  // [batch]: copies that have entered in this run
    uint16_t words[2] = {};                                     // of the conditions, for each k mod 2
    std::unordered_map<uint32_t, uint64_t> image;               // tables and programs
    Vcycle v;
};

struct Machine {
    uint32_t fpgas;
    uint64_t sizes[3];
    uint64_t lane = 0;                                          // register 21: the machine has a lane, whatever the program; 0: it has none
    std::mt19937 rnd;
    uint64_t time = 0;
    int delay = 1, pace = 1;                                    // longest journey; steps of the machines for each call
    std::vector<uint32_t> slow;                                 // [FPGA]: it moves one time in so many
    bool hasty = true;                                          // an FPGA goes on up to the appointment that is missing
    std::vector<Chip> c;
    std::unique_ptr<Modello> m;
    std::vector<std::vector<Segment>> seg;                      // [FPGA]
    std::vector<std::unordered_map<uint32_t, uint64_t>> wanted; // [FPGA]: what the loader must have written
    std::vector<std::deque<Message>> way;                       // [batch]
    std::vector<std::deque<Credit>> back;
    std::vector<int> kept;                                      // [batch]: credits given back by the host, that have not left yet
    std::vector<int> flying;                                    // [batch]: copies whose credit has not come back
    uint64_t calls = 0, rereads = 0;
    std::vector<uint32_t> lengths;
    uint32_t nap = 0;                                           // one time in so many, whoever asks what time it is has been still for long
    int trouble = NONE, countdown = 0, fired = 0, bad_loads = 0, resets = 0;
    std::string wrong;                                          // something that the library should never do

    uint32_t upto(uint32_t n) { return n ? rnd() % n : 0; }
    void complain(const std::string &s) { if (wrong.empty()) wrong = s; }

    void poison() {
        if (!m) return;
        for (auto &x : m->f) {
            for (auto &q : x.V) for (auto &y : q) y = (uint16_t)rnd();
            for (auto &q : x.C) for (auto &y : q) y = rnd() & 1;
            for (auto &q : x.M) for (auto &y : q) y = (uint16_t)rnd();
            for (auto &q : x.K) for (auto &y : q) y = (uint16_t)rnd();
            for (auto &q : x.volo) std::fill(q.begin(), q.end(), 0);
        }
    }
    void reset() {
        for (auto &x : c) x = Chip();
        for (auto &q : way) q.clear();
        for (auto &q : back) q.clear();
        std::fill(flying.begin(), flying.end(), 0);
        std::fill(kept.begin(), kept.end(), 0);
        poison();
        resets++;
    }
    void program(const int64_t *given, long n) {
        std::vector<int64_t> block(given, given + n);
        if (lane && n > 3 && !(block[3] >> 8)) block[3] |= (int64_t)(lane & 0xffff) << 8;       // a program that does not use it: its registers are there
        for (size_t i = 0; i < way.size(); i++)
            if (!way[i].empty() || !back[i].empty() || kept[i] || flying[i]) complain("another program with batch " + std::to_string(i) + " of the old one still on its way");
        m.reset(new Modello(block.data(), n));
        way.assign(m->lotti.size(), {});
        back.assign(m->lotti.size(), {});
        flying.assign(m->lotti.size(), 0);
        kept.assign(m->lotti.size(), 0);
        wanted.assign(m->F, {});
        for (auto &x : c) x.total = 0;
        poison();
    }
    // the appointments, as the agenda has them: "batch i is needed" and "batch i begins"
    void appointments(const int *deadline) {
        seg.assign(m->F, {});
        for (int f = 0; f < m->F; f++) {
            std::map<int, Segment> s;
            std::vector<int> first(m->lotti.size(), INT32_MAX), last(m->lotti.size(), -1);
            s[0];
            for (auto &y : m->f[f].ist)
                if (y.op == XSEND)
                    for (auto &z : m->voci_di[f][y.x]) {
                        first[z.first] = std::min(first[z.first], y.t);
                        last[z.first] = std::max(last[z.first], y.t);
                    }
            for (size_t i = 0; i < m->lotti.size(); i++) {
                if (m->lotti[i].a == f && m->lotti[i].tipo != FERMATA) s[deadline[i]].needs.push_back((int)i);
                if (m->lotti[i].da == f) s[first[i]].begins.push_back((int)i);
            }
            for (auto &y : m->f[f].ist) std::prev(s.upper_bound(y.t))->second.ist.push_back(y);
            for (size_t i = 0; i < m->lotti.size(); i++)
                if (m->lotti[i].da == f) std::prev(s.upper_bound(last[i]))->second.leaves.push_back((int)i);
            for (auto &x : s) { x.second.t = x.first; seg[f].push_back(std::move(x.second)); }
        }
    }

    // ---- journeys
    uint64_t arrival(uint64_t after) { return std::max(after, time + 1 + upto(delay)); }
    // a word of the conditions that does not stop the FPGAs, of a cycle that has others after it
    bool not_the_last(const Lotto &b, const Message &x) const {
        const Chip &y = c[b.da];
        return b.tipo == FERMATA && y.reg[V4_R_MASK] && !(x.d[0] & y.reg[V4_R_MASK]) && x.k - (y.j - y.done) + 1 < y.reg[V4_R_N];
    }
    void depart(int i, uint16_t run, uint32_t k, std::vector<uint16_t> d) {
        const Lotto &b = m->lotti[i];
        Message x{arrival(way[i].empty() ? 0 : way[i].back().at), (uint16_t)b.loc_a, run, k, std::move(d), i};
        flying[i]++;
        if (b.a >= 0) return way[i].push_back(std::move(x));
        x.lot = (uint16_t)i;
        if (trouble != NONE && trouble < CREDIT_ELSEWHERE && --countdown <= 0 && (trouble != STOP_WORD || not_the_last(b, x))) {
            const int what = trouble;
            fired = trouble;
            trouble = NONE;
            switch (what) {
            case LOST: return;
            case TWICE: way[i].push_back(x); break;
            case OLD_RUN: x.run--; break;
            case NO_SUCH_BATCH: x.lot = (uint16_t)(m->lotti.size() + upto(3)); break;
            case ROWS: x.d.resize(x.d.size() + 32); break;
            case FAR: x.k += 100; break;
            case PAST_THE_END: x.k += c[b.da].reg[V4_R_N]; break;
            case EXTRA_CREDIT:
                for (size_t q = 0; q < m->lotti.size(); q++) if (m->lotti[q].da < 0) for (int z = 0; z <= m->Q; z++) back[q].push_back({time, (int)q});
                break;
            case ERROR_BIT: c[b.da].errors |= 1u << (1 + upto(7)); break;
            case TRANSPORT: fired = -TRANSPORT; break;
            case STOP_WORD: x.d[0] |= (uint16_t)c[b.da].reg[V4_R_MASK]; break;
            }
        }
        way[i].push_back(std::move(x));
    }
    void credit(int i) { back[i].push_back({arrival(back[i].empty() ? 0 : back[i].back().at), i}); }
    // the credits of the host for an FPGA leave with a batch for it, or when they are told to
    void leave(int f) {
        for (size_t i = 0; i < kept.size(); i++) if (m->lotti[i].da == f) for (; kept[i]; kept[i]--) credit((int)i);
    }
    // ISA §5.2, §5.6: what is of an old run, or finds the engine stopped, is thrown away; what is of the next one waits
    void throw_away(int f) {
        for (size_t i = 0; i < way.size(); i++) {
            if (m->lotti[i].a != f) continue;
            for (auto &q = way[i]; !q.empty() && q.front().at <= time; q.pop_front()) {
                int16_t age = (int16_t)(q.front().run - (uint16_t)c[f].reg[V4_R_RUN]);
                if (age > 0 || (age == 0 && c[f].state != V4_STOPPED)) break;
                credit((int)i);
            }
        }
    }
    // what has arrived enters, if its copy is no longer in use
    void accept(int f) {
        Chip &x = c[f];
        if (x.state == V4_STOPPED) return;
        for (size_t i = 0; i < way.size(); i++) {
            const Lotto &b = m->lotti[i];
            if (b.a != f) continue;
            for (auto &q = way[i]; !q.empty() && q.front().at <= time && q.front().run == (uint16_t)x.reg[V4_R_RUN]; q.pop_front()) {
                const uint32_t k = q.front().k;
                if ((int32_t)(x.j - k) < (b.tipo == STATO ? 0 : -1)) break;
                if (k != x.j - x.done + x.got[i]) complain("batch " + std::to_string(i) + ": cycle " + std::to_string(k) + " out of order");
                if (b.tipo == FERMATA) x.words[k & 1] = q.front().d[0];
                else m->consegna((int)i, q.front().d, (int)((k + (b.tipo == STATO)) & 1));
                x.got[i]++;
                credit((int)i);
            }
        }
    }

    // ---- an FPGA goes on, up to the next thing that is missing. False: it has not moved
    bool step(int f) {
        Chip &x = c[f];
        throw_away(f);
        accept(f);
        // are the state of the cycle before, the inputs of this one, its word of the conditions here?
        auto missing = [&](int i) {
            const int type = m->lotti[i].tipo;
            return !(type == INGRESSO && x.reg[V4_R_HELD]) && x.got[i] < x.done + (type != STATO);
        };
        if (x.state == V4_STOPPED) {
            if (!x.start_at || time < x.start_at) return false;
            x.start_at = 0;
            x.reg[V4_R_RUN] = x.next_run;
            x.done = 0;
            x.left = 0;
            x.segment = 0;
            x.got.assign(m->lotti.size(), 0);
            x.state = PREPARING;
            return true;
        }
        if (x.state == PREPARING) { x.state = V4_RUNNING; return true; }
        if (x.state == V4_DRAINING) {
            for (size_t i = 0; i < way.size(); i++) if (m->lotti[i].a == f && m->lotti[i].tipo == STATO && missing((int)i)) return false;
            x.state = V4_STOPPED;
            return true;
        }
        if (x.segment < seg[f].size()) {
            Segment &s = seg[f][x.segment];
            for (int i : s.needs) if (missing(i)) return false;
            for (int i : s.begins) if (flying[i] >= m->Q) return false;
            if (!hasty)                                         // or it waits for everything at the beginning of the cycle
                for (size_t q = x.segment; q < seg[f].size(); q++) for (int i : seg[f][q].needs) if (missing(i)) return false;
            if (!x.segment) {
                x.v.fpga.assign(m->F, Atteso());
                x.v.lotti.assign(m->lotti.size(), {});
                for (size_t i = 0; i < m->lotti.size(); i++) x.v.lotti[i].resize(m->lotti[i].voci.size());
            }
            m->j = x.j;
            m->fatti = x.total;
            std::swap(m->f[f].ist, s.ist);
            try { m->esegui(f, x.v); } catch (Errore &e) { complain(e.testo); }
            std::swap(m->f[f].ist, s.ist);
            for (int i : s.leaves) depart(i, (uint16_t)x.reg[V4_R_RUN], x.j, x.v.lotti[i]);
            x.segment++;
            return true;
        }
        uint16_t word = 0;                                      // the end of the cycle
        if (x.reg[V4_R_HAS_STOP]) {
            for (size_t i = 0; i < way.size(); i++)
                if (m->lotti[i].a == f && m->lotti[i].tipo == FERMATA) {
                    if (missing((int)i)) return false;
                    word = x.words[x.j & 1];
                }
        }
        x.segment = 0;
        x.left += std::none_of(m->lotti.begin(), m->lotti.end(), [&](const Lotto &y) { return y.da == f; });
        x.total++;
        x.done++;
        x.j++;
        if (x.done == (uint32_t)x.reg[V4_R_N] || (word & x.reg[V4_R_MASK])) x.state = V4_DRAINING;
        return true;
    }
    void pass(int steps) {
        for (int q = 0; q < steps; q++) {
            time++;
            for (size_t i = 0; i < back.size(); i++)
                if (m->lotti[i].da >= 0) for (; !back[i].empty() && back[i].front().at <= time; back[i].pop_front()) flying[i]--;
            if (m) for (int f = 0; f < m->F; f++) if (upto(4) && !upto(slow[(size_t)f])) step(f);
        }
    }

    // ---- the port of the core
    int write(uint32_t f, uint32_t a, const uint64_t *d, uint32_t n) {
        Chip &x = c[f];
        if (m && f >= (uint32_t)m->F) complain("a word written to FPGA " + std::to_string(f) + ", which the program does not use");
        for (uint32_t i = 0; i < n; i++, a++) {
            const uint32_t core = a >> 20 & 0x7ff, space = a >> 18 & 3, at = a & 0x3ffff, zone = a >> 28 & 7;
            const uint64_t w = d[i];
            if (x.state != V4_STOPPED || x.start_at) { x.errors |= 1; continue; }
            if (a >> 31) {
                if (zone != V4_Z_REG) {
                    // ISA §5.6: a program is loaded with nothing on its way, not even a credit
                    for (size_t q = 0; m && q < way.size(); q++) if (flying[q] && (m->lotti[q].da == (int)f || m->lotti[q].a == (int)f)) complain("tables written with batch " + std::to_string(q) + " on its way");
                    x.image[a] = w;
                    continue;
                }
                const uint32_t r = a & 31;
                if (r == V4_R_ERRORS) { x.errors &= ~(uint32_t)w; continue; }
                if (r == V4_R_START) { start(f, (uint16_t)w); continue; }
                if (r == V4_R_NCOLLECT && w && x.left % 8 >= 1 && x.left % 8 <= 3) complain("the collection of FPGA " + std::to_string(f) + " starts during the loading");
                if (r == V4_R_VCPL && bad_loads) { bad_loads--; x.errors |= 1; }
                x.reg[r] = w;
                if (r == V4_R_J) x.j = (uint32_t)w;
                if (r != V4_R_J && r != V4_R_RUN && r != V4_R_N && r != V4_R_MASK && r != V4_R_HELD) x.image[a] = w;
                continue;
            }
            if (!m || core >= cores()) { complain("a word for core " + std::to_string(core)); continue; }
            Fpga &g = m->f[f];
            if (space == V4_SP_REG && at < g.V[core].size()) { g.V[core][at] = (uint16_t)w; g.C[core][at] = w >> 16 & 1; }
            else if (space == V4_SP_MEM && at < g.M[core].size()) g.M[core][at] = (uint16_t)w;
            else if (space == V4_SP_CTL && at >= V4_CTL_MAILBOX && at < V4_CTL_MAILBOX + g.K[core].size()) g.K[core][at - V4_CTL_MAILBOX] = (uint16_t)w;
            else if (space == V4_SP_PROG || (space == V4_SP_CTL && at < (core < (uint32_t)m->NC ? (uint32_t)V4_CTL_MAILBOX : V4_CTL_LANE_LENGTHS + V4_LANE_SLOTS))) x.image[a] = w;
            else complain("a word written where there is nothing: " + std::to_string(a));
        }
        return 0;
    }
    uint32_t cores() const { return (uint32_t)m->f[0].V.size(); }      // with the lane, which is the last one
    void start(uint32_t f, uint16_t run) {
        Chip &x = c[f];
        for (auto &w : wanted[f]) {
            auto y = x.image.find(w.first);
            if (y == x.image.end() || y->second != w.second) return complain("FPGA " + std::to_string(f) + " starts with a wrong word at address " + std::to_string(w.first));
        }
        if (!f) lengths.push_back((uint32_t)x.reg[V4_R_N]);
        if (x.errors) complain("a run on a machine with errors");
        x.next_run = run;
        x.start_at = time + 1 + upto(delay);
    }
    uint64_t read(uint32_t f, uint32_t a) {
        Chip &x = c[f];
        const uint32_t core = a >> 20 & 0x7ff, space = a >> 18 & 3, at = a & 0x3ffff, zone = a >> 28 & 7, r = a & 31;
        if (a >> 31) {
            if (zone == V4_Z_DEPARTURES) {
                for (size_t i = 0; m && i < way.size(); i++)
                    if (m->lotti[i].da == (int)f && (uint32_t)m->lotti[i].loc_da == (a & 0xfff) / 2) return (uint64_t)flying[i];
                return 0;
            }
            if (zone != V4_Z_REG) { complain("a table read"); return 0; }
            if (r >= V4_R_SIZES && r < V4_R_SIZES + 3) return sizes[r - V4_R_SIZES];
            if (r == V4_R_LANE) return lane;
            switch (r) {
            case V4_R_STATE: return (uint64_t)x.state;
            case V4_R_ERRORS: return x.errors;
            case V4_R_CYCLE: return x.segment;
            case V4_R_J: return x.j;
            default: return x.reg[r];
            }
        }
        if (x.state != V4_STOPPED || x.start_at) { x.errors |= 1; return rnd(); }
        if (space == V4_SP_CTL && at == V4_CTL_MEMORY) return sizes[0] >> 24 & 0xffff;
        if (!m || core >= cores()) { complain("a read of core " + std::to_string(core)); return 0; }
        Fpga &g = m->f[f];
        if (space == V4_SP_REG && at < g.V[core].size()) return g.V[core][at] | (uint64_t)g.C[core][at] << 16;
        if (space == V4_SP_MEM && at < g.M[core].size()) return g.M[core][at];
        if (space == V4_SP_CTL && at >= V4_CTL_MAILBOX && at < V4_CTL_MAILBOX + g.K[core].size()) return g.K[core][at - V4_CTL_MAILBOX];
        complain("a word read where there is nothing: " + std::to_string(a));
        return 0;
    }
};

// ---- the functions of the port
Machine *M(void *x) {
    Machine *m = (Machine *)x;
    m->calls++;
    m->pass((int)m->upto((uint32_t)m->pace + 1));
    return m;
}
int p_write(void *x, uint32_t f, uint32_t a, const uint64_t *d, uint32_t n, char *) { return M(x)->write(f, a, d, n); }
int p_read(void *x, uint32_t f, uint32_t a, uint64_t *d, uint32_t n, char *) {
    Machine *m = M(x);
    for (uint32_t i = 0; i < n; i++) d[i] = m->read(f, a + i);
    // an error that lights up after the state "stopped" has been read: whoever has read the errors before it does not know
    if (m->trouble == ERROR_AT_THE_END && a == V4_MACHINE(V4_Z_REG, V4_R_CYCLE) && m->c[f].state == V4_STOPPED && f == (uint32_t)m->countdown % m->fpgas) {
        m->fired = m->trouble;
        m->trouble = NONE;
        m->c[f].errors |= 1u << (1 + m->upto(7));
    }
    return 0;
}
int p_send(void *x, uint32_t f, const fnx_batch *b, int *gone, char *) {
    Machine *m = M(x);
    if (!(*gone = m->upto(8) != 0)) return 0;                   // now and then there is no room
    for (size_t i = 0; i < m->way.size(); i++) {
        const Lotto &y = m->m->lotti[i];
        if (y.da >= 0 || y.a != (int)f || y.loc_a != b->lot) continue;
        if (b->lines != (y.voci.size() + 31) / 32) m->complain("a batch with a wrong number of lines");
        for (size_t q = y.voci.size(); q < 32 * b->lines; q++) if (b->d[q]) m->complain("a word that belongs to nobody is not 0");
        m->leave((int)f);
        if (m->flying[i] >= m->m->Q) m->c[f].errors |= 1u << 7;
        m->depart((int)i, b->run, b->k, std::vector<uint16_t>(b->d, b->d + y.voci.size()));
        return 0;
    }
    m->complain("batch " + std::to_string(b->lot) + " sent to FPGA " + std::to_string(f));
    return 0;
}
int p_receive(void *x, uint32_t f, fnx_batch *b, int *got, char *) {
    Machine *m = M(x);
    std::vector<int> ready;
    *got = 0;
    for (size_t i = 0; i < m->way.size(); i++)
        if (m->m->lotti[i].a < 0 && m->m->lotti[i].da == (int)f && !m->way[i].empty() && m->way[i].front().at <= m->time) ready.push_back((int)i);
    if (ready.empty()) return 0;
    auto &q = m->way[ready[m->upto((uint32_t)ready.size())]];
    const Message &y = q.front();
    b->lot = y.lot;
    b->run = y.run;
    b->k = y.k;
    b->lines = (uint32_t)(y.d.size() + 31) / 32;
    for (auto &w : b->d) w = (uint16_t)m->rnd();                // the words after the last one are nobody's
    std::copy(y.d.begin(), y.d.end(), b->d);
    q.pop_front();
    *got = 1;
    return 0;
}
int p_give_back(void *x, uint32_t f, uint16_t lot, char *) {
    Machine *m = M(x);
    for (size_t i = 0; i < m->way.size(); i++)
        if (m->m->lotti[i].a < 0 && m->m->lotti[i].da == (int)f && m->m->lotti[i].loc_da == lot) {
            if ((int)m->back[i].size() + m->kept[i] + (int)m->way[i].size() >= m->flying[i] && !m->fired) m->complain("a credit too many for batch " + std::to_string(i));
            m->kept[i]++;
            return 0;
        }
    m->complain("a credit for batch " + std::to_string(lot) + " of FPGA " + std::to_string(f));
    return 0;
}
int p_take_credit(void *x, uint32_t f, uint16_t *lot, int *got, char *) {
    Machine *m = M(x);
    *got = 0;
    if (m->trouble == CREDIT_ELSEWHERE && --m->countdown <= 0)
        for (size_t i = 0; i < m->back.size(); i++)
            if (m->m->lotti[i].da < 0 && m->m->lotti[i].a != (int)f && m->flying[i]) {   // spent, and given back by an FPGA that has never had it
                m->fired = m->trouble;
                m->trouble = NONE;
                *lot = (uint16_t)i;
                return *got = 1, 0;
            }
    for (size_t i = 0; i < m->back.size(); i++)
        if (m->m->lotti[i].da < 0 && m->m->lotti[i].a == (int)f && !m->back[i].empty() && m->back[i].front().at <= m->time) {
            m->back[i].pop_front();
            m->flying[i]--;
            *lot = (uint16_t)i;                                 // the number of the host: that of the program
            return *got = 1, 0;
        }
    return 0;
}
int p_flush(void *x, char *) {
    Machine *m = M(x);
    if (m->m) for (int f = 0; f < m->m->F; f++) if (m->upto(4)) m->leave(f);     // now and then there is no room
    return 0;
}
int p_check(void *x, char *err) {
    if (M(x)->fired != -TRANSPORT) return 0;
    snprintf(err, FNX_TEXT, "the transport has an error");
    return FNXRT_EMACHINE;
}
int p_reset(void *x, char *) { Machine *m = M(x); m->fired = 0; m->trouble = NONE; m->reset(); return 0; }
uint64_t p_now(void *x) {
    Machine *m = (Machine *)x;
    if (m->nap && !m->upto(m->nap)) {                           // the process of the host sleeps: the machines go on until they have to wait for it
        m->pass(100);
        m->time += 40000;
        m->pass(1000);
    }
    return 100 * m->time;
}
void p_relax(void *x) { ((Machine *)x)->pass(1 + (int)((Machine *)x)->upto(40)); }
int p_rereads(void *x, uint64_t *n, char *) { *n = M(x)->rereads; return 0; }

}  // namespace

extern "C" {

Machine *model_new(uint32_t fpgas, const uint64_t *sizes, uint32_t seed, int delay, int pace, int hasty) {
    Machine *m = new Machine;
    m->fpgas = fpgas;
    std::copy(sizes, sizes + 3, m->sizes);
    m->rnd.seed(seed);
    m->delay = delay; m->pace = pace; m->hasty = hasty;
    m->c.resize(fpgas);
    m->slow.assign(fpgas, 1);
    m->c[0].state = V4_RUNNING;                                 // whoever used it before has left it running
    m->c[0].errors = 0x10;
    return m;
}
void model_free(Machine *m) { delete m; }
void model_port(Machine *m, fnx_port *p) {
    *p = {m, m->fpgas, p_write, p_read, p_send, p_receive, p_give_back, p_take_credit, p_flush, p_check, p_reset, p_now, p_relax, p_rereads};
}
// the program that the library will load: its model, the deadlines of its batches, the words of the Python loader
int model_program(Machine *m, const int64_t *block, long n, const int *deadline, const uint64_t *sizes) {
    try {
        for (int f = 0; f < (int)m->c.size(); f++)
            if (m->c[f].state != V4_STOPPED) { m->complain("another program, and FPGA " + std::to_string(f) + " is still running the one before"); return 1; }
        std::copy(sizes, sizes + 3, m->sizes);
        m->program(block, n);
        m->appointments(deadline);
        return 0;
    } catch (Errore &e) { m->complain(e.testo); }
    return 1;
}
void model_wanted(Machine *m, int f, const uint32_t *a, const uint64_t *d, long n) { for (long i = 0; i < n; i++) m->wanted[f][a[i]] = d[i]; }
void model_sizes(Machine *m, const uint64_t *sizes) { std::copy(sizes, sizes + 3, m->sizes); }
void model_lane(Machine *m, uint64_t register21) { m->lane = register21; }           // before model_program()
void model_trouble(Machine *m, int what, int countdown, int bad_loads) { m->trouble = what; m->countdown = countdown; m->fired = 0; m->bad_loads = bad_loads; }
int model_fired(Machine *m) { return m->fired; }
const char *model_wrong(Machine *m) { return m->wrong.c_str(); }
uint64_t model_calls(Machine *m) { return m->calls; }
int model_resets(Machine *m) { return m->resets; }
void model_print(Machine *m) {                                  // to look at a machine that does not move
    fprintf(stderr, "time %lu, Q %d\n", (unsigned long)m->time, m->m->Q);
    for (int f = 0; f < m->m->F; f++) {
        const Chip &x = m->c[f];
        fprintf(stderr, "FPGA %d: state %d j %u done %u segment %zu of %zu errors %x run %lu N %lu\n", f, x.state, x.j, x.done, x.segment, m->seg[f].size(), x.errors,
                (unsigned long)x.reg[V4_R_RUN], (unsigned long)x.reg[V4_R_N]);
        if (x.segment < m->seg[f].size()) {
            for (int i : m->seg[f][x.segment].needs) fprintf(stderr, "  needs %d", i);
            for (int i : m->seg[f][x.segment].begins) fprintf(stderr, "  begins %d", i);
        }
        fprintf(stderr, "\n");
    }
    for (size_t i = 0; i < m->way.size(); i++) {
        fprintf(stderr, "batch %zu type %d from %d to %d: flying %d, entered %u, credits %zu, on the way", i, m->m->lotti[i].tipo, m->m->lotti[i].da, m->m->lotti[i].a, m->flying[i],
                m->m->lotti[i].a >= 0 && !m->c[m->m->lotti[i].a].got.empty() ? m->c[m->m->lotti[i].a].got[i] : 0, m->back[i].size());
        for (auto &q : m->way[i]) fprintf(stderr, " (run %u k %u at %lu)", q.run, q.k, (unsigned long)q.at);
        fprintf(stderr, "\n");
    }
}
void model_pace(Machine *m, int delay, int pace, int hasty) {
    m->delay = delay; m->pace = pace; m->hasty = hasty;
    for (auto &x : m->slow) x = m->upto(3) ? 1 : 1u << m->upto(7);          // now and then one is left far behind
}
void model_nap(Machine *m, uint32_t one_in) { m->nap = one_in; }
long model_lengths(Machine *m, uint32_t *out, long most) {      // the N of the runs, and forgets them
    long n = 0;
    for (uint32_t x : m->lengths) if (n < most) out[n++] = x;
    m->lengths.clear();
    return n;
}
// Is a core the same as in the reference? The text says the first thing that is not. `x`: its registers {C, V}, its memory, its mailbox, one
// after the other (of the lane, which is the core after the last one, only the registers). Not the mailboxes of the inputs: those of a cycle that will not be may have entered
int model_core(void *reference, int f, int c, const uint64_t *x, char *text, size_t n) {
    Modello &b = *(Modello *)reference;
    if (c >= (int)b.f[f].V.size()) {                            // a lane that the program does not use: it stays as the loader leaves it
        for (int r = 0; r < RC; r++) if (x[r]) return snprintf(text, n, "FPGA %d, register %d of the lane that nobody uses: not 0", f, r), 0;
        return 1;
    }
    std::vector<bool> input(b.CP);
    for (auto &l : b.lotti) if (l.tipo == INGRESSO && l.a == f) for (auto &y : l.voci) for (auto &z : y.posti) if (z.first == c) input[z.second] = true;
    for (int r = 0; r < (int)b.f[f].V[c].size(); r++, x++)
        if (*x != ((uint64_t)b.f[f].C[c][r] << 16 | b.f[f].V[c][r]))
            return snprintf(text, n, "FPGA %d core %d register %d: %lx, not %x", f, c, r, (unsigned long)*x, b.f[f].C[c][r] << 16 | b.f[f].V[c][r]), 0;
    for (int q = 0; q < (int)b.f[f].M[c].size(); q++, x++) if (*x != b.f[f].M[c][q]) return snprintf(text, n, "FPGA %d core %d memory %d", f, c, q), 0;
    for (int q = 0; q < (int)b.f[f].K[c].size(); q++, x++) if (!input[q / 2] && *x != b.f[f].K[c][q]) return snprintf(text, n, "FPGA %d core %d mailbox %d.%d", f, c, q / 2, q & 1), 0;
    return 1;
}
int model_same(Machine *m, void *reference, char *text, size_t n) {
    Modello &a = *m->m, &b = *(Modello *)reference;
    for (int f = 0; f < a.F; f++) {
        if (m->c[f].j != b.j) return snprintf(text, n, "FPGA %d is at cycle %u, not %u", f, m->c[f].j, b.j), 0;
        for (size_t c = 0; c < a.f[f].V.size(); c++) {
            std::vector<uint64_t> x;
            for (size_t r = 0; r < a.f[f].V[c].size(); r++) x.push_back((uint64_t)a.f[f].C[c][r] << 16 | a.f[f].V[c][r]);
            x.insert(x.end(), a.f[f].M[c].begin(), a.f[f].M[c].end());
            x.insert(x.end(), a.f[f].K[c].begin(), a.f[f].K[c].end());
            if (!model_core(reference, f, (int)c, x.data(), text, n)) return 0;
        }
    }
    return 1;
}

}  // extern "C"
