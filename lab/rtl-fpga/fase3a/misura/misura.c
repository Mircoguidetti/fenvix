/* Fase 3a: misura del viaggio FPGA -> memoria host -> FPGA con il generatore PCIM di AWS (cl_tst.sv, non modificato).
 * Piano: docs/rtl-fpga/fase3a/PIANO-3a.md (M1-M8; M9 la fa sulla_macchina.sh). Righe di uscita: "FNX|...".
 * Ogni numero del generatore è in cicli di clk_main_a0 (4 ns); quelli dell'host in ns dell'orologio dell'host.
 * Uso: misura [--base 0x0] [--campioni N] [--solo M1,M2,...]
 * Uscita: 0 se tutte le misure chieste sono finite senza ERRORE, 1 altrimenti. */
#define _GNU_SOURCE
#include "atg_registri.h"
#include "piattaforma.h"
#include <inttypes.h>
#include <pthread.h>
#include <sched.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

static uint32_t BASE = 0;          /* base OCL del generatore */
static long CAMPIONI = 10000;      /* campioni per punto di M1 e M2 */
static const char *SOLO = NULL;
static int errori = 0;
static volatile uint8_t *VA;       /* buffer host */
static uint64_t PA;
static uint64_t TEMPO_MAX_NS = 50ull * 1000 * 1000;   /* 50 ms per ogni attesa: molto oltre ogni corsa prevista */

/* Solo per le prove (banco/prove.sh): FNX_TOGLI=pulizia,conferme,azzera,istruzione,buttare toglie una regola, per far vedere
 * che senza quella regola il numero esce sbagliato. Sulla F2 non si usa mai. */
static int togli(const char *regola) {
  const char *t = getenv("FNX_TOGLI");
  return t && strstr(t, regola) != NULL;
}

#define ERRORE(...) do { printf("FNX|ERRORE|"); printf(__VA_ARGS__); printf("\n"); fflush(stdout); errori++; } while (0)

/* ---------- registri ---------- */
static int w(uint32_t off, uint32_t v) {
  if (pf_ocl_scrivi(BASE + off, v)) { ERRORE("scrittura OCL 0x%x fallita", BASE + off); return 1; }
  return 0;
}
static uint32_t r(uint32_t off) {
  uint32_t v = 0;
  if (pf_ocl_leggi(BASE + off, &v)) ERRORE("lettura OCL 0x%x fallita", BASE + off);
  return v;
}
static uint64_t r64(uint32_t off) { uint64_t lo = r(off); return lo | ((uint64_t)r(off + 4) << 32); }

static void ferma(void) { w(ATG_VIA, 0); w(ATG_AZZERA, 2); }

/* scrive l'istruzione 0 (unica) di scrittura o lettura, intera, come la sequenza AWS (utils r. 331-339) */
static void istruzione(int lettura, uint64_t ind, uint32_t dato, unsigned beat) {
  uint32_t o = lettura ? (ATG_R_INDICE - ATG_W_INDICE) : 0;
  static int gia = 0;
  if (togli("istruzione") && gia++ > 2) { w(ATG_W_DATO + o, dato); return; }   /* prova: cambia solo il dato */
  w(ATG_W_INDICE + o, 0);
  w(ATG_W_IND_BASSO + o, (uint32_t)ind);
  w(ATG_W_IND_ALTO + o, (uint32_t)(ind >> 32));
  w(ATG_W_DATO + o, dato);
  w(ATG_W_META + o, (beat - 1) & 0xff);
}

static int corsa(uint32_t via, uint64_t scritture_attese);
static void istruzione(int lettura, uint64_t ind, uint32_t dato, unsigned beat);
static uint64_t posto(long k);

