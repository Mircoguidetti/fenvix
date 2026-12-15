/* Programma di prova per Rocket piccolo (S8h, 32 bit) e Rocket grande (S8j, 64 bit). Scrive prima di leggere (la
 * memoria parte X): niente variabili globali inizializzate, tutto in pila o in MMIO. La pila è nella DTIM in Rocket
 * piccolo e in cima ai 64 KB di memoria principale in Rocket grande (PILA in compila.sh). Usa ALU, mul/div/rem, salti, istruzioni compresse, CSR e un'
 * operazione atomica. Alla fine in MMIO (0x60000000, 4 KB):
 *   parola 0 (32 bit): 0xC0FFEE01 = finito; parola 1: valore di controllo (calcolato anche in Python, prova_rocket.py);
 *   parole 4 e 5: mcycle e minstret (solo informazione, non controllati). */
#include <stdint.h>

#define N 48
#define MMIO ((volatile uint32_t *)0x60000000)

static inline uint32_t leggi_mcycle(void) { uint32_t v; __asm__ volatile("csrr %0, mcycle" : "=r"(v)); return v; }
static inline uint32_t leggi_minstret(void) { uint32_t v; __asm__ volatile("csrr %0, minstret" : "=r"(v)); return v; }

int main(void) {
    uint32_t a[N];
    uint32_t x = 12345u;
    for (int i = 0; i < N; i++) {           /* generatore congruenziale */
        x = x * 1103515245u + 12345u;
        a[i] = x >> 7;
    }
    for (int i = 1; i < N; i++) {           /* ordinamento per inserzione */
        uint32_t v = a[i];
        int j = i - 1;
        while (j >= 0 && a[j] > v) {
            a[j + 1] = a[j];
            j--;
        }
        a[j + 1] = v;
    }
    uint32_t s = 0;
    for (int i = 0; i < N; i++) {           /* somma di controllo con mul, div e rem */
        s = s * 31u + (a[i] ^ (a[i] / (uint32_t)(i + 1))) + (a[i] % 97u);
    }
    uint32_t cont = 0;                      /* atomica in pila: cont parte scritto, poi N somme */
    __atomic_store_n(&cont, 7u, __ATOMIC_SEQ_CST);
    for (int i = 0; i < N; i++)
        __atomic_fetch_add(&cont, a[i] & 0xffu, __ATOMIC_SEQ_CST);
    s ^= cont;
    MMIO[4] = leggi_mcycle();
    MMIO[5] = leggi_minstret();
    MMIO[1] = s;
    MMIO[0] = 0xC0FFEE01u;
    return 0;
}
