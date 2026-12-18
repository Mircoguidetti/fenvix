"""Banchi per il chip di N PicoRV32 (multi_pico.py), uno per i lotti e uno per Verilator, con la stessa logica del
banco della fase 1 (fase1/banco/banco_pico.py, fase2/numeri/vl_misura.cpp) ripetuta per ogni core: memoria 64 KiB per
core con il firmware, risposta al ciclo dopo, reset 8 cicli, 0x10000000 stampa, 0x10000004 valore di fine.
Uso: genera_banchi_multi.py N CARTELLA   -> CARTELLA/banco_lotti.cpp, CARTELLA/banco_vl.cpp
Verilator non si tocca: banco_vl.cpp usa solo le porte pubbliche del modello generato.
Uscita di tutti e due: per corsia (Verilator: una sola) l'impronta di testo, trap e valore di fine di ogni core, e il
tempo; le impronte devono essere uguali fra i due simulatori.
"""
import os
import sys

n, cart = int(sys.argv[1]), sys.argv[2]

COMUNE = r'''
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>
struct Core { std::vector<uint8_t> mem; int pronto = 0; uint32_t dato = 0; std::string testo; long trap = -1;
              bool fs = false; uint32_t fine = 0; };
static inline void osserva(Core& s, long k, uint64_t trap, uint64_t valid, uint32_t a, uint32_t ws, uint32_t wd) {
    if (k < 8) return;
    if (trap && s.trap < 0) s.trap = k + 1;
    if (s.pronto) { s.pronto = 0; return; }
    if (!valid) return;
    if (ws) {
        if (a == 0x10000000u) s.testo += (char)(wd & 0xFF);
        else if (a == 0x10000004u) { s.fine = wd; s.fs = true; }
        else if (a + 4 <= s.mem.size()) for (int q = 0; q < 4; ++q) if (ws >> q & 1) s.mem[a + q] = (wd >> (8 * q)) & 0xFF;
        s.dato = 0;
    } else {
        s.dato = a + 4 <= s.mem.size() ? (uint32_t)s.mem[a] | (uint32_t)s.mem[a + 1] << 8 |
                 (uint32_t)s.mem[a + 2] << 16 | (uint32_t)s.mem[a + 3] << 24 : 0;
    }
    s.pronto = 1;
}
static uint64_t fnv(uint64_t h, uint64_t x) {
    for (int b = 0; b < 8; ++b) { h ^= (x >> (8 * b)) & 0xFF; h *= 1099511628211ULL; }
    return h;
}
static uint64_t impronta(const std::vector<Core>& cs, int da, int quanti) {
    uint64_t h = 1469598103934665603ULL;
    for (int j = da; j < da + quanti; ++j) {
        for (char c : cs[j].testo) h = fnv(h, (uint8_t)c);
        h = fnv(h, (uint64_t)cs[j].trap); h = fnv(h, cs[j].fine); h = fnv(h, cs[j].fs);
    }
    return h;
}
static std::vector<uint8_t> leggi_fw(const char* p) {
    std::vector<uint8_t> fw(1 << 16, 0);
    FILE* f = std::fopen(p, "rb");
    if (!f) { std::fprintf(stderr, "firmware non trovato\n"); std::exit(2); }
    size_t letti = std::fread(fw.data(), 1, fw.size(), f); (void)letti;
    std::fclose(f);
    return fw;
}
'''

