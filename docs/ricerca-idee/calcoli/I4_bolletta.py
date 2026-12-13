#!/usr/bin/env python3
"""I4 (13/12/2026): valore del taglio della bolletta Datadog per un cliente tipo, e quanto ne incassiamo.

Cosa vendiamo e a chi: taglio della bolletta Datadog (solo leve del fornitore via API) ad aziende che spendono
>= 100.000 $/anno su Datadog, pagati con una quota del calo misurato.
Ogni numero ha la fonte (ID in docs/ricerca-idee/fonti/). Le ipotesi sono marcate IPOTESI.
"""

# --- Dati letti ---
MEDIANA_VENDR = 154_090          # $/anno, mediana di 1.156 acquisti [I4009]
BASSO_VENDR, ALTO_VENDR = 21_775, 722_517   # [I4009]
CLIENTI_100K = 4_860             # clienti Datadog con ARR >= 100k $, 30/09/2026 [I4010]
CLIENTI_1M = 603                 # clienti con ARR >= 1M $, 31/12/2025 [I4031, dato riportato da Redress]
QUOTA_REDRESS = 0.25             # 25% del risparmio, chi negozia i contratti Datadog [I4031]
PREMIO_ON_DEMAND = 0.50          # sopra l'impegno: +50% sui log indicizzati [I4022]

# Casi di taglio senza pipeline (quota della bolletta Datadog tolta):
CASI = {
    "Ksolves fintech (filtri, tag, campionamento APM; tag tolti anche nell'Agent)": 0.45,  # [I4038]
    "Appunite e-commerce (metriche, log, synthetics)": 0.40,                                # [I4039]
    "Hashnode/Nova 38k->15k $/mese (solo anteprima letta)": (38 - 15) / 38,                 # [I4037]
    "CBTW se 360k fosse trimestrale (12k/mese su 120k/mese)": 12_000 / 120_000,             # [D026]
    "CBTW se 360k fosse annuale (12k/mese su 30k/mese)": 12_000 / 30_000,                   # [D026]
}

def metodo1_casi():
    vals = sorted(CASI.values())
    n = len(vals)
    mediana = vals[n // 2]
    return min(vals), mediana, max(vals)

# --- Metodo 2: per voce della bolletta (indipendente dai casi) ---
# Composizione IPOTESI costruita da fonti lette: log 35-40% della spesa [I4046]; indicizzazione ~17x
# l'ingestione a 15 giorni [I4006]; il resto diviso tra host infra, APM, metriche custom (IPOTESI).
VOCI = {
    # voce: (quota della bolletta, quota di quella voce che si toglie con le leve via API)
    "log indicizzati":  (0.40 * 17 / 18, 0.50),  # filtri di esclusione: 30-70% della voce [I4042], preso 50%
    "log ingestione":   (0.40 * 1 / 18, 0.00),   # i filtri NON tolgono l'ingestione [I4005, I4006]
    "metriche custom":  (0.10, 0.50),            # Metrics without Limits "fino al 70%" [I4029]; preso 50%
    "APM (host+span)":  (0.25, 0.10),            # host APM non si tolgono via API; solo span: IPOTESI 10%
    "host infra":       (0.20, 0.05),            # host inutili 5-15% della voce [I4042], preso 5%
    "altro (RUM, synth)": (0.05, 0.20),          # IPOTESI
}

def metodo2_voci():
    tot_quota = sum(q for q, _ in VOCI.values())
    taglio = sum(q * r for q, r in VOCI.values())
    return tot_quota, taglio

def incasso(bolletta, taglio, quota=QUOTA_REDRESS):
    risparmio = bolletta * taglio
    return risparmio, risparmio * quota

if __name__ == "__main__":
    lo, med, hi = metodo1_casi()
    print("Metodo 1 (casi reali): taglio min %.0f%% mediana %.0f%% max %.0f%%" % (lo*100, med*100, hi*100))
    q, t = metodo2_voci()
    print("Metodo 2 (per voce): somma quote %.2f, taglio stimato %.1f%%" % (q, t*100))
    print()
    for nome, bol in [("fascia bassa Vendr", BASSO_VENDR), ("mediana Vendr", MEDIANA_VENDR),
                      ("soglia 100k", 100_000), ("500k", 500_000), ("fascia alta Vendr", ALTO_VENDR)]:
        for tnome, tag in [("prudente 10%", 0.10), ("metodo2 %.0f%%" % (t*100), t), ("mediana casi %.0f%%" % (med*100), med)]:
            r, f = incasso(bol, tag)
            print(f"{nome:20s} bolletta {bol:>9,.0f} $  taglio {tnome:16s} risparmio {r:>9,.0f} $/anno  nostro 25% {f:>8,.0f} $/anno")
    print()
    # Effetto dell'impegno minimo: sotto l'impegno la bolletta non scende fino al rinnovo [I4022].
    # IPOTESI: rinnovo distribuito uniformemente nei 12 mesi -> in media 6 mesi senza calo nel primo anno.
    r, f = incasso(MEDIANA_VENDR, t)
    print("Mediana, primo anno se il cliente e' sotto l'impegno: risparmio in bolletta %.0f $ (metà anno), nostro %.0f $" % (r/2, f/2))
    # Se invece il cliente paga gia' sopra l'impegno, ogni unita' tolta vale il prezzo +50% [I4022]
    print("Se il taglio colpisce solo consumo sopra l'impegno: risparmio x%.1f = %.0f $" % (1+PREMIO_ON_DEMAND, r*(1+PREMIO_ON_DEMAND)))
    print()
    # Mercato: clienti Datadog >=100k $ (solo Datadog). Somma delle quote che incasseremmo se tutti comprassero.
    pool = CLIENTI_100K * MEDIANA_VENDR * t * QUOTA_REDRESS
    print("Tetto teorico (tutti i %d clienti >=100k, bolletta = mediana Vendr, taglio metodo2, 25%%): %.1f M$/anno" % (CLIENTI_100K, pool/1e6))
    print("Clienti nella fascia 100k-1M (con 603 >=1M a fine 2025): circa %d" % (CLIENTI_100K - CLIENTI_1M))
