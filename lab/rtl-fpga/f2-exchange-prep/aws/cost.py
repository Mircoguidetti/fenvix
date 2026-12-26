"""Cost of a long run on one f2.6xlarge (STIMATO), first way. What is counted: one on-demand f2.6xlarge in us-east-1 from when it is turned on to when
it deletes itself, its 300 GB gp3 disk and its public IPv4 address, in euro with 22% VAT. Not counted: S3 (cents a month for each GB kept, RISULTATI.md §2) and the synthesis.
Prices, exchange rate and VAT: lab/rtl-fpga/fase3a/costo.py (RIPORTATO). Month = 730 h. Second way: cost.awk, same data, one line at a time."""
import os
import re

F2, DISK_GB, GB_MONTH, IPV4 = 1.98, 300, 0.08, 0.005
USD_PER_EUR, VAT = 1.0855, 1.22
QA_CAP_EUR = 68

here = os.path.dirname(os.path.abspath(__file__))
t = {k: int(v) for k, v in re.findall(r"^([A-Z_]+)=(\d+)$", open(os.path.join(here, "limits.sh")).read(), re.M)}
off = t["OFF_AFTER_MIN"]
cases = [("20 ore di corsa", 1200),
         ("corsa intera", 5 + t["PREP_MAX_MIN"] + t["RUN_MAX_MIN"] + t["SAVE_MAX_MIN"] + off),
         ("tetto", t["CAP_MIN"] + t["START_MAX_MIN"])]
for name, minutes in cases:
    usd = minutes / 60 * (F2 + DISK_GB * GB_MONTH / 730 + IPV4)
    eur = usd / USD_PER_EUR * VAT
    print(f"{name}: {minutes} min, {usd:.4f} $ = {eur:.2f} EUR con IVA")
    assert eur < QA_CAP_EUR, "over the cap of QA"
