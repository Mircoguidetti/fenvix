"""Luce giro 4: confronta i registri di UNA corsia dei lotti con l'interprete della fase 1 (usato da fuori).

Stesso stimolo del banco `banco_lotti_rocket.cpp`: reset alto per R cicli (R = 8 + corsia % 4), poi altri cicli
fino a TOTALE = CICLI + 11 cicli in tutto. Legge il file scritto dal banco ("nome parola valore", parole da 64 bit) e
lo confronta con tutti i registri dell'interprete. Stampa quanti registri sono uguali e il primo diverso.
Uso: python3 -I prova_interprete.py CHIP.fnx CICLI CORSIA FILE_DEI_LOTTI [tabella]
(modo "tabella" dell'interprete per i chip grandi: il modo "generato" non entra in memoria sul Rocket a 64 core)
"""
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx as FNX  # noqa: E402
import interprete  # noqa: E402

chip, cicli, corsia, file_l = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
f = FNX.leggi_testo(open(chip).read())
t0 = time.time()
it = interprete.Interprete(f, modo=sys.argv[5] if len(sys.argv) > 5 else 'generato')
print(f'interprete pronto in {time.time() - t0:.0f} s', flush=True)
r = 8 + corsia % 4
for k in range(cicli + 11):
    it.imposta({'reset': 1 if k < r else 0})
    it.valuta()
    it.fronte()
print(f'{cicli + 11} cicli in {time.time() - t0:.0f} s', flush=True)
lotti = {}
for riga in open(file_l):
    nome, k, v = riga.split()
    lotti[(nome, int(k))] = int(v)
uguali, diversi, primo = 0, 0, None
for i, d in f.regs.items():
    val = it.R[i]
    for k in range((d['larghezza'] + 63) // 64):
        a = (val >> (64 * k)) & ((1 << 64) - 1)
        b = lotti[(d['nome'], k)]
        if a == b:
            uguali += 1
        else:
            diversi += 1
            primo = primo or (d['nome'], k, a, b)
print(f'parole di registro uguali {uguali}, diverse {diversi}; primo diverso {primo}')
print('ESITO', 'UGUALI' if diversi == 0 else 'DIVERSI')