/* modo, letture in volo e giri; sempre 0x0c = 2 prima di 0x14 (rilievo del giro 2).
 * Quando le letture in volo cambiano, una lettura da buttare: il generatore tiene pronto il posto scelto prima
 * (rd_tag_alloc_winner, r. 966-976), che 0x0c non azzera, e la prima lettura della corsa dopo ne avrebbe due in volo
 * (provato in banco/prove.sh: 205 cicli in meno su 500 letture da 4 KB a 1 in volo dopo 32). */
static unsigned volo_prima = 32;     /* 0x14 = 31 alla partenza */
static void prepara(uint32_t modo, unsigned in_volo, uint64_t giri_w, uint64_t giri_r) {
  if (in_volo != volo_prima && !togli("buttare")) {
    volo_prima = in_volo;
    prepara(0, in_volo, 0, 0);
    istruzione(1, posto(511), 0, 1);
    corsa(2, 0);
  }
  w(ATG_ACCESO, 1);
  w(ATG_ERRORE, 1);
  w(ATG_BRESP_ERR, 0); w(ATG_RRESP_ERR, 0);       /* scrivere li azzera (r. 1378, 1388): contano da qui */
  w(ATG_MODO, modo | ATG_MODO_ID_SALE);
  if (!togli("azzera")) w(ATG_AZZERA, 2);
  w(ATG_IN_VOLO, in_volo - 1);
  w(ATG_NUM_ISTR, 0);
  w(ATG_W_GIRI_CFG, (uint32_t)giri_w); w(ATG_W_GIRI_CFG + 4, (uint32_t)(giri_w >> 32));
  w(ATG_R_GIRI_CFG, (uint32_t)giri_r); w(ATG_R_GIRI_CFG + 4, (uint32_t)(giri_r >> 32));
}

/* l'indirizzo più alto toccato da un'istruzione con i giri in OR (r. 700, 728, 1234, 1238) deve stare nel buffer,
 * e la singola raffica non deve passare un confine di 4 KB (regola PCIM) */
static int nel_buffer(uint64_t ind, unsigned beat, uint64_t giri, unsigned spost) {
  uint64_t fine = (ind | ((giri ? giri - 1 : 0) << spost)) + (uint64_t)beat * 64;
  if (ind < PA || fine > PA + BUFFER_BYTE) { ERRORE("indirizzo fuori dal buffer: 0x%" PRIx64 "-0x%" PRIx64, ind, fine); return 0; }
  if ((ind & 4095) + (uint64_t)beat * 64 > 4096) { ERRORE("raffica oltre un confine di 4 KB a 0x%" PRIx64, ind); return 0; }
  return 1;
}

/* attesa: fine delle macchine (0x08 bit 2:0 a zero) e, con scritture, di tutte le conferme (0x80); poi errori */
static int aspetta(uint32_t via, uint64_t scritture_attese) {
  uint64_t t0 = pf_ns();
  while (r(ATG_VIA) & 7) {
    if (pf_ns() - t0 > TEMPO_MAX_NS) { ferma(); ERRORE("tempo massimo: il generatore non finisce (via %u)", via); return 1; }
    pf_rilassa();
  }
  if ((via & 1) && !togli("conferme"))
    while (r64(ATG_W_CONTE) < scritture_attese) {
      if (pf_ns() - t0 > TEMPO_MAX_NS) { ferma(); ERRORE("tempo massimo: conferme di scrittura %" PRIu64 " su %" PRIu64, r64(ATG_W_CONTE), scritture_attese); return 1; }
      pf_rilassa();
    }
  if (r(ATG_BRESP_ERR) || r(ATG_RRESP_ERR)) { ERRORE("risposte con errore: bresp %u, rresp %u (bus master spento?)", r(ATG_BRESP_ERR), r(ATG_RRESP_ERR)); return 1; }
  if (r(ATG_ERRORE) & 1) { ERRORE("confronto dei dati fallito (0xb0), indirizzo 0x%x%08x", r(0xb8), r(0xb4)); w(ATG_ERRORE, 1); return 1; }
  return 0;
}
/* "via" e attesa */
static int corsa(uint32_t via, uint64_t scritture_attese) { w(ATG_VIA, via); return aspetta(via, scritture_attese); }

