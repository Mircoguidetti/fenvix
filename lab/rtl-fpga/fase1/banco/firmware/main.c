// Firmware di prova per il confronto ciclo per ciclo: usa somme, spostamenti, confronti, salti, load/store di
// byte, mezze parole e parole. Scrive caratteri su 0x10000000 e ritorna un controllo.
#define USCITA (*(volatile unsigned int *)0x10000000)

static unsigned int crc32(const unsigned char *p, int n) {
    unsigned int c = 0xFFFFFFFFu;
    for (int i = 0; i < n; i++) {
        c ^= p[i];
        for (int k = 0; k < 8; k++) c = (c >> 1) ^ (0xEDB88320u & -(c & 1));
    }
    return ~c;
}

static void ordina(int *v, int n) {
    for (int i = 1; i < n; i++) {
        int x = v[i], j = i - 1;
        while (j >= 0 && v[j] > x) { v[j + 1] = v[j]; j--; }
        v[j + 1] = x;
    }
}

static unsigned int mul(unsigned int a, unsigned int b) {  // rv32i non ha la moltiplicazione
    unsigned int r = 0;
    while (b) { if (b & 1) r += a; a <<= 1; b >>= 1; }
    return r;
}

int main(void) {
    static int v[16];
    static unsigned short h[8];
    unsigned int x = 12345;
    for (int i = 0; i < 16; i++) { x = mul(x, 1103515245u) + 12345u; v[i] = (int)(x >> 8) - (1 << 22); }
    ordina(v, 16);
    for (int i = 0; i < 8; i++) h[i] = (unsigned short)(v[i] ^ v[15 - i]);
    unsigned int c = crc32((const unsigned char *)v, sizeof v) ^ crc32((const unsigned char *)h, sizeof h);
    int primi = 0;
    for (int n = 2; n < 60; n++) {
        int p = 1;
        for (int d = 2; mul(d, d) <= (unsigned)n; d++) {
            int r = n; while (r >= d) r -= d;
            if (r == 0) { p = 0; break; }
        }
        primi += p;
    }
    const char *s = "ok\n";
    while (*s) USCITA = *s++;
    return (int)(c ^ (unsigned)primi ^ (unsigned)(v[0] < v[15]) ^ (unsigned)((signed char)h[3] >> 2));
}
