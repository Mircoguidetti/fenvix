/* How long a 64-byte message takes from one FPGA to another through the memory of the host, on F2, with the public image of AWS: no circuit of ours.
 *
 * The reader B reads the same line again and again (generator of AWS, cl_tst.sv, reads in a loop) and compares it with the OLD value; the writer A writes
 * the NEW value once. The first answer that is not the old value stops B, and B's own timer stops when its last answers are in. On the host:
 *     timer(B)  =  (tw - tr)  +  (cA - cB)  +  trip  +  tail(B)
 * tr, tw: when the host gives the start to B and to A; cA, cB: how long a start takes to reach them; tail: what the timer still counts after the news.
 *   - cA - cB goes away by doing it both ways (A to B and B to A) and taking the mean. With A = B it is zero.
 *   - tail(B) is measured on the same board: the new value is already there, so timer = one read + tail; one read is measured alone.
 *     One read in flight: the tail is always the one read that leaves before the generator stops, so the MEAN is exact; min, max and percentiles also have in them
 *     how much that read changes from one time to the next. "mean_approx": with the load (the tail is measured without the reads of A), or if the host is not quiet;
 *     "at_most_approx", with more reads in flight.
 *     More reads in flight: from a standstill the reads leave all together and the tail is the shortest there is;
 *     when they are spread out it can be up to one read longer. The trip printed is then AT MOST that much, and at least that less one read.
 * trip: from the start of the write inside A to the news inside B, with the wait for the next read in it.
 * nowait (one read in flight only): the mean less half a read, that is, less the mean wait: what a reader that never waits would see.
 *
 *   trip [--boards N] [--samples N] [--inflight 1,16,64,256] [--pairs 0-0,0-1] [--load] [--raw FILE]        lines "FNX|TRIP|..." on the output, times in ns
 * Exit: 0 all measures done without an error, 1 otherwise. */
#include "boards.h"
#include "../fase3a/misura/atg_registri.h"
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define FAIL(...) do { errors++; if (errors <= 20) { printf("FNX|ERRORE|trip|"); printf(__VA_ARGS__); printf("\n"); fflush(stdout); } } while (0)
#define LINES 256                                                             /* lines used for the news, one per 4 KiB page; the load uses the other half */
#define FOREVER 0x7fffffffu
#define RAM_INDEX 0x060
#define RAM_DATA 0x06c
#define ERR_INDEX 0x0bc
#define WAIT_NS 20e6

static volatile uint8_t *va;
static uint64_t pa;
static int errors, load;
static long samples = 20000, disturbed;
static double period = 1000;                                                  /* of the reads, ns: the write falls anywhere in two whole periods */
static uint32_t seed = 0x01000000;
static uint64_t rng = 88172645463325252ull;
static FILE *raw;

static void w(int b, uint32_t off, uint32_t v) { if (bd_write(b, off, v)) FAIL("board %d: write 0x%x", b, off); }
static uint32_t r(int b, uint32_t off) { uint32_t v = 0; if (bd_read(b, off, &v)) FAIL("board %d: read 0x%x", b, off); return v; }
static double rnd(void) { rng ^= rng << 13; rng ^= rng >> 7; rng ^= rng << 17; return (double)(rng >> 11) / 9007199254740992.0; }

