"""divide un file con piu' moduli separati da '//== nome [clocks] [defines]' in file"""
import sys, re, os
d = sys.argv[2]; os.makedirs(d, exist_ok=True); cur = None
for l in open(sys.argv[1]):
    m = re.match(r"//== (\w+)\s*(.*)", l)
    if m: cur = open(f"{d}/{m.group(1)}.sv", "w"); cur.write("//C " + (m.group(2) or "clk=2") + "\n"); continue
    if cur: cur.write(l)
