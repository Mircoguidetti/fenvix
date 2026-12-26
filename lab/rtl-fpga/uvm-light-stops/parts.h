// Where the time of the UVM program goes: only for the measurement of parts.py, never in the programs that are compared.
// The processor's cycle counter is read whenever the work passes from one part to another. A part inside another stops the outer one, so the parts add up to the whole.
#pragma once
#include <array>
#include <cstdio>
#include <ctime>
#include <vector>
#include <x86intrin.h>
namespace parts {
enum Part { UVM, HOST_FOR_UVM, QUESTION, SEND, WAIT, CHECK, STATUS, LIST, PUSH, RING_SUM, OTHER, PARTS };
inline const char *NAME[PARTS] = {"uvm", "host_for_uvm", "question", "send", "wait", "check_answer", "status_by_name", "list_of_places", "records_to_host", "ring_sums", "other_of_the_link"};
using Row = std::array<unsigned long long, PARTS>;
inline Row now_row{};
inline std::vector<Row> rows;                   // one for each stop: from the end of a run of the chip to the end of the next one
inline int in = UVM;
inline unsigned long long since = 0, tsc0 = 0;
inline long long ns0 = 0, cpu_waiting = 0;
inline long long ns(clockid_t c) { timespec t; clock_gettime(c, &t); return t.tv_sec * 1000000000LL + t.tv_nsec; }
inline void go(int p) { const auto t = __rdtsc(); now_row[in] += t - since; since = t; in = p; }
struct In { int was; explicit In(int p) : was(in) { go(p); } ~In() { go(was); } };
inline void start() { now_row = {}; rows.clear(); cpu_waiting = 0; ns0 = ns(CLOCK_MONOTONIC); since = tsc0 = __rdtsc(); }
inline void stop_done() { go(in); rows.push_back(now_row); now_row = {}; }
inline void report() {                          // us of each part: up to the first stop, the stops between, from the last one on. cpu_waiting: processor time spent inside "wait"
    go(in); rows.push_back(now_row);
    const double us = (double)(ns(CLOCK_MONOTONIC) - ns0) / 1000.0 / (double)(__rdtsc() - tsc0);
    for (int part = 0; part < 3; part++) {
        Row s{};
        const size_t from = part == 0 ? 0 : part == 1 ? 1 : rows.size() - 1, to = part == 0 ? 1 : part == 1 ? rows.size() - 1 : rows.size();
        for (size_t i = from; i < to; i++) for (int p = 0; p < PARTS; p++) s[p] += rows[i][p];
        printf("PARTS %s", part == 0 ? "first" : part == 1 ? "middle" : "last");
        for (int p = 0; p < PARTS; p++) printf(" %s %.1f", NAME[p], (double)s[p] * us);
        printf("\n");
    }
    printf("PARTS cpu_waiting %.1f\n", (double)cpu_waiting / 1000.0);
}
}  // namespace parts
