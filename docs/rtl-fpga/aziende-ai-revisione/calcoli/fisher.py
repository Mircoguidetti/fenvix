"""Fisher esatto a due code: le 13 di Mirco (11 nominano l'emulatore su 13 con dati) contro le 79 nuove (34 su 48).
Uso: python3 -I fisher.py. Secondo modo: scipy non installato; il conto e' rifatto dal revisore esterno a parte."""
from math import comb
def fisher(a, b, c, d):
    n = a + b + c + d; r1 = a + b; c1 = a + c
    p = lambda x: comb(r1, x) * comb(n - r1, c1 - x) / comb(n, c1)
    p0 = p(a)
    return sum(p(x) for x in range(max(0, c1 - (n - r1)), min(r1, c1) + 1) if p(x) <= p0 + 1e-12)
print(f"13 contro nuove: 11/13 contro 34/48, p = {fisher(11, 2, 34, 14):.3f}")