static void instruction(int b, int reads, uint64_t addr, uint32_t data, unsigned beats) {
  uint32_t o = reads ? ATG_R_INDICE - ATG_W_INDICE : 0;
  w(b, ATG_W_INDICE + o, 0);
  w(b, ATG_W_IND_BASSO + o, (uint32_t)addr); w(b, ATG_W_IND_ALTO + o, (uint32_t)(addr >> 32));
  w(b, ATG_W_DATO + o, data); w(b, ATG_W_META + o, beats - 1);
}
static void loops(int b, uint32_t writes, uint32_t reads) {
  w(b, ATG_W_GIRI_CFG, writes); w(b, ATG_W_GIRI_CFG + 4, 0); w(b, ATG_R_GIRI_CFG, reads); w(b, ATG_R_GIRI_CFG + 4, 0);
}
static int quiet(int b) {                                                     /* both machines stopped and every answer in */
  double t0 = bd_ns();
  while (r(b, ATG_VIA) & 7) { if (bd_ns() - t0 > WAIT_NS && (r(b, ATG_VIA) & 7)) { w(b, ATG_VIA, 0); FAIL("board %d does not stop", b); return 1; } bd_pause(); }
  return 0;
}
static int setup(int b, int compare, unsigned inflight, uint32_t writes, uint32_t reads) {
  w(b, ATG_VIA, 0);
  if (quiet(b)) return 1;
  w(b, ATG_ACCESO, 1); w(b, ATG_ERRORE, 1);
  w(b, ATG_MODO, (compare ? ATG_MODO_CONFRONTO : 0) | ATG_MODO_GIRI | ATG_MODO_ID_SALE);
  w(b, ATG_AZZERA, 2); w(b, ATG_IN_VOLO, inflight - 1); w(b, ATG_NUM_ISTR, 0);
  loops(b, writes, reads);
  /* the generator keeps the tag chosen before the change of inflight: one read thrown away (fase3a/misura/misura.c, prepara) */
  uint32_t d = r(b, ATG_R_GIRI_CFG); (void)d;
  loops(b, writes, 1); instruction(b, 1, pa, 0, 1); w(b, ATG_VIA, 2);
  if (quiet(b)) return 1;
  w(b, ATG_ERRORE, 1); w(b, ATG_BRESP_ERR, 0); w(b, ATG_RRESP_ERR, 0);
  loops(b, writes, reads);
  return 0;
}

static volatile uint32_t *line(long k) { return (volatile uint32_t *)(va + (size_t)(k % LINES) * 4096); }
static uint64_t line_pa(long k) { return pa + (uint64_t)(k % LINES) * 4096; }
static void fill(long k, uint32_t v) { for (int j = 0; j < 16; j++) line(k)[j] = v + (uint32_t)j; bd_flush(line(k)); }
static uint64_t load_pa(int b, int reads) { return pa + (uint64_t)(LINES + 16 * b + (reads ? 8 : 0)) * 4096; }

/* The answer that stopped the reader: every word new, or every word old and the rest torn? */
static int torn(int b, uint32_t fresh) {
  uint32_t at = r(b, ERR_INDEX) & 31;
  for (uint32_t j = 0; j < 16; j++) { w(b, RAM_INDEX, at << 8 | j); if (r(b, RAM_DATA) != fresh + j) return 1; }
  return 0;
}
static void wait_ns(double t0, double d) { while (bd_ns() - t0 < d) bd_pause(); }

/* Gives a start and returns when: < 0 if the host was interrupted there (the hour of the start is then not known, and the sample is taken again). */
static double limit_ns = 1e9, took[256];
static long taken;
static int loose;                                                             /* the limit had to be wide: the host is not quiet, and the mean may not be exact */
static double start(int b, uint32_t v) { double t = bd_ns(), t1; w(b, ATG_VIA, v); bd_push(); t1 = bd_ns() - t; if (taken < 256) took[taken++] = t1; return t1 <= limit_ns ? t : -1; }