lotti = ['// Generato da genera_banchi_multi.py: banco dei lotti per multi_pico con N = %d core.' % n,
         '#include "modello.h"', '#include <fstream>', '#include <map>', COMUNE,
         'static std::map<std::string, int> off;',
         'int main(int argc, char** argv) {',
         '    if (argc < 5) { std::fprintf(stderr, "uso: N_CICLI NC firmware mappa\\n"); return 2; }',
         '    long n = std::atol(argv[1]); int nc = std::atoi(argv[2]);',
         '    if (nc % Lotti::B) { std::fprintf(stderr, "NC multiplo di B\\n"); return 2; }',
         '    { std::ifstream f(argv[4]); std::string t, nm; int o, w; while (f >> t >> nm >> o >> w) { if (t == "mem") { int x; f >> x; continue; } off[t + ":" + nm] = o; } }',
         '    auto fw = leggi_fw(argv[3]);',
         f'    const int N = {n};',
         '    Lotti m(nc / Lotti::B);',
         '    std::vector<Core> cs((size_t)nc * N); for (auto& c : cs) c.mem = fw;',
         '    const int I_res = off.at("in:resetn");',
         '    std::vector<int> Ir(N), Id(N), Ot(N), Ov(N), Oa(N), Os(N), Ow(N);',
         '    for (int j = 0; j < N; ++j) { auto s = std::to_string(j);',
         '        Ir[j] = off.at("in:mem_ready_" + s); Id[j] = off.at("in:mem_rdata_" + s); Ot[j] = off.at("out:trap_" + s);',
         '        Ov[j] = off.at("out:mem_valid_" + s); Oa[j] = off.at("out:mem_addr_" + s); Os[j] = off.at("out:mem_wstrb_" + s);',
         '        Ow[j] = off.at("out:mem_wdata_" + s); }',
         '    auto t0 = std::chrono::steady_clock::now();',
         '    for (long k = 0; k < n; ++k) for (int b = 0; b < m.NB; ++b) {',
         '        for (int l = 0; l < Lotti::B; ++l) { int c = b * Lotti::B + l; m.scrivi(I_res, c, k < 8 ? 0 : 1);',
         '            for (int j = 0; j < N; ++j) { Core& s = cs[(size_t)c * N + j]; m.scrivi(Ir[j], c, s.pronto); m.scrivi(Id[j], c, s.dato); } }',
         '        m.eval(b);',
         '        for (int l = 0; l < Lotti::B; ++l) { int c = b * Lotti::B + l;',
         '            for (int j = 0; j < N; ++j) osserva(cs[(size_t)c * N + j], k, m.leggi(Ot[j], c), m.leggi(Ov[j], c),',
         '                (uint32_t)m.leggi(Oa[j], c), (uint32_t)m.leggi(Os[j], c), (uint32_t)m.leggi(Ow[j], c)); }',
         '        m.fronte(b);',
         '    }',
         '    double sec = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();',
         '    { int uguali = 0; for (int c = 0; c < nc; ++c) uguali += impronta(cs, c * N, N) == impronta(cs, 0, N);',
         '      std::printf("corsie con la stessa impronta della corsia 0: %d su %d\\n", uguali, nc); }',
         '    for (int c = 0; c < nc; ++c) if (c < 2 || c == nc - 1) std::printf("corsia %d impronta %016llx trap0 %ld testo0 %s\\n", c,',
         '        (unsigned long long)impronta(cs, c * N, N), cs[(size_t)c * N].trap, cs[(size_t)c * N].testo == "ok\\n" ? "ok" : "ALTRO");',
         '    std::printf("tempo %.3f s, cicli %ld, corsie %d, B %d, core %d, cicli*corsie al secondo %.0f\\n", sec, n, nc, Lotti::B, N, n * (double)nc / sec);',
         '    return 0;', '}']

vl = ['// Generato da genera_banchi_multi.py: banco Verilator (modello NON modificato) per multi_pico con N = %d.' % n,
      '#include "Vmulti_pico.h"', '#include "verilated.h"', COMUNE,
      'int main(int argc, char** argv) {',
      '    if (argc < 3) { std::fprintf(stderr, "uso: N_CICLI firmware\\n"); return 2; }',
      '    long n = std::atol(argv[1]); auto fw = leggi_fw(argv[2]);',
      f'    const int N = {n};',
      '    VerilatedContext* ctx = new VerilatedContext; Vmulti_pico* t = new Vmulti_pico{ctx};',
      '    std::vector<Core> cs(N); for (auto& c : cs) c.mem = fw;',
      '    t->clk = 0; t->eval();',
      '    auto t0 = std::chrono::steady_clock::now();',
      '    for (long k = 0; k < n; ++k) {',
      '        t->resetn = k < 8 ? 0 : 1;']
for j in range(n):
    vl.append(f'        t->mem_ready_{j} = cs[{j}].pronto; t->mem_rdata_{j} = cs[{j}].dato;')
vl.append('        t->clk = 0; t->eval();')
for j in range(n):
    vl.append(f'        osserva(cs[{j}], k, t->trap_{j}, t->mem_valid_{j}, t->mem_addr_{j}, t->mem_wstrb_{j}, t->mem_wdata_{j});')
vl += ['        t->clk = 1; t->eval(); t->clk = 0;', '    }',
       '    double sec = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();',
       '    std::printf("verilator impronta %016llx trap0 %ld testo0 %s\\n", (unsigned long long)impronta(cs, 0, N), cs[0].trap, cs[0].testo == "ok\\n" ? "ok" : "ALTRO");',
       '    std::printf("tempo %.3f s, cicli %ld, core %d, cicli al secondo %.0f\\n", sec, n, N, n / sec);',
       '    t->final(); delete t; delete ctx; return 0;', '}']

os.makedirs(cart, exist_ok=True)
open(os.path.join(cart, 'banco_lotti.cpp'), 'w').write('\n'.join(lotti) + '\n')
open(os.path.join(cart, 'banco_vl.cpp'), 'w').write('\n'.join(vl) + '\n')
print(f'banchi per {n} core in {cart}')
