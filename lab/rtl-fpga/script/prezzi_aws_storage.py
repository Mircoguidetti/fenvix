"""Prezzi ufficiali AWS (Price List Bulk API, CSV) per lo spazio disco: EBS gp3 ($ per GB-mese) da AmazonEC2 e
S3 Standard ($ per GB-mese, primo scaglione) da AmazonS3. Uso: curl -s <index.csv> | python3 -I prezzi_aws_storage.py"""
import csv, sys
r = csv.reader(sys.stdin); meta = {}
for row in r:
    if row and row[0] == "SKU": h = {n: i for i, n in enumerate(row)}; break
    if len(row) >= 2: meta[row[0]] = row[1]
print("# fonte: AWS Price List Bulk API,", meta.get("OfferCode"), "versione", meta.get("Version"))
for row in r:
    if len(row) < len(h): continue
    g = lambda k: row[h[k]] if k in h else ""
    if g("TermType") != "OnDemand": continue
    ut = g("usageType")
    if ut.endswith("EBS:VolumeUsage.gp3") or (ut.endswith("TimedStorage-ByteHrs") and g("Volume Type") == "Standard" and g("StartingRange") == "0"):
        print(g("Location"), ut, g("PricePerUnit"), g("Unit"), g("PriceDescription"), sep=" | ")
