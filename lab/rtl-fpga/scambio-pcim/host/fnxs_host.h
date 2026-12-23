/* Scambio fra FPGA, la parte dell'host. Contratto: docs/rtl-fpga/scambio-pcim/SCAMBIO.md.
 *
 * Un file solo, in C. Non sa come si raggiungono i registri né come si ottiene la memoria: glielo dice chi lo usa.
 * Nessuna funzione di traffico aspetta: chi chiama gira. L'host deve sempre svuotare i suoi anelli, anche mentre aspetta di
 * mandare (regola 5): basta chiamare spesso fnxs_gira e fnxs_ricevi.
 *
 * Ordine d'uso (regola 7):  fnxs_spegni -> (rst e caricamento dei core se il trasporto non era vuoto, sempre se il programma
 * è appena partito) -> fnxs_accendi -> fnxs_manda / fnxs_ricevi / fnxs_rendi / fnxs_credito / fnxs_gira. */
#ifndef FNXS_HOST_H
#define FNXS_HOST_H
#include <stdint.h>
#include <string.h>
#ifdef __SSE4_2__
#include <nmmintrin.h>
#endif

#define FNXS_SEGNO 0x5846u
#define FNXS_IDENTITA 0x464E5853u
#define FNXS_HOST 8          /* il partecipante host nelle tabelle; nelle porte e nelle testate è 255 */
#define FNXS_MAX_RIGHE 255
#define FNXS_CODA_CREDITI 1024
enum { FNXS_R_ID = 0, FNXS_R_VERSIONE = 1, FNXS_R_COMANDO = 2, FNXS_R_STATO = 3, FNXS_R_ERRORI = 4, FNXS_R_NUMERO = 5, FNXS_R_SESSIONE = 6,
       FNXS_R_CADENZA = 7, FNXS_R_CAMP = 8, FNXS_R_CONTA = 16, FNXS_R_PARTE = 32 };
enum { FNXS_ACCESO = 1, FNXS_FERMO = 2, FNXS_NIENTE = 4 };

struct fnxs_piattaforma {                 /* le tre cose che servono da fuori */
  void *ctx;
  uint32_t (*leggi)(void *ctx, int fpga, unsigned reg);
  void (*scrivi)(void *ctx, int fpga, unsigned reg, uint32_t v);
  void (*aspetta_us)(void *ctx, unsigned us);
};

struct fnxs_host {
  struct fnxs_piattaforma p;
  int n;                                  /* FPGA di questo scambio, 1-8 */
  int tutte;                              /* FPGA della macchina che hanno il modulo, n-8: fnxs_spegni le spegne tutte, anche quelle rimaste
                                             accese da un programma di prima e che questo non usa (regola 8). Senza, fnxs_spegni dice -1 */
  int a;                                  /* log2 delle righe di un anello, 9-15 */
  uint8_t *vir[9];                        /* zona di ogni lettore (0-7 FPGA, 8 host), fnxs_zona(a) byte, allineata a fnxs_zona(a)/2 */
  uint64_t fis[9];                        /* il suo indirizzo per il bus */
  uint32_t cadenza;                       /* registro 7; 0 = i valori di partenza */
  uint32_t pos0;                          /* prima posizione: diversa da 0 solo nelle prove */
  /* stato */
  uint16_t sessione;
  struct {
    uint32_t coda, letto_da, letto, detto;  /* dove scrivo; dove è arrivato a leggere; dove leggo io; cosa gli ho detto */
    uint32_t scritta;                     /* coda del suo campanello */
    uint16_t rendi[FNXS_CODA_CREDITI]; uint32_t rw, rr;    /* crediti da ridargli */
    uint16_t avuti[FNXS_CODA_CREDITI]; uint32_t aw, ar;    /* crediti che ha ridato */
  } f[8];
  uint64_t mandati, messaggi, riletture;  /* messaggi mandati, ricevuti buoni; tentativi andati male */
  uint32_t errore;                        /* bit 0 campanello impossibile, 1 coda dei crediti piena, 2 lotto da più di 255 righe */
};

