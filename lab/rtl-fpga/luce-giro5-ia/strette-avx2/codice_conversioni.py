"""Istruzioni delle conversioni (objdump), strada AVX2 di genera_avx2.py contro quella generica, B = 4 e B = 8,
-O3 -march=native -mno-avx512f. Ogni conversione in una funzione a parte che legge e scrive in memoria.
Uso: python3 -I codice_conversioni.py > risultati/codice.txt
"""
import os
import re
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI]
import genera_avx2 as GA  # noqa: E402
import prova_conversioni as PC  # noqa: E402

D = '/tmp/codice_conversioni_avx2'
os.makedirs(D, exist_ok=True)
testa = PC.PROGRAMMA[:PC.PROGRAMMA.index('static uint64_t st')]
FUN = '''
extern "C" {
void fL1(const T::V1* a, T::V* o) { *o = T::L1(*a); }  void fL2(const T::V2* a, T::V* o) { *o = T::L2(*a); }
void fL4(const T::V4* a, T::V* o) { *o = T::L4(*a); }  void fS1(const T::V* a, T::V1* o) { *o = T::S1(*a); }
void fS2(const T::V* a, T::V2* o) { *o = T::S2(*a); }  void fS4(const T::V* a, T::V4* o) { *o = T::S4(*a); }
}
'''
GEN = testa.replace('#if 0\n@AVX2@\n#else\n#error "ramo AVX2 non preso"\n#endif', '''
    static inline V L1(V1 x) { return __builtin_convertvector(x, V); }  static inline V L2(V2 x) { return __builtin_convertvector(x, V); }
    static inline V L4(V4 x) { return __builtin_convertvector(x, V); }  static inline V1 S1(V x) { return __builtin_convertvector(x, V1); }
    static inline V2 S2(V x) { return __builtin_convertvector(x, V2); } static inline V4 S4(V x) { return __builtin_convertvector(x, V4); }''')
print('# Istruzioni per conversione (senza endbr64/ret/vzeroupper/riempitivi), g++ -O3 -march=native -mno-avx512f. MISURATO con objdump.')
for nome, src in (('AVX2 a mano', testa.replace('@AVX2@', GA.AVX2.rstrip('\n'))), ('generica', GEN)):
    for b in (4, 8):
        p = f'{D}/f_{b}_{nome[0]}.cpp'
        open(p, 'w').write(src + FUN)
        subprocess.run(['g++', '-O3', '-march=native', '-mno-avx512f', '-std=c++17', f'-DBL={b}', '-c', p, '-o', p + '.o',
                        '-Wno-psabi'], check=True)
        dis = subprocess.run(['objdump', '-d', '--no-show-raw-insn', p + '.o'], capture_output=True, text=True).stdout
        fun, ist = None, {}
        for r in dis.splitlines():
            m = re.match(r'^[0-9a-f]+ <(\w+)>:', r)
            if m:
                fun = m.group(1); ist[fun] = []
            elif fun and re.match(r'^\s+[0-9a-f]+:\s', r):
                op = r.split('\t')[1].split()[0] if '\t' in r else ''
                if op and op not in ('endbr64', 'ret', 'vzeroupper', 'nop', 'nopl', 'nopw', 'xchg', 'data16', 'cs'):
                    ist[fun].append(op)
        print(f'## {nome}, B = {b}')
        for f in sorted(ist):
            print(f'{f[1:]}: {len(ist[f])} istruzioni: {" ".join(ist[f])}')
        evex = sum(1 for r in dis.splitlines() if re.search(r'%zmm|%k[0-7]|%[xy]mm(1[6-9]|2[0-9]|3[01])', r))
        print(f'righe con registri AVX-512 (zmm, k, xmm/ymm16-31): {evex}')
