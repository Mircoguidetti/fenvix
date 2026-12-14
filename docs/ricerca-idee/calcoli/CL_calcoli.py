# Calcoli del memo copia-blacksmith-distribuzione-14-12.md (14/12/2026)
# Cosa si conta: margine lordo (solo macchina) di un runner CI ospitato su macchine Hetzner AX102 noleggiate,
# ai prezzi pubblici di GitHub, Blacksmith e Ubicloud; e ricavo medio per cliente di Blacksmith.
# Fonti: CL014 (AX102 259 EUR/mese, 0,415 EUR/ora, 129 EUR setup, letta oggi), W4053 (cambio 1,0820),
# W4022 (GitHub 0,006), CL003 (Blacksmith 0,004; 50 M$ ARR ago-26; clienti 700/5000/10000),
# AN025 (Ubicloud premium 0,002 per 2 vCPU, default per i nuovi clienti).
EUR_USD = 1.0820
MESE_EUR, ORA_EUR, SETUP_EUR = 259.0, 0.4150, 129.0
SLOT = 16                    # 32 thread / 2 vCPU per slot; 128 GB / 8 GB per slot = 16
MIN_MESE = 60 * 24 * 30
costo_mese = MESE_EUR * EUR_USD
print("== 1. Una AX102 a canone mensile ==")
print(f"costo macchina/mese = {costo_mese:.1f} $ (setup {SETUP_EUR*EUR_USD:.1f} $ una tantum, non contato)")
prezzi = [("GitHub hosted", 0.006), ("Blacksmith", 0.004), ("Ubicloud premium (prezzo-pavimento su Hetzner)", 0.002)]
for nome, p in prezzi:
    pieno = SLOT * p * MIN_MESE
    pareggio = costo_mese / pieno
    print(f"{nome:48s} prezzo {p:.4f} $/min  ricavo a uso 100% {pieno:8.1f} $  pareggio {pareggio*100:5.1f}% d'uso")
    for u in (0.10, 0.20, 0.35):
        r = pieno * u
        print(f"    uso {u*100:3.0f}% -> ricavo {r:8.1f} $  margine lordo {(r-costo_mese)/r*100:6.1f}%")
print("== 2. AX102 a ore (solo quando serve) ==")
costo_slot_min = ORA_EUR * EUR_USD / 60 / SLOT
print(f"costo per slot-minuto a macchina piena = {costo_slot_min:.6f} $")
for nome, p in prezzi:
    print(f"{nome:48s} pareggio a {costo_slot_min/p*100:5.1f}% di riempimento delle ore pagate")
print("== 3. Ricavo medio per cliente di Blacksmith (paganti e gratis insieme) ==")
for arr, clienti, nota in ((50e6, 5000, "ARR ago-26 / clienti ago-26"), (50e6, 10000, "ARR ago-26 / clienti ott-26 (minimo)")):
    print(f"{nota:40s} {arr/clienti:9.0f} $/anno per cliente")
print("== 4. Prezzo di un nuovo arrivato rispetto al pavimento ==")
print(f"Blacksmith / Ubicloud premium = {0.004/0.002:.1f}x ; GitHub / Ubicloud premium = {0.006/0.002:.1f}x")
print("== 5. Il cliente-esempio di Blacksmith (W4017 r.55, r.65): 2.500 vCPU al picco ==")
macchine = 2500 / 32
print(f"macchine AX102 da 32 vCPU per il picco = {macchine:.0f} ; costo fisso/mese = {round(macchine)*costo_mese:,.0f} $")
