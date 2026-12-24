"""riduttore con il loro check.py: python3 -I red2.py FILE TOP CLOCKS SECONDI -> toglie righe finche' check.py dice DIFFERENZA; salva FILE.red"""
import sys, re, os, subprocess, time
f, top, c, lim = sys.argv[1:5]; out = f + ".red"; src = open(out if os.path.exists(out) else f).read(); end = time.time() + float(lim); os.makedirs("/tmp/rev_g11_b/work/red2", exist_ok=True)
def bad(t):
    p = f"/tmp/rev_g11_b/work/red2/{top}.sv"; open(p, "w").write(t)
    try: r = subprocess.run([sys.executable, "-I", "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front/check.py", p, top, "-", c], capture_output=True, text=True, timeout=30).stdout
    except subprocess.TimeoutExpired: return False
    return " | DIFFERENZA" in r
lines = [x for x in re.split(r"(?<=;)(?= always| assign)|\n", src) if x.strip()]; assert bad("\n".join(lines)), "non diverso"
k = len(lines) - 1; again = False
while time.time() < end:
    if k < 0:
        if not again: print("FINITO"); break
        k = len(lines) - 1; again = False
    if k >= len(lines): k = len(lines) - 1
    l = lines[k].strip()
    if not l.startswith(("//C", "module", "endmodule")):
        t = lines[:k] + lines[k + 1:]
        if bad("\n".join(t)): lines = t; again = True; open(out, "w").write("\n".join(lines) + "\n")
    k -= 1
print("\n".join(lines))
