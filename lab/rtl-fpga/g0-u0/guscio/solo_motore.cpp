// G0: il modello C++ del motore con il guscio C ma senza Verilator e senza banco SystemVerilog. Stessa memoria e
// stessi tempi di fase1/banco/banco_pico.py, scritti in C. Serve a sapere quanto costa il motore da solo per ciclo,
// così il costo del banco e del simulatore si ottiene per differenza. Usa le stesse gu_inizia e gu_ciclo del guscio.
// Uso: solo_motore PROGRAMMA.fnxm FIRMWARE.hex
#include "svdpi.h"
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <string>
#include <vector>

extern "C" int gu_inizia(const char *, svBit *, svBit *, svBit *, int *, int *, svBitVecVal *);
extern "C" int gu_ciclo(svBit, svBit, int, svBit, int, svBit, svBit, int, svBit *, svBit *, svBit *, int *, int *,
                        svBitVecVal *);

int main(int argc, char **argv) {
    if (argc != 3) { fprintf(stderr, "uso: solo_motore PROGRAMMA.fnxm FIRMWARE.hex\n"); return 2; }
    std::vector<uint8_t> m(65536, 0);
    FILE *f = fopen(argv[2], "r");
    if (!f) return 2;
    unsigned w, i = 0;
    while (fscanf(f, "%x", &w) == 1) { for (int b = 0; b < 4; b++) m[4 * i + b] = (w >> (8 * b)) & 0xFF; i++; }
    fclose(f);
    svBit trap, valid, instr;
    int addr, wdata;
    svBitVecVal wstrb;
    if (gu_inizia(argv[1], &trap, &valid, &instr, &addr, &wdata, &wstrb)) return 1;
    const unsigned RESET = 8, USCITA = 0x10000000, FINE = 0x10000004;
    svBit pronto = 0, c_resetn = 0, c_ready = 0;
    uint32_t dato = 0, fine = 0, c_rdata = 0;
    std::string testo;
    uint64_t impronta = 0xcbf29ce484222325ull;
    auto mescola = [&](uint32_t x) { for (int b = 0; b < 4; b++) { impronta ^= (x >> (8 * b)) & 0xFF; impronta *= 0x100000001b3ull; } };
    unsigned accessi = 0, scritture = 0, cicli = 0;
    auto t0 = std::chrono::steady_clock::now();
    for (unsigned k = 0; k < 1000000; k++) {
        // fronte k: il banco vede le uscite del ciclo k (quelle messe dal guscio al fronte k-1)
        if (k >= RESET) {
            mescola((uint32_t)(trap << 1 | valid));
            if (trap) { cicli = k + 1; break; }
            if (pronto) pronto = 0;
            else if (valid) {
                uint32_t a = (uint32_t)addr, mask = 0;
                for (int b = 0; b < 4; b++) if (wstrb >> b & 1) mask |= 0xFFu << (8 * b);
                mescola(a); mescola(wstrb); mescola((uint32_t)wdata & mask);
                accessi++;
                if (wstrb) {
                    scritture++;
                    if (a == USCITA) testo += (char)(wdata & 0xFF);
                    else if (a == FINE) fine = (uint32_t)wdata;
                    else if (a + 4 <= 65536) for (int b = 0; b < 4; b++) if (wstrb >> b & 1) m[a + b] = ((uint32_t)wdata >> (8 * b)) & 0xFF;
                    dato = 0;
                } else dato = a + 4 <= 65536 ? (uint32_t)m[a] | m[a + 1] << 8 | m[a + 2] << 16 | (uint32_t)m[a + 3] << 24 : 0;
                pronto = 1;
            }
        }
        // il guscio al fronte k usa gli ingressi del ciclo k (decisi dal banco al fronte k-1)
        if (gu_ciclo(c_resetn, c_ready, (int)c_rdata, 0, 0, 0, 0, 0, &trap, &valid, &instr, &addr, &wdata, &wstrb)) return 1;
        c_resetn = k + 1 >= RESET; c_ready = pronto; c_rdata = dato;          // ingressi del ciclo k+1
    }
    double s = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    bool ok = testo == "ok\n" && fine == 3331305460u && cicli == 621533 && impronta == 0x68aff4b0567ced7eull;
    printf("G0 solo motore: cicli %u, accessi %u, scritture %u, fine %u, impronta %016llx, %.3f s, %.3f us/ciclo: %s\n",
           cicli, accessi, scritture, fine, (unsigned long long)impronta, s, cicli ? s / cicli * 1e6 : 0.0,
           ok ? "OK" : "ERRORE");
    return ok ? 0 : 1;
}