/* il disegno che il generatore scrive: parola j della raffica = dato + j (r. 768, 785) */
static int disegno_giusto(uint64_t ind, uint32_t dato, unsigned beat) {
  volatile uint32_t *p = (volatile uint32_t *)(VA + (ind - PA));
  for (unsigned j = 0; j < beat * 16; j++)
    if (p[j] != dato + j) return 0;
  return 1;
}
static void scrivi_disegno(uint64_t ind, uint32_t dato, unsigned beat) {
  volatile uint32_t *p = (volatile uint32_t *)(VA + (ind - PA));
  for (unsigned j = 0; j < beat * 16; j++) p[j] = dato + j;
}
static void azzera(uint64_t ind, unsigned beat) { memset((void *)(VA + (ind - PA)), 0, (size_t)beat * 64); }

/* ---------- conti ---------- */
static int cmp_u64(const void *a, const void *b) {
  uint64_t x = *(const uint64_t *)a, y = *(const uint64_t *)b; return x < y ? -1 : x > y;
}
static void stampa(const char *nome, const char *punto, uint64_t *v, long n, const char *unita) {
  if (n <= 0) { ERRORE("%s %s: nessun campione", nome, punto); return; }
  qsort(v, (size_t)n, sizeof v[0], cmp_u64);
  printf("FNX|%s|%s|n=%ld|min=%" PRIu64 "|p50=%" PRIu64 "|p99=%" PRIu64 "|max=%" PRIu64 "|%s\n", nome, punto, n,
         v[0], v[n / 2], v[(n * 99) / 100], v[n - 1], unita);
  fflush(stdout);
}
static struct metriche met0;
static int metriche_ok(const char *nome) {
  struct metriche x;
  if (pf_metriche(&x)) { printf("FNX|AVVISO|%s: contatori della shell non letti\n", nome); return 1; }
  if (x.errori_intervallo != met0.errori_intervallo || x.errori_protocollo != met0.errori_protocollo) {
    ERRORE("%s: contatori di errore della shell saliti (intervallo %" PRIu64 "->%" PRIu64 ", protocollo %" PRIu64 "->%" PRIu64 ")",
           nome, met0.errori_intervallo, x.errori_intervallo, met0.errori_protocollo, x.errori_protocollo);
    met0 = x; return 0;
  }
  met0 = x; return 1;
}

static const unsigned BEAT[] = {1, 2, 4, 8, 16, 32, 64};
#define NBEAT (sizeof BEAT / sizeof BEAT[0])
static uint32_t seme = 0x5a000000;

/* posto del campione k: una pagina da 4 KB diversa ogni volta, dentro il buffer */
static uint64_t posto(long k) { return PA + ((uint64_t)(k % 512) << 12); }

/* corsa da buttare: scrittura + lettura di 1 beat, così 0x88 >= 0x80 e la sync mode parte pulita (regola b) */
static int pulizia(void) {
  if (togli("pulizia")) return 0;
  for (int t = 0; t < 3; t++) {
    if (r64(ATG_R_CONTE) >= r64(ATG_W_CONTE)) return 0;
    uint64_t ind = posto(511);
    uint32_t d = seme++ << 8;
    prepara(ATG_MODO_CONFRONTO | ATG_MODO_SYNC, 1, 0, 0);
    istruzione(0, ind, d, 1); istruzione(1, ind, d, 1);
    if (corsa(3, 1)) return 1;
  }
  if (r64(ATG_R_CONTE) >= r64(ATG_W_CONTE)) return 0;
  ERRORE("pulizia: letture %" PRIu64 " < conferme %" PRIu64, r64(ATG_R_CONTE), r64(ATG_W_CONTE));
  return 1;
}

