# Piano B della parte 2 ("corri da solo" nel core) dopo le sintesi della fase 3: 1-2 sintesi in più su m7i.4xlarge,
# contate come le voci della riserva in costi_v4.py (16 h a sintesi, senza il +10% dei tetti di fase). STIMATO.
import csv, os
qui = os.path.dirname(os.path.abspath(__file__))
f = os.path.join(qui, "..", "dati", "listino-14-12", "prezzi_price_list_api.csv")
usd = {r["istanza"]: float(r["usd_ora"]) for r in csv.DictReader(open(f))}["m7i.4xlarge"]
eur = lambda u: u / 1.0855 * 1.22
TETTO = 3818.16  # PIANO-v4 sezione 7, risultato_costi_v4.txt
for n in (1, 2):
    v = eur(usd * 16 * n)
    print(f"parte2_sintesi_{n}_eur,{v:.2f},tetto_con_la_voce_eur,{TETTO + v:.2f}")
