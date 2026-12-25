"""Records a run of a random program of the v4 core on 2-8 simulated FPGAs, then replays it around one simulated FPGA with the others fake.

Recording: exchange-shell/tests/cores.py (and the real_cores bench of scambio-pcim that it uses), with one more thing in the copy of the bench: every lot that
goes over the rings is kept. The run is compared with the C++ model of the core before anything is written. Replay: bench/replay_bench.cpp."""
import ctypes
import fcntl
import os
import random
import re
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..'))
SHELL_TESTS = os.path.normpath(os.path.join(ROOT, '..', 'exchange-shell', 'tests'))
BUILD = os.environ.get('F2X_BUILD', '/tmp/f2-exchange-prep')
HOST = os.environ.get('F2X_HOST', os.path.join(ROOT, 'host'))
os.environ.setdefault('FNXS_BUILD', os.path.join(BUILD, 'cores'))              # before anybody imports real_cores.py
sys.path.insert(0, SHELL_TESTS)
import cores  # noqa: E402
import patches  # noqa: E402

real_cores = cores.real_cores
C4, prove4, rtl4 = real_cores.C4, real_cores.prove4, real_cores.rtl4
Difference = real_cores.Difference
I, L, P, U32, U64 = ctypes.c_int, ctypes.c_long, ctypes.c_void_p, ctypes.c_uint32, ctypes.c_uint64

# ------------------------------------------------------------------ the recorder: a few more lines in the copy of the bench
SPY_MEMORY = [
    ('    char s[400]; va_list v; va_start(v, f);', '    if (getenv("F2X_SILENT")) return;                       // no referee, as on a real machine\n    char s[400]; va_list v; va_start(v, f);'),
    ('  int reader_of(uint64_t addr) const { ', '  int reader_of(uint64_t addr) const { if (zone_of.empty()) return -1;    // before the layout: the bus master is still off\n    '),
    ('  bool aw_shut = false, w_shut = false;', '  std::function<void(int, int, const uint8_t *)> on_line;       // FPGA, reader, line: every line of a ring, in order\n  bool aw_shut = false, w_shut = false;'),
    ('          z.written++;\n', '          z.written++; if (on_line) on_line(f, l, s.d);\n'),
]
SPY_CORES = [
    ('#include <algorithm>\n', f'#include "{os.path.join(HOST, "replay.h")}"\n#include <algorithm>\n'),
    ('  std::string error;\n', '''  std::string error;
  std::vector<rec_message> taped; std::vector<uint16_t> tape; struct Half { int left = 0, entries = 0; } half[9][9];
  void tape_line(int f, int to, const uint8_t *d) {
    Half &y = half[f][to];
    if (!y.left) {                                                                          // a header
      uint16_t lot, run; uint32_t k; memcpy(&lot, d + 8, 2); memcpy(&run, d + 10, 2); memcpy(&k, d + 12, 4);
      y.left = d[16]; y.entries = 0;
      if (!y.left || run != run_n) return;
      int i = to == H ? lot : -1;
      for (size_t z = 0; to != H && z < lots.size(); z++) if (lots[z].to == to && lots[z].from == f && lots[z].loc_to == lot) i = (int)z;
      if (i < 0 || i >= (int)lots.size()) bad("recorder: unknown lot");
      taped.push_back({(uint32_t)i, k, (uint32_t)tape.size()}); y.entries = lots[i].entries;
      return;
    }
    int n = std::min(32, y.entries); if (n <= 0) { y.left--; return; }
    // the lines of one message come one after the other on the bus of an FPGA, and those of two FPGAs interleave: each message has its own place
    auto &m = *std::find_if(taped.rbegin(), taped.rend(), [&](const rec_message &z) { return lots[z.lot].from == f && (lots[z.lot].to < 0 ? H : lots[z.lot].to) == to; });
    int done = lots[m.lot].entries - y.entries;
    if (!done) { m.word = (uint32_t)tape.size(); tape.resize(tape.size() + lots[m.lot].entries); }
    memcpy(&tape[m.word + done], d, 2 * (size_t)n); y.entries -= n; y.left--;
  }
'''),
    ('received.clear(); how_many.clear();\n', '''received.clear(); how_many.clear();
    taped.clear(); tape.clear(); mem.on_line = [this](int f, int to, const uint8_t *d) { tape_line(f, to, d); };
'''),
    ('        travelling[i]++; partway++; c_lots++;\n', '''        travelling[i]++; partway++; c_lots++;
        taped.push_back({(uint32_t)i, next_k, (uint32_t)tape.size()}); tape.insert(tape.end(), d.begin(), d.begin() + o.entries);
'''),
    ('uint64_t v_count(void *b, int i) {', '''int v_save(void *b, const char *path, uint32_t vcycles, uint32_t mask) {
  return attempt(b, [&](RealCores &x) {
    rec_header h{RECORDING_MAGIC, RECORDING_VERSION, (uint32_t)x.F, (uint32_t)x.Q, (uint32_t)x.lots.size(), vcycles, (uint32_t)x.taped.size(), (uint32_t)x.tape.size(), mask, 0};
    std::vector<rec_lot> l; for (auto &o : x.lots) l.push_back({o.type, o.from, o.to, o.loc_to, o.loc_from, o.entries});
    FILE *f = fopen(path, "wb");
    if (!f || fwrite(&h, sizeof h, 1, f) != 1 || fwrite(l.data(), sizeof l[0], l.size(), f) != l.size() || fwrite(x.taped.data(), sizeof x.taped[0], x.taped.size(), f) != x.taped.size() ||
        fwrite(x.tape.data(), 2, x.tape.size(), f) != x.tape.size() || fclose(f)) x.bad("cannot write the recording");
  });
}
uint64_t v_count(void *b, int i) {'''),
]
real_cores.FUNCTIONS['v_save'] = (I, [P, ctypes.c_char_p, U32, U32])
_plain = patches.cores_bench


