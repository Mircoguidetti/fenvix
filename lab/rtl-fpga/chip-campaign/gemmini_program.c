/* A random program for Rocket + Gemmini (16 x 16), so that at least half of the registers move (rule 6): full-range data, both dataflows,
 * random scratchpad and accumulator rows, activations, transposes, overlapping loads and stores. It never ends. Compiled by gemmini_generate.sh
 * with our start.S; the encodings are in ../gemmini/programma/gemmini_isa.h. */
#include <stdint.h>
#include "gemmini_isa.h"

#define DIM 16
#define RAM 0x80000000ull

static inline __attribute__((always_inline)) uint64_t next(uint64_t *x) { *x ^= *x << 13; *x ^= *x >> 7; *x ^= *x << 17; return *x; }

int main(void) {
  uint64_t x = 0x9E3779B97F4A7C15ull;
  for (uint64_t a = RAM; a < RAM + 0x4000; a += 8) *(volatile uint64_t *)a = next(&x);
  g_flush();
  for (uint64_t turn = 0;; ++turn) {
    const uint64_t r = next(&x);
    const int ws = turn & 1;                                                              /* weight stationary, then output stationary */
    ROCC(K_CONFIG, (UNO_F32 << 32) | ((1 + (r & 1)) << 16) | ((r >> 1 & 1) << 8) | ((r >> 2 & 1) << 3) | (ws << 2) | CONFIG_EX,
         (1ull << 48) | ((r >> 3 & 7) << 32) | (r >> 6 & 7));
    g_config_ld(DIM << (r >> 9 & 1), DIM);
    ROCC(K_CONFIG, ((r >> 10 & 1) << 2) | CONFIG_ST, (UNO_F32 << 32) | (DIM << (r >> 11 & 1)));
    for (int i = 0; i < 6; ++i) {
      const uint64_t q = next(&x);
      const uint32_t row = (q >> 16) % (16384 - DIM), acc = ACC_ADDR | ((q >> 32) % (1024 - DIM));
      g_mvin((void *)(RAM + (q & 0x3000)), row, DIM, DIM);
      g_mvin((void *)(RAM + (q >> 2 & 0x3000)), row ^ 64, 1 + (q >> 40 & 15), 1 + (q >> 44 & 15));
      g_preload(ws ? row : (uint32_t)GARBAGE_ADDR, (ws ? acc | (q >> 50 & 1) << 30 : row ^ 128), DIM);
      g_compute_preloaded(row ^ 64, ws ? (uint32_t)GARBAGE_ADDR : row, DIM);
      if (!ws) { g_preload((uint32_t)GARBAGE_ADDR, row ^ 256, DIM); ROCC(K_COMPUTE_ACCUMULATE, RIGHE_COLONNE(row, DIM, DIM), RIGHE_COLONNE(row ^ 64, DIM, DIM)); }
      g_mvout((void *)(RAM + 0x4000 + (q >> 4 & 0x3000)), ws ? acc : row ^ 128, DIM, DIM);
    }
    __asm__ volatile("fence" ::: "memory");
  }
}