/* One start of the reader. a < 0: the news is already there (tail). Result in ns; FAILED or AGAIN if there is none. */
#define FAILED -1e18
#define AGAIN -2e18
static double shot(int a, int b, long k) {
  uint32_t old = seed, fresh = seed + 0x100; seed += 0x200;
  double tr, tw, t0;
  fill(k, a < 0 ? fresh : old);
  instruction(b, 1, line_pa(k), old, 1);
  w(b, ATG_ERRORE, 1);
  if (a >= 0) instruction(a, 0, line_pa(k), fresh, 1);
  if (load && b != a) {                                                       /* traffic against the news: B writes, A reads, 4 KiB at a time, as fast as they can */
    instruction(b, 0, load_pa(b, 0), 0, 64); w(b, ATG_VIA, 1);
    if (a >= 0) { instruction(a, 1, load_pa(a, 1), 0, 64); w(a, ATG_VIA, 2); }
  }
  (void)r(b, ATG_IN_VOLO); if (a >= 0) (void)r(a, ATG_IN_VOLO);               /* everything above has arrived */
  t0 = bd_ns(); wait_ns(t0, load ? 4000 : 200);
  tr = start(b, load && b != a ? 3 : 2);
  tw = tr;
  if (a >= 0) {
    wait_ns(bd_ns(), 3000 + 2 * period * rnd());                                         /* reads going at their own pace; the write falls anywhere between two of them */
    tw = start(a, a == b || load ? 3 : 1);
  }
  t0 = bd_ns();
  while (r(b, ATG_VIA) & 6) if (bd_ns() - t0 > WAIT_NS && (r(b, ATG_VIA) & 6)) { FAIL("board %d never saw the news", b); w(b, ATG_VIA, 0); quiet(b); if (a >= 0) { w(a, ATG_VIA, 0); quiet(a); } return FAILED; }
  double timer = (double)r(b, ATG_R_TEMPO) * CICLO_NS;
  if (load && a >= 0 && a != b) w(a, ATG_VIA, 0);
  if (quiet(b) || (a >= 0 && quiet(a))) return FAILED;
  if (!(r(b, ATG_ERRORE) & 1)) { FAIL("board %d stopped without the news", b); return FAILED; }
  if (torn(b, fresh)) { FAIL("%d-%d sample %ld: a line arrived in pieces", a, b, k); return FAILED; }
  if (a >= 0 && (tr < 0 || tw < 0)) return AGAIN;                             /* a < 0: the hours are not used */
  return timer - (tw - tr);
}

static int cmp(const void *x, const void *y) { double p = *(const double *)x, q = *(const double *)y; return p < q ? -1 : p > q; }
static double at(const double *v, long n, double q) { long i = (long)(q * (double)n); return v[i < n ? i : n - 1]; }
static double middle(const double *v, long n) { return at(v, n, 0.5); }
static double body(const double *v, long n) { double s = 0; long i = n / 10, m = 0; for (; i < n - n / 10; i++, m++) s += v[i]; return s / (double)m; }     /* mean without the ends */

static double average(const double *v, long n) { double s = 0; for (long i = 0; i < n; i++) s += v[i]; return s / (double)n; }

/* How long a start takes on the host, in the very conditions of the samples: the limit is just above, so a pause that stays hidden in a sample is shorter
 * than the limit, which is printed. If too many samples are thrown away the limit was too tight: it is doubled, the run is not lost. */
static long again;
static int learn_limit(int a, int b) {
  long n = samples / 2 < 100 ? samples / 2 + 1 : 100;
  limit_ns = 1e9; taken = 0; again = 0;
  for (long k = 0; k < n; k++) if (shot(a, b, k) == FAILED) return 1;
  qsort(took, (size_t)taken, sizeof *took, cmp);
  double p95 = 1.2 * at(took, taken, 0.95);
  limit_ns = 2 * middle(took, taken) + 50; loose = p95 > 2 * (2 * at(took, taken, 0.1) + 50);   /* the 10th percentile: half of the starts may be slow */
  if (p95 > limit_ns) limit_ns = p95;
  return 0;
}
static double sample(int a, int b, long k) {
  double x;
  while ((x = shot(a, b, k)) == AGAIN) { disturbed++; if (++again > 100 + samples / 10) { limit_ns *= 2; again = 0; loose = 1; } }
  return x;
}

