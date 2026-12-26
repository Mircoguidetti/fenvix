// uvm-ring-sum/pk_attach.cpp made lighter: at a stop nothing is looked for by name. The names become numbers once, when the engine has answered HELLO (tables()), and the
// lists used at every stop keep their memory. Same questions byte for byte, same records, same checks in the same order, same messages.
// Names are still used for the texts, for errors() and for last_look(). sum_test.cpp and taps_test.cpp use names, line, status, status_at, agent, now_of and collect as they were.
// UVM's side of the link: at every stop reads the rings of pk_logic from the program of the engine (attach_engine.cpp), by name, and gives the records to
// uvm-packets/tb/pk_host.cpp, which does not change. It does the work of uvm-packets/tb/pk_taps.sv and, like it, only reads; what is sent back
// (stalls, delays, limit, draining, ack) is what pk_host.cpp gives. taps_test.cpp compares the two on random values of every register.
#include "link.h"
#include "ring_sum.h"
#include "svdpi.h"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <ctime>
#include <functional>
#include <map>
using namespace fnx_link;

extern "C" {                                        // pk_host.cpp
void pk_stop_begins(int cycle);
void pk_push_tile(int agent, int ring, const svBitVecVal *head);
void pk_push_word(int beat, long long data);
void pk_push_bus(int agent, int cycle, const svBitVecVal *head);
void pk_push_bank(int bank, int mask, long long data);
void pk_push_error(int agent, long long err, const svBitVecVal *text);
void pk_push_ring();
void pk_push_slots(int b, int last_slot);
int pk_pull(int *b, int *what, int *addr, long long *data);
int pk_limit();
svBit pk_draining();
}

namespace {
constexpr int RING = 16, SLOTS = 64, ROWS = 2048;   // sizes of pk_tile, pk_slave and pk_ram; checked against the engine
constexpr uint32_t RUN_MOST = 100000;               // more cycles than there can be between two stops (4,096 of stalls sent in advance)
uint64_t bits(const uint32_t *v, int lo, int n) {
    uint64_t r = 0;
    for (int i = 0; i < n;) {
        const int w = (lo + i) / 32, o = (lo + i) % 32, k = std::min(32 - o, n - i);
        r |= (uint64_t)((v[w] >> o) & (k == 32 ? 0xffffffffu : (1u << k) - 1)) << i;
        i += k;
    }
    return r;
}
struct Text {                                       // text_t of pk_types.sv: 316 bits, first field at the top
    svBitVecVal v[10] = {};
    int at = 316;
    void put(uint64_t x, int n) { for (int i = n - 1; i >= 0; i--) { at--; v[at / 32] |= (uint32_t)(x >> i & 1) << at % 32; } }
};
struct Name { std::string what, name; int width, depth; };
long long clock_of(clockid_t c) { timespec t; clock_gettime(c, &t); return t.tv_sec * 1000000000LL + t.tv_nsec; }

enum Why { FULL, TABLE, ERROR, MMIO, STUB, DRAINED, STALLS, LIMIT, FORCED, WHYS };
const char *WHY[WHYS] = {"ring_full", "table_nearly_full", "error", "mmio", "stub_done", "drained", "stalls_over", "cycle_limit", "asked_with_STOP_EVERY"};

struct Attach {
    std::function<Message(Message &)> ask;          // the engine, or taps_test.cpp
    std::vector<Name> names;
    std::map<std::string, uint32_t> line;
    std::vector<size_t> status_at;                  // place of each status register in the answer to RUN, by line
    int agents = 0, tiles = 0;
    std::vector<uint32_t> inputs;                   // reset, agents, limit, draining, max_open, window, fault
    bool faulty = false, checks = true, sums = true, ring_sums = true;
    std::vector<uint32_t> image;                    // the first writes: the program
    std::vector<uint32_t> status;
    Message order;                                  // the question RUN; it keeps its memory
    struct Agent { uint64_t sum[2] = {0, 0}; uint32_t seen[2] = {0, 0}, last[2] = {0, 0}, free_to = 0, last_request = 0; bool lost_places = false, out_of_step = false, no_place = false, mixed = false; };
    std::vector<Agent> agent;
    uint32_t cycle = 0, before = 0;
    // What collect() and run() need of each agent, by number. Built by tables(); collect() always reads the values from `status`.
    struct Reg { uint32_t at = 0; uint64_t mask = 0; };     // a status register of up to 64 bits: its place in `status`
    struct Places {
        std::string base;
        Reg err, requests, longest, windows;
        Reg ep, ap, dp, d_valid, o_v, mixed;                // a bus
        Reg wp[2], gives, upgrades, open[4];                // a core: ring C, ring D
        Reg sum[2];
        uint32_t event_q = 0, head[2] = {0, 0}, data[2] = {0, 0}, bank[8] = {};     // lines of memories
    };
    std::vector<Places> places;
    uint32_t delay_line[2] = {0, 0}, ready_line[2] = {0, 0};
    Reg r_now, r_done, r_code, r_was_done, r_mmio;
    bool was_done = false;
    uint64_t why[WHYS] = {}, trips = 0, stops = 0, stop_trips[4] = {}, up = 0, down = 0, worst_up = 0, all_rings = 0, summed = 0, compared = 0;     // records in the sums, sums compared
    long every = 0;                                 // > 0: stops also after this many cycles; < 0: after a number drawn from 1 to that
    uint64_t dice = 2463534242;
    uint32_t limit = 0;
    Why at_limit = STALLS;

