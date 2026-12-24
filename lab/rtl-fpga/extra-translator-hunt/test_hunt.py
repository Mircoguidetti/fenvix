"""Does the hunt see an error when there is one? Every circuit of findings/ and known bad pieces hidden among good ones must be reported.

  python3 -I test_hunt.py [-j PROCESSES]
It is also the list to run again when the translator has been corrected: a finding is closed when its line says that something else came out than the error (a stop, a warning, or equal for divide_smallest)."""
import concurrent.futures
import glob
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import drivers  # noqa: E402
import orders  # noqa: E402
import packs  # noqa: E402
import run  # noqa: E402
import sweep  # noqa: E402

NEVER = float("inf")


def finding(path):
    name = os.path.basename(path)[:-3]
    return name, run.judge(("findings", name, "-", "clk=2", path))[5], "equal" if name == "int_multiply" else "unwarned"   # int_multiply shows only with -Os: see compiled()


def hidden(search, circuit, group, good, bad):
    got = {x: o for x, o, _ in packs.job(search, circuit, "-", "clk=2", group, "test", [*good[:3], bad, *good[3:]], NEVER)}
    return f"{search}: a bad piece among {len(good)} good ones", str(sorted(o for x, o in got.items() if x != bad)) + got[bad], str(["equal"] * len(good)) + "unwarned"


def pair():
    """a pair (maker, use) that is findings/int_wire_shift.sv, among pairs that are right"""
    bad = ("byte_diff", "shr1"); got = {p: o for p, o, _ in sweep.job("wire", 32, "test", [("sum", "shr1"), bad, ("xor", "low")], NEVER)}
    return "sweep: a bad pair among 2 good ones", str(got), str({("sum", "shr1"): "equal", bad: "unwarned", ("xor", "low"): "equal"})


def compiled():
    """after all the others, because it changes the judge for good"""
    run.other_judge("-Os"); f = os.path.join(run.HERE, "findings", "int_multiply.sv")
    return "int_multiply with -Os", run.judge(("findings", "int_multiply", "-", "clk=2", f))[5], "different"


def main(a):
    order = [p for p in orders.pieces("comb")][:5]; parts = [(k, "assign", "assign") for k in ("assign", "comb", "star", "halves")]
    todo = [lambda f=f: finding(f) for f in sorted(glob.glob(os.path.join(run.HERE, "findings", "*.sv")))]
    todo += [lambda: hidden("orders", orders.circuit, "comb", order, ("y@ <= w@;", "x@ = x@ + b;", "l@ = x@ ^ b;")), lambda: hidden("drivers", drivers.circuit, "012", parts, ("assign", "comb", "assign")), pair]
    with concurrent.futures.ThreadPoolExecutor(int(a[1]) if a else 4) as pool: done = [f.result() for f in [pool.submit(x) for x in todo]]
    done.append(compiled())
    for name, got, wanted in done: print("ok  " if got == wanted else "FAIL", name, "" if got == wanted else f"got {got}, wanted {wanted}")
    sys.exit(any(got != wanted for _, got, wanted in done))


if __name__ == "__main__": main(sys.argv[1:])
