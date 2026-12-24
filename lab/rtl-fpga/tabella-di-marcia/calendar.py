#!/usr/bin/env python3
"""Calendar of the roadmap. Counts calendar days, day 0 = evening of 25/12/2026. Durations are ESTIMATES (works.csv).
Way 1: recursive visit, start = latest end of the works it waits for. Way 2 is calendar.awk (repeated relaxation).
An other list of works can be given as argument (works-late-use.csv: the 32 vCPU are used only in stage 5).
Two cases: plan (days) and trouble (days + trouble). Also: latest day for the quota without moving the 5.5x number."""
import csv, datetime, functools, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
W = {r["id"]: r for r in csv.DictReader(open(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "works.csv")))}
DAY0 = datetime.date(2026, 12, 25)


def dates(trouble):
    def days(i):
        return float(W[i]["days"]) + (float(W[i]["trouble"]) if trouble else 0)

    @functools.lru_cache(None)
    def end(i):
        return max([end(j) for j in W[i]["after"].split()], default=0.0) + days(i)
    return days, end


def day(g):
    return (DAY0 + datetime.timedelta(days=int(-(-g // 1)))).strftime("%d/%m/%Y")


for name, trouble in (("plan", False), ("trouble", True)):
    days, end = dates(trouble)
    for i in W:
        print(f"{name},{i},{end(i) - days(i):.1f},{end(i):.1f},{day(end(i))}")
    path = ["P2"]
    while W[path[-1]]["after"]:
        path.append(max(W[path[-1]]["after"].split(), key=end))
    print(f"{name},critical,{' '.join(reversed(path))}")
    quota = max(end(j) for j in W["F1"]["after"].split() if j != "X1") - days("X1")
    print(f"{name},quota192_by,{quota:.1f},{(DAY0 + datetime.timedelta(days=int(quota))).strftime('%d/%m/%Y')}")
