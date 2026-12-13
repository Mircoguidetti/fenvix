"""I5 (giro 4): valore del triage delle CVE del kernel per UN produttore europeo con Linux embedded.

Cosa vendiamo e a chi (una riga): la valutazione scritta (VEX + motivazione) delle CVE del kernel Linux che
restano dopo i filtri automatici, per i produttori europei di dispositivi con Linux embedded soggetti al CRA.

Cosa si conta: ore di ingegnere all'anno per valutare a mano le CVE del kernel che restano dopo il filtro
automatico, per UNA configurazione kernel (una linea di prodotto). Non si contano: backport, test su hardware,
rilascio (sono lavoro diverso, Lynx I5 fonte F010), ne' le CVE dello spazio utente.

Dati (con fonte):
 - CVE kernel/anno, modo A: 2.308 nel 1o semestre 2026 x 2 [F032]
 - CVE kernel/anno, modo B: circa 16 al giorno (AWS, LPC 2026) [I5007]
 - residuo dopo il filtro forte (Kconfig + file compilati, CIP): 295 su 2.953 = 9,99% [I5051]
 - residuo dopo il filtro semplice (versione + file nel build): circa 30% (AWS toglie ~70%) [I5007];
   Ericsson/Yocto: -70% falsi positivi [I5048]
 - ore per CVE residua: 0,5 h (ipotesi bassa: AWS dice "minuti per una persona" per la sola classificazione [I5007])
   / 3 h (Chainguard: ~3 h per CVE in un container, analisi profonda [I5041]). NON misurate sul kernel embedded.
 - costo orario: 60 e 100 EUR/h interni = IPOTESI (Eurostat: media UE di tutta l'economia 34,9 EUR/h nel 2025
   [I5072]; un ingegnere embedded costa di piu', dato non trovato). Esterno: 2.400 $/giorno Canonical [I5045].
 - costo LLM: 192 $ per 481 CVE del kernel triate con una pipeline Claude a 5 livelli [I5008].
Secondo modo (indipendente, dall'alto): budget dichiarati da venditori/consulenti per la stessa cosa.
"""

anni = {"A (sem.2026 x2)": 2308 * 2, "B (16/giorno)": 16 * 365}
residui = {"filtro forte CIP 10%": 295 / 2953, "filtro semplice 30%": 0.30}
ore = (0.5, 3.0)
eur_h = (60, 100)

print("=== Modo 1: dal basso (CVE x residuo x ore x costo) ===")
righe = []
for na, n in anni.items():
    for nr, r in residui.items():
        res = n * r
        for h in ore:
            for c in eur_h:
                tot_h = res * h
                righe.append(tot_h * c)
                print(f"{na:16s} {nr:22s} residuo={res:6.0f} CVE  {h:3.1f} h/CVE  {c:3d} EUR/h"
                      f"  -> {tot_h:6.0f} h = {tot_h*c:9,.0f} EUR/anno")
print(f"min {min(righe):,.0f}  max {max(righe):,.0f} EUR/anno per linea di prodotto")
mid = sorted(righe)[len(righe) // 2]
print(f"mediana dei casi {mid:,.0f} EUR/anno")

print("\n=== Costo LLM per la stessa linea (dato I5008: 192 $ / 481 CVE) ===")
usd_cve = 192 / 481
for na, n in anni.items():
    for nr, r in residui.items():
        res = n * r
        print(f"{na:16s} {nr:22s} {res:6.0f} CVE x {usd_cve:.2f} $ = {res*usd_cve:7,.0f} $/anno")
# nota: I5008 ha triato TUTTE le 481 CVE (non solo il residuo) senza configurazione del prodotto:
# il costo per CVE con configurazione e sorgente del cliente non e' misurato.

print("\n=== Modo 2: dall'alto (budget dichiarati, numeri di venditori) ===")
alto = {
    "ByteSnap: gestione patch Linux in casa, per linea di prodotto (GBP 25.000+, ~1,17 EUR/GBP IPOTESI)": 25000 * 1.17,
    "CRA calc. i46: mantenimento conformita' prodotto base/anno [F040]": 13500,
    "CRA calc. i46: mantenimento prodotto 'critico'/anno [F040]": 37000,
    "Exein Analyzer: abbonamento 12 mesi, listino AWS (USD, ~0,92 EUR/USD IPOTESI) [I5068]": 50000 * 0.92,
}
for k, v in alto.items():
    print(f"{v:9,.0f} EUR  {k}")
print("Nota: ByteSnap e i46 coprono piu' del solo triage (patch, test, documenti); Exein e' una piattaforma"
      " per tutta l'organizzazione. Sono un tetto di spesa, non il valore del solo triage.")

print("\n=== Confronto ===")
print(f"Modo 1, caso medio {mid:,.0f} EUR/anno per linea; modo 2: 13.500-46.000 EUR/anno di spesa dichiarata.")
print("Stesso ordine di grandezza (decine di migliaia di EUR per linea di prodotto all'anno).")

print("\n=== Quante aziende (ordine di grandezza, molto incerto) ===")
ict_sc = 22773          # imprese manifattura ICT UE 2019 [I5037]
ict_ext = 249513        # definizione larga hardware [I5037]
quota_linux = 0.58      # sviluppatori embedded che usano Linux, JetBrains 2025 [I5042] (persone, NON aziende)
for nome, n in (("ICT-SC (stretta)", ict_sc), ("ICT-EXT (larga)", ict_ext)):
    print(f"{nome}: {n:,} imprese x {quota_linux:.0%} = {n*quota_linux:,.0f} (tetto grezzo, include microimprese"
          " e chi non vende in UE come produttore)")