def _spied(to, shell):
    _plain(to + '-as-it-was', shell)
    for name, changes in (('real_cores.cpp', SPY_CORES), ('memory.h', SPY_MEMORY)):
        patches.write(os.path.join(to, 'bench', name), patches.patched(os.path.join(to + '-as-it-was', 'bench', name), changes))
    patches.write(os.path.join(to, 'host', 'fnxs_host.h'), patches.patched(os.path.join(to + '-as-it-was', 'host', 'fnxs_host.h'), []))
    patches.write(os.path.join(to, 'bench', 'real_cores_top.sv'), patches.patched(os.path.join(to + '-as-it-was', 'bench', 'real_cores_top.sv'), []))


patches.cores_bench = _spied

# ------------------------------------------------------------------ the replay library
FUNCTIONS = {'r_new': (P, [I, I, U64, P, I]), 'r_error': (ctypes.c_char_p, []), 'r_free': (None, [P]), 'r_open': (I, [P, I]), 'r_close': (I, [P]), 'r_crash': (I, [P]),
             'r_recording': (I, [P, ctypes.c_char_p]), 'r_image': (I, [P, L, P, P, U32, I, U32, U32, U32, L, P, P]), 'r_how': (None, [P, I, I, I, I, I]),
             'r_replay_open': (I, [P]), 'r_many': (L, [P, L, I]), 'r_half': (I, [P, I, L]), 'r_count': (U64, [P, I])}
_LIB = {}


