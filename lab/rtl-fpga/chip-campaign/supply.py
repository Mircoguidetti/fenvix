#!/usr/bin/env python3
"""How many medium chips can we expect from the two public lists? Usage: python3 supply.py   (reads results/sample.tsv, results/sample2.tsv and whole.tsv)

What is counted: designs of 10,000 to 150,000 cells that whole.tsv calls whole (a design with its own function, not a piece, not one that we already have).
The judgement in whole.tsv is ours, one line each with the reason. The share is a minimum: designs that no tool could read are counted as not medium.
The interval is found in two ways that share no code: by the binomial formula, and by drawing many times from a list with a known number of medium chips."""
import math
import os
import random

HERE = os.path.dirname(os.path.abspath(__file__))


def table(path):
    with open(os.path.join(HERE, path)) as f: rows = [l.rstrip("\n").split("\t") for l in f if l.strip() and l[0] != "#"]
    return [dict(zip(rows[0], r)) for r in rows[1:]]


def formula(hits, n):
    """exact interval at 95% for a share (Clopper and Pearson)"""
    def upto(k, p): return sum(math.comb(n, i) * p ** i * (1 - p) ** (n - i) for i in range(k + 1))

    def solve(test):
        low, high = 0.0, 1.0
        for _ in range(60):
            middle = (low + high) / 2
            if test(middle): low = middle
            else: high = middle
        return low
    return (solve(lambda p: 1 - upto(hits - 1, p) < 0.025) if hits else 0.0), solve(lambda p: upto(hits, p) > 0.025)


def drawing(hits, n, whole, times=4000):
    """the numbers of medium chips in the whole list for which a draw like ours is not rarer than 2.5% on either side"""
    r = random.Random(1); good = []
    for total in range(hits, whole + 1, 3):
        same_or_more = same_or_less = 0
        for _ in range(times):
            got = sum(x < total for x in r.sample(range(whole), n)); same_or_more += got >= hits; same_or_less += got <= hits
        if same_or_more >= 0.025 * times and same_or_less >= 0.025 * times: good.append(total)
        elif good: break
    return good[0], good[-1]


def main():
    verdict = {(x["list"], x["order"]): x["whole"] for x in table("whole.tsv")}
    for name, title, whole in (("sample", "design list", 137), ("sample2", "OpenCores", 835)):
        rows = table(f"results/{name}.tsv"); medium = [r for r in rows if r["group"] == "medium"]
        missing = [r["order"] for r in medium if (name, r["order"]) not in verdict]
        if missing: raise SystemExit(f"whole.tsv has no line for {name} {missing}")
        good = sum(verdict[name, r["order"]] == "yes" for r in medium); n = len(rows)
        print(f"{title}: {n} looked at of {whole}; no Verilog {sum(r['group'] == 'no Verilog' for r in rows)}, not measured {sum(r['group'] == 'not measured' for r in rows)}, "
              f"small {sum(r['group'] == 'small' for r in rows)}, medium {len(medium)}, large {sum(r['group'] == 'large' for r in rows)}, large by memory {sum(r['group'] == 'large by memory' for r in rows)}; medium and whole {good}")
        if n < whole:
            low, high = formula(good, n); a, b = drawing(good, n, whole)
            print(f"  in the whole list: about {good * whole / n:.0f}; formula {low * whole:.0f}-{high * whole:.0f}, drawing {a}-{b}")


main()
