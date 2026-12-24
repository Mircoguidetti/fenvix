// Host side of the packets, C part. Only svdpi.h (IEEE 1800), so the same file can sit on the shell of the engine.
// The simulator (later: the shell) pushes the records of all the agents at a stop; UVM takes them one by one, in the order in which
// today's bench would have made them: cycle, agent (memory, mmio, core 0, 1, ...), and inside an agent the order of its monitor.
// In the other direction UVM hands over stalls and delays for the cycles and requests to come.
#include "svdpi.h"
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <string>
#include <vector>

namespace {
enum Kind { NONE, GIVE, GRANT, UNCACHED, BUS, ERR };
struct Rec {
    uint64_t key;                           // cycle, agent, place inside the agent
    int kind, agent;
    uint32_t cycle, address, req_cycle;
    uint8_t opcode, param, size, source, to_write, has_data, words, have;
    uint64_t data[8];
    uint8_t mask[8];
    uint64_t err;
    uint32_t text[10];                      // fields for the messages of an error, packed by pk_host.sv
};
std::vector<Rec> recs;
std::vector<uint32_t> order;
size_t next_rec = 0;
bool sorted = false;
uint64_t stops = 0, records = 0, rings = 0, bytes = 0, uvm_ns = 0, worst_ns = 0, down_bytes = 0;

struct Bus {
    std::vector<uint64_t> ready;            // table: one bit for each cycle
    std::vector<uint32_t> delay;            // table: one for each request
    uint64_t words = 0, delays = 0, freed = 0;    // given to the logic so far; slots free again
    uint32_t last_slot = 0;
} bus[2];
struct Down { int bus, what, addr; uint64_t data; };
std::vector<Down> down;
size_t next_down = 0;
uint32_t now = 0, test_limit = 0xffffffffu;
bool draining = false;
const int SLOTS = 64, WORDS = 64;

uint64_t bits(const svBitVecVal *v, int lo, int n) {
    uint64_t r = 0;
    for (int i = 0; i < n;) {
        int w = (lo + i) / 32, o = (lo + i) % 32, k = std::min(32 - o, n - i);
        uint64_t part = (v[w] >> o) & (k == 32 ? 0xffffffffu : (1u << k) - 1);
        r |= part << i;
        i += k;
    }
    return r;
}
// UVM starts the monitors in the order of their names, and Verilator wakes them in the order they started: mem, mmio, tile0, tile1, tile10, ...
int rank_of(int agent) {
    static std::vector<int> rank;
    if (rank.empty()) {
        std::vector<std::pair<std::string, int>> names;
        for (int k = 0; k < 254; k++) names.push_back({std::to_string(k), k});
        std::sort(names.begin(), names.end());
        rank.resize(names.size());
        for (size_t i = 0; i < names.size(); i++) rank[names[i].second] = (int)i;
    }
    return agent < 2 ? agent : 2 + rank[agent - 2];
}
Rec &add(uint32_t cycle, int agent, int place) {
    recs.emplace_back();
    Rec &r = recs.back();
    r.key = (uint64_t)cycle << 16 | (uint64_t)rank_of(agent) << 4 | place;
    r.agent = agent; r.cycle = cycle;
    r.words = r.have = r.to_write = r.has_data = 0; r.source = 0; r.param = 0; r.req_cycle = 0;
    return r;
}
}  // namespace

