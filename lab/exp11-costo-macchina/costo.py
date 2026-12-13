"""Quanto costa la macchina per la prova B (cgroup v2 + Kubernetes con swap). Metodo 1.
Cosa si conta: il noleggio di UNA macchina da 4 vCPU e 16 GB, con disco e indirizzo IPv4, per le ore in cui ESISTE
(Hetzner fa pagare il server anche spento, finché non lo cancelli; qui anche AWS si conta sempre acceso).
Non si contano traffico, backup, tempo di Claude. IVA esclusa; la colonna con IVA applica la stessa aliquota a tutti.
Uso: python3 costo.py dati.json
"""
import json, sys
if len(sys.argv) != 2:
    sys.exit("uso: python3 costo.py dati.json")
d = json.load(open(sys.argv[1]))
h, a, iva = d["hetzner_ccx23"], d["aws_m7i_xlarge"], d["iva"]
for nome, ore in d["scenari_ore"].items():
    assert 0 < ore <= d["ore_mese"], "oltre un mese il tetto mensile va contato per mese di calendario"
    het = min(h["eur_ora"] * ore, h["eur_mese_tetto_nbg1"]) + h["ipv4_eur_mese"] * ore / d["ore_mese"]
    aws = (a["usd_ora"] + a["ipv4_usd_ora"]) * ore + d["aws_ebs_gp3_usd_gb_mese"] * d["disco_ebs_gb"] * ore / d["ore_mese"]
    print(f"{nome:12} {ore:4d} h  Hetzner {het:6.2f} EUR (con IVA {iva:.0%}: {het*(1+iva):6.2f})"
          f"   AWS {aws:6.2f} USD (con IVA {iva:.0%}: {aws*(1+iva):6.2f})")
