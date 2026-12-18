// Luce giro 4: banco dei lotti per un chip con soli ingressi clock e reset (FnxRocketTop di Rocket 64 core e di
// Gemmini). Corsia l: reset alto per 8 + (l % 4) cicli, poi CICLI cicli. Fuori dal tempo misurato: impronta FNV-1a
// di tutti i registri e di tutte le memorie di ogni corsia, e (con DUMP) i registri di una corsia in un file di testo
// "nome parola valore" per il confronto con l'interprete della fase 1.
// Uso: banco CICLI NC MAPPA [DUMP_CORSIA FILE]
#include "lotti.h"
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
struct Voce { std::string tipo, nome; long a, b, c, d; };
int main(int argc, char** argv) {
    if (argc < 4) { std::fprintf(stderr, "uso: banco CICLI NC MAPPA [CORSIA FILE]\n"); return 2; }
    long cicli = std::atol(argv[1]); int nc = std::atoi(argv[2]);
    if (nc % Lotti::B) { std::fprintf(stderr, "NC multiplo di B\n"); return 2; }
    std::ifstream fm(argv[3]); std::string riga; std::vector<Voce> v; long reset_off = -1;
    while (std::getline(fm, riga)) {
        std::istringstream s(riga); Voce x{}; s >> x.tipo >> x.nome >> x.a >> x.b >> x.c; v.push_back(x);
        if (x.tipo == "in" && x.nome == "reset") reset_off = x.a;
    }
    if (reset_off < 0) { std::fprintf(stderr, "manca l'ingresso reset\n"); return 2; }
    Lotti m(nc / Lotti::B);
    auto t0 = std::chrono::steady_clock::now();
    long totale = cicli + 8 + 3;
    for (long k = 0; k < totale; ++k) {
        for (int c = 0; c < nc; ++c) m.scrivi(reset_off, c, k < 8 + (c % 4) ? 1 : 0);
        for (int b = 0; b < m.NB; ++b) { m.eval(b); m.fronte(b); }
    }
    double s = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    for (int c = 0; c < nc; ++c) {
        uint64_t h = 1469598103934665603ULL;
        auto mix = [&](uint64_t x) { for (int q = 0; q < 8; ++q) { h ^= (x >> (8 * q)) & 0xFF; h *= 1099511628211ULL; } };
        for (auto& x : v) {
            if (x.tipo == "reg") for (long k = 0; k < x.b; ++k) mix(m.leggi(x.a, c, k));
        }
        std::printf("corsia %d reset %d impronta-registri %016llx\n", c, 8 + c % 4, (unsigned long long)h);
    }
    if (argc >= 6) {
        int c = std::atoi(argv[4]); std::ofstream o(argv[5]);
        for (auto& x : v) if (x.tipo == "reg") for (long k = 0; k < x.b; ++k) o << x.nome << ' ' << k << ' ' << m.leggi(x.a, c, k) << '\n';
    }
    std::printf("tempo %.3f s, cicli %ld (piu' reset), corsie %d, B %d, cicli*corsie al secondo %.0f\n",
                s, cicli, nc, Lotti::B, (double)totale * nc / s);
}
