"""Prezzi on-demand dal listino ufficiale AWS (AWS Price List Bulk API, file CSV di EC2 per una regione).
Conta: prezzo orario Linux, tenancy Shared, senza software preinstallato, capacita' "Used", per le
istanze del piano FPGA. Uso: curl -s <url index.csv> | python3 -I prezzi_aws_ufficiali.py"""
import csv, sys
VOLUTE = {"g6.xlarge", "g5.xlarge", "g6e.xlarge", "f2.6xlarge", "f2.12xlarge", "f2.48xlarge", "m7i.4xlarge", "r7i.8xlarge", "m7i.8xlarge", "r7i.4xlarge"}
r = csv.reader(sys.stdin)
meta = {}
for row in r:
    if row and row[0] == "SKU":
        h = {n: i for i, n in enumerate(row)}; break
    if len(row) >= 2: meta[row[0]] = row[1]
print("# fonte: AWS Price List Bulk API, AmazonEC2, versione", meta.get("Version"), "pubblicata", meta.get("Publication Date"))
for row in r:
    if len(row) < len(h): continue
    g = lambda k: row[h[k]]
    if (g("Instance Type") in VOLUTE and g("TermType") == "OnDemand" and g("Operating System") == "Linux"
            and g("Tenancy") == "Shared" and g("Pre Installed S/W") == "NA" and g("CapacityStatus") == "Used"
            and g("Unit") == "Hrs"):
        print(g("Location"), g("Instance Type"), g("PricePerUnit"), g("vCPU"), g("Memory"), g("SKU"), sep=" | ")
