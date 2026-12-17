"""L7, primo numero per il knock-out su Gemmini: con l'interprete, quali istanze restano SPENTE (nessun cambio sulle
porte fra il ciclo K e N) e quanto costo L2 hanno, per un carico. Stesse funzioni del test 3 (idee-fable/knockout.py:
traccia, spente, costo_attribuito), usate da fuori. Solo una misura di quanto c'è da spegnere: il knock-out vero (porte
a costante e confronto) non si fa qui.
Uso: venv/bin/python -I spente_gemmini.py X.fnx X.ist.json N USCITA.json"""
import json
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "idee-fable"))
import knockout as KO  # noqa: E402
import costo  # noqa: E402


def main():
    fp, mp, N, out = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
    t0 = time.time()
    f = KO.fnx.leggi_testo(open(fp).read())
    m = json.load(open(mp))
    K = N // 10
    tr = KO.traccia(f, m, N, K)
    alte, tutte, senza = KO.spente(m, tr)
    c = costo.costi(f)
    gem = {p for p in KO.istanze(m) if p.endswith("/gemmini")}
    r = {"N": N, "K": K, "costo_totale_L2": c["totale"],
         "costo_gemmini": KO.costo_attribuito(f, m, gem, c),
         "spente_alte": sorted(alte), "costo_spente": KO.costo_attribuito(f, m, alte, c),
         "spente_dentro_gemmini": sorted(p for p in alte if "/gemmini" in p),
         "costo_spente_dentro_gemmini": KO.costo_attribuito(f, m, {p for p in alte if "/gemmini" in p}, c),
         "top20": sorted(((KO.costo_attribuito(f, m, {p}, c), p) for p in alte), reverse=True)[:20],
         "secondi": round(time.time() - t0)}
    json.dump(r, open(out, "w"), indent=1, sort_keys=True)
    print(json.dumps({k: v for k, v in r.items() if k not in ("spente_alte", "spente_dentro_gemmini")}, indent=1))


if __name__ == "__main__":
    main()