/* ---------- M1: sola lettura, una alla volta ---------- */
static uint64_t m1_p50[NBEAT];
static void misura_m1(void) {
  uint64_t *v = malloc(sizeof(uint64_t) * CAMPIONI);
  for (unsigned i = 0; i < NBEAT; i++) {
    unsigned n = BEAT[i]; long ok = 0;
    for (long k = 0; k < CAMPIONI; k++) {
      uint64_t ind = posto(k); uint32_t d = (seme++) << 8;
      if (!nel_buffer(ind, n, 0, 0)) break;
      scrivi_disegno(ind, d, n);                 /* l'host prepara i dati, il generatore li legge e li confronta */
      prepara(ATG_MODO_CONFRONTO, 1, 0, 0);
      istruzione(1, ind, d, n);
      if (corsa(2, 0)) break;
      if (r64(ATG_R_RISPOSTE) != 1) { ERRORE("M1 n=%u: %" PRIu64 " raffiche di risposta invece di 1", n, r64(ATG_R_RISPOSTE)); break; }
      v[ok++] = r64(ATG_R_TEMPO);
    }
    char punto[32]; snprintf(punto, sizeof punto, "beat=%u", n);
    stampa("M1", punto, v, ok, "cicli");
    m1_p50[i] = ok ? v[ok / 2] : 0;
  }
  free(v);
  metriche_ok("M1");
}

/* ---------- M2: scrittura + conferma + rilettura degli stessi byte, un giro per campione ---------- */
static void misura_m2(void) {
  uint64_t *v = malloc(sizeof(uint64_t) * CAMPIONI);
  for (unsigned i = 0; i < NBEAT; i++) {
    unsigned n = BEAT[i]; long ok = 0; int avvisi = 0;
    for (long k = 0; k < CAMPIONI; k++) {
      uint64_t ind = posto(k); uint32_t d = (seme++) << 8;
      if (!nel_buffer(ind, n, 0, 0)) break;
      if (pulizia()) break;
      azzera(ind, n);                            /* dati vecchi tolti: se la scrittura non arriva, il confronto fallisce */
      prepara(ATG_MODO_CONFRONTO | ATG_MODO_SYNC, 1, 0, 0);
      istruzione(0, ind, d, n);                  /* istruzione intera, dati e posto nuovi a ogni campione */
      istruzione(1, ind, d, n);
      if (corsa(3, 1)) break;
      if (!disegno_giusto(ind, d, n)) { ERRORE("M2 n=%u: il buffer non ha i dati scritti dalla scheda (indirizzo fisico sbagliato?)", n); break; }
      uint64_t t = r64(ATG_R_TEMPO);
      if (m1_p50[i] && t < m1_p50[i] + 3 && avvisi++ == 0)
        printf("FNX|AVVISO|M2 beat=%u: %" PRIu64 " cicli, non più di M1 (%" PRIu64 ") + 3\n", n, t, m1_p50[i]);
      v[ok++] = t;
    }
    char punto[32]; snprintf(punto, sizeof punto, "beat=%u", n);
    stampa("M2", punto, v, ok, "cicli");
  }
  free(v);
  metriche_ok("M2");
}

