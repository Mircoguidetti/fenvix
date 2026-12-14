"""Ponte tra il costo del piano v1 (1.184,98 $) e il conto del piano v2 (3.286,46 EUR IVA compresa).
Ogni passo aggiunge una sola cosa; prezzi come in tetto_euro.py (listino ufficiale AWS us-east-1)."""
P = {"sint": 0.8064, "f2.6": 1.98, "f2.48": 15.84, "r7i": 2.1168}
X = 300 * 0.08 / 730 + 0.005  # disco + IPv4 per ora
def c(o, extra=0): return sum(P[k] * h for k, h in o.items()) + extra * sum(o.values())
v1 = {"sint": 180 + 160, "f2.6": 60 + 40, "f2.48": 30 + 5 + 10}
peggiore = {"sint": 360 + 320, "f2.6": 90 + 60, "f2.48": 45 + 8 + 15}
nuove = {"sint": 3, "f2.48": 4, "r7i": 60}
a = c(v1); b = c(peggiore); d = c({**peggiore, "sint": 683, "f2.48": 72, "r7i": 60})
tutte = {"sint": 683, "f2.6": 150, "f2.48": 72, "r7i": 60}
e = c(tutte, X)
fissi = 16 + 50 * 0.023 * 12
riserva = 733.10
tot = e + fissi + riserva
righe = [("piano v1 (ore del piano, senza disco)", a),
         ("+ caso peggiore delle ore (sintesi x2, ore FPGA x1,5)", b - a),
         ("+ voci nuove: passo 3a (3 h sintesi, 4 h f2.48) e r7i.8xlarge 60 h per il SoC grande", d - b),
         ("+ disco 300 GB e IPv4 per ogni ora di macchina", e - d),
         ("+ dominio 16 $ e S3 12 mesi", fissi),
         ("+ riserva per i piani B", riserva)]
s = 0
for n, v in righe: s += v; print(f"{n:85} {v:9.2f} $  (totale {s:9.2f} $)")
iva = s * 0.22; print(f"{'+ IVA 22%':85} {iva:9.2f} $  (totale {s+iva:9.2f} $)")
print(f"{'in euro a 1,0820 $/EUR':85} {'':9}    (totale {(s+iva)/1.082:9.2f} EUR)")
