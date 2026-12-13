"""Quanto vale il risparmio di RAM per un'azienda tipo, solo con dati pubblici.
Cosa vendiamo e a chi: liberare la RAM delle sandbox degli agenti AI mentre aspettano, ad aziende che fanno girare
quelle sandbox sui propri server. Si conta SOLO la RAM delle sandbox (non CPU, disco, rete, modello).
Uso: python3 valore.py KMAX_SWAP_KERNEL SMAX_O_FMAX   (sandbox che reggono nella stessa RAM, prova 6)

Dati pubblici (fonti in RISULTATI.md):
- AWS us-east-1 on-demand, 8 vCPU: r7i.2xlarge 64 GiB 0,529 $/h; c7i.2xlarge 16 GiB 0,357 $/h
  -> prezzo implicito della RAM = (0,529 - 0,357) / 48 $/GiB-h (stesso processore, cambia solo la RAM);
- prezzo di listino della RAM per sandbox: Daytona 0,0162 $/GiB-h; E2B 0,0000045 $/GiB-s (= 0,0162 $/GiB-h);
- Daytona 1 vCPU 0,0504 $/h; giro d'affari annuo dichiarato da Daytona: 100 M$ (CEO, 3/11/2026, non certificato);
- dimensione della sandbox: E2B base 0,5 GiB, code interpreter 2 GiB; si usa 2 GiB (1 vCPU + 2 GiB).
"""
import sys

K, F = float(sys.argv[1]), float(sys.argv[2])
ram_gib_h = (0.529 - 0.357) / 48          # $/GiB-h, costo della RAM per chi compra server AWS
quota = 1 - K / F                          # RAM risparmiata a parità di sandbox, rispetto allo swap del kernel
ORE = 8760

# Metodo 1: dal giro d'affari -> sandbox attive in media -> RAM -> costo -> risparmio
prezzo_sb_h = 0.0504 * 1 + 0.0162 * 2      # Daytona, sandbox da 1 vCPU e 2 GiB
sb_medie = 100e6 / (prezzo_sb_h * ORE)
costo_ram = sb_medie * 2 * ram_gib_h * ORE
print(f"Metodo 1: sandbox attive in media {sb_medie:,.0f}; costo RAM sui server {costo_ram / 1e6:.2f} M$/anno; "
      f"risparmio {quota:.0%} = {costo_ram * quota / 1e6:.2f} M$/anno")

# Metodo 2: per server. Server da 64 GiB (r7i.2xlarge): quante sandbox ci stanno con lo swap del kernel e con noi,
# a parità di comportamento misurato (stesso rapporto K:F della prova 6). Servono meno server: si risparmia la parte
# RAM del prezzo del server (la CPU serve comunque, quindi si toglie solo la RAM, in modo prudente).
sb_server_k = 64 / 2 * (K / K)             # riferimento: 32 sandbox da 2 GiB per server con lo swap del kernel
sb_server_f = sb_server_k * F / K
server_k = sb_medie / sb_server_k
server_f = sb_medie / sb_server_f
risparmio2 = (server_k - server_f) * 64 * ram_gib_h * ORE
print(f"Metodo 2: server da 64 GiB {server_k:,.0f} -> {server_f:,.0f}; risparmio solo RAM {risparmio2 / 1e6:.2f} M$/anno")
print(f"(prezzo RAM usato {ram_gib_h:.5f} $/GiB-h; fattore di densità {F / K:.2f})")
