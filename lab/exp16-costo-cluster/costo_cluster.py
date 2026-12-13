"""Spese delle macchine per il piano v1 (metodo 1, Python). IVA esclusa; colonna con IVA 22% a parte.
Conta:
 A) T5, cluster GKE Standard zonale in us-central1: 2 nodi e2-standard-4 per le misure + 1 nodo n2-standard-4 con
    virtualizzazione annidata per M7a (E2 non la ammette), 3 dischi di avvio pd-balanced da 100 GiB, tariffa di
    gestione. Due casi per il credito di gestione: libero (nessun altro cluster zonale sull'account) e già usato.
 B) T0-T5, due server Hetzner CCX23 per tutte le settimane fino al pilot (stima di lab/exp15-tempi), con l'IPv4.
 C) T7, un server dedicato Hetzner AX42 (KVM vero) per 3-5 settimane, con l'attivazione.
 D) T6 e T8, in parallelo a T7: una CCX23 per 3-5 settimane.
Tetto mensile di Hetzner: per mese di calendario. Il giorno di partenza non è noto, quindi per B, C e D si calcolano
la partenza migliore e la peggiore (ore rimaste nel primo mese da 1 a 730, mese = 730 ore), a ore intere.
Non conta: traffico, backup, snapshot, tempo di Claude."""
import json, os
d = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "dati.json")))
iva = d["iva"]
def mesi(ore, primo, ore_mese):
    """Divide le ore nei mesi di calendario: primo blocco di 'primo' ore, poi blocchi di ore_mese."""
    out = []; resto = ore; blocco = min(primo, ore)
    while resto > 0:
        out.append(blocco); resto -= blocco; blocco = min(ore_mese, resto)
    return out
def con_tetto(eur_h, tetto, ore, ore_mese):
    costi = [sum(min(eur_h * h, tetto) for h in mesi(ore, p, ore_mese)) for p in range(1, ore_mese + 1)]
    return min(costi), max(costi)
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
c = d["hetzner_ccx23"]; a = d["hetzner_ax42"]
def ccx(s, n):
    h = int(round(168 * s)); lo, hi = con_tetto(c["eur_h"], c["tetto_eur_mese"], h, c["ore_mese"])
    ip = c["ipv4_eur_mese"] * h / c["ore_mese"]
    return n * (lo + ip), n * (hi + ip)
tot = {"min": 0.0, "max": 0.0}
print("B) T0-T5, due Hetzner CCX23 (EUR, IVA esclusa; partenza migliore / peggiore)")
for i, s in enumerate(d["settimane_pilot"]):
    lo, hi = ccx(s, c["macchine"]); print(f"  {s} sett.: {lo:6.2f} / {hi:6.2f} EUR")
    tot["min" if i == 0 else "max"] += lo if i == 0 else hi
print("C) T7, un Hetzner AX42 dedicato con KVM (EUR, IVA esclusa; partenza migliore / peggiore)")
for i, s in enumerate(d["settimane_t7"]):
    lo, hi = con_tetto(a["eur_h"], a["tetto_eur_mese"], 168 * s, a["ore_mese"]); lo += a["attivazione_eur"]; hi += a["attivazione_eur"]
    print(f"  {s} sett.: {lo:6.2f} / {hi:6.2f} EUR")
    tot["min" if i == 0 else "max"] += lo if i == 0 else hi
print("D) T6 e T8, una CCX23 in parallelo a T7 (EUR, IVA esclusa; partenza migliore / peggiore)")
for i, s in enumerate(d["settimane_t6_t8"]):
    lo, hi = ccx(s, d["hetzner_ccx23_t6_t8"]["macchine"]); print(f"  {s} sett.: {lo:6.2f} / {hi:6.2f} EUR")
    tot["min" if i == 0 else "max"] += lo if i == 0 else hi
print(f"Totale B+C+D: {tot['min']:.2f}-{tot['max']:.2f} EUR (con IVA {tot['min']*(1+iva):.2f}-{tot['max']*(1+iva):.2f})")
