# Prova della frequenza della corsia (copiato da vivado-licenza/costo.py; caso tipico portato a 4 corse): costo massimo (STIMATO). Cosa si conta: una m7i.4xlarge on-demand us-east-1 accesa al più fino
# al tetto, il suo disco gp3 e l'IPv4 pubblico, in euro con IVA 22%. Prezzi RIPORTATI: m7i.4xlarge 0,8064 $/h
# (listino 14/12, docs/rtl-fpga/PIANO.md r. 111); gp3 0,08 $/GB-mese (esempio della pagina EBS, regione non nominata); IPv4 pubblico 0,005 $/h; cambio 1,0855
# (BCE 10/12, come piano-v4/costi_v4.py). Mese = 730 h (convenzione del listino AWS).
TETTO_MIN = 100                             # il tetto conta dal primo comando della macchina (la macchina resta accesa fino al tetto se raccogli.sh non la termina)
AVVIO_MIN = 15                              # massimo: lancia.sh termina la macchina se FNX|INIZIO non arriva in 15 min
GB = 300                                    # massimo accettato da lancia.sh
CAMBIO, IVA = 1.0855, 1.22
ore = (TETTO_MIN + AVVIO_MIN) / 60
usd = ore * 0.8064 + GB * 0.08 / 730 * ore + 0.005 * ore
print(f"ore massime {ore:.3f}; macchina {ore*0.8064:.4f} $; disco {GB*0.08/730*ore:.4f} $; IPv4 {0.005*ore:.4f} $")
print(f"totale massimo {usd:.4f} $ = {usd/CAMBIO*IVA:.2f} EUR con IVA")
ore_t = (10 + 4 * 20) / 60                  # tipico: 10 min di avvio + 4 corse da circa 20 min (STIMATO)
usd_t = ore_t * (0.8064 + GB * 0.08 / 730 + 0.005)
print(f"caso tipico 90 min: {usd_t:.4f} $ = {usd_t/CAMBIO*IVA:.2f} EUR con IVA")
# Dopo la corsa del 21/12: accensione 09:02:34 (console, risultati/raccogli-aws-20261221.txt), FNX|FINE dopo 31 min;
# sulla_macchina.sh (ultima riga) lascia la macchina accesa fino al tetto e raccogli.sh la termina: Mirco ha incollato
# l'uscita di raccogli.sh ("terminata") alle 10:10:53, quindi accesa circa 68 min dall'accensione del kernel (STIMATO; la fatturazione parte poco prima; la cifra vera è
# nella bolletta di Mirco). Il caso "spenta alla fine dello script" (31,55 min) è solo il limite basso, per confronto.
for nome, minuti in (("accesa fino a raccogli.sh", 68.32), ("limite basso, spenta alla fine dello script", 31.55)):
    u = minuti / 60 * (0.8064 + GB * 0.08 / 730 + 0.005)
    print(f"corsa del 21/12, {nome} ({minuti:.2f} min): {u:.4f} $ = {u/CAMBIO*IVA:.2f} EUR con IVA")