CORE, EXCHANGE = 'core-v4/rtl/', 'scambio-pcim/rtl/'
BROKEN = {             # the real circuit with one thing wrong: what an FPGA that misbehaves would do
    'sends without credits': (CORE + 'fnx4_passo.sv', 'lib_credito = occupati[lv] < q_max;', "lib_credito = 1'b1;"),
    'one copy more than the credits': (CORE + 'fnx4_passo.sv', 'lib_credito = occupati[lv] < q_max;', 'lib_credito = occupati[lv] <= q_max;'),
    'does not wait for the lots': (CORE + 'fnx4_passo.sv', ' || (pronti[lv] != 0);', " || 1'b1;"),
    'does not wait for the stop lot': (CORE + 'fnx4_passo.sv', '(!ha_fermata || f_v[j[0]])', "1'b1"),
    'ends without its last lots': (CORE + 'fnx4_passo.sv', 'cons_ferma && attesi == 0', "cons_ferma"),
    'does not look at the stop word': (CORE + 'fnx4_passo.sv', '|(ferm_w & maschera)', "1'b0"),
    'a lot before its turn is used at once': (CORE + 'fnx4_consegna.sv', "aperto <= d_k[31] || d_k == 0 || (d_k == 1 && s_tipo != T_STATO);", "aperto <= 1'b1;"),
    'lots before the start are thrown away': (CORE + 'fnx4_consegna.sv', "nuova <= !d_corsa[15] && d_corsa != 0;", "nuova <= 1'b0;"),
    'two credits for a lot': (CORE + 'fnx4_consegna.sv', "+ {2'b0, ef.v && ef.ultimo && ef.l == LB'(i)};", "+ {1'b0, ef.v && ef.ultimo && ef.l == LB'(i), 1'b0};"),
    'the credit before the lot is used': (CORE + 'fnx4_consegna.sv', "{2'b0, butta && sl == LB'(i)} + {2'b0, ef.v && ef.ultimo && ef.l == LB'(i)};", "{2'b0, esce && sl == LB'(i)};"),
    'the bell tells one line too many': (EXCHANGE + 'fnxs_receive.sv', "head_from[v_p] <= head_from[v_p] + 24'(m_n) + 24'd1;", "head_from[v_p] <= head_from[v_p] + 24'(m_n) + 24'd2;"),
    'does not look at the CRC': (EXCHANGE + 'fnxs_receive.sv', 'wire           v_good = !spoiled && crc_advance(m_s) == m_u;', 'wire           v_good = !spoiled;'),
    'does not look at the session': (EXCHANGE + 'fnxs_receive.sv', "r1_d[31:16] == session && r1_d[55:32]", 'r1_d[55:32]'),
    'the state opens one Vcycle early': (CORE + 'fnx4_consegna.sv', "(d_k == 1 && s_tipo != T_STATO);", "(d_k == 1);"),
    'does not look at the position': (EXCHANGE + 'fnxs_receive.sv', "r1_d[55:32] == t_pos[r1_t] + 24'(r1_i)", "1'b1"),
    'does not look at the room in the ring': (EXCHANGE + 'fnxs_send.sv', "wire          t_full = t_used + 24'(t_lines) > (24'd1 << ring_a);", "wire          t_full = 1'b0;"),
}


