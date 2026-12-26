"""Puts the counters of parts.h in a copy of pk_attach.cpp and pk_host.cpp. Usage: python3 -I parts.py PK_ATTACH PK_HOST OUT_DIR
Every line it changes must be there exactly once, or it stops. Nothing else changes. It knows the reader of uvm-ring-sum and the one of this folder."""
import re
import sys


def put(text, changes):
    for old, new in changes:
        if text.count(old) != 1:
            sys.exit(f'{text.count(old)} times: {old}')
        text = text.replace(old, new)
    return text


attach, host, out = open(sys.argv[1]).read(), open(sys.argv[2]).read(), sys.argv[3]
attach, k = re.subn(r'( +void same_sums\([^)]*\) \{)', r'\1 parts::In part_(parts::RING_SUM);', attach)
if k != 1:
    sys.exit('no same_sums')
inside = lambda p: f' parts::In part_(parts::{p});'
common = [
    ('#include "link.h"\n', '#include "parts.h"\n#include "link.h"\n'),
    ('    void run(uint32_t cycles, bool stop, bool ack) {', '    void run(uint32_t cycles, bool stop, bool ack) {' + inside('QUESTION')),
    ('    void collect(int *open_n, svLogicVecVal *stats) {', '    void collect(int *open_n, svLogicVecVal *stats) {' + inside('OTHER')),
    ('            error |= ', inside('STATUS') + '\n            error |= '),
    ('                for (uint32_t i = 0; i < n; i++) {\n                    Bus x{', '                for (uint32_t i = 0; i < n; i++) {' + inside('LIST') + '\n                    Bus x{'),
    ('                    for (uint32_t i = 0; i < n; i++) {\n                        Tile x{', '                    for (uint32_t i = 0; i < n; i++) {' + inside('LIST') + '\n                        Tile x{'),
    ('        for (auto &x : tr) {', '        for (auto &x : tr) {' + inside('PUSH')),
    ('            if (ring_sums) { uint64_t &s', '            if (ring_sums) {' + inside('RING_SUM') + ' uint64_t &s'),
    ('            const Bus &x = br[i];', inside('PUSH') + '\n            const Bus &x = br[i];'),
    ('            if (ring_sums) { g.sum[0] =', '            if (ring_sums) {' + inside('RING_SUM') + ' g.sum[0] ='),
    ('    g_socket.give(q);', '    { parts::In part_(parts::SEND); g_socket.give(q); }'),
    ('    if (!g_socket.take(a)) throw Broken{"the engine closed"};',
     '    { parts::In part_(parts::WAIT); const long long w = parts::ns(CLOCK_PROCESS_CPUTIME_ID); if (!g_socket.take(a)) throw Broken{"the engine closed"}; parts::cpu_waiting += parts::ns(CLOCK_PROCESS_CPUTIME_ID) - w; }'),
    ('    if (A.sums && a.head.sum != sum_of(a.head, a.words)) throw Broken{"sum of an answer"};',
     '    { parts::In part_(parts::CHECK); if (A.sums && a.head.sum != sum_of(a.head, a.words)) throw Broken{"sum of an answer"}; }'),
    ('        g_work = g_trip = 0; g_cpu = clock_of(CLOCK_PROCESS_CPUTIME_ID);', '        g_work = g_trip = 0; g_cpu = clock_of(CLOCK_PROCESS_CPUTIME_ID); parts::start();'),
    ('        A.stop(cycle, stub_done, stub_code, open_n, stats);\n', '        parts::In part_(parts::OTHER);\n        A.stop(cycle, stub_done, stub_code, open_n, stats);\n'),
    ('        before = cycle; cycle =', '        parts::stop_done();\n        before = cycle; cycle ='),
    ('    if (g_received) g_work += clock_of(CLOCK_MONOTONIC) - g_received;\n', '    if (g_received) g_work += clock_of(CLOCK_MONOTONIC) - g_received;\n    parts::report();\n'),
]
open(f'{out}/pk_attach.cpp', 'w').write(put(attach, common))
names = ['int pk_next(', 'void pk_need(', 'void pk_give_ready(', 'void pk_give_delay(']
text = put(host, [('#include "svdpi.h"\n', '#include "parts.h"\n#include "svdpi.h"\n')])
for n in names:
    text, k = re.subn(re.escape(n) + r'[^{;]*\{', lambda m: m[0] + inside('HOST_FOR_UVM'), text, count=1)
    if k != 1:
        sys.exit(f'no {n}')
open(f'{out}/pk_host.cpp', 'w').write(text)
