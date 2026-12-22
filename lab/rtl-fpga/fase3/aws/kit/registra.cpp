// Fase 3, P10: registratore delle chiamate dell'host alla piattaforma (piattaforma.h), per la traccia della
// simulazione con il kit AWS (docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md §5). Non cambia i file di P9:
// piattaforma_cl.cpp si compila con -Dpf_xxx=vero_pf_xxx e qui ci sono le pf_xxx vere, che scrivono la chiamata nel
// file $FNX_TRACCIA e passano a vero_pf_xxx. Righe del file grezzo (numeri in esadecimale):
//   W off val          scrittura OCL            R off val      lettura OCL (val = valore avuto)
//   S                  pf_rilassa (giro di attesa attiva)
//   DW byte n w...     XDMA host -> scheda, n byte, parole da 64 bit
//   DR byte n w...     XDMA scheda -> host (parole avute)
//   BW byte n w...     BAR4 in scrittura        BR byte val    BAR4 lettura da 32 bit
//   F f                pf_scegli
// Una chiamata che torna un errore si scrive come "X <nome> <codice>": il generatore si ferma.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include "piattaforma.h"

extern "C" {
int  vero_pf_apri(void);
int  vero_pf_apri_n(int n);
int  vero_pf_scegli(int f);
void vero_pf_chiudi(void);
const char *vero_pf_nome(void);
int  vero_pf_ocl_scrivi(uint32_t off, uint32_t v);
int  vero_pf_ocl_leggi(uint32_t off, uint32_t *v);
int  vero_pf_bar4_scrivi(uint64_t off, const void *dati, size_t n);
int  vero_pf_bar4_leggi32(uint64_t off, uint32_t *v);
int  vero_pf_buffer(volatile uint8_t **va, uint64_t *pa);
int  vero_pf_dma(int verso, void *dati, size_t n, uint64_t off_scheda);
int  vero_pf_metriche(struct metriche *m);
uint64_t vero_pf_ns(void);
void vero_pf_rilassa(void);
}

static FILE *traccia() {
    static FILE *f = nullptr;
    static bool provato = false;
    if (!provato) {
        provato = true;
        const char *p = getenv("FNX_TRACCIA");
        if (p && *p) f = fopen(p, "w");
    }
    return f;
}

static void parole(FILE *f, const void *dati, size_t n) {
    // n è sempre un multiplo di 8 (parole della porta da 64 bit, CL.md §3); se no il resto si scrive come errore
    const uint8_t *b = (const uint8_t *)dati;
    for (size_t i = 0; i + 8 <= n; i += 8) {
        uint64_t w;
        memcpy(&w, b + i, 8);
        fprintf(f, " %llx", (unsigned long long)w);
    }
    fputc('\n', f);
    if (n % 8) fprintf(f, "X lunghezza %zu\n", n);
}

static int esito(FILE *f, const char *nome, int rc) {
    if (f && rc) fprintf(f, "X %s %d\n", nome, rc);
    return rc;
}

extern "C" {
int pf_apri(void) { return vero_pf_apri(); }
int pf_apri_n(int n) { return vero_pf_apri_n(n); }
int pf_scegli(int x) {
    FILE *f = traccia();
    if (f) fprintf(f, "F %x\n", x);
    return esito(f, "scegli", vero_pf_scegli(x));
}
void pf_chiudi(void) { FILE *f = traccia(); if (f) fflush(f); vero_pf_chiudi(); }
const char *pf_nome(void) { return vero_pf_nome(); }
int pf_ocl_scrivi(uint32_t off, uint32_t v) {
    FILE *f = traccia();
    if (f) fprintf(f, "W %x %x\n", off, v);
    return esito(f, "ocl_scrivi", vero_pf_ocl_scrivi(off, v));
}
int pf_ocl_leggi(uint32_t off, uint32_t *v) {
    FILE *f = traccia();
    int rc = vero_pf_ocl_leggi(off, v);
    if (f) fprintf(f, "R %x %x\n", off, rc ? 0u : *v);
    return esito(f, "ocl_leggi", rc);
}
int pf_bar4_scrivi(uint64_t off, const void *dati, size_t n) {
    FILE *f = traccia();
    if (f) { fprintf(f, "BW %llx %zx", (unsigned long long)off, n); parole(f, dati, n); }
    return esito(f, "bar4_scrivi", vero_pf_bar4_scrivi(off, dati, n));
}
int pf_bar4_leggi32(uint64_t off, uint32_t *v) {
    FILE *f = traccia();
    int rc = vero_pf_bar4_leggi32(off, v);
    if (f) fprintf(f, "BR %llx %x\n", (unsigned long long)off, rc ? 0u : *v);
    return esito(f, "bar4_leggi32", rc);
}
int pf_buffer(volatile uint8_t **va, uint64_t *pa) { return vero_pf_buffer(va, pa); }
int pf_dma(int verso, void *dati, size_t n, uint64_t off_scheda) {
    FILE *f = traccia();
    if (verso == 0) {
        if (f) { fprintf(f, "DW %llx %zx", (unsigned long long)off_scheda, n); parole(f, dati, n); }
        return esito(f, "dma", vero_pf_dma(verso, dati, n, off_scheda));
    }
    int rc = vero_pf_dma(verso, dati, n, off_scheda);
    if (f) { fprintf(f, "DR %llx %zx", (unsigned long long)off_scheda, n); parole(f, dati, n); }
    return esito(f, "dma", rc);
}
int pf_metriche(struct metriche *m) { return vero_pf_metriche(m); }
uint64_t pf_ns(void) { return vero_pf_ns(); }
void pf_rilassa(void) { FILE *f = traccia(); if (f) fputs("S\n", f); vero_pf_rilassa(); }
}