/* ---------- M3 e M4: bande, 4 KB per raffica, 512 giri ---------- */
static void misura_banda(int lettura) {
  static const unsigned VOLO[] = {1, 4, 16, 32};
  unsigned giri = 512; const unsigned beat = 64;  /* 512 x 4 KB = 2 MiB: tutto il buffer, non oltre */
  if (getenv("FNX_GIRI_BANDA")) giri = (unsigned)atoi(getenv("FNX_GIRI_BANDA"));   /* solo per le prove */
  for (int cresce = 0; cresce < 2; cresce++)
    for (unsigned j = 0; j < (lettura ? 4u : 1u); j++) {
      unsigned volo = lettura ? VOLO[j] : 1;
      unsigned spost = 12, sp = cresce ? (spost << (lettura ? 16 : 8)) : 0;
      if (!nel_buffer(PA, beat, cresce ? giri : 1, spost)) return;
      if (pulizia()) return;
      prepara((cresce ? ATG_MODO_IND_GIRI : 0) | ATG_MODO_GIRI | sp, volo, giri, giri);
      istruzione(lettura, PA, seme++ << 8, beat);
      struct metriche a, z; pf_metriche(&a);
      uint64_t t0 = pf_ns();
      if (corsa(lettura ? 2 : 1, lettura ? 0 : giri)) return;
      uint64_t ns_host = pf_ns() - t0;
      pf_metriche(&z);
      uint64_t fatte = lettura ? r64(ATG_R_RISPOSTE) : r64(ATG_W_CONTE);    /* raffiche finite (0xa0 conta le raffiche, r. 1044) */
      uint64_t shell = lettura ? z.pcim_letture - a.pcim_letture : z.pcim_scritture - a.pcim_scritture;
      uint64_t t = lettura ? r64(ATG_R_TEMPO) : r64(ATG_W_TEMPO);
      if (fatte != giri) { ERRORE("M%d: %" PRIu64 " raffiche invece di %u", lettura ? 3 : 4, fatte, giri); return; }
      double gbs = t ? (double)giri * beat * 64 / (t * CICLO_NS) : 0;     /* byte / ns = GB/s */
      printf("FNX|M%d|in_volo=%u|indirizzo=%s|raffiche=%u|byte=%u|cicli=%" PRIu64 "|GB/s=%.2f|ns_host=%" PRIu64 "|contatore_shell=%" PRIu64 "\n",
             lettura ? 3 : 4, volo, cresce ? "cresce" : "fisso", giri, beat * 64, t, gbs, ns_host, shell);
      fflush(stdout);
    }
  metriche_ok(lettura ? "M3" : "M4");
}

/* ---------- M5: la scheda scrive, l'host se ne accorge (orologio dell'host) ---------- */
static void misura_m5(void) {
  long n = CAMPIONI < 2000 ? CAMPIONI : 2000, ok = 0;
  uint64_t *v = malloc(sizeof(uint64_t) * n);
  for (long k = 0; k < n; k++) {
    uint64_t ind = posto(k); uint32_t d = (seme++) << 8;
    if (pulizia()) break;
    azzera(ind, 1);
    prepara(0, 1, 0, 0);
    istruzione(0, ind, d, 1);
    volatile uint32_t *p = (volatile uint32_t *)(VA + (ind - PA));
    uint64_t t0 = pf_ns();
    w(ATG_VIA, 1);
    while (p[15] != d + 15) {                      /* l'ultima parola della riga: la riga è arrivata tutta */
      if (pf_ns() - t0 > TEMPO_MAX_NS) { ERRORE("M5: i dati non arrivano nel buffer"); ok = -1; break; }
      pf_rilassa();
    }
    if (ok < 0) break;
    v[ok++] = pf_ns() - t0;
    if (aspetta(1, 1)) break;                      /* fine della scrittura e sua conferma, poi errori */
  }
  if (ok > 0) stampa("M5", "scheda_scrive_host_vede", v, ok, "ns");
  free(v);
  metriche_ok("M5");
}

