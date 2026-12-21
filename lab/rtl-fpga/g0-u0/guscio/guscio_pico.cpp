// Lato C del guscio a mano di PicoRV32 (G0). Usa solo svdpi.h (standard IEEE 1800) e l'interfaccia C del modello
// del motore (fase2/modello/motore.cpp, extern "C", la stessa che usa veloce.py), caricata come libreria.
// La mappa porte -> posti del motore viene da prepara_pico.py (mappa_pico.h).
// Con -DGUSCIO_ROTTO le uscite sono quelle del ciclo prima (un ciclo in ritardo): serve a provare che il confronto
// fra chip in Verilator e chip dietro il guscio prende un errore di tempi. Con -DGUSCIO_SOTTILE un solo bit sbagliato
// in alcuni cicli, con il firmware che finisce uguale: lo prende solo l'impronta.
#include "svdpi.h"
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <sstream>
#include <string>
#include "mappa_pico.h"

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
static uint64_t vcycle = 0;

static void scrivi(const Posto *p, int n, uint32_t v) {
    for (int i = 0; i < n; i++) {
        fnxm_scrivi_v(M, p[i].core, p[i].r, (int)(v & 0xFFFF));
        fnxm_scrivi_c(M, p[i].core, p[i].r, 0);
    }
}
static uint32_t leggi(const Posto *p, int n) {          // un posto per parola da 16 bit (padrone)
    uint32_t v = 0;
    for (int i = 0; i < n; i++) v |= (uint32_t)fnxm_leggi_v(M, p[i].core, p[i].r) << (16 * i);
    return v;
}

struct Uscite { uint32_t trap, valid, instr, addr, wdata, wstrb; };
static Uscite prima;

static Uscite leggi_uscite() {
    return {leggi(OUT_trap, N(OUT_trap)), leggi(OUT_mem_valid, N(OUT_mem_valid)),
            leggi(OUT_mem_instr, N(OUT_mem_instr)), leggi(OUT_mem_addr, N(OUT_mem_addr)),
            leggi(OUT_mem_wdata, N(OUT_mem_wdata)), leggi(OUT_mem_wstrb, N(OUT_mem_wstrb))};
}
static void metti(const Uscite &u, svBit *trap, svBit *valid, svBit *instr, int *addr, int *wdata, svBitVecVal *wstrb) {
    *trap = u.trap & 1; *valid = u.valid & 1; *instr = u.instr & 1;
    *addr = (int)u.addr; *wdata = (int)u.wdata; *wstrb = u.wstrb & 0xF;
}

extern "C" int gu_inizia(const char *file, svBit *trap, svBit *valid, svBit *instr, int *addr, int *wdata,
                         svBitVecVal *wstrb) {
    std::ifstream f(file);
    if (!f) { fprintf(stderr, "guscio: non apro %s\n", file); return 1; }
    std::stringstream s;
    s << f.rdbuf();
    M = fnxm_carica(s.str().c_str());
    if (!M) { fprintf(stderr, "guscio: %s\n", fnxm_errore_caricamento()); return 1; }
    prima = leggi_uscite();
    metti(prima, trap, valid, instr, addr, wdata, wstrb);
    return 0;
}

extern "C" int gu_ciclo(svBit resetn, svBit mem_ready, int mem_rdata, svBit pcpi_wr, int pcpi_rd, svBit pcpi_wait,
                        svBit pcpi_ready, int irq, svBit *trap, svBit *valid, svBit *instr, int *addr, int *wdata,
                        svBitVecVal *wstrb) {
    scrivi(IN_resetn_0, N(IN_resetn_0), resetn);
    scrivi(IN_mem_ready_0, N(IN_mem_ready_0), mem_ready);
    scrivi(IN_mem_rdata_0, N(IN_mem_rdata_0), (uint32_t)mem_rdata);
    scrivi(IN_mem_rdata_1, N(IN_mem_rdata_1), (uint32_t)mem_rdata >> 16);
    scrivi(IN_pcpi_wr_0, N(IN_pcpi_wr_0), pcpi_wr);
    scrivi(IN_pcpi_rd_0, N(IN_pcpi_rd_0), (uint32_t)pcpi_rd);
    scrivi(IN_pcpi_rd_1, N(IN_pcpi_rd_1), (uint32_t)pcpi_rd >> 16);
    scrivi(IN_pcpi_wait_0, N(IN_pcpi_wait_0), pcpi_wait);
    scrivi(IN_pcpi_ready_0, N(IN_pcpi_ready_0), pcpi_ready);
    scrivi(IN_irq_0, N(IN_irq_0), (uint32_t)irq);
    scrivi(IN_irq_1, N(IN_irq_1), (uint32_t)irq >> 16);
    if (fnxm_vcycle(M)) { fprintf(stderr, "guscio: Vcycle %llu: %s\n", (unsigned long long)vcycle, fnxm_errore(M)); return 1; }
    vcycle++;
    Uscite u = leggi_uscite();
#if defined(GUSCIO_ROTTO)
    metti(prima, trap, valid, instr, addr, wdata, wstrb);
#elif defined(GUSCIO_SOTTILE)
    // errore piccolo (proposto dalla revisione gstack del giro 1): nel ciclo in cui il banco risponde la porta mostra
    // mem_valid = 0 invece di 1; il motore riceve gli ingressi veri e il firmware finisce uguale: solo l'impronta
    // lo vede
    Uscite v = u;
    if (prima.valid && !mem_ready && !prima.trap && resetn) v.valid = 0;
    metti(v, trap, valid, instr, addr, wdata, wstrb);
#elif defined(GUSCIO_ISTR)
    // errore che il banco non legge (proposto dalla revisione gstack del giro 4): mem_instr sbagliato nei cicli senza
    // richiesta. L'impronta del banco non lo vede; la traccia completa (traccia.sh) sì
    Uscite v = u;
    if (!u.valid) v.instr ^= 1;
    metti(v, trap, valid, instr, addr, wdata, wstrb);
#else
    metti(u, trap, valid, instr, addr, wdata, wstrb);
#endif
    prima = u;
    return 0;
}
