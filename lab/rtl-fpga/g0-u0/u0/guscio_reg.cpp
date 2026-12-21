// U0: lato C del guscio di reg_dut (come ../guscio/guscio_pico.cpp: solo svdpi.h e l'interfaccia C del motore).
// Con -DGUSCIO_ROTTO l'uscita resta a 0 dopo ogni ciclo.
#include "svdpi.h"
#include <cstdio>
#include <fstream>
#include <sstream>
#include "mappa_reg.h"

extern "C" {
void *fnxm_carica(const char *testo);
const char *fnxm_errore_caricamento();
int fnxm_vcycle(void *m);
const char *fnxm_errore(void *m);
int fnxm_leggi_v(void *m, int core, int r);
void fnxm_scrivi_v(void *m, int core, int r, int x);
void fnxm_scrivi_c(void *m, int core, int r, int x);
}
#define N(a) (int)(sizeof(a) / sizeof((a)[0]))
static void *M = nullptr;
static void scrivi(const Posto *p, int n, int v) {
    for (int i = 0; i < n; i++) { fnxm_scrivi_v(M, p[i].core, p[i].r, v); fnxm_scrivi_c(M, p[i].core, p[i].r, 0); }
}
extern "C" int gr_inizia(const char *file, svBit *out) {
    std::ifstream f(file);
    if (!f) { fprintf(stderr, "guscio: non apro %s\n", file); return 1; }
    std::stringstream s;
    s << f.rdbuf();
    M = fnxm_carica(s.str().c_str());
    if (!M) { fprintf(stderr, "guscio: %s\n", fnxm_errore_caricamento()); return 1; }
#ifdef GUSCIO_ROTTO
    *out = 0;                   // prova del confronto: un'uscita sempre a 0 deve far fallire lo scoreboard
#else
    *out = fnxm_leggi_v(M, OUT_sig_out[0].core, OUT_sig_out[0].r) & 1;
#endif
    return 0;
}
extern "C" int gr_ciclo(svBit reset, svBit sig_in, svBit *out) {
    scrivi(IN_reset_0, N(IN_reset_0), reset);
    scrivi(IN_sig_in_0, N(IN_sig_in_0), sig_in);
    if (fnxm_vcycle(M)) { fprintf(stderr, "guscio: %s\n", fnxm_errore(M)); return 1; }
#ifdef GUSCIO_ROTTO
    *out = 0;                   // prova del confronto: un'uscita sempre a 0 deve far fallire lo scoreboard
#else
    *out = fnxm_leggi_v(M, OUT_sig_out[0].core, OUT_sig_out[0].r) & 1;
#endif
    return 0;
}
