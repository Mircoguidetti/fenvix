// Esperimento 1: chiede a Linux di espellere (MADV_PAGEOUT) le pagine dell'heap ZGC
// di un altro processo, senza modificare la JVM. L'heap ZGC su Linux e' un memfd
// chiamato "java_heap" mappato MAP_SHARED (zPhysicalMemoryBacking_linux.cpp).
//
// Uso: pageout <pid> [percentuale 0-100, default 100]
//   La percentuale espelle solo la prima parte di ogni mappatura dell'heap.
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <errno.h>
#include <sys/syscall.h>
#include <sys/uio.h>

#ifndef MADV_PAGEOUT
#define MADV_PAGEOUT 21
#endif
#ifndef SYS_pidfd_open
#define SYS_pidfd_open 434
#endif
#ifndef SYS_process_madvise
#define SYS_process_madvise 440
#endif

int main(int argc, char **argv) {
    if (argc < 2) { fprintf(stderr, "uso: pageout <pid> [pct]\n"); return 2; }
    int pid = atoi(argv[1]);
    int pct = argc > 2 ? atoi(argv[2]) : 100;

    char path[64];
    snprintf(path, sizeof path, "/proc/%d/maps", pid);
    FILE *f = fopen(path, "r");
    if (!f) { perror("maps"); return 1; }

    int pidfd = (int) syscall(SYS_pidfd_open, pid, 0);
    if (pidfd < 0) { perror("pidfd_open"); return 1; }

    char line[512];
    unsigned long total = 0, advised = 0;
    int ranges = 0;
    while (fgets(line, sizeof line, f)) {
        if (!strstr(line, "memfd:java_heap")) continue;
        unsigned long lo, hi;
        if (sscanf(line, "%lx-%lx", &lo, &hi) != 2) continue;
        ranges++;
        unsigned long len = hi - lo;
        total += len;
        unsigned long want = (len / 100) * pct;
        want &= ~4095UL;
        // a pezzi da 64 MB
        for (unsigned long off = 0; off < want; off += (64UL << 20)) {
            unsigned long n = want - off < (64UL << 20) ? want - off : (64UL << 20);
            struct iovec iov = { (void *)(lo + off), n };
            long r = syscall(SYS_process_madvise, pidfd, &iov, 1, MADV_PAGEOUT, 0);
            if (r < 0) {
                fprintf(stderr, "process_madvise %lx+%lx: %s\n", lo + off, n, strerror(errno));
                return 1;
            }
            advised += (unsigned long) r;
        }
    }
    fclose(f);
    printf("PAGEOUT ranges=%d mappedMB=%lu advisedMB=%lu\n", ranges, total >> 20, advised >> 20);
    return 0;
}
