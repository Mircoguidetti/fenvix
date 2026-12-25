// The taps of uvm-packets (pk_taps.sv, as they are) and pk_attach.cpp must read the same packets from the same state. Every register and memory of pk_logic that
// pk_attach.cpp can ask gets a random value, the error bits of every agent light up in turn, and what pk_host.cpp gives to UVM is compared, byte for byte.
// Usage: taps_test TRIALS [BREAK]        BREAK 1: one bit of each answer is changed before pk_attach.cpp sees it, and the comparison must notice
#define TAPS_TEST
#include "pk_attach.cpp"
#include "shadow.h"
#include <random>
extern "C" int pk_next(int *, int *, int *, int *, int *, int *, int *, int *, int *, int *, svBitVecVal *, svBitVecVal *, long long *, svBitVecVal *);
extern "C" void pk_need(int, int *, int *);

static int g_last[2] = {0, 0}, g_free[2] = {64, 64}, g_lap[2];     // slots of each bus: last pointer given, how many are free
static std::vector<int> g_seen;                         // open_n and stats, as the taps left them
static void keep(const int *open_n, const svLogicVecVal *stats) {
    g_seen.assign(open_n, open_n + 130);
    for (int i = 0; i < 650; i++) g_seen.push_back((int)stats[i].aval);
}
extern "C" void taps_seen(const int *open_n, const svLogicVecVal *stats) { keep(open_n, stats); }

static std::string packets(size_t &n) {                 // everything UVM would get
    std::string all;
    int v[10], kind;
    for (;; n++) {
        svBitVecVal data[16] = {}, mask[2] = {}, text[10] = {};
        long long err = 0;
        std::fill(v, v + 10, 0);
        kind = pk_next(v, v + 1, v + 2, v + 3, v + 4, v + 5, v + 6, v + 7, v + 8, v + 9, data, mask, &err, text);
        if (!kind) break;
        all.append((char *)&kind, sizeof kind).append((char *)v, sizeof v).append((char *)data, sizeof data).append((char *)mask, sizeof mask).append((char *)&err, sizeof err).append((char *)text, sizeof text);
    }
    all.append((char *)g_seen.data(), 4 * g_seen.size());
    return all;
}

