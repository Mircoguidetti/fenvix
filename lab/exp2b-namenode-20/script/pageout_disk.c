// Livello disco: copia un file (byte freddi veri) in memoria anonima, MADV_PAGEOUT verso lo swap
// (file di swap su disco con priorita' piu' alta di zram), poi misura:
//  - RssAnon e VmSwap del processo prima/dopo (DRAM liberata)
//  - tempo di rilettura di 1 pagina ogni 64 (page fault dal disco): mediana, p99, max
// Uso: pageout_disk <file>   (lanciato da pageout_disk.sh, che legge PAGED e poi scrive una riga)
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <time.h>
#include <unistd.h>
#ifndef MADV_PAGEOUT
#define MADV_PAGEOUT 21
#endif
static long st(const char *k) {
  FILE *f = fopen("/proc/self/status", "r"); char l[256]; long v = -1;
  while (fgets(l, sizeof l, f)) if (!strncmp(l, k, strlen(k))) v = atol(l + strlen(k));
  fclose(f); return v;
}
static int cmp(const void *a, const void *b) { double x = *(double *)a, y = *(double *)b; return x < y ? -1 : x > y; }
int main(int c, char **v) {
  FILE *f = fopen(v[1], "rb"); fseek(f, 0, SEEK_END); long n = ftell(f); rewind(f);
  long P = 4096, np = (n + P - 1) / P;
  char *m = mmap(0, np * P, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
  if (fread(m, 1, n, f) != (size_t)n) return 1; fclose(f);
  long a0 = st("RssAnon:"), s0 = st("VmSwap:");
  if (madvise(m, np * P, MADV_PAGEOUT)) { perror("madvise"); return 1; }
  sleep(3);  // la scrittura su disco e' asincrona
  long a1 = st("RssAnon:"), s1 = st("VmSwap:");
  printf("PAGED rssanon_before_kB=%ld rssanon_after_kB=%ld swap_after_kB=%ld\n", a0, a1, s1); fflush(stdout);
  getchar();  // lo script forza il recupero della swap cache (limite del cgroup), poi da' il via alla rilettura
  long k = 0, cnt = np / 64; double *t = malloc(sizeof(double) * cnt); volatile char sink = 0;
  for (long i = 0; i < cnt; i++) {
    struct timespec x, y; clock_gettime(CLOCK_MONOTONIC, &x); sink += m[(i * 64) * P]; clock_gettime(CLOCK_MONOTONIC, &y);
    t[k++] = (y.tv_sec - x.tv_sec) * 1e6 + (y.tv_nsec - x.tv_nsec) / 1e3;
  }
  qsort(t, k, sizeof(double), cmp);
  printf("bytes=%ld rssanon_before_kB=%ld rssanon_after_kB=%ld swap_before_kB=%ld swap_after_kB=%ld "
         "freed_kB=%ld reread_pages=%ld us_median=%.1f us_p99=%.1f us_max=%.1f\n",
         n, a0, a1, s0, s1, a0 - a1, k, t[k / 2], t[k * 99 / 100], t[k - 1]);
  return 0;
}
