"""Tetti per la fase 2 (stime d'ordine di grandezza, non previsioni), per un motore stile Manticore su F2.
Ingressi (dati/fase2_ingressi.csv, fonti nel file):
- e = cicli-core Manticore per istruzione x86 di Verilator, dai 9 design di Manticore: 225*475e6/(kHz*1e3)/(istr. x86);
- istruzioni Manticore per ciclo RTL di un SoC = istr. x86 per ciclo (Parendi tab. 3) * e; 8 byte l'una ("4096x64 URAM");
- core per FPGA: 225 (prototipo) o 398 (limite URAM della U200, Manticore app. A.7), 475 MHz;
- memoria interna VU47P 340,9 Mb; HBM 460 GB/s per FPGA.
Per ogni configurazione: tetto di calcolo = core*475e6/(istr. per ciclo); tetto HBM = banda/(byte istruzioni che non
stanno dentro); soglia di pareggio del caso B = (prezzo FPGA netto dei core host) / (prezzo di un core) * velocità di
un core. f2.6xlarge: 1 FPGA, 12 core host, 1,98 $/h; f2.48xlarge: 8 FPGA, 96 core host, 15,84 $/h (listino AWS).
Due capacità di memoria istruzioni per FPGA: "Manticore com'è" = core*4096 istruzioni (1 URAM per core);
"tutta dentro" = tutta la BRAM+URAM usata per istruzioni (progetto nuovo, non Manticore).
Non contati: lo stato del chip e la comunicazione tra FPGA; si assume scaling perfetto. I tetti sono ottimisti."""
import csv, math, sys
rows = [r for r in csv.reader(l for l in open(sys.argv[1]) if not l.startswith("#"))][1:]
e = [225 * 475e6 / (float(r[3]) * 1e3) / (float(r[2]) * 1e3) for r in rows if r[0] == "manticore"]
eff = {"media": math.exp(sum(map(math.log, e)) / len(e)), "migliore": min(e)}
print("cicli-core per istruzione x86: migliore %.2f  media %.2f" % (eff["migliore"], eff["media"]))
core_h = 0.714 / 8
uno = {"lr10": 0.45, "sr15": 0.43}
conf = [("1 FPGA, 225 core", 1, 225, 1.98, 12), ("1 FPGA, 398 core", 1, 398, 1.98, 12), ("8 FPGA, 398 core l'una", 8, 398, 15.84, 96)]
for r in rows:
    if r[0] != "soc": continue
    I = float(r[2]) * 1e6
    for nome, nf, nc, prezzo, host in conf:
        soglia = (prezzo - host * core_h) / core_h * uno[r[1]]
        for k, x in eff.items():
            istr = I * x
            calc = nf * nc * 475e6 / istr / 1e3
            fuori = istr * 8 - nf * 340.9e6 / 8
            hbm = float("inf") if fuori <= 0 else nf * 460e9 / fuori / 1e3
            ok = "passa" if min(calc, hbm) >= soglia else "NO"
            com_e = nf * nc * 4096
            print(f"{r[1]} | {nome:22} | {k:8} | soglia {soglia:6.2f} kHz | calcolo {calc:6.2f} | HBM {hbm:8.2f} | "
                  f"istr. {istr/1e6:5.1f} M; Manticore com'e' ne tiene {com_e/1e6:5.2f} M | {ok} (se tutta dentro)")
