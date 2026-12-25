#!/usr/bin/env python3
"""How many medium and large chips are there? Usage: python3 supply.py > results/supply.txt   (reads results/*.tsv, whole.tsv and names.tsv)


Medium: designs of 10,000 to 150,000 cells that whole.tsv calls whole (a design with its own function, not a piece, not one that we already have).
The judgement in whole.tsv is ours, one line each with the reason. The share is a minimum: designs that no tool could read are counted as not medium.
The interval is found in two ways that share no code: by the binomial formula, and by drawing many times from a list with a known number of medium chips.
Large: the names of the plan and the ones found since (names.tsv). Large for sure when our own measure gives more than 150,000 logic cells; "by registers" when
no tool gave the cells but Verilator found more than 150,000 register bits that moved in our own run (results/run.tsv, the lowest of three seeds). Yosys can join or drop some of them, but in the chips measured in both ways the logic cells are never less than 2.78 times the register bits; "published" when
only somebody else has measured it, or our reader could not and no number of ours says otherwise (HighTide, arxiv.org/pdf/2606.04126); "kept apart" when it is large but we do not know yet if it can be used; the others are not known yet."""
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
    for total in range(hits, whole + 1, max(3, whole // 200)):
        same_or_more = same_or_less = 0
        for _ in range(times):
            got = sum(x < total for x in r.sample(range(whole), n)); same_or_more += got >= hits; same_or_less += got <= hits
        if same_or_more >= 0.025 * times and same_or_less >= 0.025 * times: good.append(total)
        elif good: break
    return good[0], good[-1]


def main():
    verdict = {(x["list"], x["order"]): x["whole"] for x in table("whole.tsv")}; why = {(x["list"], x["order"]): x["why"] for x in table("whole.tsv")}
    for name, title, whole in (("sample", "design list", 137), ("sample2", "OpenCores", 835), ("sample3", "GitHub, 20 stars or more", 2720)):
        rows = table(f"results/{name}.tsv"); medium = [r for r in rows if r["group"] == "medium"]
        missing = [r["order"] for r in rows if (r["group"] == "medium" or name == "sample3" and r["group"] == "large") and (name, r["order"]) not in verdict]
        if missing: raise SystemExit(f"whole.tsv has no line for {name} {missing}")
        good = sum(verdict[name, r["order"]] == "yes" for r in medium); n = len(rows)
        print(f"{title}: {n} looked at of {whole}; no Verilog {sum(r['group'] == 'no Verilog' for r in rows)}, not measured {sum(r['group'] == 'not measured' for r in rows)}, "
              f"small {sum(r['group'] == 'small' for r in rows)}, medium {len(medium)}, large {sum(r['group'] == 'large' for r in rows)}, large by memory {sum(r['group'] == 'large by memory' for r in rows)}; medium and whole {good}")
        if n < whole:
            # the logic of some designs is mostly memories that they write as registers: whole.tsv says it for the ones that we found
            counts = [("medium and whole", good), ("the same with 10,000 logic cells or more", sum(verdict[name, r["order"]] == "yes" and int(r["logic_cells"]) >= 10000 and "memories written as registers" not in why[name, r["order"]] for r in medium))]
            if name == "sample3": counts.append(("large and whole", sum(verdict[name, r["order"]] == "yes" for r in rows if r["group"] == "large")))
            for what, hits in counts:
                low, high = formula(hits, n); a, b = drawing(hits, n, whole)
                print(f"  {what}, {hits} here, in the whole list: about {hits * whole / n:.0f}; formula {low * whole:.0f}-{high * whole:.0f}, drawing {a}-{b}")
    large()


def large():
    found = {"size": {x["chip"]: x for x in table("results/size.tsv")}, "large": {x["name"]: x for x in table("results/large.tsv")}, "a2o": {x["name"]: x for x in table("results/a2o.tsv")}, **{k: {x["order"]: x for x in table(f"results/{k}.tsv")} for k in ("sample", "sample3", "chosen")}}
    moved = {x["chip"]: int(int(x["register_bits"]) * min(map(float, x["moved_percent_seeds_1_2_3"].split("/"))) / 100) for x in table("results/run.tsv") if x["register_bits"]}
    groups = {}
    for x in table("names.tsv"):
        where, _, key = x["key"].partition(":"); row = found[where].get(key, {}) if where else {}
        if row.get("group") in ("small", "medium", "large", "large by memory"): kind, number = "measured, " + row["group"] + (", kept apart" if x["note"].startswith("apart:") else ""), int(row["logic_cells"])
        elif where == "size" and moved.get(key, 0) > 150000: kind, number = "large by registers that moved", moved[key]
        elif x["published"]: kind, number = "large, published only", int(x["published"])
        else: kind, number = "not known", 0
        groups.setdefault(kind, []).append((-number, x["name"] + (f" {number:,}" if number else "") + (" *" if x["planned"] == "no" else "")))
    print("\nLarge names (logic cells; * is not in the 31 names of the plan):")
    for kind in sorted(groups): print(f"  {kind}: {len(groups[kind])}\n    " + "; ".join(n for _, n in sorted(groups[kind])))
    sure = len(groups.get("measured, large", [])) + len(groups.get("large by registers that moved", [])); told = len(groups.get("large, published only", []))
    print(f"  large for sure {sure}, with the published ones {sure + told}; needed 28, with spares 32: {32 - sure - told} missing, to find among {len(groups.get('not known', []))} names not known yet and new ones")


main()
