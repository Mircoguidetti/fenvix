#!/usr/bin/env python3
"""Z1 - Disponibilita' a pagare per i connettori (giro Z, 14/12/2026).

Cosa si conta: quanto paga OGGI, ai prezzi di listino pubblici, un'azienda (fintech, SaaS, prodotto AI)
per ogni suo cliente collegato a un gestionale tramite un "unified API" (Merge, Apideck).
Riga di mercato: vendiamo un connettore (API + MCP) ai gestionali dei commercialisti italiani
a fintech, SaaS e prodotti AI che servono PMI italiane. Ogni numero fuori da questa riga non conta.

Fonti:
- Merge Launch: 650 $/mese fino a 10 account collegati, poi 65 $ per account [Z1050].
- Apideck: tabella listino mensile per consumatori attivi [Z1051] (prezzo, prezzo per consumatore).
- Plaid ARR 2024 390 M$, 2025 546 M$ (stima Sacra) [Z1026]; Zapier 230 -> 310 M$ (stima Sacra) [Z1030].
"""

def merge_mese(account):
    # formula di listino: 650 $ coprono i primi 10, poi 65 $ ciascuno
    return 650.0 if account <= 10 else 650.0 + 65.0 * (account - 10)

# Apideck: (prezzo mensile $, prezzo per consumatore $) come scritti in Z1051; None = non scritto
APIDECK = [(599, 23.96), (999, 19.98), (1299, 12.99), (1799, 11.99), (2199, 10.99),
           (2499, 10.00), (2850, 9.50), (3600, None), (4250, 8.50)]

print("== 1. Merge Launch: costo per numero di clienti collegati ==")
for n in (10, 25, 100, 500):
    m = merge_mese(n)
    print(f"account={n:4d}  mese={m:9.2f} $  anno={12*m:10.2f} $  per account/anno={12*m/n:8.2f} $")

print("\n== 2. Apideck: consumatori impliciti = prezzo / prezzo per consumatore ==")
for p, pc in APIDECK:
    if pc is None:
        print(f"prezzo={p:5d} $/mese  per consumatore=non scritto nella pagina  -> scaglione non ricavabile")
        continue
    n = p / pc
    print(f"prezzo={p:5d} $/mese  per consumatore={pc:6.2f} $  consumatori={n:6.1f}  per consumatore/anno={12*pc:7.2f} $")

print("\n== 3. Crescita dei prodotti da milioni (stime Sacra) ==")
for nome, a, b in (("Plaid 2024->2025", 390, 546), ("Zapier 2022->2023", 230, 310)):
    print(f"{nome}: {a} -> {b} M$  crescita={100*(b-a)/a:5.1f}%")