    uint32_t add(const std::string &what, const std::string &name, int width, int depth = 0) {
        names.push_back({what, name, width, depth});
        return line[name] = (uint32_t)names.size() - 1;
    }
    void name_all() {
        add("stop", "stop_next", 1); add("pulse", "ack", 1);
        add("input", "reset", 1); add("input", "agents", 8); add("input", "limit", 32); add("input", "draining", 1); add("input", "max_open", 32); add("input", "window", 32);
        if (faulty) add("input", "fault", 3);
        const std::string u = "u_logic/";
        for (auto &x : std::vector<std::pair<const char *, int>>{{"now", 32}, {"stub_done", 1}, {"stub_code", 32}, {"was_done", 1}, {"took_mmio", 1}}) add("status", u + x.first, x.second);
        for (int a = 0; a < 2; a++) {
            const std::string b = u + (a ? "u_mmio/" : "u_mem/");
            const char *s = a < agents ? "status" : "register";
            for (auto &x : std::vector<std::pair<const char *, int>>{{"ep", 7}, {"ap", 7}, {"dp", 7}, {"d_valid", 1}, {"err", 12}, {"o_v", 16}, {"u_watch/requests", 32}}) add(s, b + x.first, x.second);
            if (a) for (const char *x : {"u_watch/longest", "u_watch/windows", "u_watch/from", "row_q"}) add("removed", b + x, 0);
            else { add(s, b + "u_watch/longest", 32); add(s, b + "u_watch/windows", 16); add("register", b + "u_watch/from", 32); }
            for (auto &x : std::vector<std::pair<const char *, int>>{{"x_addr", 32}, {"x_size", 3}, {"x_src", 4}, {"x_op", 3}, {"x_mask", 8}, {"u_watch/started", 1}}) add("register", b + x.first, x.second);
            for (int i = 0; i < 16; i++) for (const char *x : {".addr", ".since"}) add("register", b + "g_open_" + std::to_string(i) + x, 32);
            if (ring_sums && a < agents) { add("status", b + "e_sum/sum", 64); add("status", b + "mixed", 1); }
            add("memory", b + "event_q", 38, SLOTS); add("memory", b + "head", 88, SLOTS); add("memory", b + "delay", 16, SLOTS); add("memory", b + "ready_bits", 64, SLOTS);
            for (int i = 0; i < 8; i++) add("memory", b + "b" + std::to_string(i) + "/words", 72, SLOTS);
            if (!a) for (int i = 0; i < 8; i++) add("memory", b + "b" + std::to_string(i) + "/u_ram/ram", 64, ROWS);
        }
        for (int k = 0; k < tiles; k++) {
            const std::string t = u + "t" + std::to_string(k) + "/";
            for (auto &x : std::vector<std::pair<const char *, int>>{{"c_wp", 5}, {"d_wp", 5}, {"err", 40}, {"oa_v", 4}, {"ob_v", 8}, {"oc_v", 4}, {"od_v", 8}, {"u_watch/requests", 32},
                     {"u_watch/longest", 32}, {"upgrades", 32}, {"gives", 32}, {"u_watch/windows", 16}}) add("status", t + x.first, x.second);
            for (auto &x : std::vector<std::pair<const char *, int>>{{"x_a_addr", 32}, {"x_a_size", 4}, {"x_a_src", 2}, {"x_a_param", 3}, {"x_b_addr", 32}, {"x_b_size", 4}, {"x_b_op", 3},
                     {"x_b_param", 2}, {"x_c_addr", 32}, {"x_c_size", 4}, {"x_c_op", 3}, {"x_c_param", 3}, {"x_c_src", 2}, {"x_d_op", 3}, {"x_d_src", 2}, {"x_d_param", 2}, {"x_d_sink", 3},
                     {"x_e_sink", 3}, {"c_addr", 32}, {"d_req", 42}, {"u_watch/from", 32}, {"u_watch/started", 1}}) add("register", t + x.first, x.second);
            for (int i = 0; i < 4; i++) for (auto &x : std::vector<std::pair<const char *, int>>{{".req", 42}, {".a_since", 32}, {".addr", 32}, {".c_since", 32}})
                add("register", t + "g_ac_" + std::to_string(i) + x.first, x.second);
            for (int i = 0; i < 8; i++) for (const char *g : {"g_b_", "g_d_"}) for (const char *x : {".addr", ".since"}) add("register", t + g + std::to_string(i) + x, 32);
            if (ring_sums && k + 2 < agents) { add("status", t + "c_sum/sum", 64); add("status", t + "d_sum/sum", 64); }
            add("memory", t + "c_head", 83, RING); add("memory", t + "d_head", 83, RING); add("memory", t + "c_data", 64, 8 * RING); add("memory", t + "d_data", 64, 8 * RING);
        }
    }
    void hello() {
        std::string t;
        for (auto &n : names) t += n.what + " " + n.name + "\n";
        Message q;
        q.head.kind = HELLO;
        q.words.assign((t.size() + 4) / 4, 0);      // at least one 0 at the end
        memcpy(q.words.data(), t.data(), t.size());
        const Message a = ask(q);
        if (a.words.size() != 2 * names.size()) throw Broken{"HELLO: " + std::to_string(a.words.size() / 2) + " names instead of " + std::to_string(names.size())};
        size_t at = 1;
        status_at.assign(names.size(), 0);
        for (size_t i = 0; i < names.size(); i++) {
            const Name &n = names[i];
            if (n.what != "removed" && (a.words[2 * i] != (uint32_t)n.width || a.words[2 * i + 1] != (uint32_t)n.depth))
                throw Broken{n.name + ": in the engine " + (a.words[2 * i] ? std::to_string(a.words[2 * i]) + " bits, depth " + std::to_string(a.words[2 * i + 1]) : "missing")};
            if (n.what == "status") { status_at[i] = at; at += (size_t)(n.width + 31) / 32; }
        }
        status.assign(at, 0);
        tables();
    }
    Reg reg(const std::string &n) const {
        const uint32_t l = line.at(n);
        if (names[l].what != "status" || names[l].width > 64) throw Broken{n + ": not a status register"};
        return {(uint32_t)status_at[l], names[l].width == 64 ? ~0ull : (1ull << names[l].width) - 1};
    }
    void tables() {
        const std::string u = "u_logic/";
        r_now = reg(u + "now"); r_done = reg(u + "stub_done"); r_code = reg(u + "stub_code"); r_was_done = reg(u + "was_done"); r_mmio = reg(u + "took_mmio");
        for (int b = 0; b < 2; b++) { delay_line[b] = line.at(u + (b ? "u_mmio/" : "u_mem/") + "delay"); ready_line[b] = line.at(u + (b ? "u_mmio/" : "u_mem/") + "ready_bits"); }
        places.assign((size_t)agents, {});
        for (int a = 0; a < agents; a++) {
            Places &p = places[(size_t)a];
            const std::string b = p.base = u + (a == 0 ? "u_mem/" : a == 1 ? "u_mmio/" : "t" + std::to_string(a - 2) + "/");
            p.err = reg(b + "err"); p.requests = reg(b + "u_watch/requests");
            if (a != 1) { p.longest = reg(b + "u_watch/longest"); p.windows = reg(b + "u_watch/windows"); }     // in mmio the converter took them as 0: mask 0
            if (a < 2) {
                p.ep = reg(b + "ep"); p.ap = reg(b + "ap"); p.dp = reg(b + "dp"); p.d_valid = reg(b + "d_valid"); p.o_v = reg(b + "o_v");
                if (ring_sums) { p.mixed = reg(b + "mixed"); p.sum[0] = reg(b + "e_sum/sum"); }
                p.event_q = line.at(b + "event_q"); p.head[0] = line.at(b + "head");
                for (int k = 0; k < 8; k++) p.bank[k] = line.at(b + "b" + std::to_string(k) + "/words");
            } else {
                p.gives = reg(b + "gives"); p.upgrades = reg(b + "upgrades");
                for (int i = 0; i < 4; i++) p.open[i] = reg(b + (const char *[]){"oa_v", "ob_v", "oc_v", "od_v"}[i]);
                for (int r = 0; r < 2; r++) {
                    const std::string x = b + (r ? "d_" : "c_");
                    p.wp[r] = reg(x + "wp"); p.head[r] = line.at(x + "head"); p.data[r] = line.at(x + "data");
                    if (ring_sums) p.sum[r] = reg(x + "sum/sum");
                }
            }
        }
    }
    uint64_t now_of(const Reg &r) const { return (status[r.at] | (r.mask >> 32 ? (uint64_t)status[r.at + 1] << 32 : 0)) & r.mask; }
    uint64_t now_of(const std::string &n) const { const uint32_t l = line.at(n); return bits(&status[status_at[l]], 0, names[l].width); }

