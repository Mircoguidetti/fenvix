# Revisione U1 - rifaccio il calcolo GTO con un metodo diverso (per kW, componente per componente)
# e con dati letti nelle fonti invece delle ipotesi.
# Cosa si conta: euro/anno di tariffa di trasporto legata ai kW (Liander MS 2026: kWcontract 2,29 + kWmax 3,57
# EUR/kW/mese [U1022 r.125]) per un gruppo GTO; la quota attribuibile al software.
KC, KM = 2.29*12, 3.57*12          # EUR/kW/anno per componente
per_kw = KC + KM
print(f"costo potenza per kW/anno = {per_kw:.2f} EUR  (U1: 562560/8000 = {562560/8000:.2f})")

# 1) Rifaccio U1 con metodo per-kW: 8000 kW
for f, c in [(0.6,1.0),(0.7,1.0),(0.6,1.21),(0.7,1.21)]:
    s = 8000*per_kw*(1-f*c)
    print(f"U1 f={f} corr={c}: risparmio {s:,.0f} EUR, fee25% {0.25*s:,.0f}")

# 2) Scenario separando le due componenti (fonti):
#    - kWcontract di gruppo: Hapert, gruppo tiene 60-70% del contratto sommato [R5011 r.302]
#    - kWmax: picco di gruppo / somma picchi. Netbeheerders: 1/1,21 = 0,826 come "ongelijktijdigheid toevallige"
#      [U1033 r.269; R5001 r.1977-1979]; Bergeijk: "nauwelijks lager" [R5011 r.303] -> provo 0,95
#    - correzione 1,21 TOLTA nel codice finale [R5001 r.592, r.2020]
#    - base: contratto individuale = picco individuale (ipotesi U1) -> sum contratti = sum picchi
P = 8000.0
for keep_c in (0.6, 0.7):
    for fmax in (0.826, 0.95):
        base = P*per_kw
        gruppo = P*keep_c*KC + P*fmax*KM
        s = base-gruppo
        print(f"contratto al {keep_c:.0%}, kWmax f={fmax}: risparmio {s:,.0f} EUR ({100*s/base:.1f}%)")

# 3) Quota attribuibile al software: solo la parte di coordinamento oltre la diversita' naturale
#    (la diversita' naturale la incassa il gruppo firmando il GTO, senza software [R5001 r.5646-5653]).
#    Coordinamento ipotetico: kWmax da 0,826 a 0,70 (U1 "prova che decide" usa 0,70).
s_coord = P*(0.826-0.70)*KM + 0  # il contratto lo fissa il gestore, non il software
print(f"risparmio da coordinamento kWmax 0,826->0,70 su 8 MW: {s_coord:,.0f} EUR; fee25% {0.25*s_coord:,.0f}")

# 4) Dimensione hub dalle fonti: 480 iniziative / 3800 aziende [U1028 r.76] -> aziende per iniziativa
print(f"aziende per iniziativa = {3800/480:.2f} (U1 usa 20)")
# Bergeijk: 2,8 MW di gruppo, 14 allacci [R5011 r.300, r.311] -> kW medi
print(f"Bergeijk kW medi per allaccio = {2800/14:.0f} (U1 usa 400)")
# hub tipico dalle fonti: 7,92 aziende x 400 kW (tengo 400 di U1) e x 200 kW
for n,p in [(20,400),(3800/480,400),(3800/480,200)]:
    Pk = n*p
    s_nat = Pk*(1-0.65)*KC + Pk*(1-0.826)*KM   # firmando il GTO, senza software
    s_c = Pk*(0.826-0.70)*KM
    print(f"hub {n:.1f}x{p}kW: risparmio naturale {s_nat:,.0f}; da coordinamento {s_c:,.0f}; fee25% coord {0.25*s_c:,.0f}; x500 hub {500*0.25*s_c:,.0f}")
