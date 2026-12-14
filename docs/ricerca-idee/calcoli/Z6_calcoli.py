#!/usr/bin/env python3
"""Z6 - sandbox per agenti AI: calcoli del tema (giro Z, 14/12/2026).
Cosa vendiamo e a chi: un servizio di sandbox per agenti (esecuzione isolata del codice scritto dagli agenti),
a team che oggi pagano gia' E2B/Daytona/Modal o che se lo fanno in casa. Ogni numero fuori da questa riga non conta.
Tutti i dati in ingresso sono copiati dalle fonti (ID tra parentesi). Rifatto in modo indipendente in Z6_calcoli.awk.
"""
from datetime import date

def mesi(a, b):
    return (b - a).days / 30.4375

print("== §1 Ricavi dichiarati delle sandbox pure (M$ di run-rate) ==")
e2b = 120.0          # E2B, fine ottobre 2026 (Z6047 r.79; G2005 r.34) - dichiarato dall'azienda
daytona = 100.0      # Daytona, proiezione di ottobre 2026 (G2022 r.29)
modal_sb = 300.0     # Modal Sandboxes, ottobre 2026 (Z6028 r.265; pagina scritta da un LLM, r.342)
print(f"somma E2B+Daytona+Modal Sandboxes = {e2b+daytona+modal_sb:.0f} M$")
modal_maggio_tot = 300.0  # Modal intera, maggio 2026: 'surpassing $300 million' (Z6027 r.99)
quota = 1/3               # 'Sandboxes already drive more than a third of our revenue' (Z6027 r.153)
print(f"Modal Sandboxes a maggio 2026 (controllo, solo dati dell'azienda): > {modal_maggio_tot*quota:.0f} M$")

print("\n== §2 Crescita di E2B (Sacra, Z6047 r.79-80) ==")
p = [(date(2025,10,31), 8.5), (date(2025,12,31), 16.0), (date(2026,10,31), 120.0)]
print(f"ott-2025 -> ott-2026: x{p[2][1]/p[0][1]:.1f} in {mesi(p[0][0],p[2][0]):.1f} mesi")
print(f"dic-2025 -> ott-2026: x{p[2][1]/p[1][1]:.1f} in {mesi(p[1][0],p[2][0]):.1f} mesi")

print("\n== §3 Quanto tempo ai leader per il prodotto vero ==")
print(f"Daytona: rilancio 17/4/2025 -> 100 M$ (ottobre 2026): {mesi(date(2025,4,17), date(2026,10,10)):.1f} mesi (G2022 r.57, r.29)")
print(f"Daytona: azienda nata 9/2023 -> 100 M$: {mesi(date(2023,9,1), date(2026,10,10)):.1f} mesi (G2022 r.56)")
print(f"Modal: Sandboxes dal 2023, 'took two years for the explosion' (Z6027 r.113) -> circa 24 mesi")
print(f"E2B: primo miliardo di sandbox in circa 3 anni, terzo miliardo in circa 1 mese (G2005 r.22) -> 36 mesi")
print("Daytona: 4 CVE di classe 'escape' in 24 mesi (G2022 r.137) -> 1 ogni 6 mesi")

print("\n== §4 Costo di farselo in casa vs comprarlo ==")
base = 189000.0             # stipendio medio ingegnere (Carta, citato da Blaxel, Z6008 r.169)
mult = (1.25, 1.40)         # costo pieno (Z6008 r.170)
inge = (5, 6)               # StackAI: '5-6 of our platform engineers' (Z6024 r.29)
lo = base*mult[0]*inge[0]; hi = base*mult[1]*inge[1]
print(f"StackAI, persone sulla sandbox in casa: {lo/1e6:.2f} - {hi/1e6:.2f} M$/anno (solo stipendi)")
vcpu_h = 0.0504; gib_h = 0.0162     # listino E2B/Daytona (G2022 r.40; Z6047 r.129: 0.000014 $/vCPU-s, 0.0000045 $/GiB-s)
print(f"controllo listino E2B: 0.000014*3600 = {0.000014*3600:.4f} $/vCPU-h; 0.0000045*3600 = {0.0000045*3600:.4f} $/GiB-h")
sb_h = 1*vcpu_h + 2*gib_h           # sandbox tipo: 1 vCPU, 2 GiB
print(f"sandbox 1 vCPU + 2 GiB a listino: {sb_h:.4f} $/ora")
for c in (lo, hi):
    ore = c/sb_h
    print(f"  con {c/1e6:.2f} M$ si comprano {ore/1e6:.1f} M ore-sandbox = {ore/8760:.0f} sandbox sempre accese")
print(f"Lovable: codice di orchestrazione 15.000 -> 700 righe (G2008 r.118): -{(1-700/15000)*100:.1f}%")
print("Blaxel (venditore): 2 ingegneri anno 1 = 470-530 k$ (Z6008 r.170); on-call 24/7 = minimo 8 persone (Z6008 r.203)")

print("\n== §5 Prezzi a confronto ($/vCPU-ora) ==")
nf = 0.01667               # Northflank (Z6038 r.49; Z6046 r.96)
modal_core = 0.1419        # Modal, per core fisico = 2 vCPU (Z6046 r.120, r.185)
sprites = 0.03825          # Fly.io Sprites (Z6046 r.129)
print(f"E2B/Daytona {vcpu_h} / Northflank {nf} = x{vcpu_h/nf:.2f}")
print(f"Modal per vCPU = {modal_core/2:.4f} -> x{(modal_core/2)/vcpu_h:.2f} rispetto a E2B")
print(f"Sprites {sprites} -> x{sprites/vcpu_h:.2f} rispetto a E2B")

print("\n== §6 Europa: spesa cloud sovrano (Gartner via The Register, Z6052 r.102-106) ==")
eu25 = 6.9
print(f"Europa 2025 = {eu25} G$; 'more than triple' al 2027 -> > {eu25*3:.1f} G$")
prem = 0.13  # GSMA: disposti a pagare in media +13% (Z6050 r.94, solo titolo, report a pagamento)
print(f"Prezzo E2B con +13% di 'sovranita'': {vcpu_h*(1+prem):.4f} $/vCPU-h (resta x{vcpu_h*(1+prem)/nf:.2f} Northflank)")

print("\n== §7 Limiti di durata delle sandbox (ore) ==")
lim = {"AWS Lambda MicroVMs": 8, "E2B Pro": 24, "E2B Base": 1}  # Z6015 r.235; Z6003 r.128
need = 11*24  # esempio Cortex: migrazione di 11 giorni (Z6013 r.37)
for k, v in lim.items():
    print(f"{k}: {v} h -> il lavoro di 11 giorni ({need} h) e' x{need/v:.0f} il limite")