int main(int argc, char **argv) {
    const long trials = argc > 1 ? atol(argv[1]) : 1000;
    const bool broken = argc > 2 && atoi(argv[2]);
    std::unique_ptr<Shadow> s(shadow_new());
    std::mt19937_64 dice(1);
    std::vector<Seen> at;
    long asked = 0, bits_lit[2][40] = {}, noticed = 0;
    size_t given = 0;
    auto get = [&](Message &q) {
        Message a;
        asked++;
        a.head.kind = q.head.kind;
        if (q.head.kind == HELLO) for (size_t i = 0; i < A.names.size(); i++) {
            at.push_back(s->find(A.names[i].name));
            const bool port = A.names[i].what == "stop" || A.names[i].what == "pulse" || A.names[i].what == "input";
            a.words.push_back(port ? (uint32_t)A.names[i].width : (uint32_t)at[i].bits); a.words.push_back(port ? 0 : (uint32_t)at[i].depth);
        } else if (q.head.kind == RUN) {
            a.words.push_back(1);
            for (size_t i = 0; i < A.names.size(); i++) if (A.names[i].what == "status") for (int j = 0; 32 * j < at[i].bits; j++) a.words.push_back(at[i].word(0, j));
            a.head.cycles = A.names.empty() ? 0 : at[A.line.at("u_logic/now")].word(0, 0) - 1u;
        } else {
            for (size_t i = 0; i < q.words.size(); i += 2) for (int j = 0; 32 * j < at[q.words[i]].bits; j++) a.words.push_back(at[q.words[i]].word((int)q.words[i + 1], j));
            if (broken) { const size_t w = dice() % a.words.size(); a.words[w] ^= 1u << dice() % 32; }
        }
        return a;
    };
    try {
        A.ask = get; A.checks = false;
        A.start(NTILES + 2, NTILES, 0x7fffffff, 0, -1);
        for (long t = 0; t < trials; t++) {
            for (size_t i = 0; i < A.names.size(); i++) {
                const Name &n = A.names[i];
                if (n.what != "status" && n.what != "register" && n.what != "memory") continue;
                const bool err = n.name.size() > 4 && !n.name.compare(n.name.size() - 4, 4, "/err");
                for (int e = 0; e < std::max(n.depth, 1); e++) for (int j = 0; 32 * j < n.width; j++) {
                    const int left = n.width - 32 * j;
                    at[i].put(e, j, err ? 0 : (uint32_t)dice() & (left < 32 ? (1u << left) - 1 : ~0u));
                }
                if (err) {                                              // in two trials of three one bit, in turn; otherwise none or many
                    const bool core = n.name.find("/t") != std::string::npos;
                    uint64_t v = 1ull << (t + (long)i) % n.width;
                    if (t % 3 == 2) v = t % 2 ? 0 : dice() & ((1ull << n.width) - 1);
                    at[i].put(0, 0, (uint32_t)v);
                    if (n.width > 32) at[i].put(0, 1, (uint32_t)(v >> 32));
                    for (int b = 0; b < n.width; b++) if (v >> b & 1) bits_lit[core][b]++;
                }
            }
            for (int a = 0; a < 2; a++) if (t % 4) {                    // most of the time the answers go in order, as in a real run
                const Seen &q = at[A.line.at(a ? "u_logic/u_mmio/event_q" : "u_logic/u_mem/event_q")];
                for (int e = 0; e < SLOTS; e++) q.put(SLOTS - 1 - e, 0, (q.word(SLOTS - 1 - e, 0) & ~63u) | (uint32_t)e);
            }
            s->settle();
            pk_stop_begins((int)(at[A.line.at("u_logic/now")].word(0, 0) - 1));
            s->set("push", (uint64_t)(~t & 1)); s->settle();            // the taps push
            s->set("see", (uint64_t)(~t & 1)); s->settle();             // taps_seen
            size_t n = 0, m = 0;
            const std::string want = packets(n);
            given += n;
            // the free slots went to the same pk_host.cpp: put the pointer back where it was, so that the second reader must bring it here again (one lap more)
            for (int b = 0; b < 2; b++) {
                int w, free1;
                pk_need(b, &w, &free1);
                const int moved = free1 - g_free[b], last = (g_last[b] + moved) & 127;
                pk_push_slots(b, g_last[b]);
                g_last[b] = last; g_lap[b] = moved ? 128 : 0; g_free[b] = free1 + g_lap[b];
            }
            int c, d, k, open_n[130] = {};
            svLogicVecVal stats[650] = {};
            A.stop(&c, &d, &k, open_n, stats);
            keep(open_n, stats);
            for (int b = 0; b < 2; b++) { int w, x; pk_need(b, &w, &x); if (x != g_free[b]) { printf("DIFFERENT at trial %ld: free slots of bus %d\n", t, b); return 1; } }
            const std::string got = packets(m);
            if (got != want) {
                noticed++;
                if (!broken) { size_t p = 0; while (p < std::min(got.size(), want.size()) && got[p] == want[p]) p++;
                    printf("DIFFERENT at trial %ld: %zu and %zu packets, byte %zu of %zu (%zu a packet)\n", t, n, m, p, want.size(), sizeof(int) * 11 + 64 + 8 + 8 + 40); return 1; }
            }
        }
    } catch (Broken &x) { printf("BROKEN: %s\n", x.text.c_str()); return 1; }
    int kinds = 0;
    for (int b = 0; b < 40; b++) kinds += (bits_lit[1][b] > 0) + (b < 12 && bits_lit[0][b] > 0);
    printf("%s%s: %ld trials, %zu packets, %d kinds of error lit of 52, %ld questions%s\n", !broken && kinds != 52 ? "NOT ENOUGH TRIALS, " : "", broken ? "BREAK" : "SAME", trials, given, kinds, asked, broken ? (", noticed " + std::to_string(noticed)).c_str() : "");
    return broken ? noticed == 0 : kinds != 52;      // SAME only if every kind of error has been seen
}
