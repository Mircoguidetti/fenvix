# writes the number of lines of each file of front/ in PIANO.md again
import glob, os, re
os.chdir(os.environ["R"] + "/front"); P = os.environ["FENVIX"] + "/docs/rtl-fpga/traduttore-radice/PIANO.md"; s = open(P).read()
n = lambda *f: sum(len(open(x).read().splitlines()) for x in f)
f = lambda k: f"{k:,}".replace(",", ".")
main = "tree cxx early execute graph schedule moment netlist".split(); t = n(*glob.glob("*.py")); tr = n(*[x + ".py" for x in main])
for x in main: s = re.sub(r"(\| `" + x + r"\.py` \| .* \| )[\d.]+( \|)", lambda m: m[1] + f(n(x + ".py")) + m[2], s)
s = re.sub(r"(\| `bench\.py`, `check\.py` \| .* \| )[\d.]+( \|)", lambda m: m[1] + f(n("bench.py", "check.py")) + m[2], s)
l = next(x for x in s.split("\n") if x.startswith("| `by_hand.py`, `cost.py`")); fs = re.findall(r"`(\w+\.py)`", l)
print("not in the table:", set(glob.glob("*.py")) - {x + ".py" for x in [*main, "bench", "check"]} - set(fs))
s = s.replace(l, re.sub(r"\| [\d.]+ \|$", f"| {f(n(*fs))} |", l)); s = re.sub(r"[\d.]+ righe, [\d.]+ sono prove e banco", f"{f(t)} righe, {f(t - tr)} sono prove e banco", s); open(P, "w").write(s)
