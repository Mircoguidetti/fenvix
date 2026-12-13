"""P2 - Recupero di somme pagate in piu' ai fornitori (recovery audit) per un'azienda media italiana.
Cosa si conta: soldi recuperati in un audit e quota a noi, per un cliente tipo.
Fonti dei tassi (numeri dei venditori, P2008): PRGX ~1 M$ per 1 mld$ di spesa (0,10%);
apexanalytix ~3,5 M$ per 1 mld$ (0,35%); Xelix 0,25-0,5% della spesa annua in un audit storico (P2007);
Texas con controlli buoni ~0,05% (P2008). Commissione: Texas 22,5% (P2008), apexanalytix 20-30% (P2005).
Ipotesi (non verificate): spesa fornitori del cliente 20, 50, 200 M EUR/anno; audit su 2 anni di storico
(le fatture XML SdI sono disponibili dal 2019, P2040); i tassi sono per anno di spesa.
"""
spese = [20e6, 50e6, 200e6]
tassi = {"Texas buoni controlli": 0.0005, "PRGX": 0.0010, "Xelix basso": 0.0025, "apexanalytix": 0.0035, "Xelix alto": 0.0050}
anni = 2
fee = [0.20, 0.225, 0.30]
print("spesa_M  tasso_nome  tasso%  recuperato_k  quota20_k  quota22.5_k  quota30_k")
for s in spese:
    for n, t in tassi.items():
        rec = s * t * anni
        print(f"{s/1e6:6.0f}  {n:22s} {t*100:5.2f}  {rec/1e3:10.1f}  " + "  ".join(f"{rec*f/1e3:8.1f}" for f in fee))
# Controllo esempio Tellius: 1 mld$ -> 1-3,5 M$ recuperati, fee 22,5% -> 225-790 k$
for t in (0.0010, 0.0035):
    print(f"controllo Tellius: 1 mld * {t*100:.2f}% * 22,5% = {1e9*t*0.225/1e3:.0f} k")
