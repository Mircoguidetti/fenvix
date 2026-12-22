/* Programma dell'host della fase 3 (P9): vedi fnx_host.h. */
#include "fnx_host.h"
#include "fnx_cl_mappa.h"
#include "piattaforma.h"
#include <string.h>

#define PROVA(x) do { if (x) return FNXH_EPIATTAFORMA; } while (0)

static int NF = 0;

static int scegli(int f) {
  if (f < 0 || f >= NF) return FNXH_EARGOMENTI;
  return pf_scegli(f) ? FNXH_EPIATTAFORMA : FNXH_OK;
}

int fnxh_apri(int n) {
  if (n < 1) return FNXH_EARGOMENTI;
  PROVA(pf_apri_n(n));
  NF = n;
  for (int f = 0; f < n; f++) {
    uint32_t id, ver;
    PROVA(pf_scegli(f));
    PROVA(pf_ocl_leggi(OCL_ID, &id));
    PROVA(pf_ocl_leggi(OCL_VERSIONE, &ver));
    if (id != CL_ID || ver != CL_VERSIONE) return FNXH_EID;
  }
  return FNXH_OK;
}

void fnxh_chiudi(void) { pf_chiudi(); NF = 0; }

int fnxh_scrivi(int f, uint32_t a, uint64_t d) {
  int e = scegli(f); if (e) return e;
  PROVA(pf_ocl_scrivi(OCL_IND_ADDR, a));
  PROVA(pf_ocl_scrivi(OCL_IND_WLO, (uint32_t)d));
  PROVA(pf_ocl_scrivi(OCL_IND_WHI, (uint32_t)(d >> 32)));
  PROVA(pf_ocl_scrivi(OCL_IND_CMD, 1));
  return FNXH_OK;
}

int fnxh_leggi(int f, uint32_t a, uint64_t *d) {
  int e = scegli(f); if (e) return e;
  uint32_t lo, hi;
  PROVA(pf_ocl_scrivi(OCL_IND_ADDR, a));
  PROVA(pf_ocl_scrivi(OCL_IND_CMD, 0));
  PROVA(pf_ocl_leggi(OCL_IND_RLO, &lo));
  PROVA(pf_ocl_leggi(OCL_IND_RHI, &hi));
  *d = ((uint64_t)hi << 32) | lo;
  return FNXH_OK;
}

int fnxh_macch_scrivi(int f, int k, uint32_t v) {
  int e = scegli(f); if (e) return e;
  if (k < 0 || k > 15) return FNXH_EARGOMENTI;
  PROVA(pf_ocl_scrivi(OCL_MACCH + 4u * (unsigned)k, v));
  return FNXH_OK;
}

int fnxh_macch_leggi(int f, int k, uint32_t *v) {
  int e = scegli(f); if (e) return e;
  if (k < 0 || k > 15) return FNXH_EARGOMENTI;
  PROVA(pf_ocl_leggi(OCL_MACCH + 4u * (unsigned)k, v));
  return FNXH_OK;
}

/* XDMA: al più 8 KB per chiamata (P9 §3.1: con il caso peggiore di 8 µs per transazione) */
int fnxh_scrivi_blocco(int f, uint32_t a, const uint64_t *d, size_t n) {
  int e = scegli(f); if (e) return e;
  size_t passo = XDMA_MAX_BYTE / 8;
  for (size_t i = 0; i < n; i += passo) {
    size_t k = n - i < passo ? n - i : passo;
    PROVA(pf_dma(0, (void *)(d + i), k * 8, PCIS_BYTE(a + i)));
  }
  return FNXH_OK;
}

int fnxh_leggi_blocco(int f, uint32_t a, uint64_t *d, size_t n) {
  int e = scegli(f); if (e) return e;
  size_t passo = XDMA_MAX_BYTE / 8;
  for (size_t i = 0; i < n; i += passo) {
    size_t k = n - i < passo ? n - i : passo;
    PROVA(pf_dma(1, d + i, k * 8, PCIS_BYTE(a + i)));
  }
  return FNXH_OK;
}

/* BAR4: pezzi da 64 byte allineati alla finestra, poi l'attesa del contatore delle parole (le scritture di BAR4 sono
 * postate: l'host non vede la risposta, P9 §3.3); una corsia scartata non si conta e si vede nel bit 0 */
int fnxh_scrivi_bar4(int f, uint32_t a, const uint64_t *d, size_t n, uint64_t ns) {
  int e = scegli(f); if (e) return e;
  uint32_t prima, ora, err;
  PROVA(pf_ocl_leggi(OCL_PAROLE, &prima));
  for (size_t i = 0; i < n;) {
    size_t k = 8 - ((a + i) % 8);                 /* fino alla fine della riga da 64 byte */
    if (k > n - i) k = n - i;
    PROVA(pf_bar4_scrivi(PCIS_BYTE(a + i), d + i, k * 8));
    i += k;
  }
  uint64_t t0 = pf_ns();
  for (;;) {
    PROVA(pf_ocl_leggi(OCL_PAROLE, &ora));
    if ((uint32_t)(ora - prima) >= (uint32_t)n) break;
    PROVA(pf_ocl_leggi(OCL_ERRORI, &err));
    if (err) return FNXH_ECL;
    if (pf_ns() - t0 > ns) return FNXH_ETEMPO;
    pf_rilassa();
  }
  PROVA(pf_ocl_leggi(OCL_ERRORI, &err));
  if (err) return FNXH_ECL;
  /* una parola arrivata a motore non fermo è contata in 0x0C ma la macchina la butta (regola 1): si vede negli errori
   * della macchina. Anche quelli accesi da prima danno EMACCHINA: nessuna funzione di fnx_host li spegne, lo fa il
   * chiamante dopo averli guardati (fnxh_macch_scrivi(f, M_ERR, bit); per la CL pf_ocl_scrivi(OCL_ERRORI, bit)) */
  PROVA(pf_ocl_leggi(OCL_MACCH + 4u * M_ERR, &err));
  return err ? FNXH_EMACCHINA : FNXH_OK;
}

