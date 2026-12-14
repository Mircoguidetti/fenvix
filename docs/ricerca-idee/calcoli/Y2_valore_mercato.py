#!/usr/bin/env python3
"""Y2 - DRS/gestione memoria per Proxmox dopo VMware: valore per host, prezzo dei concorrenti, mercato.

Cosa vendiamo e a chi: software che bilancia il carico e gestisce la memoria (overcommit, rightsizing,
"cosa succede se") nei cluster Proxmox di aziende che hanno lasciato vSphere con DRS acceso; pagato con
pilot a prezzo fisso, poi percentuale del risparmio verificato (host non comprati / liberati).
Ogni numero fuori da questa riga non conta.

Dati (fonte tra parentesi, file in fonti/):
"""
# --- dati letti ---
HOST_COST_USD = 30_000          # nuovo host "upwards of USD 30,000" [Y2045 r.33]
REFRESH_YEARS = 5               # ciclo di rinnovo 5 anni [Y2046 r.520]
TURBO_USD_PER_VM = 135          # licenza Turbonomic $135 per VM l'anno [Y2046 r.1051]
TURBO_RANGE = (50, 190)         # $50-190 per workload l'anno [Q3072 r.52] (numero di terzi)
VM_PER_HOST = {"HorizonIQ": 300 / 19,   # 300 VM su 19 nodi [Y2042 r.301-302]
               "Denver": 1500 / 40}      # 1.500 VM su 40 host [Y2045 r.13]
PVE_SUB_EUR_SOCKET = {"Basic": 370, "Standard": 550, "Premium": 1100}  # [Q3001 r.211,236,260]
SOCKETS_PER_HOST = 2            # [ipotesi] host a 2 socket
VCF_LIST_USD_CORE = 350         # listino VCF per core l'anno [W2046 r.33]
VCF_REAL_USD_CORE = (185, 275)  # dove chiudono i contratti [W2046 r.125]
MIN_CORES_PER_CPU = 16          # minimo 16 core per processore [W2046 r.53]
DRS_2006_USD_SERVER = 2000      # DRS venduto a parte, $2.000 per server, 2006 [Y2051 r.137]
PVE_HOSTS = [("2025-04", 1.5e6, "Y2031 r.182"), ("2026-05", 2.0e6, "Y2001 r.215"),
             ("2026-09", 2.3e6, "O2073 r.184"), ("2026-11", 2.6e6, "O2072 r.217")]
PVE_SUPPORT_ENTERPRISES = 60_000  # [O2072 r.219]
OUR_SHARE = 0.25                # 25% del risparmio: modello Redress [W2046 r.14, r.48] e Q3 (registro)

# --- ipotesi dichiarate (da verificare con la prova) ---
HOSTS_SAVED = {"basso": 0.10, "medio": 0.20, "alto": 0.33}  # 0,33 = Denver, ma è CPU+RAM usate, non host [Y2045 r.33]

print("A) Costo annuo di un host (solo ferro, ammortizzato):")
host_year = HOST_COST_USD / REFRESH_YEARS
print(f"   {HOST_COST_USD} / {REFRESH_YEARS} = {host_year:.0f} $/host/anno")

print("\nB) Risparmio per host del cluster e nostra quota (25%):")
for k, p in HOSTS_SAVED.items():
    s = host_year * p
    print(f"   {k}: {p:.0%} host in meno -> {s:.0f} $/host/anno risparmiati; a noi {s*OUR_SHARE:.0f} $/host/anno")

print("\nC) Cosa costa oggi il prodotto originale per host:")
for name, v in VM_PER_HOST.items():
    print(f"   Turbonomic, {name} ({v:.1f} VM/host): {TURBO_USD_PER_VM*v:.0f} $/host/anno "
          f"(range terzi {TURBO_RANGE[0]*v:.0f}-{TURBO_RANGE[1]*v:.0f})")
print(f"   DRS 2006 venduto a parte: {DRS_2006_USD_SERVER} $/server (una tantum, listino)")
cores = SOCKETS_PER_HOST * MIN_CORES_PER_CPU
print(f"   VCF oggi (DRS incluso, non separabile): {cores} core x {VCF_LIST_USD_CORE} = {cores*VCF_LIST_USD_CORE} $/host/anno listino; "
      f"{cores*VCF_REAL_USD_CORE[0]}-{cores*VCF_REAL_USD_CORE[1]} reale")
for k, e in PVE_SUB_EUR_SOCKET.items():
    print(f"   Proxmox {k}: {e*SOCKETS_PER_HOST} EUR/host/anno")

print("\nD) Budget liberato per host uscendo da VCF (minimo 32 core) verso Proxmox Standard:")
lo = cores*VCF_REAL_USD_CORE[0] - PVE_SUB_EUR_SOCKET["Standard"]*SOCKETS_PER_HOST
hi = cores*VCF_LIST_USD_CORE - PVE_SUB_EUR_SOCKET["Standard"]*SOCKETS_PER_HOST
print(f"   {lo:.0f}-{hi:.0f} (misto $ e EUR, cambio non applicato) per host l'anno")

print("\nE) Crescita host Proxmox (numeri dichiarati da Proxmox):")
for (d0, h0, s0), (d1, h1, s1) in zip(PVE_HOSTS, PVE_HOSTS[1:]):
    print(f"   {d0} -> {d1}: +{(h1-h0)/1e6:.1f} M host ({s0} -> {s1})")
print(f"   totale apr 2025 -> nov 2026 (19 mesi): +{(PVE_HOSTS[-1][1]-PVE_HOSTS[0][1])/1e6:.1f} M")

print("\nF) Host e clienti necessari per 1 M$ l'anno a noi:")
for k, p in HOSTS_SAVED.items():
    fee = host_year * p * OUR_SHARE
    h = 1e6 / fee
    print(f"   {k}: {h:.0f} host gestiti = {h/50:.0f} clienti da 50 host, {h/20:.0f} da 20 host")
print(f"   quota sugli host Proxmox dichiarati (2,6 M), scenario medio: {1e6/(host_year*0.20*OUR_SHARE)/2.6e6:.4%}")
