"""Errori messi apposta nelle conversioni AVX2 (genera_avx2.AVX2): ognuno deve essere scoperto da prova_conversioni.py
e, con --chip, anche dai chip finti di prova_avx2.py (seme 0, 3 tile, pezzo 7). Uso: python3 -I mutanti_avx2.py [--chip]
"""
import os
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI]
import genera_avx2 as GA  # noqa: E402

MUTANTI = [
    ('L1 con segno', '_mm256_cvtepu8_epi64', '_mm256_cvtepi8_epi64'),
    ('L2 con segno', '_mm256_cvtepu16_epi64', '_mm256_cvtepi16_epi64'),
    ('L4 con segno', '_mm256_cvtepu32_epi64', '_mm256_cvtepi32_epi64'),
    ('S4 corsie scambiate', '_mm256_setr_epi32(0, 2, 4, 6, 0, 2, 4, 6)', '_mm256_setr_epi32(0, 2, 6, 4, 0, 2, 4, 6)'),
    ('S2 byte scambiati', '_mm_setr_epi8(0, 1, 4, 5, 8, 9, 12, 13,', '_mm_setr_epi8(0, 1, 4, 5, 8, 9, 13, 12,'),
    ('S1 byte sbagliato', '_mm_setr_epi8(0, 4, 8, 12,', '_mm_setr_epi8(0, 4, 8, 13,'),
    ('B = 8 L1 seconda metà spostata', 'Un(L1h(p), L1h(p + 4))', 'Un(L1h(p), L1h(p + 3))'),
    ('B = 8 L4 seconda metà spostata', 'Un(L4h(p), L4h(p + 16))', 'Un(L4h(p), L4h(p + 12))'),
    ('B = 8 S1 metà scambiate', '_mm_unpacklo_epi32(B8(Lo(x)), B8(Hi(x)))', '_mm_unpacklo_epi32(B8(Hi(x)), B8(Lo(x)))'),
    ('B = 8 S2 parte alta', '_mm_unpacklo_epi64(B16(Lo(x)), B16(Hi(x)))', '_mm_unpackhi_epi64(B16(Lo(x)), B16(Hi(x)))'),
    ('B = 8 S4 metà scambiate', '_mm256_setr_m128i(B32(Lo(x)), B32(Hi(x)))', '_mm256_set_m128i(B32(Lo(x)), B32(Hi(x)))'),
    ('B = 8 Hi uguale a Lo', '(const char*)&x + 32, 32); return h;', '(const char*)&x, 32); return h;'),
]


def main():
    chip = '--chip' in sys.argv
    d = '/tmp/mutanti_avx2'
    os.makedirs(d, exist_ok=True)
    scoperti = 0
    for i, (nome, da, a) in enumerate(MUTANTI):
        assert GA.AVX2.count(da) == 1, (nome, GA.AVX2.count(da))
        p = f'{d}/m{i}.txt'
        open(p, 'w').write(GA.AVX2.replace(da, a))
        r = subprocess.run([sys.executable, '-I', f'{QUI}/prova_conversioni.py', '200000', '--testo', p],
                           capture_output=True, text=True)
        casi = [x.split(':')[0] for x in r.stdout.splitlines() if x.endswith('DIVERSE')]
        riga = f'{nome}: prova delle conversioni {"SCOPERTO" if r.returncode else "NON SCOPERTO"} ({len(casi)} casi su 8: {", ".join(casi)})'
        ok = r.returncode != 0
        if chip:
            # chip finti: semi 0-9, 3 e 16 tile, pezzo 7, fino al primo caso diverso (i chip piccoli hanno poche
            # parole da 2 e 4 byte, spesso con lo stesso valore in tutte le corsie: un seme solo non basta sempre)
            b = '8' if nome.startswith('B = 8') else '4'
            visto = None
            for s in range(10):
                for t in ('3', '16'):
                    q = subprocess.run([sys.executable, '-I', f'{QUI}/prova_avx2.py', str(s), str(s + 1), '--tile', t,
                                        '--pezzo', '7', '--b', b, '--testo', p, '--cartella', f'{d}/chip{i}'],
                                       capture_output=True, text=True)
                    if q.returncode:
                        visto = f'seme {s}, {t} tile'
                        break
                if visto:
                    break
            riga += f'; chip finti B = {b}: ' + (f'SCOPERTO ({visto})' if visto else 'NON SCOPERTO (semi 0-9, 3 e 16 tile)')
            ok = ok and visto is not None
        scoperti += ok
        print(riga, flush=True)
    print(f'ESITO {scoperti} su {len(MUTANTI)} scoperti')
    sys.exit(0 if scoperti == len(MUTANTI) else 1)


if __name__ == '__main__':
    main()
