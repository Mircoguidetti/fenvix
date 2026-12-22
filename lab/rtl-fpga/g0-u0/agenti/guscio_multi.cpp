// Lato C del guscio a mano del chip `multi` (N copie di PicoRV32), come guscio/guscio_pico.cpp: solo svdpi.h e
// l'interfaccia C del modello del motore (fase2/modello/motore.cpp, extern "C"), caricata come libreria. La mappa
// porte -> posti viene da prepara_multi.py (mappa_multi.h nella cartella di N).
// Con -DGUSCIO_ROTTO le uscite della copia N-1 sono quelle del ciclo prima: prova che il banco con N agenti prende
// un errore su una sola copia.
// Modo 3 (revisione esterna del giro 2): con -DGUSCIO_REGISTRA il guscio scrive le uscite di ogni ciclo nel file
// $FNX_TRACCIA; con -DGUSCIO_RIPETI non carica il motore e rilegge quelle uscite dal file, un ciclo alla volta. Così il
// banco gira con lo stesso guscio e le stesse chiamate DPI ma senza il modello C++ del motore sulla CPU, come nel
// prodotto (dove il motore è sulla FPGA e l'host legge le uscite da un buffer). Il banco controlla l'impronta come
// sempre: un file sbagliato si vede.
#include "svdpi.h"
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <sstream>
#include <cstdlib>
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

static FILE *T = nullptr;                              // modo 3: file delle uscite
static uint32_t ingressi[N_COPIE][4];                  // modo 3: gli ingressi si tengono, come un buffer verso l'host

static void leggi_tutte() {
#if defined(GUSCIO_RIPETI)
    // dopo l'ultimo ciclo registrato (il trap) restano le ultime uscite: il banco ha già controllato tutto fino al trap
    if (fread(ora, sizeof(ora), 1, T) != 1) return;
#else
    for (int i = 0; i < N_COPIE; i++)
        for (int j = 0; j < 6; j++) ora[i].v[j] = leggi(COPIE[i].out[j]);
#if defined(GUSCIO_REGISTRA)
    fwrite(ora, sizeof(ora), 1, T);
#endif
#endif
}

extern "C" int gm_inizia(const char *file) {
#if defined(GUSCIO_REGISTRA) || defined(GUSCIO_RIPETI)
    const char *nt = getenv("FNX_TRACCIA");
    if (!nt) { fprintf(stderr, "guscio: manca FNX_TRACCIA\n"); return 1; }
#if defined(GUSCIO_REGISTRA)
    T = fopen(nt, "wb");
#else
    T = fopen(nt, "rb");
#endif
    if (!T) { fprintf(stderr, "guscio: non apro %s\n", nt); return 1; }
#endif
#if defined(GUSCIO_RIPETI)
    (void)file;
    leggi_tutte();
    for (int i = 0; i < N_COPIE; i++) prima[i] = ora[i];
    return 0;
#endif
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
#if defined(GUSCIO_RIPETI)
    ingressi[i][0] = resetn; ingressi[i][1] = mem_ready; ingressi[i][2] = (uint32_t)mem_rdata; ingressi[i][3] = 0;
    return;
#endif
    scrivi(COPIE[i].in[0], resetn);
    scrivi(COPIE[i].in[1], mem_ready);
    scrivi(COPIE[i].in[2], (uint32_t)mem_rdata);
    scrivi(COPIE[i].in[3], (uint32_t)mem_rdata >> 16);
}

extern "C" int gm_vcycle() {
    for (int i = 0; i < N_COPIE; i++) prima[i] = ora[i];
#if defined(GUSCIO_RIPETI)
    vcycle++;
    leggi_tutte();
    return 0;
#endif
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