/* ---------- M6: host -> scheda con BAR4, e lettura OCL ---------- */
static void misura_m6(void) {
  long n = CAMPIONI < 2000 ? CAMPIONI : 2000, ok = 0;
  uint64_t *v = malloc(sizeof(uint64_t) * n);
  uint32_t st = 0;
  if (pf_ocl_leggi(0x300, &st) || ((st >> 1) & 3) != 3) { printf("FNX|AVVISO|M6: HBM non pronta (OCL 0x300 = 0x%x): BAR4 saltata\n", st); }
  else {
    const uint64_t HBM = 0x1000000000ull;          /* finestra HBM di BAR4 (README di cl_dram_hbm_dma) */
    uint32_t riga[16];
    for (long k = 0; k < n; k++) {
      for (int j = 0; j < 16; j++) riga[j] = (uint32_t)(seme + j);
      seme++;
      uint64_t off = HBM + (uint64_t)(k % 1024) * 64;
      uint64_t t0 = pf_ns();
      uint32_t x = 0;
      if (pf_bar4_scrivi(off, riga, 64) || pf_bar4_leggi32(off, &x)) { ERRORE("M6: BAR4 non risponde"); break; }
      uint64_t t = pf_ns() - t0;
      if (x != riga[0]) { ERRORE("M6: BAR4 riletto 0x%x invece di 0x%x", x, riga[0]); break; }
      v[ok++] = t;
    }
    if (ok > 0) stampa("M6", "bar4_scrivi64_rileggi", v, ok, "ns");
    /* banda di BAR4 per il modo con l'host: 4 KB scritti (write combining) e l'ultima parola riletta, che li spinge
     * tutti fino alla scheda prima di fermare l'orologio (le scritture PCIe non sorpassano la lettura) */
    static uint32_t blocco[1024];
    long m = n < 200 ? n : 200; ok = 0;
    for (long k = 0; k < m; k++) {
      for (int j = 0; j < 1024; j++) blocco[j] = (uint32_t)(seme + j);
      seme++;
      uint64_t off = HBM + 0x100000 + (uint64_t)(k % 64) * 4096;
      uint64_t t0 = pf_ns();
      uint32_t x = 0;
      if (pf_bar4_scrivi(off, blocco, sizeof blocco) || pf_bar4_leggi32(off + 4092, &x)) { ERRORE("M6: BAR4 4 KB non risponde"); break; }
      uint64_t t = pf_ns() - t0;
      if (x != blocco[1023]) { ERRORE("M6: BAR4 4 KB riletto 0x%x invece di 0x%x", x, blocco[1023]); break; }
      v[ok++] = t;
    }
    if (ok > 0) stampa("M6", "bar4_scrivi4K_rileggi", v, ok, "ns");
  }
  ok = 0;
  for (long k = 0; k < n; k++) { uint64_t t0 = pf_ns(); (void)r(ATG_IN_VOLO); v[ok++] = pf_ns() - t0; }
  stampa("M6", "ocl_leggi", v, ok, "ns");
  free(v);
}

/* ---------- M7: driver XDMA ---------- */
static void misura_m7(void) {
  static const size_t GR[] = {64, 4096, 65536, 1u << 20};
  void *buf = NULL;
  uint32_t st = 0;                                 /* il DMA scrive nell'HBM: come M6, prima si guarda che sia pronta */
  if (pf_ocl_leggi(0x300, &st) || ((st >> 1) & 3) != 3) { printf("FNX|AVVISO|M7: HBM non pronta (OCL 0x300 = 0x%x): DMA saltato\n", st); return; }
  if (posix_memalign(&buf, 4096, 1u << 20)) { ERRORE("M7: memoria"); return; }
  for (int verso = 0; verso < 2; verso++) {
    char riga[512]; int pos = snprintf(riga, sizeof riga, "FNX|M7|%s", verso ? "c2h" : "h2c");
    for (unsigned g = 0; g < 4; g++) {
      long n = g < 2 ? 200 : 20, ok = 0; uint64_t v[200];
      for (long k = 0; k < n; k++) {
        memset(buf, (int)k, GR[g]);
        uint64_t t0 = pf_ns();
        int e = pf_dma(verso, buf, GR[g], 0x1000000000ull);
        if (e == 2) { printf("FNX|AVVISO|M7: driver XDMA assente, misura saltata\n"); free(buf); return; }
        if (e) { ERRORE("M7: DMA %s di %zu byte fallito", verso ? "c2h" : "h2c", GR[g]); free(buf); return; }
        v[ok++] = pf_ns() - t0;
      }
      qsort(v, (size_t)ok, sizeof v[0], cmp_u64);
      pos += snprintf(riga + pos, sizeof riga - pos, "|%zuB_p50_ns=%" PRIu64, GR[g], v[ok / 2]);
    }
    printf("%s\n", riga); fflush(stdout);
  }
  free(buf);
}

