#!/usr/bin/env python3
"""Calcoli del tema Z7 (gateway dei modelli). Uso: python3 -I Z7_calcoli.py <cartella calcoli>
Ogni sezione dice cosa conta e da quale fonte vengono i numeri."""
import sys, datetime as dt, pathlib
D = pathlib.Path(sys.argv[1])

def mesi(a, b):
    a = dt.date.fromisoformat(a); b = dt.date.fromisoformat(b)
    return (b - a).days / 30.4375

print("§1 Quanto ci hanno messo i leader (mesi dal primo prodotto pubblico alla data indicata)")
casi = [
  ("LiteLLM: primo rilascio PyPI -> v1.113.4 (Z7033, dati in Z7_dati_rilasci_litellm.txt)", "2023-07-27", "2026-12-13"),
  ("Portkey: seed agosto 2023 (Z7039 r.40) -> acquisto chiuso 29/5/2026 (Z7004 r.22)", "2023-08-01", "2026-05-29"),
  ("Kong AI Gateway: lancio febbraio 2024 (Z7020 r.175) -> oggi 14/12/2026", "2024-02-01", "2026-12-14"),
]
for n, a, b in casi:
    print(f"  {n}: {mesi(a,b):.1f} mesi")
print("  OpenRouter: venduta circa 40 mesi dopo il lancio (Z4005 r.121, dato del comunicato, non ricalcolabile)")

print("\n§2 Ritmo di manutenzione di LiteLLM (versioni pubblicate)")
vers = {}
for riga in (D / "Z7_dati_rilasci_litellm.txt").read_text().split("\n"):
    if not riga.strip(): continue
    v, d = riga.split()
    vers[v] = d            # toglie i doppioni della stessa versione
peranno = {}
for v, d in vers.items():
    peranno[d[:4]] = peranno.get(d[:4], 0) + 1
for a in sorted(peranno):
    print(f"  {a}: {peranno[a]} versioni distinte con sorgente (sdist) su PyPI")
v2026 = peranno.get("2026", 0)
giorni2026 = (dt.date(2026,12,13) - dt.date(2026,1,1)).days + 1
print(f"  2026: {v2026} versioni in {giorni2026} giorni = {v2026/giorni2026*7:.1f} versioni a settimana")
tot = 0; giorni = set()
for riga in (D / "Z7_dati_dicembre_litellm.txt").read_text().split("\n"):
    if not riga.strip() or riga.startswith("#"): continue
    d, n = riga.split(); tot += int(n); giorni.add(d)
print(f"  dicembre 2026 (changelog Z7031): {tot} versioni in 13 giorni ({len(giorni)} giorni con rilasci) = {tot/13:.2f} al giorno")

print("\n§3 Costo di tenersi in casa un gateway open source (numeri di TrueFoundry, concorrente: Z7019 r.240, r.251-259)")
costo_ing = 250000
for fte in (0.25, 0.375, 0.5):
    print(f"  {fte} FTE x {costo_ing} $ = {fte*costo_ing:,.0f} $/anno")
lic = 30000; infra = (9000, 18000)
for i in infra:
    tot_ = lic + i + 0.375*costo_ing
    print(f"  licenza Premium stimata {lic} + infrastruttura {i} + 0,375 FTE = {tot_:,.0f} $/anno (senza MCP e setup)")
print(f"  quota della licenza sul totale: {lic/(lic+infra[1]+0.375*costo_ing):.0%} - {lic/(lic+infra[0]+0.375*costo_ing):.0%}")

print("\n§4 Preavviso di ritiro dei modelli (Z7048 r.351-364) contro tempo di passaggio")
preavvisi = {"OpenAI anteprima": 14, "Bedrock/Google breve": 45, "Anthropic": 60, "OpenAI varianti": 90, "OpenAI GA / Bedrock": 180}
for k, g in preavvisi.items():
    print(f"  {k}: {g} giorni = {g/7:.1f} settimane")
mig = (14, 28)   # 2-4 settimane di migrazione tecnica (Z7019 r.458, venditore)
print(f"  migrazione tecnica di un gateway 2-4 settimane = {mig[0]}-{mig[1]} giorni: con 14 giorni di preavviso il margine e' {14-mig[1]} .. {14-mig[0]} giorni")

print("\n§5 Ordini di grandezza dei soldi")
print(f"  Portkey: 500.000 $/giorno di spesa AI gestita (Z7039 r.43) = {500000*365/1e6:.1f} M$/anno passati dal gateway")
print(f"  OpenRouter: 160 M$ di ricavi (stima Sacra, Z4004 r.91) al 5% (r.132) = {160/0.05/1000:.1f} G$/anno di spesa")
print(f"  LiteLLM: ARR oltre 25 M$, 6 volte un anno prima (E046 r.48) -> un anno prima circa {25/6:.1f} M$")
print(f"  Langdock: 67 M$ ARR a fine ottobre 2026 da 15,81 M$ a fine 2025 (stima Sacra, Z7044 r.84) = x{67/15.81:.1f}")

print("\n§6 Chi c'e' gia' nell'angolo (conteggio dei nomi trovati nelle pagine lette)")
angoli = {
 "UE/residenza dati": ["Opper","Cortecs","Requesty","Orq.ai","Eden AI","EUrouter","nexos.ai","Langdock","Regolo/Brick","Swfte","OpenRouter EU","Helicone EU","Kong (piano di controllo UE)"],
 "installazione nei server del cliente / air-gap": ["LiteLLM Enterprise","TrueFoundry","Kong","Red Hat OpenShift AI MaaS","Portkey (gateway gratis)","BKN301 (banche IT)","Opper (enterprise)","Orq.ai"],
 "costi per reparto / riaddebito": ["LiteLLM","Cortecs (euro)","Eden AI (budget per reparto, PA)","Red Hat showback","Kong + OpenMeter","TrueFoundry","Bifrost","Writer (interno)"],
 "PA italiana": ["Eden AI (pagine in italiano per enti)","Regolo/Seeweb","PSN (Z5001, giro precedente)"],
 "prova di uscita DORA per banche UE": ["Swfte","Particula (consulenza)"],
}
for k, v in angoli.items():
    print(f"  {k}: {len(v)} -> {', '.join(v)}")
