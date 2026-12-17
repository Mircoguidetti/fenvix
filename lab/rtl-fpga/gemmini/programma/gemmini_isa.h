/* Istruzioni RoCC di Gemmini scritte da noi (gemmini.h non si compila senza libc e chiede xcustom.h, che manca).
 * Codifica: opcode custom3 (0x7b, XCUSTOM_ACC = 3 in gemmini_params.h), funct7 = comando (GemminiISA.scala e i
 * k_* di gemmini.h al commit 1a1a1c6), funct3 = 3 (xs1 = xs2 = 1, xd = 0), rd = x0. Campi di rs1 e rs2 come le macro di
 * gemmini.h (ADDR_LEN = 32). */
#ifndef GEMMINI_ISA_H
#define GEMMINI_ISA_H
#include <stdint.h>

#define K_CONFIG 0
#define K_MVIN 2
#define K_MVOUT 3
#define K_COMPUTE_PRELOADED 4
#define K_COMPUTE_ACCUMULATE 5
#define K_PRELOAD 6
#define K_FLUSH 7

#define CONFIG_EX 0
#define CONFIG_LD 1
#define CONFIG_ST 2
#define WEIGHT_STATIONARY 1
#define NO_ACTIVATION 0
#define UNO_F32 0x3F800000ull   /* 1,0 in float a 32 bit: scale_t e acc_scale_t sono float */
#define GARBAGE_ADDR 0xFFFFFFFFull
#define ACC_ADDR (1u << 31)      /* indirizzo nell'accumulatore */
#define ACC_SOMMA (1u << 30)     /* nell'accumulatore: somma invece di sovrascrivere */

#define ROCC(funct, rs1, rs2) \
  __asm__ volatile(".insn r 0x7b, 3, %2, x0, %0, %1" :: "r"((uint64_t)(rs1)), "r"((uint64_t)(rs2)), "i"(funct) : "memory")

#define RIGHE_COLONNE(addr, cols, rows) \
  (((uint64_t)(rows) << 48) | ((uint64_t)(cols) << 32) | (uint64_t)(uint32_t)(addr))

static inline void g_flush(void) { ROCC(K_FLUSH, 0, 0); }
/* config_ld: stride in byte della memoria, scala 1,0, block_mvin_stride = DIM */
static inline void g_config_ld(uint64_t stride, uint64_t dim) {
  ROCC(K_CONFIG, (UNO_F32 << 32) | (dim << 16) | (1ull << 8) | CONFIG_LD, stride);
}
/* config_ex: WS, nessuna attivazione, scala dell'accumulatore 1,0, A_stride = 1, C_stride = 1, shift 0 */
static inline void g_config_ex(void) {
  ROCC(K_CONFIG, (UNO_F32 << 32) | (1ull << 16) | (NO_ACTIVATION << 3) | (WEIGHT_STATIONARY << 2) | CONFIG_EX,
       (1ull << 48) | 0);
}
/* config_st: stride in byte, nessuna attivazione, scala 1,0 */
static inline void g_config_st(uint64_t stride) {
  ROCC(K_CONFIG, (NO_ACTIVATION << 2) | CONFIG_ST, (UNO_F32 << 32) | (uint32_t)stride);
}
static inline void g_mvin(const void *dram, uint32_t spad, uint32_t cols, uint32_t rows) {
  ROCC(K_MVIN, (uintptr_t)dram, RIGHE_COLONNE(spad, cols, rows));
}
static inline void g_mvout(void *dram, uint32_t spad, uint32_t cols, uint32_t rows) {
  ROCC(K_MVOUT, (uintptr_t)dram, RIGHE_COLONNE(spad, cols, rows));
}
static inline void g_preload(uint32_t bd, uint32_t c, uint32_t dim) {
  ROCC(K_PRELOAD, RIGHE_COLONNE(bd, dim, dim), RIGHE_COLONNE(c, dim, dim));
}
static inline void g_compute_preloaded(uint32_t a, uint32_t bd, uint32_t dim) {
  ROCC(K_COMPUTE_PRELOADED, RIGHE_COLONNE(a, dim, dim), RIGHE_COLONNE(bd, dim, dim));
}
#endif
