// Lato C del guscio a mano del chip `multi` (N copie di PicoRV32), come guscio/guscio_pico.cpp: solo svdpi.h e
// l'interfaccia C del modello del motore (fase2/modello/motore.cpp, extern "C"), caricata come libreria. La mappa
// porte -> posti viene da prepara_multi.py (mappa_multi.h nella cartella di N).
// Con -DGUSCIO_ROTTO le uscite della copia N-1 sono quelle del ciclo prima: prova che il banco con N agenti prende
// un errore su una sola copia.
#include "svdpi.h"
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <sstream>
#include <string>
#include "mappa_multi.h"

extern "C" {
void *fnxm_carica(const char *testo);
const char *fnxm_errore_caricamento();
int fnxm_vcycle(void *m);
const char *fnxm_errore(void *m);
int fnxm_leggi_v(void *m, int core, int r);
void fnxm_scrivi_v(void *m, int core, int r, int x);
void fnxm_scrivi_c(void *m, int core, int r, int x);
}

static void *M = nullptr;
static uint64_t vcycle = 0;

static void scrivi(const Lista &l, uint32_t v) {
    for (int i = 0; i < l.n; i++) {
        fnxm_scrivi_v(M, l.p[i].core, l.p[i].r, (int)(v & 0xFFFF));
        fnxm_scrivi_c(M, l.p[i].core, l.p[i].r, 0);
    }
}
static uint32_t leggi(const Lista &l) {               // un posto per parola da 16 bit (padrone)
    uint32_t v = 0;
    for (int i = 0; i < l.n; i++) v |= (uint32_t)fnxm_leggi_v(M, l.p[i].core, l.p[i].r) << (16 * i);
    return v;
}

struct Uscite { uint32_t v[6]; };                      // trap, mem_valid, mem_instr, mem_addr, mem_wdata, mem_wstrb
static Uscite ora[N_COPIE], prima[N_COPIE];

static void leggi_tutte() {
    for (int i = 0; i < N_COPIE; i++)
        for (int j = 0; j < 6; j++) ora[i].v[j] = leggi(COPIE[i].out[j]);
}

extern "C" int gm_inizia(const char *file) {
    std::ifstream f(file);
    if (!f) { fprintf(stderr, "guscio: non apro %s\n", file); return 1; }
    std::stringstream s;
    s << f.rdbuf();
    M = fnxm_carica(s.str().c_str());
    if (!M) { fprintf(stderr, "guscio: %s\n", fnxm_errore_caricamento()); return 1; }
    leggi_tutte();
    for (int i = 0; i < N_COPIE; i++) prima[i] = ora[i];
    return 0;
}

extern "C" void gm_ingressi(int i, svBit resetn, svBit mem_ready, int mem_rdata) {
    scrivi(COPIE[i].in[0], resetn);
    scrivi(COPIE[i].in[1], mem_ready);
    scrivi(COPIE[i].in[2], (uint32_t)mem_rdata);
    scrivi(COPIE[i].in[3], (uint32_t)mem_rdata >> 16);
}

extern "C" int gm_vcycle() {
    for (int i = 0; i < N_COPIE; i++) prima[i] = ora[i];
    if (fnxm_vcycle(M)) { fprintf(stderr, "guscio: Vcycle %llu: %s\n", (unsigned long long)vcycle, fnxm_errore(M)); return 1; }
    vcycle++;
    leggi_tutte();
    return 0;
}

extern "C" void gm_uscite(int i, svBit *trap, svBit *valid, svBit *instr, int *addr, int *wdata, svBitVecVal *wstrb) {
#if defined(GUSCIO_ROTTO)
    const Uscite &u = (i == N_COPIE - 1) ? prima[i] : ora[i];
#else
    const Uscite &u = ora[i];
#endif
    *trap = u.v[0] & 1; *valid = u.v[1] & 1; *instr = u.v[2] & 1;
    *addr = (int)u.v[3]; *wdata = (int)u.v[4]; *wstrb = u.v[5] & 0xF;
}
