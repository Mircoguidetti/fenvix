#!/usr/bin/env python3
"""U2 - Idea A: recupero dazi (duty drawback) per importatori USA medi.

COSA SI CONTA: i dazi doganali USA rimborsabili con il drawback che oggi NON vengono chiesti
(soldi lasciati sul tavolo dagli importatori-esportatori), e la parte che un servizio
pagato a percentuale (contingency) potrebbe incassare. NON si contano i rimborsi IEEPA
(evento una-tantum, sentenza Corte Suprema) ne' i dazi non rimborsabili (AD/CVD).

Dati (tutti dalle fonti lette):
- FY2018: drawback restituito ~1 mld $ [U2024]; dazi FY2018 41,3 mld $ [U2034].
- Specialisti 2020: 3-4 mld $/anno non chiesti [U2024].
- Caspian 2025: >10 mld $/anno non chiesti [U2018]; Pax: 10 mld $ = 80% del rimborsabile [U2019].
- Dazi FY2025: 195 mld $; FY2024 = 195-118 = 77 mld $; ~90 mld $ IEEPA forse da rimborsare [U2032].
- Commissione tipica: 15-30% del recuperato [U2033]; broker 10-20% e niente sotto 100k$ [U2019].
"""

def metodo1_stime_venditori():
    print("== Metodo 1: stime 'non chiesto' dichiarate da specialisti/venditori x commissione ==")
    for nome, u in [("specialisti 2020 (min)", 3.0), ("specialisti 2020 (max)", 4.0),
                    ("Caspian/Pax 2025", 10.0)]:
        for fee in (0.15, 0.30):
            print(f"  {nome:24s} non chiesto={u:5.1f} mld$  fee={fee:.0%}  -> pool commissioni={u*fee:5.2f} mld$/anno")

def metodo2_rapporto_ufficiale():
    print("== Metodo 2: rapporto ufficiale FY2018 applicato alla base dazi di oggi ==")
    dazi_2018 = 41.3          # mld $ [U2034]
    chiesto_2018 = 1.0        # mld $ [U2024]
    non_chiesto_2018 = 3.5    # mld $ punto medio 3-4 [U2024]
    quota_chiesta = chiesto_2018 / dazi_2018
    quota_non_chiesta = non_chiesto_2018 / dazi_2018
    print(f"  quota dazi chiesta a rimborso 2018 = {quota_chiesta:.2%}; quota rimborsabile non chiesta = {quota_non_chiesta:.2%}")
    basi = {"FY2024 (pre-dazi 2025)": 77.0,
            "FY2025 senza IEEPA (195-90)": 195.0 - 90.0,
            "FY2025 lordo (con IEEPA)": 195.0}
    for nome, d in basi.items():
        nc = d * quota_non_chiesta
        print(f"  base {nome:30s} {d:6.1f} mld$ -> non chiesto ~{nc:5.1f} mld$; pool fee 15-30% = {nc*0.15:4.2f}-{nc*0.30:4.2f} mld$")
    print("  ATTENZIONE: assume che la quota rimborsabile resti come nel 2018 (non verificato);")
    print("  i dazi 232 hanno drawback limitato [U2031][U2033] -> la base vera e' piu' bassa.")

def scenario_fondatore():
    print("== Scenario fondatore solo: clienti 'trascurati' (recupero annuo 50k-500k$) [U2033] ==")
    fee = 0.20
    for rec in (50_000, 150_000, 500_000):
        per_cliente = rec * fee
        n_per_1M = 1_000_000 / per_cliente
        print(f"  recupero annuo {rec:>8,}$ -> commissione {per_cliente:>9,.0f}$/cliente -> clienti per 1 M$ ricavi: {n_per_1M:5.1f}")

if __name__ == "__main__":
    metodo1_stime_venditori(); print(); metodo2_rapporto_ufficiale(); print(); scenario_fondatore()
