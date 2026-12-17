// T9 (ISTRUZIONI-VERILATOR.md): main nostro attorno a un modello Verilator NON modificato, compilato solo per la misura
// (un thread, senza VPI né --public). Fa N cicli di clock (2 eval per ciclo: fronte che sale e che scende) col banco
// della fase 1 e stampa un'impronta di uscite e registri dei core letti dai campi pubblici di rootp.
// I file "vl_top.h" e "sonda.inc" (scritto da istruzioni_verilator.py dopo un grep negli header generati) definiscono:
//   CORE_TROVATI: quanti core ha trovato; CONTROLLO: ciclo dei valori confrontati con VPI; void valori(VTOP* t, std::vector<uint64_t>& v): registri dei core;
//   per il Rocket ROCKET e uint64_t mmio(VTOP* t, int i); per PicoRV32 PICO.
// Uso: vl_misura N [firmware.bin] ; stampa righe "impronta CICLO HEX", "valori CICLO v v ...", "fine ...".
#include "vl_top.h"   // scritto da istruzioni_verilator.py: header del modello e #define VTOP
#include "verilated.h"
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>
#include "sonda.inc"

static uint64_t fnv(uint64_t h, uint64_t x) {
    for (int b = 0; b < 8; ++b) { h ^= (x >> (8 * b)) & 0xFF; h *= 1099511628211ULL; }
    return h;
}

static void stampa(VTOP* t, long k) {
    std::vector<uint64_t> v;
    valori(t, v);
    uint64_t h = 1469598103934665603ULL;
    for (uint64_t x : v) h = fnv(h, x);
    std::printf("impronta %ld %016llx core %d\n", k, (unsigned long long)h, CORE_TROVATI);
    std::printf("valori %ld", k);
    for (uint64_t x : v) std::printf(" %llx", (unsigned long long)x);
    std::printf("\n");
}

int main(int argc, char** argv) {
    if (argc < 2) { std::fprintf(stderr, "uso: vl_misura N [firmware]\n"); return 2; }
    long n = std::atol(argv[1]);
    bool senza_clock = std::getenv("VL_SENZA_CLOCK") != nullptr;   // guasto della prova 3
    VerilatedContext* ctx = new VerilatedContext;
    VTOP* t = new VTOP{ctx};
#ifdef PICO
    // banco di fase1/banco/banco_pico.py, in C++: memoria da 64 KiB, risposta al ciclo dopo, reset per 8 cicli
    std::vector<uint8_t> mem(1 << 16, 0);
    if (argc < 3) { std::fprintf(stderr, "PicoRV32: manca il firmware\n"); return 2; }
    FILE* f = std::fopen(argv[2], "rb");
    if (!f) { std::fprintf(stderr, "firmware non trovato\n"); return 2; }
    size_t letti = std::fread(mem.data(), 1, mem.size(), f);
    std::fclose(f);
    (void)letti;
    int pronto = 0; uint32_t dato = 0; std::string testo; long trap = -1; bool fine_scritta = false; uint32_t fine = 0;
    t->clk = 0;
#else
    t->clock = 0;
#endif
    t->eval();
    for (long k = 0; k < n; ++k) {
#ifdef PICO
        t->resetn = k < 8 ? 0 : 1;
        t->mem_ready = pronto; t->mem_rdata = dato;
        t->pcpi_wr = 0; t->pcpi_rd = 0; t->pcpi_wait = 0; t->pcpi_ready = 0; t->irq = 0;
        t->clk = 0; t->eval();
        // osserva (uscite prima del fronte), come banco_pico.osserva
        if (k >= 8) {
            if (t->trap && trap < 0) trap = k + 1;
            if (pronto) { pronto = 0; }
            else if (t->mem_valid) {
                uint32_t a = t->mem_addr, ws = t->mem_wstrb, wd = t->mem_wdata;
                if (ws) {
                    if (a == 0x10000000u) testo += (char)(wd & 0xFF);
                    else if (a == 0x10000004u) { fine = wd; fine_scritta = true; }
                    else if (a + 4 <= mem.size()) for (int b = 0; b < 4; ++b) if (ws >> b & 1) mem[a + b] = (wd >> (8 * b)) & 0xFF;
                    dato = 0;
                } else {
                    dato = a + 4 <= mem.size() ? (uint32_t)mem[a] | (uint32_t)mem[a + 1] << 8 | (uint32_t)mem[a + 2] << 16 | (uint32_t)mem[a + 3] << 24 : 0;
                }
                pronto = 1;
            }
        }
        if (!senza_clock) { t->clk = 1; t->eval(); }
        t->clk = 0;
#else
        t->reset = k < 20 ? 1 : 0;
        if (!senza_clock) { t->clock = 1; t->eval(); }
        t->clock = 0; t->eval();
#endif
        if (k + 1 == CONTROLLO || k + 1 == n) stampa(t, k + 1);
    }
#ifdef PICO
    std::printf("fine testo ");
    for (char c : testo) std::printf(c == '\n' ? "\\n" : "%c", c);
    std::printf(" trap %ld valore %s%u\n", trap, fine_scritta ? "" : "nessuno ", fine);
#endif
#ifdef ROCKET
    uint64_t w0 = mmio(t, 0), w2 = mmio(t, 2);
    std::printf("fine segno %#llx valore %#llx mcycle %llu\n", (unsigned long long)(w0 & 0xffffffffULL),
                (unsigned long long)(w0 >> 32), (unsigned long long)(w2 & 0xffffffffULL));
#endif
    t->final();
    delete t;
    delete ctx;
    return 0;
}