def library(conf, W, lim, broken=None):
    """broken: a name of BROKEN"""
    r4 = rtl4
    par = dict({k: conf[k] for k in ('NX', 'NY', 'L', 'DP')}, W=W, HR=1, **{r4.PARAMETRI[k]: v for k, v in lim.items() if k in r4.PARAMETRI})
    source = [os.path.join(r4.RTL, 'fnx4.vlt'), *r4.FUORI, *(os.path.join(r4.RTL, n) for n in r4.NOSTRI),
              *(os.path.join(real_cores.RTL, n) for n in ('fnxs_exchange.sv', 'fnxs_send.sv', 'fnxs_receive.sv')),
              *(os.path.join(cores.RTL, n) for n in cores.OURS), *(os.path.join(SHELL_TESTS, n) for n in ('bench_top.sv', 'cores_top.sv'))]
    if broken:
        path, *change = BROKEN[broken]
        i = next(i for i, x in enumerate(source) if os.path.basename(x) == os.path.basename(path))
        text = patches.patched(source[i], list(zip(change[::2], change[1::2])))
        source[i] = os.path.join(BUILD, 'broken-' + re.sub('[^a-z0-9]+', '-', broken.lower()), os.path.basename(path))
        patches.write(source[i], text)
    bench = os.path.join(patches.EXCHANGE, 'bench')
    c_files = [os.path.join(cores.HOST, 'exchange_platform.c'), *(os.path.join(HOST, n + '.c') for n in ('mixed_platform', 'peers', 'replay'))]
    others = [os.path.join(ROOT, 'bench', 'replay_bench.cpp'), os.path.join(bench, 'memory.h'), *c_files, *(x[:-1] + 'h' for x in c_files), os.path.join(patches.EXCHANGE, 'host', 'fnxs_host.h'),
              *(os.path.join(SHELL_TESTS, n) for n in ('cores_sdk.h', 'ocl_driver.h', 'cores_redirect.h')), os.path.join(real_cores.RTL, 'fnxs_crc.svh')]
    key = 'replay-' + real_cores.motore4.sha(*source, *others) + '-' + '-'.join(f'{k}{v}' for k, v in par.items())
    if key in _LIB:
        return _LIB[key]
    # the Verilog part does not change when only the C part does (run_faults.py): it is kept apart
    model = os.path.join(BUILD, 'model-' + real_cores.motore4.sha(*source, others[-1]) + '-' + '-'.join(f'{k}{v}' for k, v in par.items()))
    folder = os.path.join(BUILD, key)
    os.makedirs(folder, exist_ok=True)
    os.makedirs(model, exist_ok=True)
    lib = os.path.join(folder, 'libreplay.so')
    with open(os.path.join(model, 'lock'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        obj = os.path.join(model, 'obj')
        if not os.path.exists(os.path.join(obj, 'done')):
            shutil.rmtree(obj, ignore_errors=True)
            r4._esegui(['verilator', '--cc', '--build', '-j', '2', '--Mdir', obj, '--top-module', 'cores_top', '-Wno-fatal', '--x-assign', 'unique', '--x-initial', 'unique',
                        *(f'-G{k}={v}' if k != 'SENZA_MEM' else f"-G{k}=2048'h{v:x}" for k, v in par.items()), f'-I{real_cores.RTL}', '-CFLAGS', '-fPIC -O2', *source])
            open(os.path.join(obj, 'done'), 'w').close()
        if not os.path.exists(lib):
            inc = os.path.join(r4._esegui(['verilator', '--getenv', 'VERILATOR_ROOT']), 'include')
            objects = []
            for c in c_files:
                objects.append(os.path.join(folder, os.path.basename(c)[:-1] + 'o'))
                r4._esegui(['gcc', '-std=c11', '-O2', '-msse4.2', '-fPIC', '-Wall', '-Wextra', '-Werror', '-I', cores.SDK, '-include', os.path.join(SHELL_TESTS, 'cores_redirect.h'), '-c', c, '-o', objects[-1]])
            r4._esegui(['g++', '-std=c++17', '-O2', '-msse4.2', '-shared', '-fPIC', '-I', obj, '-I', inc, '-I', os.path.join(inc, 'vltstd'), '-I', SHELL_TESTS, '-I', HOST, '-I', bench,
                        '-I', cores.SDK, os.path.join(ROOT, 'bench', 'replay_bench.cpp'), *objects, os.path.join(obj, 'Vcores_top__ALL.a'), os.path.join(obj, 'libverilated.a'),
                        '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', lib + '.tmp'])
            os.replace(lib + '.tmp', lib)
    _LIB[key] = real_cores.motore4.tipi(ctypes.CDLL(lib), FUNCTIONS)
    return _LIB[key]


# ------------------------------------------------------------------ a program, its recording, its replay
def early(c, V=400):
    """2 FPGAs: 0 sends its state at the beginning of the Vcycle and reads that of 1 at the end; 1 waits for the host, reads the state of 0 late and sends at
    the end. So the lot of k from 0 finds 1 still in k - 1, and must wait (ISA v4 §5.2)."""
    L = c['L']
    zero = [(0, 'ADD', dict(rd=10, a=10, b=1)), (L, 'XSEND', dict(slot=0, a=10)), (V - 4 * L, 'XRCV', dict(rd=20, posto=0)), (V - 3 * L, 'ADD', dict(rd=11, a=11, b=20))]
    one = [(V - 6 * L, 'XRCV', dict(rd=20, posto=0)), (V - 6 * L + 1, 'XRCV', dict(rd=21, posto=1)), (V - 5 * L, 'ADD', dict(rd=12, a=11, b=20)), (V - 5 * L + 1, 'ADD', dict(rd=11, a=11, b=20)),
           (V - 4 * L + 1, 'XSEND', dict(slot=1, a=11)), (V - 3 * L + 2, 'XSEND', dict(slot=2, a=12))]
    lots = [dict(tipo='stato', da=0, a=1, scadenza=0, voci=[dict(casella=0, stato=['b', 0], posti=[[0, 0]])]),
            dict(tipo='stato', da=1, a=0, scadenza=V - 5 * L, voci=[dict(casella=1, stato=['a', 0], posti=[[0, 0]])]),
            dict(tipo='ingresso', da='host', a=1, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 1]])]),
            dict(tipo='uscita', da=1, a='host', voci=[dict(casella=2, uscita=['o', 0])])]
    doc, code = prove4.a_mano(dict(NX=c['NX'], NY=c['NY'], L=L), {(0, 0): zero, (1, 0): one}, lots, F=2, Q=2, vcpl=V, ingr=dict(i=dict(w=16)), uscite=dict(o=dict(w=16, parole=[[1, 0, 12]])),
                              registri=dict(b=dict(w=16, padrone=[[0, 0, 10]], copie=[]), a=dict(w=16, padrone=[[1, 0, 11]], copie=[]), c=dict(w=16, padrone=[[0, 0, 11]], copie=[])),
                              cassetta={(1, 0): [[0, 5]], (0, 0): [[0, 3]]})
    first = {(0, 0): [[10, 5], [11, 1]], (1, 0): [[11, 3]]}
    for x in doc['core']:
        x['init'] = [[1, 7919], *first.get((x['fpga'], x['core']), [])]
    return doc, code