extern "C" {
long long pk_clock() {
    timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec * 1000000000LL + t.tv_nsec;
}

// ---- table of the stalls and delays drawn by another run: lines "R bus hex" (64 cycles, first cycle = lowest bit) and "D bus number"
int pk_table(const char *file) {
    FILE *f = fopen(file, "r");
    if (!f) return 0;
    char what; int b; char text[64];
    while (fscanf(f, " %c %d %63s", &what, &b, text) == 3) {
        if (b < 0 || b > 1) return 0;
        if (what == 'R') bus[b].ready.push_back(strtoull(text, nullptr, 16));
        else if (what == 'D') bus[b].delay.push_back(strtoul(text, nullptr, 10));
        else return 0;
    }
    fclose(f);
    return 1;
}

// ---- from the logic, at a stop
void pk_stop_begins(int cycle) {
    now = cycle; stops++;
    recs.clear(); next_rec = 0; sorted = false;
}
void pk_push_tile(int agent, int ring, const svBitVecVal *head) {
    uint32_t cycle = bits(head, 50, 32);
    Rec &r = add(cycle, agent, ring ? 3 : 1);
    r.has_data = bits(head, 49, 1); r.have = bits(head, 41, 8); r.opcode = bits(head, 38, 3);
    r.size = bits(head, 32, 3); r.address = bits(head, 0, 32);
    if (ring) { r.kind = bits(head, 36, 1) ? GRANT : UNCACHED; r.to_write = bits(head, 35, 1); }
    else { r.kind = GIVE; r.param = bits(head, 35, 3); }
    memset(r.data, 0, sizeof r.data);
    records++; bytes += 16;
}
void pk_push_word(int beat, long long data) { recs.back().data[beat] = data; bytes += 8; }
void pk_push_bus(int agent, int cycle, const svBitVecVal *head) {
    Rec &r = add(cycle, agent, 3);
    r.kind = BUS;
    r.address = bits(head, 0, 32); r.source = bits(head, 32, 4); r.size = bits(head, 36, 3); r.param = bits(head, 39, 3);
    r.opcode = bits(head, 42, 3); r.have = bits(head, 45, 8); r.req_cycle = bits(head, 56, 32);
    r.words = r.opcode < 2 && r.size > 3 ? std::min(1 << (r.size - 3), 8) : 1;
    records++; bytes += 20;
}
// the logic keeps data by bank; the request had them in beat order
void pk_push_bank(int bank, int mask, long long data) {
    Rec &r = recs.back();
    int beat = (bank - (r.address >> 3)) & 7;
    r.data[beat] = data; r.mask[beat] = mask; bytes += 9;
}
void pk_push_error(int agent, long long err, const svBitVecVal *text) {
    // the messages of one cycle are split where the operations of that cycle go in between
    static const uint64_t tile[3] = {0x3ffffULL, 0x1fffc0000ULL, ~0x1ffffffffULL}, slave[3] = {0, 0x1ffULL, ~0x1ffULL};
    for (int i = 0; i < 3; i++) {
        uint64_t e = err & (agent < 2 ? slave : tile)[i];
        if (!e) continue;
        Rec &r = add(now, agent, 2 * i);
        r.kind = ERR; r.err = e;
        memcpy(r.text, text, sizeof r.text);
    }
    bytes += 40;
}
void pk_push_ring() { rings++; }            // a ring that was not empty: one read, if the shell cannot group them
void pk_push_slots(int b, int last_slot) {  // slots of a bus agent that are free again
    bus[b].freed += (last_slot - bus[b].last_slot) & (2 * SLOTS - 1);
    bus[b].last_slot = last_slot;
}

// ---- to UVM
int pk_next(int *agent, int *cycle, int *opcode, int *param, int *size, int *source, int *address, int *req_cycle, int *flags, int *words,
            svBitVecVal *data, svBitVecVal *mask, long long *err, svBitVecVal *text) {
    if (!sorted) {
        order.resize(recs.size());
        for (size_t i = 0; i < order.size(); i++) order[i] = i;
        std::sort(order.begin(), order.end(), [](uint32_t a, uint32_t b) { return recs[a].key != recs[b].key ? recs[a].key < recs[b].key : a < b; });
        sorted = true;
    }
    if (next_rec == order.size()) return NONE;
    const Rec &r = recs[order[next_rec++]];
    *agent = r.agent; *cycle = r.cycle;
    if (r.kind == ERR) { *err = r.err; memcpy(text, r.text, sizeof r.text); return ERR; }
    *opcode = r.opcode; *param = r.param; *size = r.size; *source = r.source; *address = r.address; *req_cycle = r.req_cycle;
    *flags = r.has_data | r.to_write << 1; *words = r.words;
    if (r.kind == BUS) { memcpy(data, r.data, 8 * r.words); memcpy(mask, r.mask, 8); }
    else if (r.has_data) memcpy(data, r.data, 64);
    return r.kind;
}

// ---- stalls and delays: how many the logic can take now, and the hand-over
void pk_need(int b, int *words, int *delays) {
    *words = (int)((now >> 6) + WORDS - bus[b].words);
    *delays = (int)(bus[b].freed + SLOTS - bus[b].delays);
}
void pk_give_ready(int b, long long word) {
    uint64_t i = bus[b].words++;
    if (!bus[b].ready.empty()) word = i < bus[b].ready.size() ? bus[b].ready[i] : 0;     // a table wins over the draw
    down.push_back({b, 0, (int)(i % WORDS), (uint64_t)word}); down_bytes += 8;
}
void pk_give_delay(int b, int delay) {
    uint64_t i = bus[b].delays++;
    if (!bus[b].delay.empty()) delay = i < bus[b].delay.size() ? bus[b].delay[i] : 0;
    down.push_back({b, 1, (int)(i % SLOTS), (uint64_t)delay}); down_bytes += 2;
}
void pk_fill_from_table(int b) {            // without UVM
    int w, d;
    pk_need(b, &w, &d);
    while (w-- > 0) pk_give_ready(b, 0);
    while (d-- > 0) pk_give_delay(b, 0);
}
void pk_run(int limit, svBit drain) { test_limit = limit; draining = drain; }

// ---- to the logic, before the chip goes on
int pk_pull(int *b, int *what, int *addr, long long *data) {
    if (next_down == down.size()) { down.clear(); next_down = 0; return 0; }
    const Down &d = down[next_down++];
    *b = d.bus; *what = d.what; *addr = d.addr; *data = d.data;
    return 1;
}
int pk_limit() {                            // the chip also stops before the stalls sent in advance run out
    uint64_t t = std::min(bus[0].words, bus[1].words) * 64 - 2;
    return (int)std::min<uint64_t>(t, test_limit);
}
svBit pk_draining() { return draining; }
// ---- the packets of a run in a file, to give them again to UVM alone (tb/tb_uvm.sv): what the taps pushed at each stop
struct Stop {
    uint32_t cycle, stub_done, stub_code, count, last_slot[2], open_n[130], stats[130][5];
    uint64_t freed[2];
};
static FILE *trace = nullptr;
static std::vector<Stop> fed;
static std::vector<Rec> fed_recs;
static size_t fed_stop = 0, fed_rec = 0;
void pk_trace_open(const char *file) {
    trace = fopen(file, "wb");
    if (!trace) { fprintf(stderr, "cannot write %s\n", file); exit(1); }
}
void pk_trace(int stub_done, int stub_code, const int *open_n, const svBitVecVal *stats) {
    Stop s;
    memset(&s, 0, sizeof s);
    s.cycle = now; s.stub_done = stub_done; s.stub_code = stub_code; s.count = recs.size();
    memcpy(s.open_n, open_n, sizeof s.open_n); memcpy(s.stats, stats, sizeof s.stats);
    for (int b = 0; b < 2; b++) { s.freed[b] = bus[b].freed; s.last_slot[b] = bus[b].last_slot; }
    fwrite(&s, sizeof s, 1, trace); fwrite(recs.data(), sizeof(Rec), recs.size(), trace);
}
void pk_trace_close() { if (trace && fclose(trace)) { fprintf(stderr, "packets not written\n"); exit(1); } }
int pk_feed_open(const char *file) {        // all in memory before the clock starts
    FILE *f = fopen(file, "rb");
    Stop s;
    if (!f) return 0;
    while (fread(&s, sizeof s, 1, f) == 1) {
        size_t n = fed_recs.size();
        fed.push_back(s); fed_recs.resize(n + s.count);
        if (fread(&fed_recs[n], sizeof(Rec), s.count, f) != s.count) return 0;
    }
    fclose(f);
    return (int)fed.size();
}
int pk_feed(int *cycle, int *stub_done, int *stub_code, int *open_n, svBitVecVal *stats) {
    if (fed_stop == fed.size()) return 0;
    const Stop &s = fed[fed_stop++];
    pk_stop_begins(s.cycle);
    recs.assign(fed_recs.begin() + fed_rec, fed_recs.begin() + fed_rec + s.count);
    fed_rec += s.count; records += s.count;
    for (int b = 0; b < 2; b++) { bus[b].freed = s.freed[b]; bus[b].last_slot = s.last_slot[b]; }
    *cycle = s.cycle; *stub_done = s.stub_done; *stub_code = s.stub_code;
    memcpy(open_n, s.open_n, sizeof s.open_n); memcpy(stats, s.stats, sizeof s.stats);
    return 1;
}
void pk_uvm_time(long long ns) { uvm_ns += ns; worst_ns = std::max<uint64_t>(worst_ns, ns); }
void pk_report(int cycles) {
    printf("PACKETS cycles %d stops %llu ring_reads %llu records %llu bytes_up %llu bytes_down %llu uvm_ns %llu worst_stop_ns %llu\n", cycles,
           (unsigned long long)stops, (unsigned long long)rings, (unsigned long long)records, (unsigned long long)bytes, (unsigned long long)down_bytes,
           (unsigned long long)uvm_ns, (unsigned long long)worst_ns);
}
}
