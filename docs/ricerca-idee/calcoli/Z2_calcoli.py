#!/usr/bin/env python3
"""Z2 (dati per agenti), calcoli del giro Z. Ogni numero ha la fonte (ID e riga).
Cosa si conta: ricavi netti dei mercati di esperti, prezzi pagati per dati e contenuti
con licenza, e quanto è grande l'angolo "dati non in inglese" dove si vede.
Secondo modo indipendente: Z2_calcoli.awk (riscritto da capo, conti in altro ordine)."""

def riga(t, v, u=""):
    print(f"{t:<70} {v:>14,.2f} {u}")

print("== 1. Mercor: ricavo netto dal lordo [Z2005 r.22, r.30] ==")
lordo = 2_000e6            # >2 mld $ lordi annualizzati, giugno 2026 [Z2005 r.22]
for quota_contractor in (0.60, 0.70):   # 60-70% ai contractor [Z2005 r.30]
    riga(f"netto con {quota_contractor:.0%} ai contractor (M$)", lordo*(1-quota_contractor)/1e6)
h1 = 614e6                  # lordo primo semestre 2026 [Z2006 r.48]
riga("H1 2026 lordo x2 = anno al ritmo del semestre (M$)", h1*2/1e6)
riga("quota OpenAI+Anthropic del lordo H1 (M$, 91%) [Z2006 r.69]", h1*0.91/1e6)

print("\n== 2. Handshake: quota trattenuta [Z2037 r.19-20] ==")
lordo_ai, netto_ai = 1_000e6, 300e6     # 'nearly $1B' lordo, netto 'approaches $300M'
riga("netto/lordo Handshake AI (%)", netto_ai/lordo_ai*100, "%")
riga("quota pagata ai contractor (%)", (1-netto_ai/lordo_ai)*100, "%")

print("\n== 3. Licenze di contenuti: prezzo all'anno [Z2015 r.91] ==")
riga("News Corp-OpenAI 250 M$ / 5 anni (M$/anno)", 250/5)
riga("Amazon-NYT (M$/anno)", 20)
riga("People Inc da OpenAI, minimo (M$/anno)", 16)
riga("Thomson Reuters ricavi da licenze AI (M$)", 33)

print("\n== 4. Editori di libri italiani: contattati e firmati [Z2025 r.54-65, r.160] ==")
n = 97
riga("editori contattati su 97 (27,7%)", n*0.277)
riga("editori che hanno firmato su 97 (3,7%)", n*0.037)
riga("firmati / contattati (%)", 0.037/0.277*100, "%")

print("\n== 5. Exa Connect: verifica di un'impresa USA vs estera [Z2029 r.79-84] ==")
usa, estero = 1.00, 4.00
riga("rapporto prezzo ricerca estera / ricerca USA (volte)", estero/usa, "x")

print("\n== 6. Dati di aziende comprati dai broker [Z2050 r.78, r.119; Z2048 r.51] ==")
casi = [450_000, 300_000, 275_000, 110_000]   # 4 casi pubblicati di Polyshares [Z2050 r.78]
riga("media dei 4 casi Polyshares ($)", sum(casi)/len(casi))
riga("somma dei 4 casi ($)", sum(casi))
riga("Spirit Airlines, asta dati (M$) [Z2043 r.65]", 12.5)
riga("Google per i dati Spirit (M$) [Z2048 r.59, Z2049 r.200]", 10)

print("\n== 7. Openapi (dati ufficiali italiani via API) [Z2018 r.145, r.152] ==")
clienti, arpu = 125_000, 55.2
riga("clienti x ricavo medio (M€) - periodo dell'ARPU NON scritto", clienti*arpu/1e6)
riga("crescita ricavo medio per cliente (%)", (55.2/39.4-1)*100, "%")

print("\n== 8. Ricerca web per agenti: quanti venditori nel benchmark [Z2022 r.217-300] ==")
prov = ["Brave","DeepSeek","Exa","Firecrawl","Keenable","Linkup","Nimble","Octen",
        "OpenAI","Parallel","Perplexity","Tavily","TinyFish","You.com"]
riga("venditori distinti di API di ricerca nel benchmark", len(prov))
