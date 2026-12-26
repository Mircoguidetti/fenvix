#!/usr/bin/env python3
"""How many days a work can slip before the end of an other one moves. Usage: slack.py works.csv. ESTIMATES, same rules as calendar.py.
Way 2 is slack-way2.sh: the list with the longer work goes through calendar.awk."""
import csv, sys
ROWS = list(csv.DictReader(open(sys.argv[1])))


def end(target, late, trouble):
    done = {}
    while target not in done:
        before = len(done)
        for r in ROWS:
            if r["id"] not in done and all(j in done for j in r["after"].split()):
                days = float(r["days"]) + (float(r["trouble"]) if trouble else 0) + late.get(r["id"], 0)
                done[r["id"]] = max([done[j] for j in r["after"].split()], default=0.0) + days
        if len(done) == before:
            sys.exit("a work waits for a name that is not in the list, or for itself")
    return done[target]


for name, trouble in (("plan", False), ("trouble", True)):
    for target in ("F2", "P2"):
        base = end(target, {}, trouble)
        for work in ("LC", "KA", "KB", "L1", "HL", "HM", "PL", "Q2", "R1", "C1", "GC", "XS", "D1"):
            half = 0
            while half < 200 and end(target, {work: (half + 1) / 2}, trouble) <= base + 1e-9:
                half += 1
            text = "100 days or more, or never moves it" if half == 200 else f"{half / 2} days"
            print(f"{name},{target},{work},{text}")