    void run(uint32_t cycles, bool stop, bool ack) {
        Message &q = order;
        q.head = {};
        q.head.kind = RUN;
        q.words.assign({cycles, stop, ack, 0});
        q.words.insert(q.words.end(), inputs.begin(), inputs.end());
        q.words.insert(q.words.end(), image.begin(), image.end());
        size_t writes = image.size() / 4;
        image.clear();
        int b, what, addr;
        long long data;
        while (pk_pull(&b, &what, &addr, &data)) {
            const uint32_t l = (what ? delay_line : ready_line)[b ? 1 : 0];
            q.words.insert(q.words.end(), {l, (uint32_t)(SLOTS - 1 - addr), what ? (uint32_t)data & 0xffff : (uint32_t)data, what ? 0 : (uint32_t)((uint64_t)data >> 32)});
            writes++;
        }
        q.words[3] = (uint32_t)writes;
        Message a = ask(q);
        if (a.words.size() != status.size()) throw Broken{"status of the wrong length"};
        status = std::move(a.words);
        if (stop && !status[0]) throw Broken{"no stop in " + std::to_string(cycles) + " cycles"};
        if (now_of(r_now) != a.head.cycles + 1) throw Broken{"the cycle of the logic is not the one of the engine"};
    }

    // ---- a list of things to read in one question. want() says where the value will be in the answer
    struct List {
        Message m;                                  // the question, line and place of each thing
        size_t size = 0;                            // words of the answer
        std::vector<uint32_t> v;
        void clear() { m.words.clear(); size = 0; }
    };
    size_t want(List &q, uint32_t l, int place = 0) const {
        const Name &n = names[l];
        const uint32_t x[2] = {l, n.depth ? (uint32_t)(n.depth - 1 - place) : 0};   // arrays declared [N]: the other way round
        q.m.words.insert(q.m.words.end(), x, x + 2);
        const size_t at = q.size;
        q.size += (size_t)(n.width + 31) / 32;
        return at;
    }
    size_t want(List &q, const std::string &n) const { return want(q, line.at(n)); }
    void read(List &q) {
        if (q.m.words.empty()) return;
        q.m.head = {};
        q.m.head.kind = READ;
        Message a = ask(q.m);
        if (a.words.size() != q.size) throw Broken{"READ of the wrong length"};
        q.v = std::move(a.words);
    }
    const uint32_t *at(const List &q, size_t place) const { return &q.v[place]; }
    uint32_t got(const List &q, const std::string &n) const {                       // a register of 32 bits or less, by name
        const uint32_t l = line.at(n);
        size_t at = 0;
        for (size_t i = 0; i < q.m.words.size(); i += 2) { if (q.m.words[i] == l) return q.v[at]; at += (size_t)(names[q.m.words[i]].width + 31) / 32; }
        throw Broken{n + " was not asked"};
    }
    // Second defence, without any sum. Every record belongs to a cycle after the last stop, up to this one, later than the record before it.
    void in_time(uint32_t c, uint32_t &last, const std::string &base, const char *ring) const {
        if (checks && (c <= before || c > cycle || c <= last))
            throw Broken{base + ring + ": a record of cycle " + std::to_string(c) + " between the stops at " + std::to_string(before) + " and " + std::to_string(cycle) + ", after one of cycle " + std::to_string(last)};
        last = c;
    }