/* ---------- M8: barriera fra 8 thread dell'host (orologio vero dell'host, anche nella finta) ---------- */
static pthread_barrier_t barriera;
static long GIRI_BARRIERA = 100000;
static void *thread_barriera(void *a) {
  long id = (long)a;
  cpu_set_t c; CPU_ZERO(&c); CPU_SET((int)(id % sysconf(_SC_NPROCESSORS_ONLN)), &c);
  pthread_setaffinity_np(pthread_self(), sizeof c, &c);
  for (long i = 0; i < GIRI_BARRIERA; i++) pthread_barrier_wait(&barriera);
  return NULL;
}
static uint64_t ns_veri(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return (uint64_t)t.tv_sec * 1000000000ull + t.tv_nsec; }
static void misura_m8(void) {
  const long T = 8; pthread_t th[8];
  if (getenv("FNX_GIRI_BARRIERA")) GIRI_BARRIERA = atol(getenv("FNX_GIRI_BARRIERA"));
  pthread_barrier_init(&barriera, NULL, (unsigned)T);
  uint64_t t0 = ns_veri();
  for (long i = 0; i < T; i++) pthread_create(&th[i], NULL, thread_barriera, (void *)i);
  for (long i = 0; i < T; i++) pthread_join(th[i], NULL);
  uint64_t t = ns_veri() - t0;
  pthread_barrier_destroy(&barriera);
  printf("FNX|M8|thread=8|cpu=%ld|barriere=%ld|ns_per_barriera=%.0f\n", sysconf(_SC_NPROCESSORS_ONLN), GIRI_BARRIERA, (double)t / GIRI_BARRIERA);
  fflush(stdout);
}

