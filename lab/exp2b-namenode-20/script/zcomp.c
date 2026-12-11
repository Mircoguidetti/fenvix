// Misura la compressione zram reale di un file: lo copia in memoria anonima, MADV_PAGEOUT,
// poi legge mem_used_total e compr_data_size da /sys/block/zramN/mm_stat prima e dopo.
// Uso: zcomp <file> <zram_dev_num>
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
#ifndef MADV_PAGEOUT
#define MADV_PAGEOUT 21
#endif
static void mmstat(int dev, long long v[9]) {
  char p[128]; snprintf(p, sizeof p, "/sys/block/zram%d/mm_stat", dev);
  FILE *f = fopen(p, "r"); memset(v, 0, 9 * sizeof(long long));
  if (!f) { perror(p); exit(1); }
  for (int i = 0; i < 9 && fscanf(f, "%lld", &v[i]) == 1; i++);
  fclose(f);
}
int main(int argc, char **argv) {
  FILE *f = fopen(argv[1], "rb"); int dev = atoi(argv[2]);
  fseek(f, 0, SEEK_END); long n = ftell(f); fseek(f, 0, SEEK_SET);
  long pg = 4096, sz = (n + pg - 1) / pg * pg;
  char *m = mmap(NULL, sz, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
  if (fread(m, 1, n, f) != (size_t)n) { perror("read"); return 1; }
  memset(m + n, 0, sz - n);
  long long a[9], b[9]; mmstat(dev, a);
  for (long off = 0; off < sz; off += 64L << 20) {
    long len = sz - off < (64L << 20) ? sz - off : (64L << 20);
    if (madvise(m + off, len, MADV_PAGEOUT)) { perror("madvise"); return 1; }
  }
  sleep(2); mmstat(dev, b);
  // mm_stat: orig_data_size compr_data_size mem_used_total ...
  printf("bytes=%ld orig_delta=%lld compr_delta=%lld mem_used_delta=%lld\n", n, b[0] - a[0], b[1] - a[1], b[2] - a[2]);
  return 0;
}
