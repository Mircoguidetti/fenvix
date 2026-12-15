// Funzioni che clang chiama per * / % su rv32i (che non ha istruzioni per farle). Compilate con -O0 perché a -O2
// clang riconoscerebbe i cicli e li trasformerebbe di nuovo in chiamate a queste stesse funzioni.
unsigned int __mulsi3(unsigned int a, unsigned int b) {
    unsigned int r = 0;
    while (b) { if (b & 1) r += a; a <<= 1; b >>= 1; }
    return r;
}

unsigned int __udivsi3(unsigned int n, unsigned int d) {
    unsigned int q = 0, r = 0;
    if (d == 0) return 0xFFFFFFFFu;
    for (int i = 31; i >= 0; i--) {
        r = (r << 1) | ((n >> i) & 1);
        if (r >= d) { r -= d; q |= 1u << i; }
    }
    return q;
}

unsigned int __umodsi3(unsigned int n, unsigned int d) {
    if (d == 0) return n;
    return n - __mulsi3(__udivsi3(n, d), d);
}
