"""Totals of one or more lots of sample.py, read from their printed lines (also from the logs of GitHub, where every line starts with a time).

  python3 -I exam.py LOG [LOG...]
Equal modules (same fingerprint) count once, unless their outcome is a wrong one, and so do those already seen in the lots before (raccolte/esiti). "compared": the outcome is `same`; "little tested": less than half
of their bits moved, so they are not in the count, and neither are the `partial` ones (some registers could not be compared) and those with `two answers`."""
import collections
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check  # noqa: E402

LINE = re.compile(r"CASE (.*) (\S+) \| ([a-z ]+): (.*) \| (\w{12}|-) \| ([\d.]+)s\s*$")


def reason(text): return re.sub(r"^line \d+: |^\S*[.\d]\S*: |\d+", "", re.sub(r"\S*\.\S+", "NAME", text))[:100]


def main(logs):
    count, stops, marks, lines, bad = collections.Counter(), collections.Counter(), set(), 0, []
    for f in logs:
        with open(f, encoding="utf8", errors="replace") as h:
            for l in h:
                m = LINE.search(l)
                if not m: lines += "CASE " in l; continue
                name, top, outcome, text, mark, _ = m.groups()
                if outcome == "skipped": count[outcome] += 1; continue
                if mark in marks and outcome not in check.FAILED:   # the fingerprint is of the top module alone: a copy may have other modules inside
                    count["copy of a module already seen"] += 1; continue
                marks.add(mark); moved = re.search(r"(\d+)% of the bits moved", text)
                if outcome == "same" and (not moved or int(moved.group(1)) < 50): outcome = "same, little tested"
                count[outcome] += 1; count["same, with values that Verilator does not define"] += "does not define" in text
                if outcome == "stop": stops[reason(text)] += 1
                if outcome in (*check.FAILED, "two answers", "partial"): bad.append(f"{outcome}: {name} {top} | {text[:300]}")
    print("\n".join(bad))
    for r, n in stops.most_common(40): print("REASON", n, r)
    translated = sum(count[k] for k in ("same", "same, little tested", "partial", "two answers", "no witness", "unwarned", "different", "broken"))
    print("TOTAL", dict(count), "| translated", translated, "| lines not understood", lines)
    print(f"RESULT compared {count['same']}, partial {count['partial']}, two answers {count['two answers']}, two answers without a note {count['unwarned']}, wrong without a message {count['different']}, broken {count['broken']}, to do again with more time {count['slow']}, to work out by hand {count['no witness']}")
    return 1 if any(count[x] for x in check.FAILED) or lines else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