def long_lots(c, N=1056, IN=40, OUT=70, V=4500):
    """2 FPGAs, and lots of 33 lines, as many as 6 cores can take: more than the 8-20 of the big circuits (a Rocket of 64 cores), and more than a counter of 5 bits.
    The random programs have at most 12 entries in a lot. Each FPGA adds to its N registers those that the other has sent; 0 also adds a long input, 1 also gives a
    long output. The Vcycle is long too, and 1 sends at its end: counters of 10 and of 12 bits are not enough."""
    nc, regs, lots, boxes, init = c['NX'] * c['NY'], {}, [], {}, {}
    code = {(f, core): [] for f in (0, 1) for core in range(nc)}
    first = lambda f, q: 1000 * f + 3 * q + 1                                  # noqa: E731
    top, R = -(-N // nc), 20                                                   # the places of the state in a core; its registers start from R, those before are used in turn
    adds = lambda f, core, k: code[f, core].extend([(300 + 2 * k, 'XRCV', dict(rd=2 + k % 16, posto=k)), (315 + 2 * k, 'ADD', dict(rd=R + k, a=R + k, b=2 + k % 16))])      # noqa: E731
    sends = (1000, V - 500)
    for f in (0, 1):
        for q in range(N):
            core, k = q % nc, q // nc
            adds(f, core, k)
            code[f, core].append((sends[f] + 2 * k, 'XSEND', dict(slot=2000 * f + q, a=R + k)))
            boxes.setdefault((f, core), []).append([k, first(1 - f, q)])
            init.setdefault((f, core), [[1, 7919]]).append([R + k, first(f, q)])
            regs[f'r{f}_{q}'] = dict(w=16, padrone=[[f, core, R + k]], copie=[])
        lots.append(dict(tipo='stato', da=f, a=1 - f, scadenza=290, voci=[dict(casella=2000 * f + q, stato=[f'r{f}_{q}', 0], posti=[[q % nc, q // nc]]) for q in range(N)]))
    for q in range(IN):                                                        # after the state, in the same way
        core, k = q % nc, top + q // nc
        adds(0, core, k)
        init[0, core].append([R + k, 0])
        regs[f'i{q}'] = dict(w=16, padrone=[[0, core, R + k]], copie=[])
    lots.append(dict(tipo='ingresso', da='host', a=0, scadenza=290, voci=[dict(ingresso=['i', q], posti=[[q % nc, top + q // nc]]) for q in range(IN)]))
    for q in range(OUT):
        core, k = q % nc, q // nc
        code[1, core] += [(sends[1] - 99 + 2 * k, 'ADD', dict(rd=R + top + k, a=R + k, b=1)), (sends[1] + 1 + 2 * k, 'XSEND', dict(slot=5000 + q, a=R + top + k))]
    lots.append(dict(tipo='uscita', da=1, a='host', voci=[dict(casella=5000 + q, uscita=['o', q]) for q in range(OUT)]))
    doc, code = prove4.a_mano(dict(NX=c['NX'], NY=c['NY'], L=c['L']), code, lots, F=2, Q=2, vcpl=V, registri=regs, cassetta=boxes, ingr=dict(i=dict(w=16 * IN)),
                              uscite=dict(o=dict(w=16 * OUT, parole=[[1, q % nc, R + top + q // nc] for q in range(OUT)])))
    for x in doc['core']:
        x['init'] = init[x['fpga'], x['core']]
    return doc, code


def many_lots(c, F=8, PER=8, V=700):
    """8 FPGAs that run on, and 57 lots in each direction of each one (the circuit takes 64): 8 for each of the others and one of the host. The random programs of 8 FPGAs
    have at most 18. Each lot is one register: the sum of what it was and of the value that came in the lot of the same number from the same FPGA."""
    nc, regs, lots, boxes, init = c['NX'] * c['NY'], {}, [], {}, {}
    code = {(f, core): [] for f in range(F) for core in range(nc)}
    first = lambda f, q: 100 * f + 7 * q + 1                                   # noqa: E731
    others = {f: [(g, i) for i in range(PER) for g in range(F) if g != f] for f in range(F)}
    for f in range(F):
        for q, (g, i) in enumerate(others[f]):
            core, k = q % nc, q // nc
            there = others[g].index((f, i))                                    # the same lot, seen from the other one
            half = 60 if i < PER // 2 else 380                                 # half of them are read early and sent late, the others the other way round
            code[f, core] += [(half + 2 * k, 'XRCV', dict(rd=100 + k, posto=k)), (half + 40 + 2 * k, 'ADD', dict(rd=20 + k, a=20 + k, b=100 + k)),
                              (half + 100 + 2 * k, 'XSEND', dict(slot=100 * f + q, a=20 + k))]
            boxes.setdefault((f, core), []).append([k, first(g, there)])
            init.setdefault((f, core), [[1, 7919]]).append([20 + k, first(f, q)])
            regs[f'r{f}_{q}'] = dict(w=16, padrone=[[f, core, 20 + k]], copie=[])
            lots.append(dict(tipo='stato', da=f, a=g, scadenza=half - 10, voci=[dict(casella=100 * f + q, stato=[f'r{f}_{q}', 0], posti=[[there % nc, there // nc]])]))
        code[f, 0] += [(61, 'XRCV', dict(rd=200, posto=200)), (101, 'ADD', dict(rd=201, a=201, b=200)), (620, 'ADD', dict(rd=202, a=201, b=20)), (640, 'XSEND', dict(slot=1000 + f, a=202))]
        init[f, 0].append([201, 0])
        regs[f'i{f}'] = dict(w=16, padrone=[[f, 0, 201]], copie=[])
        lots.append(dict(tipo='ingresso', da='host', a=f, scadenza=50, voci=[dict(ingresso=[f'i{f}_in', 0], posti=[[0, 200]])]))
        lots.append(dict(tipo='uscita', da=f, a='host', voci=[dict(casella=1000 + f, uscita=[f'o{f}', 0])]))
    doc, code = prove4.a_mano(dict(NX=c['NX'], NY=c['NY'], L=c['L']), code, lots, F=F, Q=2, vcpl=V, registri=regs, cassetta=boxes, ingr={f'i{f}_in': dict(w=16) for f in range(F)},
                              uscite={f'o{f}': dict(w=16, parole=[[f, 0, 202]]) for f in range(F)})
    for x in doc['core']:
        x['init'] = init[x['fpga'], x['core']]
    return doc, code


VCYCLES = {'early': 70, 'long': 12, 'many': 20}                                            # early: more than a counter of 6 bits; the others: as many as the test asks


class Recorded:
    """One run of a program (`early`, `long`, `many`, or a random one) on n simulated FPGAs, right according to the model, in a file; and what a board needs to run it again."""

    def __init__(self, folder, kind, seed, n, vcycles, conf=None, bus=None):
        r, vcycles = random.Random(f'record {kind} {seed} {n}'), VCYCLES.get(kind, vcycles)
        self.conf = conf or (dict(NX=3, NY=2, L=4, DP=2, DT=2) if kind == 'long' else real_cores.CONF[seed % len(real_cores.CONF)])
        c = self.conf
        if kind == 'early':
            doc, code = early(c)
        elif kind == 'long':
            doc, code = long_lots(c)
        elif kind == 'many':
            doc, code = many_lots(c)
        elif kind == 'dense':
            doc, code, _ = prove4.denso4.genera(seed, NX=c['NX'], NY=c['NY'], L=c['L'], fermata=r.random() < .8, densita=r.choice([1, .9]), F=n)
        else:
            doc, code = prove4.G.compila(prove4.G.Circuito(seed), seed, voli=1, NX=c['NX'], NY=c['NY'], L=c['L'])
        m = self.m = real_cores.machine(doc, code, c, seed if bus is None else bus)               # bus: other times of the bus
        self.car, self.n = m.car, m.p.F
        index = lambda x: -1 if x == 'host' else x                             # noqa: E731
        self.sizes = dict(fpgas=m.p.F, vcycles=0, period=m.p.vcpl, lines=max((len(x['voci']) + 31) // 32 for x in m.p.lotti), copies=m.p.Q,
                          received=max(sum(index(x['a']) == f for x in m.p.lotti) for f in range(m.p.F)), sent=max(sum(index(x['da']) == f for x in m.p.lotti) for f in range(m.p.F)))
        self.mask = r.choice([0, 0, 0xFFFF]) if m.p.ferma else 0
        m.corsa(vcycles, ingressi=prove4.ingressi(m, seed), maschera=self.mask)
        m.svuota()
        self.asked, self.done = vcycles, m.fatti
        self.sizes['vcycles'] = m.fatti
        self.path = os.path.join(folder, f'{kind}-{seed}-{n}.fnxr')
        m._bene(m.v.v_save(m.b, self.path.encode(), self.done, self.mask))
        m.confronta_n1()

    def state(self, f):
        """registers, memories and live mailboxes of FPGA f in the model (ISA §6.2): as real_cores.confronta_n1"""
        m, p, a, v = self.m, self.m.p, [], []
        for (g, c) in p.core:
            if g != f:
                continue
            boxes = sorted({q for x in p.lotti if x['tipo'] == 'stato' and x['a'] == f for z in x['voci'] for d, q in z['posti'] if d == c})
            memory = [] if self.car.lim['SENZA_MEM'] >> c & 1 else range(p.W)
            a += [C4.a_core(c, C4.SP_REG, x) for x in range(p.R)] + [C4.a_core(c, C4.SP_MEM, x) for x in memory] + [C4.a_core(c, C4.SP_CTL, C4.CTL_CAS + 2 * q + (m.j & 1)) for q in boxes]
            v += [m._reg(f, c, x) for x in range(p.R)] + [m._mem(f, c, x) for x in memory] + [m._cas(f, c, 2 * q + (m.j & 1)) for q in boxes]
        return a, v


class Replay:
    """One FPGA of a Recorded, simulated, and the others fake."""

    def __init__(self, rec, real, seed, times=None, every=None, a=11, turn_on=True, broken=None):
        r = random.Random(f'replay {seed} {real}')
        self.rec, self.real, self.v, self.b = rec, real, library(rec.conf, rec.m.p.W, rec.car.lim, broken), None
        self.times, self.a = times or real_cores.random_times(r), a
        self.b = self.v.r_new(rec.n, real, seed, (ctypes.c_double * 7)(*self.times), every or r.choice([1, 20, 200]))
        if not self.b:
            raise Difference(self.v.r_error().decode())
        self.ok(self.v.r_recording(self.b, rec.path.encode()))
        w = [x for x in rec.car.scritture(real, 0)]
        sa, sv = rec.state(real)
        self.ok(self.v.r_image(self.b, len(w), (U32 * len(w))(*[x for x, _ in w]), (U64 * len(w))(*[y for _, y in w]), C4.a_macchina(C4.Z_REG, C4.M_CORSA), len(rec.car.partenze[real]),
                               rec.asked, rec.mask, rec.done, len(sa), (U32 * len(sa))(*sa), (U64 * len(sv))(*sv)))
        if turn_on:
            self.start()

    def __del__(self):
        if self.b:
            self.v.r_free(self.b)
            self.b = None

    def ok(self, r):
        if r:
            raise Difference(self.v.r_error().decode('utf-8', 'replace'))

    def start(self):
        self.ok(self.v.r_open(self.b, self.a))
        self.ok(self.v.r_replay_open(self.b))

    def stop(self):
        self.ok(self.v.r_close(self.b))

    def crash(self):
        self.ok(self.v.r_crash(self.b))

    def how(self, what, p=0, q=0, v=0, w=0):
        self.v.r_how(self.b, ('slow', 'fault', 'run', 'no loading', 'no reset', 'no referee').index(what), p, q, v, w)

    def many(self, rounds, first_run=1):
        """rounds that went right, and the error"""
        n = self.v.r_many(self.b, rounds, first_run)
        return n, '' if n == rounds else self.v.r_error().decode('utf-8', 'replace')

    def half(self, run, cycles):
        self.ok(self.v.r_half(self.b, run, cycles))

    def count(self, what):
        return self.v.r_count(self.b, ('cycles', 'lots', 'words', 'sent', 'bytes', 'recorded words', 'messages', 'vcycles', 'faults', 'rereads').index(what))
