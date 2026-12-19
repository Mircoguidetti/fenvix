// Luce giro 5, 16 tile: banda di lettura+scrittura di un core secondo la grandezza dei dati (come lo stato dei lotti,
// letto e riscritto tutto a ogni ciclo). Per ogni grandezza: 5 misure, ciascuna di almeno 1 s.
// Uso: ./banda MB1 MB2 ...   Compilato: gcc -O2 -march=native banda.c -o banda
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
static double ora(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec * 1e-9; }
int main(int argc, char** argv) {
    for (int a = 1; a < argc; ++a) {
        size_t mb = strtoul(argv[a], 0, 10), n = mb * 1024 * 1024 / 8;
        uint64_t* x = aligned_alloc(4096, n * 8);
        for (size_t i = 0; i < n; ++i) x[i] = i;
        printf("%4zu MB:", mb);
        for (int r = 0; r < 5; ++r) {
            double t0 = ora(), t; long giri = 0;
            do { for (size_t i = 0; i < n; ++i) x[i] = x[i] * 3 + 1; ++giri; t = ora() - t0; } while (t < 1.0);
            printf(" %.1f", 2.0 * giri * n * 8 / t / 1e9);
            fflush(stdout);
        }
        printf(" GB/s (lettura+scrittura)\n");
        free(x);
    }
    return 0;
}