/* One read alone, and the tail of board b with these settings. */
static int tail_of(int b, unsigned inflight, double *one, double *tail) {
  long n = samples < 2000 ? samples : 2000, ok = 0;
  double *v = malloc(sizeof *v * (size_t)n);
  if (setup(b, 1, 1, load ? FOREVER : 1, 1)) { free(v); return 1; }
  for (long k = 0; k < n; k++) {
    uint32_t d = seed; seed += 0x200;
    fill(k, d); instruction(b, 1, line_pa(k), d, 1);
    if (load) { instruction(b, 0, load_pa(b, 0), 0, 64); w(b, ATG_VIA, 1); (void)r(b, ATG_IN_VOLO); double t0 = bd_ns(); wait_ns(t0, 4000); }
    w(b, ATG_VIA, load ? 3 : 2);
    double t0 = bd_ns();
    while (r(b, ATG_VIA) & 6) if (bd_ns() - t0 > WAIT_NS && (r(b, ATG_VIA) & 6)) { FAIL("board %d: one read never ends", b); break; }
    v[ok++] = (double)r(b, ATG_R_TEMPO) * CICLO_NS;
    if (load) { w(b, ATG_VIA, 0); if (quiet(b)) break; }
  }
  if (r(b, ATG_ERRORE) & 1) FAIL("board %d: one read, wrong data", b);
  if (ok < n) { free(v); return 1; }
  qsort(v, (size_t)ok, sizeof *v, cmp); *one = inflight == 1 ? average(v, ok) : body(v, ok); period = *one;
  if (setup(b, 1, inflight, load ? FOREVER : 1, FOREVER)) { free(v); return 1; }
  for (ok = 0; ok < n; ok++) if ((v[ok] = sample(-1, b, ok)) == FAILED) { free(v); return 1; }
  qsort(v, (size_t)ok, sizeof *v, cmp); *tail = (inflight == 1 ? average(v, ok) : body(v, ok)) - *one;
  printf("FNX|TRIP|tail|board=%d|inflight=%u|load=%d|one_read=%.0f|tail=%.0f|p1=%.0f|p99=%.0f\n", b, inflight, load, *one, *tail, at(v, ok, 0.01) - *one, at(v, ok, 0.99) - *one);
  free(v);
  return 0;
}

/* n samples from a to b: v = timer - (tw - tr) - tail, sorted. Still has cA - cB in it when a != b. */
static int one_way(int a, int b, unsigned inflight, double tail, double *v) {
  if (a != b && setup(a, 0, load ? 32 : 1, 1, load ? FOREVER : 1)) return 1;
  if (setup(b, 1, inflight, load && a != b ? FOREVER : 1, FOREVER)) return 1;
  if (learn_limit(a, b)) return 1;
  for (long k = 0; k < samples; k++) {
    double x = sample(a, b, k);
    if (x == FAILED) return 1;
    v[k] = x - tail;
    if (raw) fprintf(raw, "%d %d %u %d %.1f\n", a, b, inflight, load, v[k]);
  }
  uint32_t e = r(b, ATG_BRESP_ERR) + r(b, ATG_RRESP_ERR) + (a != b ? r(a, ATG_BRESP_ERR) + r(a, ATG_RRESP_ERR) : 0);
  if (e) FAIL("%d-%d: %u answers with an error (bus master off?)", a, b, e);
  qsort(v, (size_t)samples, sizeof *v, cmp);
  return e != 0;
}
static void show(int a, int b, unsigned inflight, const double *v, double skew, double one, double hidden, int wide) {
  printf("FNX|TRIP|%s|%d-%d|inflight=%u|load=%d|n=%ld|mean=%.0f|min=%.0f|p1=%.0f|p50=%.0f|p99=%.0f|p99.9=%.0f|p99.99=%.0f|max=%.0f|skew=%.0f|hidden_pause=%.0f|%s", a == b ? "same" : "pair", a, b, inflight, load, samples,
         average(v, samples) - skew, v[0] - skew, at(v, samples, 0.01) - skew, middle(v, samples) - skew, at(v, samples, 0.99) - skew, at(v, samples, 0.999) - skew, at(v, samples, 0.9999) - skew, v[samples - 1] - skew, skew, hidden, (const char *[]){"mean_exact", "mean_approx", "at_most", "at_most_approx"}[2 * (inflight > 1) + (load || wide)]);
  if (inflight == 1) printf("|nowait=%.0f", average(v, samples) - skew - one / 2);
  printf("\n");
  fflush(stdout);
}

