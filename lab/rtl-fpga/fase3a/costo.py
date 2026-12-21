# Fase 3a, corsa su f2.6xlarge: costo (STIMATO). Cosa si conta: una f2.6xlarge on-demand us-east-1 accesa al più fino
# al tetto, il suo disco gp3 e l'IPv4 pubblico, in euro con IVA 22%. Niente sintesi, niente S3, niente AFI nostra:
# l'immagine FPGA è quella pubblica di AWS (agfi-09d63a981b83fa3ea), gratis.
# Prezzi RIPORTATI: f2.6xlarge 1,98 $/h (Price List API 11/12/2026, docs/rtl-fpga/PIANO-v4.md sez. 7); gp3 0,08 $/GB-mese
# e IPv4 0,005 $/h come lab/rtl-fpga/vivado-licenza/costo.py; cambio 1,0855 e IVA 1,22 come piano-v4/costi_v4.py.
# Mese = 730 h. Il secondo modo è costo.awk (stessi dati, formula scritta da capo).
F2, GB_MESE, IPV4 = 1.98, 0.08, 0.005
CAMBIO, IVA = 1.0855, 1.22
GB = 300                 # massimo accettato da lancia.sh
TETTO_MIN = 120          # sulla_macchina.sh spegne (e cancella) la macchina dopo 120 min dal suo avvio
AVVIO_MIN = 15           # lancia.sh termina la macchina se FNX|INIZIO non arriva in 15 min
TIPICO_MIN = 60          # STIMATO: avvio 5, strumenti e driver 15, immagine 2, misure 20, margine 18

def eur(minuti):
    h = minuti / 60
    usd = h * (F2 + GB * GB_MESE / 730 + IPV4)
    return usd, usd / CAMBIO * IVA

for nome, m in (("tipico", TIPICO_MIN), ("tetto", TETTO_MIN + AVVIO_MIN)):
    usd, e = eur(m)
    print(f"{nome}: {m} min, {usd:.4f} $ = {e:.2f} EUR con IVA")
