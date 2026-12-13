"""Quanto vale il risparmio di RAM per un'azienda tipo, solo con dati pubblici (versione 2, dopo la revisione).

Cosa vendiamo e a chi: liberare la RAM delle sandbox degli agenti AI mentre aspettano, ad aziende che fanno girare
quelle sandbox sui propri server. Si conta SOLO la RAM prenotata per le sandbox: non CPU, disco, rete, modello.

Uso: python3 valore.py K S [RSS_FENVIXD_MIB] [CPU_PER_SANDBOX]
  K = sandbox che reggono con lo swap del kernel, S = con fenvixd, nella stessa RAM della prova 6 (L = 1 GiB);
  RSS_FENVIXD_MIB = picco di RAM di fenvixd fuori dal limite (si aggiunge alla RAM della condizione S).

Dati pubblici (fonti in LEGGIMI.md):
- AWS us-east-1 on-demand, 8 vCPU stesso processore: c7i.2xlarge 16 GiB 0,357 $/h; m7i.2xlarge 32 GiB 0,403 $/h;
  r7i.2xlarge 64 GiB 0,529 $/h. Il prezzo della RAM si ricava dalla differenza (cambia solo la RAM).
- Daytona: 0,0504 $/vCPU-h e 0,0162 $/GiB-h; giro d'affari annuo dichiarato dal CEO: 100 M$ (3/11/2026, non certificato).
Ipotesi (non dati): sandbox da 1 vCPU e 2 GiB (taglia del code interpreter di E2B); variante da 0,5 GiB (taglia base).

Il fattore di risparmio viene dalla prova 6 così: RAM per sandbox con lo swap del kernel = L / K;
con fenvixd = (L + RSS_FENVIXD) / S. Risparmio = 1 - (RAM con fenvixd) / (RAM con swap del kernel).
Vale solo se la RAM è il limite del server (nella prova 6 la CPU era al 19-24%: va dichiarato).
"""
import math, sys

K, S = float(sys.argv[1]), float(sys.argv[2])
RSS = float(sys.argv[3]) if len(sys.argv) > 3 else 0.0
CPU_SB = float(sys.argv[4]) if len(sys.argv) > 4 else 0.03  # vCPU per sandbox misurata nella prova 6 (da aggiornare col giro 2)
L = 1024.0
ORE = 8760
assert 0 < K < S, "serve S > K > 0: senza vantaggio di fenvixd non c'è risparmio da contare"
quota = 1 - ((L + RSS) / S) / (L / K)
assert 0 < quota < 1, f"quota fuori da (0, 1): {quota}"
print(f"Risparmio di RAM rispetto allo swap del kernel: {quota:.1%} (K={K:.0f}, S={S:.0f}, fenvixd {RSS:.0f} MiB)")

# ---- prezzo della RAM, due coppie di server indipendenti ----
p_a = (0.529 - 0.357) / 48   # r7i - c7i
p_b = (0.403 - 0.357) / 16   # m7i - c7i
print(f"Prezzo della RAM: {p_a:.5f} $/GiB-h (r7i-c7i), {p_b:.5f} $/GiB-h (m7i-c7i)")

# ---- quante sandbox attive in media ha un'azienda come Daytona ----
prezzo_sb_h = 0.0504 * 1 + 0.0162 * 2
sb = 100e6 / (prezzo_sb_h * ORE)
print(f"Sandbox attive in media (100 M$/anno / {prezzo_sb_h:.4f} $ per sandbox-ora): {sb:,.0f}")

for gib in (2.0, 0.5):
    # Metodo 1: lineare. RAM prenotata x prezzo x ore x quota.
    m1 = [sb * gib * p * ORE * quota for p in (p_b, p_a)]
    # Metodo 2: per server, contando i server interi. Server r7i.2xlarge (64 GiB, 8 vCPU). Con lo swap del kernel
    # ogni sandbox prenota gib; con fenvixd ne prenota gib*(1-quota). Server = ceil(sandbox / per server), dove per
    # server = min(RAM / prenotazione, limite di CPU). Il limite di CPU usa la CPU misurata nella prova 6 per sandbox
    # (0,03 vCPU) con margine 2x. Il risparmio è la parte RAM del prezzo dei server in meno (prudente: la CPU dei
    # server tolti non si conta come risparmio).
    cpu_per_sb = CPU_SB * 2
    def server(pren):
        per = min(math.floor(64 / pren), math.floor(8 / cpu_per_sb))
        return math.ceil(sb / per), per
    nk, pk = server(gib)
    nf, pf = server(gib * (1 - quota))
    m2 = [(nk - nf) * 64 * p * ORE for p in (p_b, p_a)]
    print(f"Sandbox da {gib} GiB: metodo 1 {m1[0] / 1e6:.2f}-{m1[1] / 1e6:.2f} M$/anno; metodo 2 server {nk:,} -> {nf:,} "
          f"({pk} -> {pf} sandbox per server), {m2[0] / 1e6:.2f}-{m2[1] / 1e6:.2f} M$/anno")
