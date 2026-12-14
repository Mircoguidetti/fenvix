/* faultlat: misura la latenza di un page fault "maggiore" (pagina in swap).
   Uso (da root, dentro un cgroup v2): faultlat <MB> <campioni> <file.csv> <cartella_cgroup>
   1) alloca MB di memoria anonima (senza pagine enormi), riempie ogni pagina: 2048 byte casuali + 2048 zeri
      (comprimibile circa 2:1, conta per zswap);
   2) legge 1 byte di <campioni> pagine a caso residenti (riga "residente");
   3) spinge tutta la memoria in swap scrivendo su memory.reclaim del cgroup;
   4) legge 1 byte di <campioni> altre pagine a caso (ognuna una sola volta) e misura il tempo di ognuna (riga "fault").
   Scrive su stderr il numero di fault maggiori (getrusage) per controllo. */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/mman.h>
#include <sys/resource.h>

static uint64_t s = 88172645463325252ULL;
static inline uint64_t xr(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s; }
static inline uint64_t now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return (uint64_t)t.tv_sec * 1000000000ULL + t.tv_nsec; }
static long stat_key(const char *cg, const char *key) {
  char p[512], k[128]; long v; snprintf(p, sizeof p, "%s/memory.stat", cg);
  FILE *f = fopen(p, "r"); if (!f) return -1;
  while (fscanf(f, "%127s %ld", k, &v) == 2) if (!strcmp(k, key)) { fclose(f); return v; }
  fclose(f); return -1;
}
static long rd(const char *cg, const char *name) {
  char p[512]; long v = -1; snprintf(p, sizeof p, "%s/%s", cg, name);
  FILE *f = fopen(p, "r"); if (!f) return -1; if (fscanf(f, "%ld", &v) != 1) v = -1; fclose(f); return v;
}
int main(int argc, char **argv) {
  if (argc < 5) { fprintf(stderr, "uso: faultlat MB campioni out.csv cgroup\n"); return 1; }
  size_t mb = atol(argv[1]); int S = atoi(argv[2]); const char *out = argv[3]; const char *cg = argv[4];
  size_t n = mb * 256, sz = n * 4096;
  if ((size_t)2 * S > n) { fprintf(stderr, "troppi campioni\n"); return 1; }
  if (mlockall(MCL_CURRENT)) perror("mlockall");            /* codice e librerie restano in RAM */
  uint32_t *perm = malloc(n * sizeof *perm); uint32_t *res = malloc(2 * S * sizeof *res);
  if (!perm || !res) return 1;
  for (size_t i = 0; i < n; i++) perm[i] = i;
  for (size_t i = n - 1; i > 0; i--) { size_t j = xr() % (i + 1); uint32_t t = perm[i]; perm[i] = perm[j]; perm[j] = t; }
  memset(res, 0, 2 * S * sizeof *res);
  mlock(perm, n * sizeof *perm); mlock(res, 2 * S * sizeof *res);
  char *m = mmap(NULL, sz, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
  if (m == MAP_FAILED) { perror("mmap"); return 1; }
  madvise(m, sz, MADV_NOHUGEPAGE);
  for (size_t i = 0; i < n; i++) { uint64_t *p = (uint64_t *)(m + i * 4096); for (int j = 0; j < 256; j++) p[j] = xr(); }
  volatile char sink = 0; struct rusage r0, r1;
  getrusage(RUSAGE_SELF, &r0);
  for (int k = 0; k < S; k++) { char *p = m + (size_t)perm[k] * 4096 + (k * 64 % 4096); uint64_t t0 = now(); sink += *(volatile char *)p; uint64_t t1 = now(); res[k] = (uint32_t)(t1 - t0); }
  getrusage(RUSAGE_SELF, &r1);
  fprintf(stderr, "residente: fault maggiori %ld\n", r1.ru_majflt - r0.ru_majflt);
  /* spinge in swap */
  char rp[512]; snprintf(rp, sizeof rp, "%s/memory.reclaim", cg);
  uint64_t tr0 = now();
  for (int t = 0; t < 40; t++) {
    long anon = stat_key(cg, "anon"); if (anon >= 0 && anon < 48L << 20) break;
    int fd = open(rp, O_WRONLY); if (fd < 0) { perror("memory.reclaim"); break; }
    char b[64]; int l = snprintf(b, sizeof b, "%ld", (long)sz); if (write(fd, b, l) < 0) {} close(fd);
  }
  uint64_t tr1 = now();
  fprintf(stderr, "dopo reclaim (%.1f s): anon=%ld current=%ld swap.current=%ld zswap.current=%ld zswapped=%ld\n",
          (tr1 - tr0) / 1e9, stat_key(cg, "anon"), rd(cg, "memory.current"), rd(cg, "memory.swap.current"), rd(cg, "memory.zswap.current"), stat_key(cg, "zswapped"));
  getrusage(RUSAGE_SELF, &r0);
  for (int k = 0; k < S; k++) { char *p = m + (size_t)perm[S + k] * 4096 + (k * 64 % 4096); uint64_t t0 = now(); sink += *(volatile char *)p; uint64_t t1 = now(); res[S + k] = (uint32_t)(t1 - t0); }
  getrusage(RUSAGE_SELF, &r1);
  fprintf(stderr, "fault: campioni %d, fault maggiori %ld, minori %ld\n", S, r1.ru_majflt - r0.ru_majflt, r1.ru_minflt - r0.ru_minflt);
  FILE *o = fopen(out, "w"); if (!o) return 1;
  fprintf(o, "tipo,ns\n");
  for (int k = 0; k < S; k++) fprintf(o, "residente,%u\n", res[k]);
  for (int k = 0; k < S; k++) fprintf(o, "fault,%u\n", res[S + k]);
  fclose(o);
  return sink == 123 ? 2 : 0;
}
