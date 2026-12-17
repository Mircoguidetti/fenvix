// T10 (docs/rtl-fpga/fase2/DEBUG-A.md §2 punto 4): riferimento Verilator per le forme d'onda. Main nostro attorno a un
// modello Verilator NON modificato, compilato con --trace. Fa N cicli col banco della fase 1 (PicoRV32: memoria da
// 64 KiB e firmware come banco_pico.py; Rocket: reset nei primi 20 cicli) e scrive una VCD con un punto per ciclo
// per i cicli [N - W, N), preso prima del fronte: ingressi del ciclo messi, eval con clock basso, dump al tempo k.
// "vl_top.h" (scritto da debug_a.py) include l'header del modello, definisce VTOP e PICO o ROCKET.
// Uso: vl_traccia N W uscita.vcd rand_reset [firmware]
#include "vl_top.h"
#include "verilated.h"
#include "verilated_vcd_c.h"
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>

int main(int argc, char** argv) {
    if (argc < 5) { std::fprintf(stderr, "uso: vl_traccia N W uscita.vcd rand_reset [firmware]\n"); return 2; }
    long n = std::atol(argv[1]), w = std::atol(argv[2]);
    if (w <= 0 || w > n) { std::fprintf(stderr, "serve 0 < W <= N\n"); return 2; }
    VerilatedContext* ctx = new VerilatedContext;
    ctx->randReset(std::atoi(argv[4]));       // valori iniziali con --x-initial unique (fase1/banco/vlib.cpp)
    ctx->traceEverOn(true);
    VTOP* t = new VTOP{ctx};
    VerilatedVcdC* tf = nullptr;
#ifdef PICO
    std::vector<uint8_t> mem(1 << 16, 0);
    if (argc < 6) { std::fprintf(stderr, "PicoRV32: manca il firmware\n"); return 2; }
    FILE* f = std::fopen(argv[5], "rb");
    if (!f) { std::fprintf(stderr, "firmware non trovato\n"); return 2; }
    size_t letti = std::fread(mem.data(), 1, mem.size(), f);
    std::fclose(f);
    (void)letti;
    int pronto = 0; uint32_t dato = 0;
    t->clk = 0;
#else
    t->clock = 0;
#endif
    t->eval();
    for (long k = 0; k < n; ++k) {
        if (k == n - w) {
            tf = new VerilatedVcdC;
            t->trace(tf, 99);
            tf->open(argv[3]);
        }
#ifdef PICO
        t->resetn = k < 8 ? 0 : 1;
        t->mem_ready = pronto; t->mem_rdata = dato;
        t->pcpi_wr = 0; t->pcpi_rd = 0; t->pcpi_wait = 0; t->pcpi_ready = 0; t->irq = 0;
        t->clk = 0; t->eval();
        if (tf) tf->dump(static_cast<uint64_t>(k));
        if (k >= 8) {                          // banco_pico.osserva
            if (pronto) { pronto = 0; }
            else if (t->mem_valid) {
                uint32_t a = t->mem_addr, ws = t->mem_wstrb, wd = t->mem_wdata;
                if (ws) {
                    if (a != 0x10000000u && a != 0x10000004u && uint64_t(a) + 4 <= mem.size())
                        for (int b = 0; b < 4; ++b) if (ws >> b & 1) mem[a + b] = (wd >> (8 * b)) & 0xFF;
                    dato = 0;
                } else {
                    dato = uint64_t(a) + 4 <= mem.size() ? (uint32_t)mem[a] | (uint32_t)mem[a + 1] << 8 | (uint32_t)mem[a + 2] << 16 | (uint32_t)mem[a + 3] << 24 : 0;
                }
                pronto = 1;
            }
        }
        t->clk = 1; t->eval();
        t->clk = 0;
#else
        t->reset = k < 20 ? 1 : 0;
        t->clock = 0; t->eval();
        if (tf) tf->dump(static_cast<uint64_t>(k));
        t->clock = 1; t->eval();
        t->clock = 0;
#endif
    }
    if (tf) { tf->dump(static_cast<uint64_t>(n)); tf->close(); delete tf; }   // un tempo n in più: chiude l'ultimo intervallo
    t->final();
    delete t;
    delete ctx;
    return 0;
}