struct fnxs_lotto { uint16_t lotto, corsa; uint32_t k; unsigned righe; uint8_t d[FNXS_MAX_RIGHE * 64]; };

/* ------------------------------------------------------------------ memoria: la zona di un lettore */
static inline uint64_t fnxs_anello_byte(int a) { return (uint64_t)64 << a; }
static inline uint64_t fnxs_zona(int a) { return 16 * fnxs_anello_byte(a); }          /* 8 anelli, poi i campanelli; A = 11: 2 MiB */
static inline uint64_t fnxs_off_anello(int a, int posto) { return (uint64_t)posto * fnxs_anello_byte(a); }
static inline uint64_t fnxs_off_camp(int a) { return 8 * fnxs_anello_byte(a); }
/* il posto di chi scrive nella zona di chi legge: l'host sta al posto della FPGA stessa */
static inline int fnxs_posto(int scrive, int legge) { return scrive == FNXS_HOST ? legge : scrive; }

/* ------------------------------------------------------------------ CRC-32C, senza partenza né inversione */
static inline uint32_t fnxs_crc(uint32_t s, const void *dati, size_t n) {
  const uint8_t *b = (const uint8_t *)dati;
#ifdef __SSE4_2__
  uint64_t s64 = s;
  for (; n >= 8; n -= 8, b += 8) { uint64_t v; memcpy(&v, b, 8); s64 = _mm_crc32_u64(s64, v); }
  s = (uint32_t)s64;
#endif
  while (n--) { s ^= *b++; for (int i = 0; i < 8; i++) s = (s >> 1) ^ (0x82F63B78u & (0u - (s & 1))); }
  return s;
}

static inline uint32_t fnxs_avanti(uint32_t nuovo, uint32_t vecchio) {      /* di quanto va avanti; 0 se è uguale o più vecchio */
  uint32_t d = (nuovo - vecchio) & 0xFFFFFF;
  return d & 0x800000 ? 0 : d;
}

static inline void fnxs_suona(struct fnxs_host *h, int i) {
  uint64_t v = (uint64_t)(h->f[i].coda & 0xFFFFFF) | (uint64_t)(h->f[i].letto & 0xFFFFFF) << 24 | (uint64_t)h->sessione << 48;
  uint64_t *c = (uint64_t *)(void *)(h->vir[i] + fnxs_off_camp(h->a)) + fnxs_posto(FNXS_HOST, i);
  __atomic_store_n(c, v, __ATOMIC_RELEASE);                  /* dopo tutte le righe */
  h->f[i].detto = h->f[i].letto;
}

/* ------------------------------------------------------------------ accendere e spegnere (regole 7 e 8) */
/* Lo stato, senza il bit `niente`. Se la CL non risponde la shell può dare tutti 1 (lo fa sul BAR4, spec r. 219;
 * per l'OCL non è scritto): non è né acceso né fermo. */
static inline uint32_t fnxs_stato(struct fnxs_host *h, int i) { return h->p.leggi(h->p.ctx, i, FNXS_R_STATO) & ~(uint32_t)FNXS_NIENTE; }

static inline void fnxs_reg64(struct fnxs_host *h, int i, unsigned reg, uint64_t v) {
  h->p.scrivi(h->p.ctx, i, reg, (uint32_t)v); h->p.scrivi(h->p.ctx, i, reg + 1, (uint32_t)(v >> 32));
}

