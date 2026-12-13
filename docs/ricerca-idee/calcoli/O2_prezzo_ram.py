"""O2 — Prezzo al GB-mese della RAM venduta dai provider prima/dopo i rincari 2026 (righe con GB>0),
e ricavo lordo per host da 512 GB se si liberano il 25-35% di pagine fredde vendute al nuovo prezzo per GB.
Dati: O2_prezzo_ram.tsv (prezzi letti nelle fonti O2012, O2008). Uso: python3 -I O2_prezzo_ram.py"""
import pathlib
P = pathlib.Path(__file__).resolve().parent / "O2_prezzo_ram.tsv"
for l in open(P):
    if l.startswith("#"):
        continue
    voce, a, b, gb, fonte = l.split()
    a, b, gb = float(a), float(b), float(gb)
    if gb <= 0:
        print(f"{voce}: {a:.2f} -> {b:.2f} EUR/mese (+{(b/a-1)*100:.0f}%) [{fonte}]")
        continue
    pa, pb = a / gb, b / gb
    print(f"{voce}: {pa:.3f} -> {pb:.3f} EUR/GB-mese (+{(pb/pa-1)*100:.0f}%) [{fonte}]")
    if voce.startswith(("OVH_VPS", "netcup")):
        for fr in (0.25, 0.35):
            print(f"   host 512 GB, fredda {fr:.0%}: {512*fr:.0f} GB liberati -> ricavo lordo {512*fr*pb*12:.0f} EUR/anno "
                  f"(prima {512*fr*pa*12:.0f})")
