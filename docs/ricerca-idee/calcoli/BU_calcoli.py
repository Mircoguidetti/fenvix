# Calcoli del memo "angolo Blacksmith/Ubicloud" (14/12/2026). Fonti tra parentesi quadre.
# Cosa si conta: (1) quanto varrebbe un "Blacksmith" per Azure DevOps e per Bitbucket se avesse la stessa
# penetrazione che Blacksmith ha su GitHub Actions (stima per proporzione, NON verificata);
# (2) prezzo per minuto pagato oggi agli agenti Microsoft; (3) pareggio di una macchina Hetzner noleggiata.
ARR_BLACKSMITH = 50e6          # $ stima Sacra [W4001 r.80]
AZIENDE_BLACKSMITH = 10000     # "more than 10,000 companies" [W4012 r.52]
# Quote d'uso [BU005]: organizzazioni (CI/CD Tools Adoption Survey 2026, n=827) e sviluppatori al lavoro (DevEco 2026)
org = {"GitHub Actions": 47, "Azure DevOps": 15, "Bitbucket": 6, "Jenkins": 28}
dev = {"GitHub Actions": 38.1, "Azure DevOps": 11.7, "Bitbucket": 4.2, "Jenkins": 37.0}
print("§1 Valore per proporzione (stessa penetrazione di Blacksmith su GitHub Actions) [stima]")
for k in ("Azure DevOps", "Bitbucket", "Jenkins"):
    a = ARR_BLACKSMITH * org[k] / org["GitHub Actions"]
    b = ARR_BLACKSMITH * dev[k] / dev["GitHub Actions"]
    print(f"  {k:13s} per organizzazioni: {a/1e6:5.1f} M$   per sviluppatori: {b/1e6:5.1f} M$")
print(f"  ARR medio per azienda Blacksmith: {ARR_BLACKSMITH/AZIENDE_BLACKSMITH:,.0f} $/anno")

print("§2 Prezzo pagato oggi a Microsoft per un parallel job ospitato (40 $/mese, minuti illimitati) [BU004]")
for nome, minuti in (("8 h x 22 giorni", 8*60*22), ("24 h x 30 giorni", 24*60*30)):
    print(f"  {nome:16s}: {minuti:6d} min -> {40/minuti:.5f} $/min (2 core, 7 GB) [BU003 r.158]")
print(f"  Blacksmith 2 vCPU: 0.00400 $/min [W4003]")
# Il cliente che usa agenti esterni paga a Microsoft 15 $/mese per parallel job self-hosted (il primo gratis) [BU004 r.231]
soglia = (40 - 15) / 0.004
print(f"  Minuti al mese per slot sotto cui 15 $ + 0,004 $/min costa meno di 40 $: {soglia:,.0f}")
print(f"  Cliente del caso BU006 (20 parallel job ospitati, il primo gratis [BU004 r.230]): {19*40} $/mese = {19*40*12:,} $/anno")

print("§3 Hetzner AX102: 259 €/mese + 129 € attivazione [W4042 r.204, r.210], cambio 1,0820 $/€ [W4053]")
eur_mese = 259 + 129/24
usd_mese = eur_mese * 1.0820
slot = 16                      # 32 thread -> 16 slot da 2 vCPU, come in W4_calcoli
ricavo_pieno = slot * 0.004 * 43200
print(f"  costo macchina {usd_mese:.1f} $/mese; ricavo al 100% d'uso a 0,004 $/min: {ricavo_pieno:,.0f} $/mese")
print(f"  pareggio (solo macchina): {100*usd_mese/ricavo_pieno:.1f}% di uso")
print("  Non contati: cache, banda, persone, macchine di riserva, licenze Windows.")
