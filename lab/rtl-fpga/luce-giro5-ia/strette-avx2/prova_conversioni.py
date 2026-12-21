"""Prova delle sole conversioni AVX2 di genera_avx2.py contro __builtin_convertvector (la strada generica).

Per B = 4 e B = 8, a -O1 e -O3, con -march=native -mno-avx512f (e una volta con -fsanitize=address per le letture
fuori dal dato): ogni funzione L1/L2/L4 (lettura, estensione con zeri) e S1/S2/S4 (scrittura, byte bassi) su
N vettori casuali più i bordi (0, 1, massimi, bit alti, un bit per volta). Controlla anche che il ramo preso sia
quello AVX2. Uso: python3 -I prova_conversioni.py [N] [--testo FILE]  (--testo: blocco AVX2 da un file, per i mutanti)
Esce con 1 se una conversione è DIVERSA.
"""
import os
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI]
import genera_avx2 as GA  # noqa: E402

PROGRAMMA = r'''
#include <cstdint>
#include <cstring>
#include <cstdio>
#include <immintrin.h>
struct T {
    typedef uint64_t V __attribute__((vector_size(8 * BL)));
    typedef uint8_t V1 __attribute__((vector_size(1 * BL)));
    typedef uint16_t V2 __attribute__((vector_size(2 * BL)));
    typedef uint32_t V4 __attribute__((vector_size(4 * BL)));
#if 0
@AVX2@
#else
#error "ramo AVX2 non preso"
#endif
};
static uint64_t st = 0x9E3779B97F4A7C15ULL;
static uint64_t rnd() { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return st; }
static uint64_t speciale(long i, int k) {
    switch ((i + k) % 8) {
        case 0: return 0; case 1: return 1; case 2: return ~0ULL; case 3: return 1ULL << ((i * 7 + k) % 64);
        case 4: return 0x8080808080808080ULL; case 5: return 0xFFFFFFFF00000000ULL; case 6: return 0x00000000FFFFFFFFULL;
        default: return rnd();
    }
}
int main(int, char** argv) {
    long n = atol(argv[1]), male = 0;
    for (long i = 0; i < n; ++i) {
        T::V x; T::V1 a1; T::V2 a2; T::V4 a4;
        for (int k = 0; k < BL; ++k) {
            x[k] = i < 4096 ? speciale(i, k) : rnd();
            uint64_t r = i < 4096 ? speciale(i + 3, k) : rnd();
            a1[k] = (uint8_t)r; a2[k] = (uint16_t)(r >> 3); a4[k] = (uint32_t)(r >> 5);
        }
        T::V g1 = __builtin_convertvector(a1, T::V), g2 = __builtin_convertvector(a2, T::V), g4 = __builtin_convertvector(a4, T::V);
        T::V h1 = T::L1(a1), h2 = T::L2(a2), h4 = T::L4(a4);
        T::V1 s1 = T::S1(x), e1 = __builtin_convertvector(x, T::V1);
        T::V2 s2 = T::S2(x), e2 = __builtin_convertvector(x, T::V2);
        T::V4 s4 = T::S4(x), e4 = __builtin_convertvector(x, T::V4);
        for (int k = 0; k < BL; ++k) {
            if (g1[k] != h1[k] || g2[k] != h2[k] || g4[k] != h4[k] || s1[k] != e1[k] || s2[k] != e2[k] || s4[k] != e4[k]) {
                if (male < 5) std::printf("DIVERSO i=%ld corsia %d\n", i, k);
                ++male;
            }
        }
    }
    std::printf("%ld vettori, %ld corsie diverse\n", n, male);
    return male ? 1 : 0;
}
'''


def prova(testo, n, cartella='/tmp/prova_conversioni_avx2'):
    os.makedirs(cartella, exist_ok=True)
    # il blocco comincia con #elif: qui diventa il primo ramo vero (#if 0 / #elif ... / #else #error)
    src = PROGRAMMA.replace('@AVX2@', testo.rstrip('\n'))
    p = os.path.join(cartella, 'c.cpp')
    open(p, 'w').write(src)
    male = 0
    casi = [(b, o, s) for b in (4, 8) for o in ('-O1', '-O3') for s in ([], ['-fsanitize=address'])]
    for b, o, s in casi:
        exe = os.path.join(cartella, f'c_b{b}{o}{"_asan" if s else ""}')
        subprocess.run(['g++', o, '-march=native', '-mno-avx512f', '-std=c++17', f'-DBL={b}', p, '-o', exe] + s
                       + ['-Wno-psabi'], check=True)
        r = subprocess.run([exe, str(n if not s else max(n // 10, 5000))], capture_output=True, text=True)
        esito = 'UGUALI' if r.returncode == 0 else 'DIVERSE'
        male += r.returncode != 0
        print(f'B = {b} {o}{" asan" if s else ""}: {r.stdout.strip().splitlines()[-1] if r.stdout.strip() else r.stderr[-300:]} -> {esito}', flush=True)
    return male


def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 and not sys.argv[1].startswith('--') else 2_000_000
    testo = open(sys.argv[sys.argv.index('--testo') + 1]).read() if '--testo' in sys.argv else GA.AVX2
    male = prova(testo, n)
    print('ESITO', 'TUTTE UGUALI' if not male else f'{male} CASI DIVERSI')
    sys.exit(1 if male else 0)


if __name__ == '__main__':
    main()
