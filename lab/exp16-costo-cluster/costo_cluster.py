"""Spese delle macchine per il piano v1 (metodo 1, Python). IVA esclusa; colonna con IVA 22% a parte.
Conta:
 A) T5, cluster GKE Standard zonale in us-central1: 2 nodi e2-standard-4 per le misure + 1 nodo n2-standard-4 con
    virtualizzazione annidata per M7a (E2 non la ammette), 3 dischi di avvio pd-balanced da 100 GiB, tariffa di
    gestione. Due casi per il credito di gestione: libero (nessun altro cluster zonale sull'account) e già usato.
 B) T0-T5, due server Hetzner CCX23 per tutte le settimane fino al pilot (stima di lab/exp15-tempi), con il tetto
    mensile per ogni blocco di 730 ore e l'IPv4.
 C) T7, un server dedicato Hetzner AX42 (KVM vero) per 3-5 settimane, con il tetto mensile e l'attivazione.
Non conta: traffico, backup, snapshot, tempo di Claude."""
import json, math, os
d = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "dati.json")))
iva = d["iva"]
def con_tetto(eur_h, tetto, ore, ore_mese):
    mesi_pieni = math.floor(ore / ore_mese); resto = ore - mesi_pieni * ore_mese
    return mesi_pieni * min(eur_h * ore_mese, tetto) + min(eur_h * resto, tetto)
g = d["gke"]
print("A) T5 cluster GKE (USD, IVA esclusa)")
for s in d["settimane_t5"]:
    h = 168 * s
    nodi = (g["nodi_e2_standard_4"] * g["e2_standard_4_usd_h"] + g["nodi_annidati_n2_standard_4"] * g["n2_standard_4_usd_h"]) * h
    n_nodi = g["nodi_e2_standard_4"] + g["nodi_annidati_n2_standard_4"]
    dischi = n_nodi * g["disco_avvio_gib_per_nodo"] * g["pd_balanced_usd_gib_h"] * h
    gest_lordo = g["gestione_usd_h"] * h
    gest_credito = max(0.0, gest_lordo - g["credito_mese_usd"] * min(1, h / g["ore_mese"]))
    for nome, gest in (("credito libero", gest_credito), ("credito gia usato", gest_lordo)):
        tot = nodi + dischi + gest
        print(f"  {s} sett. {nome:17}: nodi {nodi:6.2f} + dischi {dischi:5.2f} + gestione {gest:5.2f} = {tot:6.2f} $ (con IVA {tot*(1+iva):6.2f})")
c = d["hetzner_ccx23"]
print("B) T0-T5, due Hetzner CCX23 (EUR, IVA esclusa)")
for s in d["settimane_pilot"]:
    h = 168 * s
    una = con_tetto(c["eur_h"], c["tetto_eur_mese"], h, c["ore_mese"]) + c["ipv4_eur_mese"] * h / c["ore_mese"]
    tot = c["macchine"] * una
    print(f"  {s} sett.: {c['macchine']} x {una:6.2f} = {tot:6.2f} EUR (con IVA {tot*(1+iva):6.2f})")
a = d["hetzner_ax42"]
print("C) T7, un Hetzner AX42 dedicato con KVM (EUR, IVA esclusa)")
for s in d["settimane_t7"]:
    h = 168 * s
    tot = con_tetto(a["eur_h"], a["tetto_eur_mese"], h, a["ore_mese"]) + a["attivazione_eur"]
    print(f"  {s} sett.: {tot:6.2f} EUR (con IVA {tot*(1+iva):6.2f})")