    void give_up(Agent &g, const std::string &who) const {
        if (!g.lost_places) printf("RINGS %s not checked any more from cycle %u: the chip made a request cover another one that was still to be read\n", who.c_str(), cycle);
        g.lost_places = true;
    }

    // Third defence: the sum that the logic kept while it wrote the ring. It comes with the pointers, so it belongs to this same stop; it is compared even if nothing is new.
    void same_sums() {
        for (int a = 0; a < agents; a++) for (int r = 0; r < (a < 2 ? 1 : 2); r++) {
            Agent &g = agent[a];
            if (g.lost_places) continue;
            compared++;
            if (now_of(places[a].sum[r]) == g.sum[r]) continue;
            if (g.mixed) give_up(g, places[a].base);
            else throw Broken{places[a].base + (a < 2 ? "event" : r ? "D" : "C") + ": the records read up to cycle " + std::to_string(cycle) + " do not have the sum of the ring"};
        }
    }

    struct Tile { int k, ring; uint32_t slot; size_t head, data; };
    struct Bus { int a; uint32_t index; size_t event, head, bank; };
    std::vector<Tile> tr;                           // the records of this stop; like the two lists, they keep their memory from a stop to the next
    std::vector<Bus> br;
    std::vector<size_t> moved;
    List rings, extra;
    void collect(int *open_n, svLogicVecVal *stats) {
        List &q = rings;
        q.clear(); extra.clear(); tr.clear(); br.clear();
        bool error = false, open = false, full = false, table = false;
        for (int a = 0; a < agents; a++) {
            const Places &p = places[a];
            Agent &g = agent[a];
            const uint64_t err = now_of(p.err);
            error |= err != 0;
            if (a < 2) {
                // mixed (pk_slave.sv): since the last stop a place was written again before it was read, and that is the chip's fault. If the sum of this stop is not equal it is said, and
                // that bus is not checked any more. In every other case a sum that is not equal is the link's fault.
                g.mixed = ring_sums && now_of(p.mixed);
                g.out_of_step |= (err & 0x980) != 0;        // after errors 7, 8 and 11 requests and answers may not be in order any more: only the sum says if they are right
                g.no_place |= (err & 0x800) != 0;
                const uint32_t n = ((uint32_t)now_of(p.ep) - g.seen[0]) & (2 * SLOTS - 1);
                const uint32_t done_to = ((uint32_t)now_of(p.dp) - (uint32_t)now_of(p.d_valid)) & (2 * SLOTS - 1);
                for (uint32_t i = 0; i < n; i++) {
                    Bus x{a, g.seen[0] + i, 0, 0, 0};
                    const int s = (int)(x.index % SLOTS);   // answers go in order, so the slot is almost always this one
                    x.event = want(q, p.event_q, s); x.head = want(q, p.head[0], s); x.bank = want(q, p.bank[0], s);
                    for (int k = 1; k < 8; k++) want(q, p.bank[k], s);
                    br.push_back(x);
                }
                g.seen[0] += n;
                if ((((uint32_t)now_of(p.ap) - g.free_to) & (2 * SLOTS - 1)) >= SLOTS - 2 && done_to != g.free_to) table = true;
                g.free_to = done_to;
                open_n[a] = __builtin_popcountll(now_of(p.o_v));
            } else {
                for (int r = 0; r < 2; r++) {
                    const uint32_t n = ((uint32_t)now_of(p.wp[r]) - g.seen[r]) & (2 * RING - 1);
                    for (uint32_t i = 0; i < n; i++) {
                        Tile x{a, r, (g.seen[r] + i) % RING, 0, 0};
                        x.head = want(q, p.head[r], (int)x.slot);
                        x.data = q.size;                    // 8 words of 64 bits, one after the other
                        for (int j = 0; j < 8; j++) want(q, p.data[r], (int)x.slot * 8 + j);
                        tr.push_back(x);
                    }
                    g.seen[r] += n;
                    if (n >= RING - 1) full = true;
                }
                open_n[a] = 0;
                for (const Reg &t : p.open) open_n[a] += __builtin_popcountll(now_of(t));
            }
            open |= open_n[a] != 0;
            svLogicVecVal *s = stats + 5 * a;               // stats_t: requests, longest, upgrades, gives, windows (16 bits). What an agent does not have is 0 (mask 0)
            const uint32_t w = (uint32_t)now_of(p.windows), f[4] = {(uint32_t)now_of(p.gives), (uint32_t)now_of(p.upgrades), (uint32_t)now_of(p.longest), (uint32_t)now_of(p.requests)};
            const uint32_t v[5] = {w | f[0] << 16, f[0] >> 16 | f[1] << 16, f[1] >> 16 | f[2] << 16, f[2] >> 16 | f[3] << 16, f[3] >> 16};
            for (int i = 0; i < 5; i++) { s[i].aval = v[i]; s[i].bval = 0; }
        }
        reasons(full, table, error, open);
        read(q);

        // records of the cores
        int ring_now = -1;
        for (auto &x : tr) {
            if (ring_now != 2 * x.k + x.ring) { pk_push_ring(); ring_now = 2 * x.k + x.ring; }
            const uint32_t *h = at(q, x.head);
            in_time((uint32_t)bits(h, 50, 32), agent[x.k].last[x.ring], places[x.k].base, x.ring ? "D" : "C");
            pk_push_tile(x.k, x.ring, h);
            if (ring_sums) { uint64_t &s = agent[x.k].sum[x.ring]; s = ring_sum::tile_record(s, h, at(q, x.data)); summed++; }
            if (bits(h, 49, 1)) for (int j = 0; j < 8; j++) if (h[1] >> (9 + j) & 1) pk_push_word(j, (long long)ring_sum::two(at(q, x.data + 2 * (size_t)j)));
        }
        // More answers than places since the last stop: the first events are covered. It happens only when 128 requests have been without an answer (each after the first 63 is an error 11 and
        // a stop) and the logic, that counts them up to 127, has taken the full table for an empty one. The ring itself says it: every place holds an event of after the last stop. The
        // pointers alone are not believed: with fewer than 64 answers in the stop some event is old, and wrong or old pointers are a fault of the link. With exactly 64 a pointer that is
        // too high is still taken for the chip's fault: it takes 128 requests without an answer and a fault of the link at that very stop.
        for (int a = 0; a < std::min(agents, 2); a++) {
            uint32_t n = 0;
            bool fresh = true;
            for (auto &x : br) if (x.a == a) { const uint32_t c = (uint32_t)bits(at(q, x.event), 6, 32); n++; fresh &= c > before && c <= cycle; }
            if (n > SLOTS && fresh && agent[a].no_place) give_up(agent[a], places[a].base);
        }
        // records of the buses: first the ones whose slot was not the expected one
        moved.assign(br.size(), 0);
        for (size_t i = 0; i < br.size(); i++) {
            const int s = (int)bits(at(q, br[i].event), 0, 6);
            if (s == (int)(br[i].index % SLOTS)) continue;
            moved[i] = want(extra, places[br[i].a].head[0], s) + 1;
            for (int k = 0; k < 8; k++) want(extra, places[br[i].a].bank[k], s);
        }
        read(extra);
        ring_now = -1;
        for (size_t i = 0; i < br.size(); i++) {
            const Bus &x = br[i];
            if (ring_now != x.a) { pk_push_ring(); ring_now = x.a; }
            const uint32_t *h = moved[i] ? at(extra, moved[i] - 1) : at(q, x.head), *banks = moved[i] ? h + 3 : at(q, x.bank);     // banks of 3 words each, one after the other
            const uint32_t event = (uint32_t)bits(at(q, x.event), 6, 32), request = (uint32_t)bits(h, 56, 32);
            Agent &g = agent[x.a];
            if (!g.lost_places) in_time(event, g.last[0], places[x.a].base, "event");
            if (checks && !g.out_of_step && (request > event || (!moved[i] && request <= g.last_request)))
                throw Broken{places[x.a].base + ": a request of cycle " + std::to_string(request) + " answered at " + std::to_string(event) + ", after one of cycle " + std::to_string(g.last_request)};
            if (!moved[i]) g.last_request = request;
            pk_push_bus(x.a, (int)event, h);
            if (ring_sums) { g.sum[0] = ring_sum::bus_record(g.sum[0], at(q, x.event), h, banks); summed++; }
            for (int k = 0; k < 8; k++) if (bits(h, 45 + k, 1)) {
                const uint32_t *w = banks + 3 * k;
                pk_push_bank(k, (int)(w[2] & 255), (long long)ring_sum::two(w));
            }
        }
        if (ring_sums) same_sums();
        for (int a = 0; a < std::min(agents, 2); a++) pk_push_slots(a, (int)agent[a].free_to);
        if (error) errors();
    }
    void reasons(bool full, bool table, bool error, bool open) {
        const bool done = now_of(r_done), over = cycle >= limit, r[WHYS] = {full, table, error, now_of(r_mmio) != 0, done && !now_of(r_was_done),
            inputs[3] && !open, over && at_limit == STALLS, over && at_limit == LIMIT, over && at_limit == FORCED};
        bool any = false;
        for (int i = 0; i < WHYS; i++) { why[i] += r[i]; any |= r[i]; }
        if (checks && !any) throw Broken{"stopped at cycle " + std::to_string(cycle) + " for no reason"};
    }
    void errors() {     // only now the fields of the messages, and the tables if a request is too old
        List q;
        for (int a = 0; a < agents; a++) {
            const std::string &b = places[a].base;
            const uint64_t e = now_of(b + "err");
            if (!e) continue;
            for (auto &n : names) if (n.what == "register" && !n.name.compare(0, b.size(), b)) {
                const std::string x = n.name.substr(b.size());
                if (x.compare(0, 2, "g_") || (a < 2 ? e >> 10 & 1 : e >> 35 & 15)) want(q, n.name);
            }
        }
        read(q);
        const uint32_t max_open = inputs[4];
        auto old = [&](uint32_t since) { return cycle - since > max_open; };
        for (int a = 0; a < agents; a++) {
            const std::string &b = places[a].base;
            const uint64_t e = now_of(b + "err");
            if (!e) continue;
            auto r = [&](const std::string &n) { return got(q, b + n); };
            auto g = [&](const char *x, int i, const char *y) { return got(q, b + x + std::to_string(i) + y); };
            uint32_t channel = 0, address = 0, since = 0;
            auto name = [&](uint32_t c, uint32_t x, uint32_t s) { channel = c; address = x; since = s; };
            Text t;
            if (a < 2) {
                t.put(r("x_addr"), 32); t.put(r("x_size"), 4); t.put(r("x_src"), 4); t.put(0, 3); t.put(r("x_op"), 3); t.put(r("x_mask"), 8);
                t.put(0, 41 + 44 + 64); t.put(0, 13);
                if (e >> 10 & 1) for (int i = 15; i >= 0; i--) if (now_of(b + "o_v") >> i & 1 && old(g("g_open_", i, ".since"))) name(1, g("g_open_", i, ".addr"), g("g_open_", i, ".since"));
                t.put(a ? 0 : r("u_watch/from"), 32);
            } else {
                t.put(r("x_a_addr"), 32); t.put(r("x_a_size"), 4); t.put(r("x_a_src"), 4); t.put(r("x_a_param"), 3); t.put(0, 3); t.put(0, 8);
                t.put(r("x_b_addr"), 32); t.put(r("x_b_size"), 4); t.put(r("x_b_op"), 3); t.put(r("x_b_param"), 2);
                t.put(r("x_c_addr"), 32); t.put(r("x_c_size"), 4); t.put(r("x_c_op"), 3); t.put(r("x_c_param"), 3); t.put(r("x_c_src"), 2);
                t.put(r("c_addr"), 32); t.put(r("d_req"), 32);
                t.put(r("x_d_op"), 3); t.put(r("x_d_sink"), 3); t.put(r("x_e_sink"), 3); t.put(r("x_d_src"), 2); t.put(r("x_d_param"), 2);
                // the request that today's bench would name (pk_taps.sv)
                if (e >> 35 & 1) { for (int i = 3; i >= 0; i--) if (now_of(b + "oa_v") >> i & 1 && old(g("g_ac_", i, ".a_since"))) name(1, g("g_ac_", i, ".req"), g("g_ac_", i, ".a_since")); }
                else if (e >> 36 & 1) { for (int i = 3; i >= 0; i--) if (now_of(b + "oc_v") >> i & 1 && old(g("g_ac_", i, ".c_since"))) name(3, g("g_ac_", i, ".addr"), g("g_ac_", i, ".c_since")); }
                else if (e >> 37 & 1) {
                    for (int i = 0; i < 8; i++) if (now_of(b + "ob_v") >> i & 1 && old(g("g_b_", i, ".since")) && (!channel || g("g_b_", i, ".addr") < address)) name(2, g("g_b_", i, ".addr"), g("g_b_", i, ".since"));
                } else if (e >> 38 & 1) for (int i = 7; i >= 0; i--) if (now_of(b + "od_v") >> i & 1 && old(g("g_d_", i, ".since"))) name(4, g("g_d_", i, ".addr"), g("g_d_", i, ".since"));
                t.put(r("u_watch/from"), 32);
            }
            t.put(address, 32); t.put(since, 32); t.put(r("u_watch/started"), 1); t.put(channel, 3);
            pk_push_error(a, (long long)e, t.v);
        }
    }

