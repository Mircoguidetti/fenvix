#!/usr/bin/env python3
"""Calcoli del tema Z8 (review del codice con AI). Ogni numero in ingresso ha la fonte accanto.
Cosa vendiamo e a chi: review del codice con AI (prodotto tipo CodeRabbit/Qodo) a team software
che oggi pagano o costruiscono in casa un revisore AI, negli angoli GitLab self-managed, Bitbucket DC,
Azure DevOps Server, Gerrit e reti chiuse. Ogni numero fuori da questa riga non conta."""

def mesi(a1, m1, a2, m2):
    return (a2 - a1) * 12 + (m2 - m1)

print("§1 CodeRabbit: tempo dalla fondazione a 100 M$ di ARR")
# fondata "early 2023" [Z8043 r.77; Z8044 r.98] -> gennaio-aprile 2023 (ipotesi)
# 100 M$ ARR: ottobre 2026 [Z8044 r.90], annuncio 12/11/2026 [Z4001 r.19-24]
lo, hi = mesi(2023, 4, 2026, 10), mesi(2023, 1, 2026, 11)
print(f"  mesi: {lo}-{hi}  (anni {lo/12:.1f}-{hi/12:.1f})")
arr = [("set 2025", 15), ("fine 2025", 25), ("ott 2026", 100)]  # [Z8043 r.81; Z8044 r.90]
for (n1, a), (n2, b) in zip(arr, arr[1:]):
    print(f"  {n1} {a} M$ -> {n2} {b} M$: x{b/a:.2f}")
clienti = 20000  # [Z4001 r.24]
print(f"  ARR medio per cliente: {100e6/clienti:,.0f} $")

print("§2 CodeRabbit self-hosted: spesa minima l'anno (500 posti minimo [Z4021 r.25; Z8059 r.36])")
for p in (24, 30):  # 24 $ Pro [Z8044 r.117]; 30 $ al mese [Z8043 r.91]
    print(f"  500 posti x {p} $/mese x 12 = {500*p*12:,} $")

print("§3 Costo di farlo in casa: Cloudflare, 30 giorni [Z8027 r.1590-1607]")
runs, mr, costo_medio = 131246, 48095, 1.19
tok_mese = runs * costo_medio
print(f"  token: {runs} review x {costo_medio} $ = {tok_mese:,.0f} $ in 30 giorni")
print(f"  su un anno (x365/30): {tok_mese*365/30:,.0f} $")
print(f"  per merge request: {tok_mese/mr:.2f} $ ({runs/mr:.2f} review per MR)")
for nome, prezzo in (("Greptile base 1 $ [H3002 r.138]", 1.00), ("Qodo media 1,55 $ [H3041 r.221]", 1.55)):
    print(f"  stesse review a listino {nome}: {runs*prezzo:,.0f} $ in 30 giorni")
print("  Uber [Z8026 r.115]: 10.000 commit/sett x 10 min")
ore = 10000 * 10 / 60
print(f"  = {ore:,.0f} ore/sett (Uber scrive ~1.500); 1.500 x 52 / 2.000 ore = {1500*52/2000:.0f} anni-persona")

print("§4 GitLab: ricavi da clienti self-managed (FY26) [Z8024 r.147, r.230, r.256]")
ric = 955
print(f"  955 M$ x (1 - 0,32 SaaS) = {ric*(1-0.32):.1f} M$")
print(f"  955 M$ x 0,70 ('nearly 70%') = {ric*0.70:.1f} M$")

print("§5 Quanto ci hanno messo i leader")
print(f"  Qodo: primo agente di review 2023 [Z8022 r.93] -> tutto in rete chiusa ott 2026 [Z8019 r.100]: {mesi(2023,12,2026,10)}-{mesi(2023,1,2026,10)} mesi")
print(f"  Qodo Gerrit: webhook set 2025 [Z8050] -> integrazione nativa ago 2026 [Z8019 r.108]: {mesi(2025,9,2026,8)} mesi")
print(f"  Greptile: v3 riscritta set 2025 [Z8001 r.76] -> v5 ago 2026 [Z8001 r.146]: {mesi(2025,9,2026,8)} mesi")
print(f"  Graphite: fondata ~2021 ('nearly five years' a dic 2025) [Z4030 r.74] -> comprata dic 2025 [Z4029 r.69]: ~{mesi(2021,1,2025,12)} mesi")

print("§6 Bitbucket Data Center: tempo che resta [Z8016 r.451]")
print(f"  dic 2026 -> 28 mar 2029: {mesi(2026,12,2029,3)} mesi")
