/* Programma dell'host della fase 3 (P9): parla con la CL (lab/rtl-fpga/fase3/rtl/fnx_cl.sv) attraverso il livello
 * piattaforma (piattaforma.h: vera sulla F2, finta in Verilator). Contratto: docs/rtl-fpga/contratti/CL.md.
 * Ogni funzione torna 0 se va bene, un FNXH_E* se no. Le regole fra due Vcycle (CL.md, regola 2) le segue chi chiama. */
#ifndef FNX_HOST_H
#define FNX_HOST_H
#include <stddef.h>
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif

enum {
  FNXH_OK = 0,
  FNXH_EPIATTAFORMA = 1,   /* una chiamata della piattaforma è fallita */
  FNXH_ETEMPO = 2,         /* tempo massimo passato (Vcycle che non finisce, contatore che non arriva) */
  FNXH_EAVVIO = 3,         /* avvio rifiutato o Vcycle non contato */
  FNXH_ECL = 4,            /* errori della CL accesi (fnxh_errori li dice) */
  FNXH_EMACCHINA = 5,      /* errori della macchina accesi */
  FNXH_EID = 6,            /* la CL non risponde con l'identità giusta */
  FNXH_EARGOMENTI = 7
};

/* apre n FPGA e controlla l'identità della CL di ognuna */
int fnxh_apri(int n);
void fnxh_chiudi(void);

/* una parola della porta dell'host con l'OCL (accesso indiretto) */
int fnxh_scrivi(int f, uint32_t a, uint64_t d);
int fnxh_leggi(int f, uint32_t a, uint64_t *d);
/* registro k della macchina con un solo accesso OCL */
int fnxh_macch_scrivi(int f, int k, uint32_t v);
int fnxh_macch_leggi(int f, int k, uint32_t *v);

/* n parole contigue della porta (un solo spazio di un solo core) con XDMA, in chiamate da al più 8 KB */
int fnxh_scrivi_blocco(int f, uint32_t a, const uint64_t *d, size_t n);
int fnxh_leggi_blocco(int f, uint32_t a, uint64_t *d, size_t n);
/* lo stesso con BAR4 (seconda strada): poi aspetta il contatore delle parole della CL, al più `ns` nanosecondi, e
 * guarda gli errori della CL e della macchina (ECL, ETEMPO, EMACCHINA; CL.md regola 9) */
int fnxh_scrivi_bar4(int f, uint32_t a, const uint64_t *d, size_t n, uint64_t ns);

/* un core: programma (np parole), lunghezza, tabella (32 voci), registri (2.048 {C, V}), memoria a 0 (w parole) */
int fnxh_carica_core(int f, int c, const uint64_t *prog, size_t np, const uint16_t *tab, const uint32_t *reg,
                     size_t w);

/* Vcycle: fnxh_avvia scrive 1 in avvio; fnxh_aspetta aspetta che Vcycle fatti salga di 1 e lo stato sia 0 (al più
 * `ns` nanosecondi), poi controlla gli errori della macchina e della CL. fnxh_vcycle = tutte e due. */
int fnxh_avvia(int f, uint32_t *nvc_prima);
int fnxh_aspetta(int f, uint32_t nvc_prima, uint64_t ns);
int fnxh_vcycle(int f, uint64_t ns);

/* buffer degli XSEND del core c: numero con l'OCL, poi le voci con XDMA ({casella, valore}), al più max */
int fnxh_xsend(int f, int c, uint32_t *voci, size_t max, size_t *n);

/* errori della macchina e della CL (si possono passare NULL) */
int fnxh_errori(int f, uint32_t *macchina, uint32_t *cl);

#ifdef __cplusplus
}
#endif
#endif