    // ---- one stop: what UVM decided goes down, the chip runs, the records come up
    void stop(int *at_cycle, int *stub_done, int *stub_code, int *open_n, svLogicVecVal *stats) {
        const uint64_t up0 = up, trips0 = trips;
        limit = (uint32_t)pk_limit();
        at_limit = (limit + 2) % 64 ? LIMIT : STALLS;       // the end of the stalls is always at 64 n - 2; the test gives up elsewhere
        if (every) {
            dice ^= dice << 13; dice ^= dice >> 7; dice ^= dice << 17;
            const uint32_t sooner = cycle + (every > 0 ? (uint32_t)every : 1 + (uint32_t)(dice % (uint64_t)-every));
            if (sooner < limit) { limit = sooner; at_limit = FORCED; }
        }
        inputs[2] = limit; inputs[3] = pk_draining();
        const bool first = stops == 0;
        run(RUN_MOST, true, !first);
        before = cycle; cycle = (uint32_t)now_of(r_now) - 1;
        stops++;
        pk_stop_begins((int)cycle);
        *at_cycle = (int)cycle; *stub_done = (int)now_of(r_done); *stub_code = (int)now_of(r_code);
        collect(open_n, stats);
        worst_up = std::max(worst_up, up - up0);
        stop_trips[std::min<uint64_t>(trips - trips0, 4) - 1]++;
        all_rings += 4 * status.size() + (uint64_t)std::min(agents, 2) * SLOTS * 4 * (2 + 3 + 8 * 3) + (uint64_t)std::max(agents - 2, 0) * 2 * RING * 4 * (3 + 8 * 2);
    }
    // The run is over and the chip is still. A ring pointer that arrived too low is seen at the next stop, when its records come late; after the last stop there is
    // none, so the pointers are read again.
    void last_look() {
        List q;
        for (int a = 0; a < agents; a++) {
            const std::string b = std::string("u_logic/") + (a == 0 ? "u_mem/" : a == 1 ? "u_mmio/" : "t" + std::to_string(a - 2) + "/");
            if (a < 2) want(q, b + "ep"); else { want(q, b + "c_wp"); want(q, b + "d_wp"); }
        }
        read(q);
        size_t i = 0;
        for (int a = 0; a < agents; a++) for (int r = 0; r < (a < 2 ? 1 : 2); r++, i++)
            if ((q.v[i] ^ agent[a].seen[r]) & (a < 2 ? 2 * SLOTS - 1 : 2 * RING - 1)) throw Broken{names[q.m.words[2 * i]].name + ": records not read at the last stop"};
    }
    void start(int n_agents, int n_tiles, uint32_t max_open, uint32_t window, int fault) {
        agents = n_agents; tiles = n_tiles; faulty = fault >= 0;
        if (agents < 1 || agents > tiles + 2) throw Broken{"agents: " + std::to_string(agents)};
        agent.assign((size_t)agents, {});
        for (int a = 0; a < agents; a++) for (int r = 0; r < 2; r++) agent[(size_t)a].sum[r] = ring_sum::start(a, r);
        inputs = {1, (uint32_t)agents, 0, 0, max_open, window};
        if (faulty) inputs.push_back((uint32_t)fault);
        name_all();
        hello();
    }
} A;

Socket g_socket;
uint32_t g_number = 0;
uint64_t g_cycles = 0;
long long g_work = 0, g_received = 0, g_cpu = 0, g_worst = 0, g_trip = 0;
std::string g_error;
bool g_open = false;

// (a): from an answer received to the next question ready to go. (d): processor time of the whole program from the end of the reset on.
Message over_socket(Message &q) {
    q.head.number = ++g_number; q.head.cycles = g_cycles;
    long long t = clock_of(CLOCK_MONOTONIC);
    if (g_received) { g_work += t - g_received; g_trip += t - g_received; }
    if (q.head.kind == RUN) { g_worst = std::max(g_worst, g_trip); g_trip = 0; }
    g_socket.give(q);
    Message a;
    if (!g_socket.take(a)) throw Broken{"the engine closed"};
    t = clock_of(CLOCK_MONOTONIC);
    if (A.sums && a.head.sum != sum_of(a.head, a.words)) throw Broken{"sum of an answer"};
    if (a.head.number != g_number || a.head.kind != q.head.kind) throw Broken{"answer " + std::to_string(a.head.number) + " to question " + std::to_string(g_number)};
    if (q.head.kind == RUN ? a.head.cycles <= g_cycles : a.head.cycles != g_cycles) throw Broken{"answer of another cycle"};
    g_cycles = a.head.cycles;
    A.trips++; A.up += sizeof a.head + 4 * a.words.size(); A.down += sizeof q.head + 4 * q.words.size();
    if (A.stops || q.head.kind == RUN) g_received = t;
    return a;
}
template <class F> int guarded(F f) {
    try { f(); return 1; } catch (Broken &x) { g_error = x.text; } catch (std::exception &x) { g_error = x.what(); }
    g_open = false;
    return 0;
}
}  // namespace

