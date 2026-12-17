#!/usr/bin/env python3
"""Prezzo di f2.48xlarge nelle 8 regioni, dal listino ufficiale AWS (Price List bulk API).

Cosa conta: dollari all'ora per una f2.48xlarge on-demand, Linux, tenancy condivisa, senza
software preinstallato, macchina usata (CapacityStatus=Used). Conta anche quante righe
"Reserved" (istanze riservate) ci sono per Linux: nel listino del 17/12/2026 sono zero.

Dati: studi/prezzi/dati/aws-f2-48xlarge-<regione>.csv, righe di
https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonEC2/current/<regione>/index.csv
filtrate con grep '"f2\\.48xlarge"' (versione del listino in dati/aws-listino-versione.txt).
Uso: python3 -I prezzi_f2.py <cartella dati>
"""
import csv
import os
import sys

REGIONI = ["us-east-1", "us-west-2", "ca-central-1", "eu-central-1",
           "eu-west-2", "ap-southeast-2", "ap-northeast-1", "ap-northeast-2"]


def leggi(percorso):
    with open(percorso, newline="") as f:
        return list(csv.DictReader(f))


def filtro_base(r):
    return (r["Instance Type"] == "f2.48xlarge" and r["Operating System"] == "Linux"
            and r["Tenancy"] == "Shared" and r["Pre Installed S/W"] == "NA"
            and r["CapacityStatus"] == "Used" and r["Unit"] in ("Hrs", "Quantity"))


def prezzo(righe, termine, durata=None, opzione=None):
    trovati = set()
    for r in righe:
        if not filtro_base(r) or r["TermType"] != termine:
            continue
        if termine == "Reserved":
            if (r["LeaseContractLength"] != durata or r["PurchaseOption"] != opzione
                    or r["OfferingClass"] != "standard" or r["Unit"] != "Hrs"):
                continue
        trovati.add(float(r["PricePerUnit"]))
    if len(trovati) != 1:
        raise SystemExit(f"atteso 1 prezzo, trovati {sorted(trovati)} ({termine} {durata} {opzione})")
    return trovati.pop()


def main():
    cartella = sys.argv[1]
    print("regione,luogo,on_demand_usd_h,usd_per_fpga_h,righe_reserved_linux")
    od = []
    for reg in REGIONI:
        righe = leggi(os.path.join(cartella, f"aws-f2-48xlarge-{reg}.csv"))
        luogo = {r["Location"] for r in righe if filtro_base(r)}
        p = prezzo(righe, "OnDemand")
        ris = sum(1 for r in righe if r["TermType"] == "Reserved" and r["Operating System"] == "Linux")
        od.append(p)
        print(f"{reg},{'/'.join(sorted(luogo))},{p:.4f},{p/8:.4f},{ris}")
    print(f"minimo_on_demand,{min(od):.4f}")
    print(f"massimo_on_demand,{max(od):.4f}")


if __name__ == "__main__":
    main()
