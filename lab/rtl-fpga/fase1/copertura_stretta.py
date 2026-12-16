"""Quota dei bit-ciclo confrontati in modo stretto (P1) nelle prove della fase 1, letta dai file dei risultati.
Conta: bit-ciclo stretti / (stretti + dipendenti da X). Secondo modo: stessa quota calcolata con frazioni esatte."""
import re, sys, pathlib
from fractions import Fraction
R = pathlib.Path(__file__).parent / 'risultati'
for nome in ['picorv32-fine-firmware', 'rocket-piccolo-programma', 'rocket-grande-programma', 'rocket-64core-300cicli']:
    t = (R / f'{nome}.txt').read_text()
    s, x = map(int, re.search(r'bit-ciclo confrontati in modo stretto: (\d+), dipendenti da X \(liberi, P1\): (\d+)', t).groups())
    q1 = 100.0 * s / (s + x)
    q2 = Fraction(100 * s, s + x)
    assert abs(q1 - float(q2)) < 1e-9
    print(f'{nome}: stretti {s}, liberi {x}, quota stretta {q1:.2f}%')
