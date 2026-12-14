#!/usr/bin/env python3
"""X3: calcoli del tema sicurezza/compliance AI.
Cosa si conta:
 (a) clienti di Knox Systems nominati nei titoli dei comunicati (fonte X3006), contando le aziende
     che "Achieves/Earns ... FedRAMP" o "Brings ... FedRAMP" o partner "to pursue"/"to Fast-Track"/"to Achieve" (una volta ciascuna);
 (b) ricavo annuo implicito di Knox = clienti x 500.000 $ (prezzo dichiarato dal CEO, X3005) [deduzione, limite superiore
     se tutti pagano il listino; limite inferiore se ci sono clienti non annunciati];
 (c) risparmio per cliente: FedRAMP in proprio 2-5 M$ il primo anno e >1 M$/anno dopo (X3023) contro 500 k$/anno (X3005);
 (d) certificati ISO 42001 di BSI nel 2026: 50 totali al 21/10/2026 meno 11 nel 2025 (X3010).
"""
import re, pathlib
src = pathlib.Path(__file__).resolve().parent.parent / "fonti" / "X3006-knox-intro.txt"
txt = src.read_text()
names = set()
for line in txt.splitlines():
    l = line.strip()
    m = re.match(r"^(.+?) (Achieves|Earns|Brings) .*FedRAMP", l)
    if m and not l.startswith("Knox"):
        names.add(m.group(1).split(" Brings")[0])
        continue
    m = re.match(r"^(.+?) Partners with Knox Systems to (Pursue|Fast-Track|Achieve|Secure)", l)
    if m:
        names.add(m.group(1))
    m = re.match(r"^(.+?) (Selects|Accelerates FedRAMP Authorization with) Knox", l)
    if m:
        names.add(m.group(1))
names = sorted(n.replace(" Partners","") for n in names)
print("(a) clienti nominati:", len(names))
for n in names: print("   -", n)
price = 500_000
print("(b) ricavo implicito $/anno: %d" % (len(names) * price))
print("    con '>20' clienti dichiarati a marzo 2026 (X3005): >= %d" % (20 * price))
for own_first, own_next in [(2_000_000, 1_000_000), (5_000_000, 1_000_000)]:
    print("(c) in proprio primo anno %d, poi %d; Knox %d -> risparmio anno1 %d, anni dopo %d" % (
        own_first, own_next, price, own_first - price, own_next - price))
print("(d) certificati BSI 42001 nel 2026 (fino al 21/10):", 50 - 11)
