// Luce giro 4: banco Verilator (non modificato: solo porte pubbliche) per FnxRocketTop. Reset alto 8 cicli, poi CICLI.
// Uso: vl CICLI
#include "VFnxRocketTop.h"
#include "verilated.h"
#include <chrono>
#include <cstdio>
#include <cstdlib>
int main(int argc, char** argv) {
    long cicli = std::atol(argv[1]);
    VerilatedContext ctx; VFnxRocketTop t(&ctx);
    auto t0 = std::chrono::steady_clock::now();
    long totale = cicli + 8;
    for (long k = 0; k < totale; ++k) {
        t.reset = k < 8; t.clock = 0; t.eval(); t.clock = 1; t.eval();
    }
    double s = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    std::printf("vivo %d\ntempo %.3f s, cicli %ld, cicli al secondo %.0f\n", (int)t.io_vivo, s, totale, totale / s);
}