/* Punti 1 e 3. 0 = tutte ferme, la memoria si può toccare o liberare; -1 = una non si ferma entro 1 s: si ricarica l'AFI (o `tutte` è sbagliato). */
static inline int fnxs_spegni(struct fnxs_host *h) {
  int male = 0;
  if (h->tutte < h->n || h->tutte > 8) return -1;
  for (int i = 0; i < h->tutte; i++) h->p.scrivi(h->p.ctx, i, FNXS_R_COMANDO, 0);
  for (int i = 0; i < h->tutte; i++) {
    unsigned us = 0;
    while (fnxs_stato(h, i) != FNXS_FERMO && us < 1000000) { h->p.aspetta_us(h->p.ctx, 10); us += 10; }
    if (us >= 1000000) male = -1;
  }
  h->p.aspetta_us(h->p.ctx, 1000);
  return male;
}

/* Punti 4-6: azzera sempre la memoria, scrive i registri, accende. Da chiamare dopo fnxs_spegni. 0 = tutte accese;
 * -1 = no, e qualcuna può essere accesa: si rifà fnxs_spegni prima di toccare la memoria. Se una FPGA della macchina non è ferma,
 * o `a` (9-15), `n` (1-8) o `tutte` sono sbagliati, dà -1 senza toccare niente. */
static inline int fnxs_accendi(struct fnxs_host *h) {
  uint32_t s = 0;
  if (h->a < 9 || h->a > 15) return -1;
  if (h->n < 1 || h->tutte < h->n || h->tutte > 8) return -1;
  for (int i = 0; i < h->tutte; i++) if (fnxs_stato(h, i) != FNXS_FERMO) return -1;
  for (int i = 0; i < h->n; i++) {
    uint32_t v = h->p.leggi(h->p.ctx, i, FNXS_R_SESSIONE) & 0xFFFF;
    if (h->p.leggi(h->p.ctx, i, FNXS_R_ID) != FNXS_IDENTITA || h->p.leggi(h->p.ctx, i, FNXS_R_VERSIONE) != 1) return -1;
    if (v > s) s = v;
  }
  h->sessione = (uint16_t)(s >= 0xFFFF ? 1 : s + 1);
  memset(h->f, 0, sizeof h->f);
  h->mandati = h->messaggi = h->riletture = 0; h->errore = 0;
  for (int i = 0; i < 8; i++) h->f[i].coda = h->f[i].letto_da = h->f[i].letto = h->f[i].detto = h->f[i].scritta = h->pos0;
  for (int i = 0; i < 9; i++) if (i < h->n || i == FNXS_HOST) memset(h->vir[i], 0, fnxs_off_camp(h->a) + 64);
  __atomic_thread_fence(__ATOMIC_SEQ_CST);
  for (int i = 0; i < h->n; i++) {
    h->p.scrivi(h->p.ctx, i, FNXS_R_NUMERO, (uint32_t)i | (uint32_t)h->a << 8);
    h->p.scrivi(h->p.ctx, i, FNXS_R_SESSIONE, h->sessione);
    h->p.scrivi(h->p.ctx, i, FNXS_R_CADENZA, h->cadenza ? h->cadenza : 48 | 64u << 16);
    fnxs_reg64(h, i, FNXS_R_CAMP, h->fis[i] + fnxs_off_camp(h->a));
    for (int p = 0; p < 9; p++) {
      unsigned r = FNXS_R_PARTE + 8 * (unsigned)p;
      int c_e = p == FNXS_HOST || (p < h->n && p != i);
      if (c_e) {
        fnxs_reg64(h, i, r + 0, h->fis[p] + fnxs_off_anello(h->a, fnxs_posto(i, p)));
        fnxs_reg64(h, i, r + 2, h->fis[i] + fnxs_off_anello(h->a, fnxs_posto(p, i)));
        fnxs_reg64(h, i, r + 4, h->fis[p] + fnxs_off_camp(h->a));
      }
      h->p.scrivi(h->p.ctx, i, r + 6, (uint32_t)c_e);
    }
  }
  for (int i = 0; i < h->n; i++) {
    h->p.scrivi(h->p.ctx, i, FNXS_R_COMANDO, 1);
    if (fnxs_stato(h, i) != FNXS_ACCESO) return -1;
  }
  return 0;
}

