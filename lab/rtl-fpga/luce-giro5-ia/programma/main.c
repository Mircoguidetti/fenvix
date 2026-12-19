/* Luce giro 5: copia di ../gemmini/programma/main.c con N da -DN (16 o 32) e MEM_B, MEM_C dopo A (N × N byte
 * ciascuna). Il resto è uguale.
 * Programma di prova di Gemmini (lab/rtl-fpga/gemmini, piano PIANO-GEMMINI.md L2). Gira dalla ROM di avvio come il
 * programma di Rocket. C = A × B con A e B 16 × 16 int8 (valori da -2 a 1, così ogni elemento di C sta in int8 senza
 * saturare: |c| ≤ 16 × 4 = 64 con N = 16; con N = 32 il massimo teorico è 128, ma i valori veri vanno da -16 a 39), divise in blocchi DIM × DIM (DIM = 8 in Gemmini piccolo: 2 × 2 × 2 blocchi; DIM = 16
 * in Gemmini di serie: un blocco). Gemmini in WS: tutti i mvin, poi tutti i preload/compute, poi tutti i mvout, e un
 * solo fence alla fine (così più voci della reservation station sono occupate insieme). La CPU poi fa la somma di
 * controllo di C e la scrive in MMIO; la stessa somma la rifà Python (atteso.py, controllo_atteso).
 * Dati in memoria a indirizzi fissi (la memoria parte X: si scrive tutto prima di leggerlo; C si azzera prima). */
#include <stdint.h>
#include "gemmini_isa.h"

#ifndef DIM
#error "DIM da compila.sh (8 o 16)"
#endif
#ifndef N
#define N 16
#endif
#define MMIO ((volatile uint32_t *)0x60000000)
#define MEM_A ((int8_t *)0x80001000)
#define MEM_B ((int8_t *)(0x80001000 + N * N))
#define MEM_C ((int8_t *)(0x80001000 + 2 * N * N))
#define T (N / DIM)                   /* blocchi per lato */
#define SP_A 0u                       /* righe dello scratchpad: A da 0, B dopo */
#define SP_B ((uint32_t)(T * T * DIM))

static inline uint32_t leggi_mcycle(void) { uint32_t v; __asm__ volatile("csrr %0, mcycle" : "=r"(v)); return v; }

int main(void) {
    uint32_t x = 2024u;
    for (int i = 0; i < N * N; i++) {         /* generatore congruenziale: valori da -2 a 1 */
        x = x * 1103515245u + 12345u;
        MEM_A[i] = (int8_t)((int)((x >> 16) & 3u) - 2);
        x = x * 1103515245u + 12345u;
        MEM_B[i] = (int8_t)((int)((x >> 16) & 3u) - 2);
        MEM_C[i] = 0;
    }
    g_flush();
    g_config_ld(N, DIM);                      /* righe di A e B lunghe N byte in memoria */
    g_config_ex();
    g_config_st(N);
    for (int i = 0; i < T; i++)               /* blocco (i, k) di A e (k, j) di B nello scratchpad */
        for (int k = 0; k < T; k++) {
            g_mvin(MEM_A + i * DIM * N + k * DIM, SP_A + (uint32_t)((i * T + k) * DIM), DIM, DIM);
            g_mvin(MEM_B + i * DIM * N + k * DIM, SP_B + (uint32_t)((i * T + k) * DIM), DIM, DIM);
        }
    for (int i = 0; i < T; i++)
        for (int j = 0; j < T; j++) {
            uint32_t c = ACC_ADDR | (uint32_t)((i * T + j) * DIM);
            for (int k = 0; k < T; k++) {
                g_preload(SP_B + (uint32_t)((k * T + j) * DIM), k ? (c | ACC_SOMMA) : c, DIM);
                g_compute_preloaded(SP_A + (uint32_t)((i * T + k) * DIM), (uint32_t)GARBAGE_ADDR, DIM);
            }
        }
    for (int i = 0; i < T; i++)
        for (int j = 0; j < T; j++)
            g_mvout(MEM_C + i * DIM * N + j * DIM, ACC_ADDR | (uint32_t)((i * T + j) * DIM), DIM, DIM);
    __asm__ volatile("fence" ::: "memory");   /* Rocket aspetta che RoCC non sia occupato */
    uint32_t s = 0;
    for (int i = 0; i < N * N; i++)
        s = s * 31u + (uint8_t)MEM_C[i];
    MMIO[4] = leggi_mcycle();
    MMIO[1] = s;
    MMIO[0] = 0xC0FFEE01u;
    return 0;
}