int main(int argc, char **argv) {
  uint32_t ocl_off[4], ocl_val[4]; int n_ocl = 0;   /* --ocl OFF=VAL: scritture OCL prima di tutto (cl_sde: 0x2000=0x8) */
  for (int i = 1; i < argc; i++) {
    if (!strcmp(argv[i], "--base") && i + 1 < argc) BASE = (uint32_t)strtoul(argv[++i], NULL, 0);
    else if (!strcmp(argv[i], "--campioni") && i + 1 < argc) CAMPIONI = atol(argv[++i]);
    else if (!strcmp(argv[i], "--solo") && i + 1 < argc) SOLO = argv[++i];
    else if (!strcmp(argv[i], "--ocl") && i + 1 < argc && n_ocl < 4) {
      char *u; ocl_off[n_ocl] = (uint32_t)strtoul(argv[++i], &u, 0);
      if (*u != '=') { fprintf(stderr, "--ocl vuole OFF=VAL\n"); return 2; }
      ocl_val[n_ocl++] = (uint32_t)strtoul(u + 1, NULL, 0);
    }
    else { fprintf(stderr, "uso: misura [--base 0x0] [--campioni N] [--solo M1,M2,...] [--ocl OFF=VAL]\n"); return 2; }
  }
  if (CAMPIONI < 1) { fprintf(stderr, "campioni < 1\n"); return 2; }
  if (pf_apri()) { ERRORE("piattaforma non aperta"); return 1; }
  printf("FNX|INIZIO_MISURA|piattaforma=%s|base=0x%x|campioni=%ld\n", pf_nome(), BASE, CAMPIONI);
  for (int k = 0; k < n_ocl; k++) {
    uint32_t v = 0;
    if (pf_ocl_scrivi(ocl_off[k], ocl_val[k]) || pf_ocl_leggi(ocl_off[k], &v)) ERRORE("OCL 0x%x non scritto", ocl_off[k]);
    else printf("FNX|OCL|0x%x=0x%x|riletto=0x%x\n", ocl_off[k], ocl_val[k], v);
  }
  if (pf_buffer(&VA, &PA)) { ERRORE("buffer host non avuto (pagine grandi riservate? root?)"); pf_chiudi(); return 1; }
  if (PA == 0 || (PA % BUFFER_BYTE)) { ERRORE("indirizzo fisico del buffer non valido: 0x%" PRIx64, PA); pf_chiudi(); return 1; }
  uint32_t volo = r(ATG_IN_VOLO);
  if (volo != 31) printf("FNX|AVVISO|0x14 alla partenza = %u invece di 31: il generatore potrebbe non essere quello del commit c0671419\n", volo);
  /* senza --solo: tutte, M7 per ultima. Sulla F2 sulla_macchina.sh fa tre chiamate (PIANO-3a.md sez. 2): M8,M6;
   * M5,M1,M2,M3,M4 (bande per ultime); M7 dopo l'installazione del driver. Con --solo, l'ordine dato */
  char lista[128];
  snprintf(lista, sizeof lista, "%s", SOLO ? SOLO : "M8,M5,M6,M1,M2,M3,M4,M7");
  int pcim = 0;                                    /* la lista ha misure del generatore PCIM (M1-M5)? */
  for (const char *c = "12345"; *c; c++) { char nome[3] = {'M', *c, 0}; if (strstr(lista, nome)) pcim = 1; }
  int pcim_ok = 1;
  if (pcim) {
    /* riscaldamento da buttare: in Verilator la prima corsa di letture dopo l'accensione dura una lettura in più
     * (banco/prove.sh, M3 a 500 giri: 134.499 contro 134.294 cicli); poi una scrittura + lettura in sync mode, che è
     * anche la prova dell'indirizzo fisico: il buffer azzerato deve avere il disegno scritto dalla scheda.
     * Se qualcosa non va, niente misure PCIM (un numero sbagliato è peggio di nessun numero). */
    int e0 = errori; uint32_t d = seme++ << 8;
    scrivi_disegno(posto(0), d, 1);
    prepara(ATG_MODO_CONFRONTO, 1, 0, 0); istruzione(1, posto(0), d, 1);
    if (!corsa(2, 0)) {
      d = seme++ << 8; azzera(posto(0), 1); prepara(ATG_MODO_CONFRONTO | ATG_MODO_SYNC, 1, 0, 0);
      istruzione(0, posto(0), d, 1); istruzione(1, posto(0), d, 1);
      if (!corsa(3, 1) && !disegno_giusto(posto(0), d, 1))
        ERRORE("prova dell'indirizzo fisico: il buffer non ha i dati scritti dalla scheda");
    }
    if (errori > e0) { pcim_ok = 0; ERRORE("riscaldamento o prova dell'indirizzo fisico falliti: misure PCIM (M1-M5) non fatte"); }
  }
  pf_metriche(&met0);
  for (char *t = strtok(lista, ","); t; t = strtok(NULL, ",")) {
    if (!pcim_ok && t[0] == 'M' && t[1] >= '1' && t[1] <= '5' && !t[2]) continue;
    if (!strcmp(t, "M1")) misura_m1(); else if (!strcmp(t, "M2")) misura_m2();
    else if (!strcmp(t, "M3")) misura_banda(1); else if (!strcmp(t, "M4")) misura_banda(0);
    else if (!strcmp(t, "M5")) misura_m5(); else if (!strcmp(t, "M6")) misura_m6();
    else if (!strcmp(t, "M7")) misura_m7(); else if (!strcmp(t, "M8")) misura_m8();
    else ERRORE("misura sconosciuta: %s", t);
  }
  ferma();
  printf("FNX|FINE_MISURA|errori=%d\n", errori);
  pf_chiudi();
  return errori ? 1 : 0;
}
