"""python3 -I many.py CARTELLA [parte/parti] [ticks]: ogni file NOME.sv ha il modulo piu' alto NOME e in prima riga //C clk=2 (o //C - oppure auto)"""
import sys, os, glob, time, collections
sys.path.insert(0, "/tmp/rev_g11_b"); import jd
from concurrent.futures import ThreadPoolExecutor
def main(a):
    files = sorted(glob.glob(a[0] + "/*.*v")) if os.path.isdir(a[0]) else a[0].split(","); tot = collections.Counter(); t0 = time.time(); ticks = int(a[1]) if len(a) > 1 else 300
    def one(f):
        top = os.path.basename(f).rsplit(".", 1)[0]; l = open(f).readline(); c = l[3:].split() if l.startswith("//C") else ["clk=2"]
        return f, jd.apart(95, [f], top, jd.parse_clocks(c[0]) if c[0] != "auto" else {}, ticks, (1, 2, 3), c[1:], c[0] == "auto")
    with ThreadPoolExecutor(2) as p:
        for f, (o, t) in p.map(one, files):
            tot[o] += 1; print(f"{os.path.basename(f):28} {o:6} {t[:330]}", flush=True)
    print(dict(tot), f"{time.time() - t0:.0f} s")
if __name__ == "__main__": main(sys.argv[1:])
