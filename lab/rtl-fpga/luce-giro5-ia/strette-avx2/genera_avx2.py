"""Parole strette con conversioni AVX2 scritte a mano (piano: docs/rtl-fpga/luce-giro5-ia/PIANO-strette-avx2.md).

Usa `strette/genera_strette.py` da fuori, senza cambiarlo: genera i lotti come lui, poi aggiunge a `lotti.h` un ramo
`#elif` con le conversioni AVX2 (B = 4 e B = 8) prima del ramo generico. Il ramo AVX-512 (B = 8) resta il primo e
non cambia; con `-DSTRETTE_GENERICO` resta la strada generica.

Uso: python3 -I genera_avx2.py CHIP.fnx CHIP.ist.json CARTELLA [--pezzo 4000]
"""
import json
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
STRETTE = os.path.join(QUI, '..', 'strette')
sys.path[:0] = [STRETTE]
import genera_strette as GS  # noqa: E402

GENERA_ORIGINALE = GS.genera

# testo del ramo generico in lotti.h (deve comparire una volta sola)
GENERICO = '#else\n#define L1(x) __builtin_convertvector((x), V)\n'

AVX2 = r'''#elif defined(__AVX2__) && (BL == 4 || BL == 8) && !defined(STRETTE_GENERICO)
    // AVX2 (strette-avx2/genera_avx2.py): letture con vpmovzx{bq,wq,dq}, scritture con vpermd (parte bassa di
    // ogni corsia da 64 bit) e, per 1 e 2 byte, vpshufb. Le letture prendono solo i byte del dato (memcpy).
    typedef uint64_t H __attribute__((vector_size(32)));   // 4 corsie da 64 bit = un registro ymm
    static inline H L1h(const uint8_t* p) { int32_t t; std::memcpy(&t, p, 4); return (H)_mm256_cvtepu8_epi64(_mm_cvtsi32_si128(t)); }
    static inline H L2h(const uint8_t* p) { int64_t t; std::memcpy(&t, p, 8); return (H)_mm256_cvtepu16_epi64(_mm_cvtsi64_si128(t)); }
    static inline H L4h(const uint8_t* p) { __m128i t; std::memcpy(&t, p, 16); return (H)_mm256_cvtepu32_epi64(t); }
    // le 4 parti basse da 32 bit nei primi 16 byte
    static inline __m128i B32(H x) { return _mm256_castsi256_si128(_mm256_permutevar8x32_epi32((__m256i)x, _mm256_setr_epi32(0, 2, 4, 6, 0, 2, 4, 6))); }
    static inline __m128i B16(H x) { return _mm_shuffle_epi8(B32(x), _mm_setr_epi8(0, 1, 4, 5, 8, 9, 12, 13, -1, -1, -1, -1, -1, -1, -1, -1)); }
    static inline __m128i B8(H x) { return _mm_shuffle_epi8(B32(x), _mm_setr_epi8(0, 4, 8, 12, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1)); }
#if BL == 4
    static inline V L1(const V1& x) { return L1h((const uint8_t*)&x); }
    static inline V L2(const V2& x) { return L2h((const uint8_t*)&x); }
    static inline V L4(const V4& x) { return L4h((const uint8_t*)&x); }
    static inline V1 S1(V x) { __m128i r = B8(x); V1 o; std::memcpy(&o, &r, 4); return o; }
    static inline V2 S2(V x) { __m128i r = B16(x); V2 o; std::memcpy(&o, &r, 8); return o; }
    static inline V4 S4(V x) { __m128i r = B32(x); V4 o; std::memcpy(&o, &r, 16); return o; }
#else
    // B = 8: il vettore da 512 bit è fatto di due metà da 256 (due registri ymm). Metà e unione con memcpy: con
    // __builtin_shufflevector GCC 13 spezza l'unione in 8 scritture da 64 bit (MISURATO con objdump, risultati/codice.txt)
    static inline H Lo(V x) { H h; std::memcpy(&h, &x, 32); return h; }
    static inline H Hi(V x) { H h; std::memcpy(&h, (const char*)&x + 32, 32); return h; }
    static inline V Un(H a, H b) { V o; std::memcpy(&o, &a, 32); std::memcpy((char*)&o + 32, &b, 32); return o; }
    static inline V L1(const V1& x) { const uint8_t* p = (const uint8_t*)&x; return Un(L1h(p), L1h(p + 4)); }
    static inline V L2(const V2& x) { const uint8_t* p = (const uint8_t*)&x; return Un(L2h(p), L2h(p + 8)); }
    static inline V L4(const V4& x) { const uint8_t* p = (const uint8_t*)&x; return Un(L4h(p), L4h(p + 16)); }
    static inline V1 S1(V x) { __m128i r = _mm_unpacklo_epi32(B8(Lo(x)), B8(Hi(x))); V1 o; std::memcpy(&o, &r, 8); return o; }
    static inline V2 S2(V x) { __m128i r = _mm_unpacklo_epi64(B16(Lo(x)), B16(Hi(x))); V2 o; std::memcpy(&o, &r, 16); return o; }
    static inline V4 S4(V x) { __m256i r = _mm256_setr_m128i(B32(Lo(x)), B32(Hi(x))); V4 o; std::memcpy(&o, &r, 32); return o; }
#endif
'''


def aggiungi_avx2(cartella):
    p = os.path.join(cartella, 'lotti.h')
    t = open(p).read()
    if t.count(GENERICO) != 1:
        raise SystemExit(f'{p}: il ramo generico compare {t.count(GENERICO)} volte (atteso 1): genera_strette.py è cambiato?')
    # con -DSTRETTE_RICHIEDI_AVX2 (prove e misure) la strada generica non compila: si è sicuri che il ramo AVX2 è preso
    t = t.replace(GENERICO, AVX2 + '#else\n#ifdef STRETTE_RICHIEDI_AVX2\n#error "strada generica con STRETTE_RICHIEDI_AVX2"\n#endif\n'
                  + GENERICO[len('#else\n'):])
    t = t.replace('// Generato da luce-giro5-ia/strette/genera_strette.py: NON modificare a mano.',
                  '// Generato da luce-giro5-ia/strette/genera_strette.py + strette-avx2/genera_avx2.py: NON modificare a mano.', 1)
    open(p, 'w').write(t)


def genera(f, d, cartella, pezzo):
    info = GENERA_ORIGINALE(f, d, cartella, pezzo)
    aggiungi_avx2(cartella)
    return info


def main():
    GS.genera = genera   # GS.main chiama genera(): così passa da qui
    GS.main()


if __name__ == '__main__':
    main()
