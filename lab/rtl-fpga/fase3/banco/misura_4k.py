"""Cicli di una chiamata XDMA da 4 e 8 KB (scrittura e lettura) con la CL e la shell finta (P9, CL.md §3)."""
import sys, ctypes
sys.path.insert(0, '.')
import test_cl as T
m = T.macchina(); P = T.Porta(m)
a = T.byte(T.ind(0, 2, 0))
for n in (4096, 8192):
    for verso in ('w', 'r'):
        c0 = m.so.br_cicli_f(0)
        if verso == 'w': P.dma_w(a, bytes(n), intero=True)
        else: P.dma_r(a, n, intero=True)
        c = m.so.br_cicli_f(0) - c0
        print(f'{verso} {n} B: {c} cicli in tutto la chiamata, {c / (n // 64):.2f} cicli per battuta, {c * 4 / 1000:.2f} µs')
