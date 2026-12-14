"""Spesa AWS del piano FPGA: valore di base (ore del piano) e TETTO (caso peggiore che non si supera, perche'
ogni fase si ferma quando arriva al suo tetto). Prezzi: listino ufficiale AWS (Price List Bulk API, us-east-1,
versione 20261211174825 per EC2/EBS, 20261214192436 per S3), file in lab/rtl-fpga/dati/prezzi_aws_*_14-12.txt.
Regole del tetto: ogni sintesi dura il doppio del piano; ore sulle macchine FPGA x1,5. Ore = stime (non misure).
Disco: ogni macchina accesa ha 300 GB gp3 (0,08 $/GB-mese, 730 h/mese), cancellato quando la macchina si spegne.
S3: 50 GB per 7 mesi (0,023 $/GB-mese). Dominio: 20 $ (stima, prezzo non letto). Traffico in uscita: non contato."""
P = {"sintesi": 0.8064, "f2.6": 1.98, "f2.48": 15.84}
DISCO_H = 300 * 0.08 / 730
fasi = {  # fase: (ore base, ore tetto)
    "3 core su 1 FPGA + misura scambio": ({"sintesi": 30 * 6, "f2.6": 60, "f2.48": 2}, {"sintesi": 30 * 12, "f2.6": 90, "f2.48": 4}),
    "4 otto FPGA, SoC grande": ({"sintesi": 20 * 8, "f2.48": 30}, {"sintesi": 20 * 16, "f2.48": 45}),
    "5 testbench": ({"f2.6": 40, "f2.48": 5}, {"f2.6": 60, "f2.48": 8}),
    "6 prodotto da mostrare": ({"f2.48": 10}, {"f2.48": 15}),
}
extra = {"6 prodotto da mostrare": 20.0}
def costo(ore): return sum(P[k] * h for k, h in ore.items()) + DISCO_H * sum(ore.values())
tb = tt = 0
for f, (b, t) in fasi.items():
    cb, ct = costo(b) + extra.get(f, 0), costo(t) + extra.get(f, 0)
    tb += cb; tt += ct
    print(f"fase {f:36} base {cb:8.2f} $   tetto {ct:8.2f} $   tetto cumulato {tt:8.2f} $")
s3 = 50 * 0.023 * 7
print(f"S3 50 GB x 7 mesi {s3:.2f} $")
print(f"TOTALE base {tb + s3:.2f} $   TETTO {tt + s3:.2f} $")