int fnxh_carica_core(int f, int c, const uint64_t *prog, size_t np, const uint16_t *tab, const uint32_t *reg,
                     size_t w) {
  enum { R = 2048, P = 4096, BLOCCO = 1024 };
  if (np > P) return FNXH_EARGOMENTI;
  uint64_t buf[BLOCCO];
  int e;
  if (np && (e = fnxh_scrivi_blocco(f, A_CORE(c, SP_PROG, 0), prog, np))) return e;
  uint64_t t[TAB_LUNGHEZZA + 1];
  for (int j = 0; j < TAB_LUNGHEZZA; j++) t[j] = tab ? tab[j] : 0;
  t[TAB_LUNGHEZZA] = np;                          /* lunghezza del programma, subito dopo la tabella */
  if ((e = fnxh_scrivi_blocco(f, A_CORE(c, SP_TAB, 0), t, TAB_LUNGHEZZA + 1))) return e;
  for (int r = 0; r < R; r += BLOCCO) {
    for (int j = 0; j < BLOCCO; j++) buf[j] = reg ? reg[r + j] & 0x1FFFFu : 0;
    if ((e = fnxh_scrivi_blocco(f, A_CORE(c, SP_REG, r), buf, BLOCCO))) return e;
  }
  memset(buf, 0, sizeof buf);
  for (size_t a = 0; a < w; a += BLOCCO) {
    size_t k = w - a < BLOCCO ? w - a : BLOCCO;
    if ((e = fnxh_scrivi_blocco(f, A_CORE(c, SP_MEM, a), buf, k))) return e;
  }
  return FNXH_OK;
}

int fnxh_avvia(int f, uint32_t *nvc_prima) {
  int e;
  if ((e = fnxh_macch_leggi(f, M_NVC, nvc_prima))) return e;
  return fnxh_macch_scrivi(f, M_AVVIO, 1);
}

int fnxh_aspetta(int f, uint32_t nvc_prima, uint64_t ns) {
  int e;
  uint32_t nvc, st, em, ec;
  uint64_t t0 = pf_ns();
  /* prima lo stato, poi Vcycle fatti: i due cambiano nello stesso ciclo, quindi con lo stato già 0 il conto letto
   * dopo è quello finale (letti nell'altro ordine, un Vcycle che finisce fra le due letture sembrerebbe rifiutato) */
  for (;;) {
    if ((e = fnxh_macch_leggi(f, M_STATO, &st))) return e;
    if (st == 0) {
      if ((e = fnxh_macch_leggi(f, M_NVC, &nvc))) return e;
      if (nvc == nvc_prima + 1) break;
      return FNXH_EAVVIO;                         /* fermo e non contato (avvio rifiutato), o contato più di una volta */
    }
    if (pf_ns() - t0 > ns) return FNXH_ETEMPO;
    pf_rilassa();
  }
  if ((e = fnxh_errori(f, &em, &ec))) return e;
  if (ec) return FNXH_ECL;
  if (em) return FNXH_EMACCHINA;
  return FNXH_OK;
}

int fnxh_vcycle(int f, uint64_t ns) {
  uint32_t n0;
  int e = fnxh_avvia(f, &n0);
  return e ? e : fnxh_aspetta(f, n0, ns);
}

int fnxh_xsend(int f, int c, uint32_t *voci, size_t max, size_t *n) {
  enum { XD = 4096, BLOCCO = 1024 };
  uint64_t x, buf[BLOCCO];
  int e;
  if ((e = fnxh_leggi(f, A_CORE(c, SP_TAB, TAB_NXSEND), &x))) return e;
  if (x > XD || x > max) return FNXH_EARGOMENTI;
  *n = (size_t)x;
  for (size_t j = 0; j < *n; j += BLOCCO) {
    size_t k = *n - j < BLOCCO ? *n - j : BLOCCO;
    if ((e = fnxh_leggi_blocco(f, A_CORE(c, SP_TAB, TAB_XSEND + j), buf, k))) return e;
    for (size_t i = 0; i < k; i++) voci[j + i] = (uint32_t)buf[i];
  }
  return FNXH_OK;
}

int fnxh_errori(int f, uint32_t *macchina, uint32_t *cl) {
  int e;
  uint32_t m, c;
  if ((e = fnxh_macch_leggi(f, M_ERR, &m))) return e;
  if ((e = scegli(f))) return e;
  PROVA(pf_ocl_leggi(OCL_ERRORI, &c));
  if (macchina) *macchina = m;
  if (cl) *cl = c;
  return FNXH_OK;
}