int main(int argc, char **argv) {
  int boards = 1, with_load = 0; const char *flight = "1,16,64,256", *pairs = NULL;
  for (int i = 1; i < argc; i++) {
    if (!strcmp(argv[i], "--load")) with_load = 1;
    else if (i + 1 >= argc) { fprintf(stderr, "trip: %s?\n", argv[i]); return 2; }
    else if (!strcmp(argv[i], "--boards")) boards = atoi(argv[++i]);
    else if (!strcmp(argv[i], "--samples")) samples = atol(argv[++i]);
    else if (!strcmp(argv[i], "--inflight")) flight = argv[++i];
    else if (!strcmp(argv[i], "--pairs")) pairs = argv[++i];
    else if (!strcmp(argv[i], "--raw")) { raw = fopen(argv[++i], "w"); if (!raw) { perror("raw"); return 2; } }
    else { fprintf(stderr, "trip: %s?\n", argv[i]); return 2; }
  }
  if (boards < 1 || boards > 8 || samples < 1) { fprintf(stderr, "trip: 1-8 boards, at least 1 sample\n"); return 2; }
  if (bd_open(boards)) { FAIL("boards not opened"); return 1; }
  if (bd_page(&va, &pa) || !pa || pa % PAGE_BYTES) { FAIL("no huge page"); bd_close(); return 1; }
  printf("FNX|TRIP|start|%s|boards=%d|samples=%ld\n", bd_name(), boards, samples);
  char all[256] = "", list[256]; int n = 0;
  if (!pairs) { for (int a = 0; a < boards; a++) for (int b = a; b < boards; b++) n += snprintf(all + n, sizeof all - (size_t)n, "%s%d-%d", n ? "," : "", a, b); pairs = all; }
  double *ab = malloc(sizeof *ab * (size_t)samples), *ba = malloc(sizeof *ba * (size_t)samples);
  for (load = 0; load <= with_load; load++)
    for (const char *f = flight; f && *f; f = strchr(f, ',') ? strchr(f, ',') + 1 : NULL) {
      unsigned inflight = (unsigned)atoi(f);
      double one[8], tail[8]; int good[8] = {0};
      if (inflight < 1 || inflight > 512) { FAIL("inflight %u", inflight); continue; }
      snprintf(list, sizeof list, "%s", pairs);
      for (char *p = strtok(list, ","); p; p = strtok(NULL, ",")) {
        int a, b;
        if (sscanf(p, "%d-%d", &a, &b) != 2 || a < 0 || b < 0 || a >= boards || b >= boards) { FAIL("pair %s", p); continue; }
        if (load && a == b) continue;                                         /* one writing machine for each board: it cannot make the news and the load */
        if (!good[a]) good[a] = !tail_of(a, inflight, &one[a], &tail[a]);
        if (!good[b]) good[b] = !tail_of(b, inflight, &one[b], &tail[b]);
        if (!good[a] || !good[b]) continue;
        if (a == b) { if (!one_way(a, a, inflight, tail[a], ab)) show(a, a, inflight, ab, 0, one[a], limit_ns, loose); continue; }
        period = one[b]; if (one_way(a, b, inflight, tail[b], ab)) continue;
        double hidden = limit_ns; int wide = loose;
        period = one[a]; if (one_way(b, a, inflight, tail[a], ba)) continue;
        double skew = (body(ab, samples) - body(ba, samples)) / 2;            /* cA - cB, if the two ways are equal; the mean of the two ways does not need that */
        show(a, b, inflight, ab, skew, one[b], hidden, wide || loose); show(b, a, inflight, ba, -skew, one[a], limit_ns, wide || loose);
      }
    }
  for (int b = 0; b < boards; b++) w(b, ATG_VIA, 0);
  printf("FNX|TRIP|end|errors=%d|taken_again=%ld\n", errors, disturbed);
  if (raw) fclose(raw);
  bd_close();
  return errors != 0;
}