/* ------------------------------------------------------------------ traffico */
static inline void fnxs_guarda(struct fnxs_host *h, int i) {
  uint64_t v = __atomic_load_n((uint64_t *)(void *)(h->vir[FNXS_HOST] + fnxs_off_camp(h->a)) + i, __ATOMIC_ACQUIRE);
  if ((v >> 48) != h->sessione) return;
  uint32_t coda = (uint32_t)(v & 0xFFFFFF), letto = (uint32_t)(v >> 24 & 0xFFFFFF);
  if (fnxs_avanti(coda, h->f[i].scritta)) {
    if (((coda - h->f[i].letto) & 0xFFFFFF) <= (1u << h->a)) h->f[i].scritta = coda; else h->errore |= 1;
  }
  uint32_t d = fnxs_avanti(letto, h->f[i].letto_da);
  if (d) { if (d <= ((h->f[i].coda - h->f[i].letto_da) & 0xFFFFFF)) h->f[i].letto_da = letto; else h->errore |= 1; }
}

/* Un messaggio alla FPGA i, con i crediti che le si devono. 1 = partito, 0 = non c'è posto adesso, -1 = più di 255 righe: non parte mai.
 * righe = 0: solo crediti. */
static inline int fnxs_manda(struct fnxs_host *h, int i, uint16_t lotto, uint16_t corsa, uint32_t k, unsigned righe, const void *dati) {
  if (righe > FNXS_MAX_RIGHE) { h->errore |= 4; return -1; }
  fnxs_guarda(h, i);
  uint32_t giro = 1u << h->a, usati = (h->f[i].coda - h->f[i].letto_da) & 0xFFFFFF;
  if (usati + 1 + righe > giro) return 0;
  uint8_t *an = h->vir[i] + fnxs_off_anello(h->a, fnxs_posto(FNXS_HOST, i));
  uint32_t pos = h->f[i].coda, n = h->f[i].rw - h->f[i].rr, crc = 0xFFFFFFFFu;
  uint8_t t[64];
  if (n > 16) n = 16;
  for (unsigned r = 0; r < righe; r++) {
    const uint8_t *d = (const uint8_t *)dati + 64 * (size_t)r;
    crc = fnxs_crc(crc, d, 64);
    memcpy(an + 64 * (uint64_t)((pos + 1 + r) & (giro - 1)), d, 64);
  }
  memset(t, 0, 64);
  uint32_t w0 = FNXS_SEGNO | (uint32_t)h->sessione << 16, w1 = (pos & 0xFFFFFF) | 255u << 24, w2 = lotto | (uint32_t)corsa << 16;
  memcpy(t, &w0, 4); memcpy(t + 4, &w1, 4); memcpy(t + 8, &w2, 4); memcpy(t + 12, &k, 4);
  t[16] = (uint8_t)righe; t[17] = (uint8_t)n;
  for (uint32_t j = 0; j < n; j++) memcpy(t + 32 + 2 * j, &h->f[i].rendi[(h->f[i].rr + j) % FNXS_CODA_CREDITI], 2);
  crc = ~fnxs_crc(crc, t, 64);
  memcpy(t + 20, &crc, 4);
  memcpy(an + 64 * (uint64_t)(pos & (giro - 1)), t, 64);
  h->f[i].rr += n;
  h->f[i].coda = (pos + 1 + righe) & 0xFFFFFF;
  h->mandati++;
  fnxs_suona(h, i);
  return 1;
}

