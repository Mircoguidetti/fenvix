/* Carichi del test del risveglio (docs/rtl-fpga/idee-fable/PIANO-RISVEGLIO.md). Gira dalla RAM (0x80008000, copiato
 * da rom.S). Scrive in MMIO (0x60000000): parola 1 = valore di controllo, parola 2 = segno della funzione in più
 * (rifatti in risveglio.py), parola 0 = 0xC0FFEE01 alla fine. Un solo carico per compilazione: -DC0 ... -DC8. */
#include <stdint.h>

#define MMIO ((volatile uint32_t *)0x60000000)
#define CLINT_MTIMECMP ((volatile uint64_t *)0x2004000)
#define CLINT_MTIME ((volatile uint64_t *)0x200bff8)

/* il lavoro di A (fase1/rocket/prova/main.c), con n elementi */
#ifndef NA
#define NA 48
#endif
static uint32_t lavoro(void) {
    uint32_t a[NA];
    uint32_t x = 12345u;
    for (int i = 0; i < NA; i++) { x = x * 1103515245u + 12345u; a[i] = x >> 7; }
    for (int i = 1; i < NA; i++) {
        uint32_t v = a[i]; int j = i - 1;
        while (j >= 0 && a[j] > v) { a[j + 1] = a[j]; j--; }
        a[j + 1] = v;
    }
    uint32_t s = 0;
    for (int i = 0; i < NA; i++) s = s * 31u + (a[i] ^ (a[i] / (uint32_t)(i + 1))) + (a[i] % 97u);
    uint32_t cont = 0;
    __atomic_store_n(&cont, 7u, __ATOMIC_SEQ_CST);
    for (int i = 0; i < NA; i++) __atomic_fetch_add(&cont, a[i] & 0xffu, __ATOMIC_SEQ_CST);
    return s ^ cont;
}

uint64_t causa_vista;                  /* .bss non azzerata: si scrive prima di leggerla */

#if defined(C2) || defined(C3) || defined(C5)
/* chiamato da trappola (start.S), che salva i registri e fa mret */
void gestore_c(uint64_t causa, uint64_t *mepc_p) {
    causa_vista = causa;
#ifdef C2
    if (causa == 0x8000000000000007ull) { *CLINT_MTIMECMP = ~0ull; MMIO[2] = MMIO[2] + 1; return; }
#endif
#ifdef C5
    if (causa == 5) { MMIO[2] = MMIO[2] | 0x5u; *mepc_p += 4; return; }   /* se la lettura dà eccezione: salta la lw */
#endif
#ifdef C3
    if (causa == 9) { MMIO[2] = MMIO[2] | 0x300u; return; }         /* ecall dal modo S: gestito in assembly */
#endif
    MMIO[2] = 0xBAD00000u | (uint32_t)causa;
    for (;;) { }
}
#endif

#ifdef C3
extern void entra_in_s(void);
void lavoro_in_s(void) {                 /* gira in modo S con la memoria virtuale */
    volatile uint32_t *p = (volatile uint32_t *)0x80005000;
    p[0] = 0x1234u; p[1] = p[0] + 1u;
    MMIO[2] = (p[1] == 0x1235u) ? 0x30u : 0xBAD3u;
}
#endif

int main(void) {
    MMIO[2] = 0;
    uint32_t s = 0;
#ifdef C1
    volatile float fa = 1.5f, fb = 0.1f;
    volatile double dd = 2.25;
    double d = (double)fa * (double)fb;   /* fcvt.d.s */
    float g = (float)(d + dd);            /* fcvt.s.d */
    union { float f; uint32_t u; } ug = { .f = g };
    MMIO[2] = ug.u;
#endif
#ifdef C2
    *CLINT_MTIMECMP = *CLINT_MTIME + 3;   /* tra circa 300 cicli (mtime avanza ogni 100) */
    __asm__ volatile("csrs mie, %0" :: "r"(1u << 7));       /* MTIE */
    __asm__ volatile("csrs mstatus, %0" :: "r"(1u << 3));   /* MIE */
    while (MMIO[2] == 0) __asm__ volatile("wfi");
    __asm__ volatile("csrc mstatus, %0" :: "r"(1u << 3));
#endif
#ifdef C3
    entra_in_s();                         /* start.S: PMP, tabella, satp, mret in S; l'ecall torna qui in M */
#endif
#ifdef C4
    volatile uint32_t *p = (volatile uint32_t *)0x80004000;
    p[0] = 0x40u;                         /* scritta prima: dopo il blocco la scrittura è vietata anche in M */
    __asm__ volatile("csrw pmpaddr0, %0" :: "r"((0x80004000ull >> 2) | 0x1ffull));   /* NAPOT 4 KB */
    __asm__ volatile("csrw pmpcfg0, %0" :: "r"(0x9dull));   /* L, NAPOT, R, X (niente W) */
    MMIO[2] = p[0];                       /* lettura permessa nella regione */
#endif
#ifdef C5
    uint32_t v;
    __asm__ volatile(".option push\n.option norvc\nlw %0, 0(%1)\n.option pop" : "=r"(v) : "r"(0x3000ull) : "memory");
    (void)v;
    MMIO[2] = MMIO[2] | 0x50u;            /* la lettura è tornata (con o senza eccezione: 0x55 se c'è stata) */
#endif
#if defined(C7)
    {
        uint32_t b[4400];
        uint32_t x = 12345u;
        for (int i = 0; i < 4400; i++) { x = x * 1103515245u + 12345u; b[i] = x >> 7; }
        for (int i = 0; i < 4400; i++) s = s * 31u + (b[i] ^ (b[i] % 97u));
    }
#endif
#if defined(C8)
    {
        uint32_t a[3072], b[3072];        /* 24 KB in pila */
        for (int i = 0; i < 3072; i++) a[i] = (uint32_t)i * 2654435761u;
        for (int blk = 0; blk < 3072; blk += 64)            /* copia a blocchi rovesciati */
            for (int i = 0; i < 64; i++) b[3072 - 64 - blk + i] = a[blk + i] ^ (uint32_t)blk;
        for (int i = 0; i < 3072; i += 3) s += b[i] + (a[i] >> 3);
    }
#endif
    s ^= lavoro();
    MMIO[1] = s;
    MMIO[0] = 0xC0FFEE01u;
    return 0;
}
