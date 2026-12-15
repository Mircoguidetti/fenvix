#!/usr/bin/env python3
"""Catena "quota Standard piu bassa": giorni di macchina delle sintesi con meno m7i.4xlarge in parallelo.
Ore di sintesi (STIMATO): fase 3 30 x 11 h = 330 h; fase 4 20 x 11 h = 220 h. Le due fasi sono sul cammino critico."""
ore = {"3": 330, "4": 220}; base = {"3": 3, "4": 4}
for macchine, nome in ((3, "B"), (2, "B2"), (1, "C")):
    extra = sum(max(0, ore[f] / min(macchine, base[f]) / 24 - ore[f] / base[f] / 24) for f in ore)
    print(f"{nome},{macchine}_macchine," + ",".join(f"fase{f}_{ore[f]/min(macchine, base[f])/24:.2f}g" for f in ore) + f",extra_{extra:.2f}g")