#ifndef TAPS_TEST
extern "C" {
const char *attach_error() { return g_error.c_str(); }
void attach_quit(int code) { fflush(nullptr); _exit(code); }
// sums 0: the sums of the messages are not looked at, to prove the other defences; ring_sums 0: the sums of the rings are not even read
int attach_open(const char *path, int agents, int tiles, int max_open, int window, int fault, int every, int sums, int ring_sums, int wait_ms) {
    return guarded([&] {
        const auto a = address(path);
        g_socket.wait_ms = wait_ms;
        g_socket.fd = socket(AF_UNIX, SOCK_STREAM, 0);
        const auto end = std::chrono::steady_clock::now() + std::chrono::milliseconds(wait_ms);
        while (connect(g_socket.fd, (const sockaddr *)&a, sizeof a)) {       // the engine may still be loading its program
            if (std::chrono::steady_clock::now() > end) throw Broken{"no engine at " + std::string(path)};
            usleep(20000);
        }
        A.ask = over_socket; A.every = every; A.sums = sums; A.ring_sums = ring_sums;
        g_open = true;
        A.start(agents, tiles, (uint32_t)max_open, (uint32_t)window, fault);
    });
}
void attach_word(int address, long long data) {     // 64-bit word of the memory, before attach_reset
    if (!g_open) return;
    A.image.insert(A.image.end(), {A.line.at("u_logic/u_mem/b" + std::to_string(address & 7) + "/u_ram/ram"), (uint32_t)(ROWS - 1 - (address >> 3)), (uint32_t)data, (uint32_t)((uint64_t)data >> 32)});
}
int attach_reset(int cycles) {
    return g_open && guarded([&] {
        A.inputs[2] = (uint32_t)pk_limit();
        A.run((uint32_t)cycles, false, false);
        A.cycle = (uint32_t)A.now_of(A.r_now) - 1;
        A.inputs[0] = 0;
        g_work = g_trip = 0; g_cpu = clock_of(CLOCK_PROCESS_CPUTIME_ID);
    });
}
int attach_stop(int *cycle, int *stub_done, int *stub_code, int *open_n, svLogicVecVal *stats) {
    return g_open && guarded([&] {
        A.stop(cycle, stub_done, stub_code, open_n, stats);
    });
}
int attach_close(int cycles) {
    if (!g_open) return 0;
    if (A.stops && !guarded([] { A.last_look(); })) return 0;
    if (g_received) g_work += clock_of(CLOCK_MONOTONIC) - g_received;
    const long long cpu = clock_of(CLOCK_PROCESS_CPUTIME_ID) - g_cpu;
    printf("ATTACH cycles %d stops %llu trips %llu up %llu down %llu most_up %llu trips_a_stop %llu %llu %llu %llu all_rings %llu work_ns %lld worst_ns %lld cpu_ns %lld summed %llu compared %llu\n", cycles, (unsigned long long)A.stops,
           (unsigned long long)A.trips, (unsigned long long)A.up, (unsigned long long)A.down, (unsigned long long)A.worst_up, (unsigned long long)A.stop_trips[0], (unsigned long long)A.stop_trips[1],
           (unsigned long long)A.stop_trips[2], (unsigned long long)A.stop_trips[3], (unsigned long long)A.all_rings, g_work, g_worst, cpu, (unsigned long long)A.summed, (unsigned long long)A.compared);
    printf("REASONS");
    for (int i = 0; i < WHYS; i++) printf(" %s %llu", WHY[i], (unsigned long long)A.why[i]);
    printf("\n");
    g_received = 0;
    return guarded([&] { Message q; q.head.kind = BYE; over_socket(q); });
}
}
#endif
