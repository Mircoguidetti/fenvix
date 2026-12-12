// Comprime un file con zram vero: lo carica in memoria anonima, chiede a Linux di
// espellerlo (MADV_PAGEOUT) verso la swap zram e legge mm_stat prima e dopo.
// Uso: zcomp <file> <dispositivo zram, es. 1>
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <fcntl.h>
#include <unistd.h>
#ifndef MADV_PAGEOUT
#define MADV_PAGEOUT 21
#endif
static void mm(const char *dev, unsigned long v[3]) {
    char p[128]; snprintf(p, sizeof p, "/sys/block/zram%s/mm_stat", dev);
    FILE *f = fopen(p, "r"); fscanf(f, "%lu %lu %lu", &v[0], &v[1], &v[2]); fclose(f);
}
int main(int argc, char **argv) {
    int fd = open(argv[1], O_RDONLY); struct stat st; fstat(fd, &st);
    size_t len = (st.st_size + 4095) & ~4095UL;
    char *m = mmap(NULL, len, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    size_t o = 0; while (o < (size_t) st.st_size) { ssize_t r = read(fd, m + o, st.st_size - o); if (r <= 0) break; o += r; }
    unsigned long a[3], b[3]; mm(argv[2], a);
    for (size_t x = 0; x < len; x += 64UL << 20) madvise(m + x, (len - x) < (64UL << 20) ? len - x : 64UL << 20, MADV_PAGEOUT);
    sleep(2); mm(argv[2], b);
    long resident = 0; unsigned char *vec = malloc(len / 4096); mincore(m, len, vec);
    for (size_t i = 0; i < len / 4096; i++) resident += vec[i] & 1;
    printf("ZCOMP fileMB=%.1f origMB=%.1f comprMB=%.1f usedMB=%.1f residentMB=%.1f ratio_used=%.3f\n",
           st.st_size / 1048576.0, (b[0] - a[0]) / 1048576.0, (b[1] - a[1]) / 1048576.0, (b[2] - a[2]) / 1048576.0,
           resident * 4096 / 1048576.0, (double)(b[0] - a[0]) / (double)(b[2] - a[2]));
    return 0;
}
