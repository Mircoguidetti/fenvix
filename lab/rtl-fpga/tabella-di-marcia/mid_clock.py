#!/usr/bin/env python3
"""Writes works-mid-clock-yes-DAY.csv from works.csv: clock of lr10 between 227 and 236 MHz.
10 of the 30 syntheses run, the other 20 wait for the exchange measured on 8 FPGAs (X1).
YS = day of the yes to the 32 vCPU, counted from the evening of 25/12. ESTIMATES, same rules as calendar.py."""
import csv
ROWS = list(csv.DictReader(open("works.csv")))
for name, wait in (("28-12", 3), ("02-01", 8)):
    out = [dict(id="YS", days=wait, trouble=0, after="", what=f"yes to the 32 vCPU on {name}")]
    for r in ROWS:
        r = dict(r)
        if r["id"] in ("Q1", "Q2"):
            r["after"] = (r["after"] + " YS").strip()
        if r["id"] == "T1":
            out.append(dict(r, id="TA", days=round(14 / 3, 2), what="first 10 of the 30 syntheses"))
            r.update(days=round(28 / 3, 2), trouble=0, after="TA X1", what="other 20 syntheses: only after the exchange is measured")
        out.append(r)
    with open(f"works-mid-clock-yes-{name}.csv", "w") as f:
        w = csv.DictWriter(f, ["id", "days", "trouble", "after", "what"], lineterminator="\n")
        w.writeheader()
        w.writerows(out)
