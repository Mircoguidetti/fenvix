// Banco PicoRV32 per il prototipo "lotti": lo stesso banco di fase1/banco/banco_pico.py e fase2/numeri/vl_misura.cpp
// (memoria 64 KiB, risposta al ciclo dopo, reset 8 cicli, 0x10000000 stampa, 0x10000004 valore di fine), ma per NC
// corse (corsie) insieme. Il modello è modello.h generato da genera_lotti.py; gli indirizzi dei valori vengono da
// modello.mappa. Uso: banco_pico N_CICLI NC firmware.bin modello.mappa [impronte]
// Stampa per ogni corsia: testo, trap, valore di fine, impronta dei registri; e il tempo.
#include "modello.h"
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <map>
#include <sstream>
#include <string>

#ifndef BL
#define BL 8
#endif
typedef Lotti M;

struct Voce { int off, nw; };
static std::map<std::string, Voce> ingr, usc, regs;

static void leggi_mappa(const char* p) {
    std::ifstream f(p); std::string t, n; int o, w;
    while (f >> t >> n >> o >> w) {
        if (t == "mem") { int x; f >> x; continue; }
        (t == "in" ? ingr : t == "out" ? usc : regs)[n] = {o, w};
    }
}

static uint64_t fnv(uint64_t h, uint64_t x) {
    for (int b = 0; b < 8; ++b) { h ^= (x >> (8 * b)) & 0xFF; h *= 1099511628211ULL; }
    return h;
}

int main(int argc, char** argv) {
    if (argc < 5) { std::fprintf(stderr, "uso: banco_pico N NC firmware mappa\n"); return 2; }
    long n = std::atol(argv[1]);
    int nc = std::atoi(argv[2]);
    if (nc % BL) { std::fprintf(stderr, "NC deve essere multiplo di %d\n", BL); return 2; }
    leggi_mappa(argv[4]);
    std::vector<uint8_t> fw(1 << 16, 0);
    FILE* f = std::fopen(argv[3], "rb");
    if (!f) return 2;
    size_t letti = std::fread(fw.data(), 1, fw.size(), f); (void)letti;
    std::fclose(f);
    M m(nc / BL);
    struct Corsia { std::vector<uint8_t> mem; int pronto = 0; uint32_t dato = 0; std::string testo; long trap = -1;
                    bool fs = false; uint32_t fine = 0; };
    std::vector<Corsia> cs(nc);
    for (auto& c : cs) c.mem = fw;
    const Voce I_resetn = ingr["resetn"], I_ready = ingr["mem_ready"], I_rdata = ingr["mem_rdata"];
    const Voce O_trap = usc["trap"], O_valid = usc["mem_valid"], O_addr = usc["mem_addr"], O_wstrb = usc["mem_wstrb"],
               O_wdata = usc["mem_wdata"];
    // gli altri ingressi restano 0 (pcpi_*, irq), come nel banco della fase 1
    auto t0 = std::chrono::steady_clock::now();
    for (long k = 0; k < n; ++k) {
        for (int b = 0; b < m.NB; ++b) {
            for (int l = 0; l < BL; ++l) {
                int c = b * BL + l; Corsia& s = cs[c];
                m.scrivi(I_resetn.off, c, k < 8 ? 0 : 1);
                m.scrivi(I_ready.off, c, s.pronto);
                m.scrivi(I_rdata.off, c, s.dato);
            }
            m.eval(b);
            if (k >= 8) for (int l = 0; l < BL; ++l) {
                int c = b * BL + l; Corsia& s = cs[c];
                if (m.leggi(O_trap.off, c) && s.trap < 0) s.trap = k + 1;
                if (s.pronto) { s.pronto = 0; continue; }
                if (!m.leggi(O_valid.off, c)) continue;
                uint32_t a = m.leggi(O_addr.off, c), ws = m.leggi(O_wstrb.off, c), wd = m.leggi(O_wdata.off, c);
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
            m.fronte(b);
        }
    }
    double sec = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    for (int c = 0; c < nc; ++c) {
        uint64_t h = 1469598103934665603ULL;
        for (auto& kv : regs) for (int w = 0; w < kv.second.nw; ++w) h = fnv(h, m.leggi(kv.second.off, c, w));
        if (c < 2 || c == nc - 1) {
            std::printf("corsia %d testo ", c);
            for (char ch : cs[c].testo) std::printf(ch == '\n' ? "\\n" : "%c", ch);
            std::printf(" trap %ld valore %s%u impronta %016llx\n", cs[c].trap, cs[c].fs ? "" : "nessuno ", cs[c].fine,
                        (unsigned long long)h);
        }
    }
    std::printf("tempo %.3f s, cicli %ld, corsie %d, B %d, cicli*corsie al secondo %.0f\n", sec, n, nc, BL,
                n * (double)nc / sec);
    return 0;
}
