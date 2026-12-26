// G1, prova dei valori X e Z sulle porte di ingresso (revisione gstack del giro 1, M2), sul guscio generato del chip
// chip/largo.v, chiamando da C++ la funzione DPI-C generata fnxg_largo_ciclo (la stessa che chiama il modulo SV).
// Due istanze dello stesso chip, A e B, per N cicli con gli stessi ingressi a caso: ad A i valori puliti; a B gli stessi
// con bit a caso in X o Z (dove A ha 0, perché il guscio scrive X e Z come 0) e bit di avanzo a caso sopra la larghezza
// della porta (in aval e in bval). Le uscite di A e B devono essere uguali a ogni ciclo, e alla chiusura B deve dire
// di aver visto X o Z. Una terza istanza C con fnxg_largo_x_ferma deve fermarsi al primo X, con il messaggio.
// Costruzione: g++ -std=c++17 -I GEN -I QUI -I VERILATOR/include prova_x.cpp guscio_comune.cpp nomi.cpp -lmotore
// Uso: prova_x FILE.fnxm [CICLI]; esce con 0 solo se tutto è vero.
#include "guscio_largo.cpp"   // funzioni generate da genera.py per il chip largo (cartella GEN)

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

// This program has no simulator. The wrapper asks for its scope only for messages and for the access by name
extern "C" svScope svGetScope(void) { return nullptr; }
extern "C" svScope svSetScope(const svScope) { return nullptr; }

static uint64_t s = 0x9E3779B97F4A7C15ull;
static uint64_t caso() { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s; }

// ingressi di largo nell'ordine della funzione generata: rst a1 a7 a33 a64 a65 a128 a200 we wa ra
static const int W[] = {1, 1, 7, 33, 64, 65, 128, 200, 1, 4, 4};
static const int NI = 11;
static const int WO[] = {1, 7, 33, 64, 65, 128, 200, 130};   // q1 q7 q33 q64 q65 q128 q200 qm
static const int NO = 8;

struct Ingressi {
    svLogic bit[NI];                     // per le porte di 1 bit
    std::vector<svLogicVecVal> v[NI];    // per le altre
};

static int ciclo(void *g, Ingressi &in, std::vector<svBitVecVal> *o, svBit *o0) {
    return fnxg_largo_ciclo(g, in.bit[0], in.bit[1], in.v[2].data(), in.v[3].data(), in.v[4].data(), in.v[5].data(),
                            in.v[6].data(), in.v[7].data(), in.bit[8], in.v[9].data(), in.v[10].data(), o0,
                            o[1].data(), o[2].data(), o[3].data(), o[4].data(), o[5].data(), o[6].data(), o[7].data());
}

int main(int argc, char **argv) {
    if (argc < 2) { fprintf(stderr, "uso: prova_x FILE.fnxm [CICLI]\n"); return 2; }
    int cicli = argc > 2 ? atoi(argv[2]) : 3000;
    void *A = fnxg_largo_apri(argv[1]), *B = fnxg_largo_apri(argv[1]), *C = fnxg_largo_apri(argv[1]);
    if (!A || !B || !C) { fprintf(stderr, "apertura: %s\n", fnxg_largo_errore(nullptr)); return 1; }
    std::vector<svBitVecVal> oa[NO], ob[NO];
    for (int k = 1; k < NO; k++) { oa[k].assign((WO[k] + 31) / 32, 0); ob[k].assign((WO[k] + 31) / 32, 0); }
    svBit a0 = 0, b0 = 0;
    long bit_x = 0, avanzi = 0;
    for (int c = 0; c < cicli; c++) {
        Ingressi ia, ib;
        for (int k = 0; k < NI; k++) {
            int w = W[k], n = (w + 31) / 32;
            if (w == 1) {
                int v = k == 0 ? (c < 3 || caso() % 50 == 0) : (int)(caso() & 1);
                ia.bit[k] = (svLogic)v;
                ib.bit[k] = (svLogic)v;
                if (k != 0 && caso() % 8 == 0) {        // X (3) o Z (2) a B, 0 ad A
                    ia.bit[k] = 0;
                    ib.bit[k] = (svLogic)(caso() & 1 ? 3 : 2);
                    bit_x++;
                }
                continue;
            }
            ia.v[k].assign(n, {0, 0});
            ib.v[k].assign(n, {0, 0});
            for (int j = 0; j < n; j++) {
                int bits = w - 32 * j < 32 ? w - 32 * j : 32;
                uint32_t mask = bits == 32 ? 0xFFFFFFFFu : (1u << bits) - 1;
                uint32_t v = (uint32_t)caso() & mask;
                uint32_t x = caso() % 4 == 0 ? (uint32_t)caso() & (uint32_t)caso() & (uint32_t)caso() & mask : 0;
                uint32_t sopra_a = (uint32_t)caso() & ~mask, sopra_b = (uint32_t)caso() & ~mask;
                ia.v[k][j] = {v & ~x, 0};
                ib.v[k][j] = {(v & ~x) | ((uint32_t)caso() & x) | sopra_a, x | sopra_b};
                bit_x += __builtin_popcount(x);
                avanzi += sopra_a || sopra_b;
            }
        }
        if (ciclo(A, ia, oa, &a0) || ciclo(B, ib, ob, &b0)) {
            fprintf(stderr, "ciclo %d: %s %s\n", c, fnxg_largo_errore(A), fnxg_largo_errore(B));
            return 1;
        }
        bool uguali = a0 == b0;
        for (int k = 1; k < NO; k++) uguali = uguali && oa[k] == ob[k];
        if (!uguali) { printf("ciclo %d: uscite di A e B diverse\n", c); return 1; }
    }
    // C: x_ferma, un X su a7 al primo ciclo
    fnxg_largo_x_ferma(C);
    Ingressi ic;
    for (int k = 0; k < NI; k++) { ic.bit[k] = 0; ic.v[k].assign((W[k] + 31) / 32, {0, 0}); }
    ic.v[2][0] = {1, 1};
    int e = ciclo(C, ic, oa, &a0);
    std::string msg = fnxg_largo_errore(C);
    bool fermo = e != 0 && msg.find("X o Z") != std::string::npos && msg.find("a7") != std::string::npos;
    printf("%d cicli: uscite di A (ingressi puliti) e B (%ld bit in X o Z, %ld pezzi da 32 bit con bit di avanzo sopra "
           "la larghezza) uguali a ogni ciclo\n", cicli, bit_x, avanzi);
    printf("x_ferma: %s (%s)\n", fermo ? "fermato al primo X" : "NON fermato", msg.c_str());
    fflush(stdout);
    fnxg_largo_chiudi(A);
    fnxg_largo_chiudi(B);   // stampa su stderr gli ingressi con X o Z
    fnxg_largo_chiudi(C);
    return fermo ? 0 : 1;
}
