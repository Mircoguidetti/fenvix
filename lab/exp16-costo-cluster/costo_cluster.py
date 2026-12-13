"""Costo di un cluster gestito per la misura T5 del piano v1 (2 nodi, 1 o 2 settimane).
Conta: tariffa di gestione del cluster + nodi on-demand. Non conta: dischi, rete, IVA (scritta a parte).
Prezzi letti il 13/12/2026 (vedi dati.json con le fonti)."""
import json, os
d = json.load(open(os.path.join(os.path.dirname(__file__), "dati.json")))
for settimane in (1, 2):
    ore = 168 * settimane
    gke_nodi = d["nodi"] * d["gke_e2_standard_4_usd_h"] * ore
    gke_gestione = max(0.0, d["gke_gestione_usd_h"] * ore - d["gke_credito_mese_usd"] * min(1, ore / 744))
    eks_gestione = d["eks_gestione_usd_h"] * ore
    print(f"{settimane} sett. {ore} h: GKE zonale nodi {gke_nodi:.2f} + gestione {gke_gestione:.2f} = {gke_nodi+gke_gestione:.2f} USD "
          f"(con IVA 22%: {(gke_nodi+gke_gestione)*1.22:.2f}); solo gestione EKS {eks_gestione:.2f} USD")