/* Il prossimo lotto della FPGA i, se c'è. 1 = eccolo, 0 = niente. I crediti che porta finiscono in fnxs_credito. */
static inline int fnxs_ricevi(struct fnxs_host *h, int i, struct fnxs_lotto *l) {
  const uint8_t *an = h->vir[FNXS_HOST] + fnxs_off_anello(h->a, i);
  uint32_t giro = 1u << h->a;
  fnxs_guarda(h, i);
  for (;;) {
    uint32_t pos = h->f[i].letto, resto = (h->f[i].scritta - pos) & 0xFFFFFF, w0, w1, w2, crc, c;
    uint8_t t[64];
    if (!resto) return 0;
    memcpy(t, an + 64 * (uint64_t)(pos & (giro - 1)), 64);
    memcpy(&w0, t, 4); memcpy(&w1, t + 4, 4); memcpy(&w2, t + 8, 4); memcpy(&crc, t + 20, 4);
    unsigned righe = t[16], n = t[17];
    int bene = w0 == (FNXS_SEGNO | (uint32_t)h->sessione << 16) && w1 == (pos | (uint32_t)i << 24) && n <= 16 && 1 + righe <= resto;
    if (bene) {
      c = 0xFFFFFFFFu;
      for (unsigned r = 0; r < righe; r++) {
        memcpy(l->d + 64 * (size_t)r, an + 64 * (uint64_t)((pos + 1 + r) & (giro - 1)), 64);
        c = fnxs_crc(c, l->d + 64 * (size_t)r, 64);
      }
      memset(t + 20, 0, 4);
      bene = ~fnxs_crc(c, t, 64) == crc;
    }
    if (!bene) { h->riletture++; return 0; }                 /* la memoria non ha ancora tutto: si riprova alla prossima chiamata */
    if (h->f[i].aw - h->f[i].ar + n > FNXS_CODA_CREDITI) { h->errore |= 2; return 0; }
    for (unsigned j = 0; j < n; j++) memcpy(&h->f[i].avuti[h->f[i].aw++ % FNXS_CODA_CREDITI], t + 32 + 2 * j, 2);
    h->f[i].letto = (pos + 1 + righe) & 0xFFFFFF;
    h->messaggi++;
    if (((h->f[i].letto - h->f[i].detto) & 0xFFFFFF) >= giro / 4) fnxs_suona(h, i);
    if (righe) {
      l->lotto = (uint16_t)w2; l->corsa = (uint16_t)(w2 >> 16); l->righe = righe; memcpy(&l->k, t + 12, 4);
      return 1;
    }
  }
}

/* Un credito da ridare alla FPGA i: parte con il prossimo lotto, o con fnxs_gira. 0 = la coda è piena (errore di chi chiama). */
static inline int fnxs_rendi(struct fnxs_host *h, int i, uint16_t lotto) {
  if (h->f[i].rw - h->f[i].rr >= FNXS_CODA_CREDITI) { h->errore |= 2; return 0; }
  h->f[i].rendi[h->f[i].rw++ % FNXS_CODA_CREDITI] = lotto;
  return 1;
}

/* Un credito che la FPGA i ha ridato. 1 = eccolo, 0 = nessuno. */
static inline int fnxs_credito(struct fnxs_host *h, int i, uint16_t *lotto) {
  if (h->f[i].aw == h->f[i].ar) return 0;
  *lotto = h->f[i].avuti[h->f[i].ar++ % FNXS_CODA_CREDITI];
  return 1;
}

/* Manda da soli i crediti che nessun lotto ha portato. Da chiamare a ogni giro del programma. */
static inline void fnxs_gira(struct fnxs_host *h) {
  for (int i = 0; i < h->n; i++)
    while (h->f[i].rw != h->f[i].rr && fnxs_manda(h, i, 0, 0, 0, 0, 0) == 1) {}
}

/* L'host non ha più crediti da ridare. Che il trasporto sia vuoto lo dicono i crediti tornati, di tutti i lotti (ISA v4 §5.6). */
static inline int fnxs_niente(struct fnxs_host *h) {
  for (int i = 0; i < h->n; i++) if (h->f[i].rw != h->f[i].rr) return 0;
  return 1;
}
#endif
