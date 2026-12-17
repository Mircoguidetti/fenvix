# Effetto dei tre passi aggiunti il 17/12/2026 sul calendario di PIANO-v4 (STIMATO).
# Conta: ore di lavoro dei tre passi, divise fra lavori nel margine (prima della prova finale
# della fase 5) e lavori sul cammino critico, convertite in giorni del piano in due modi:
# 8 h = 1 giorno, oppure il ritmo della fase 2 (66 h per 33,5 giorni del piano, PROGETTO-fase2.md r. 231).
MARGINE_F5 = 13.5            # giorni, PIANO-v4 sezione 4 (sì alla fase 5)
RITMO = 33.5 / 66            # giorni del piano per ora di lavoro
nel_margine = {"G1-K2 (fase 5, prima della prova finale)": (42, 67)}
critici = {
    "regola ISA (fase 2)": (2, 3),
    "parte 2 nel core (F3.1, margine 0,5 g)": (6, 10),
    "parte 1 nel runtime host (fase 4)": (6, 10),
    "C6 dentro la prova finale (F5.3)": (10, 20),
}
def giorni(h):
    return h / 8, h * RITMO
for nome, (a, b) in nel_margine.items():
    for modo, i in (("8 h/g", 0), ("ritmo fase 2", 1)):
        ga, gb = giorni(a)[i], giorni(b)[i]
        print(f"{nome} | {modo} | {ga:.2f}-{gb:.2f} g | margine che resta {MARGINE_F5-gb:.2f}..{MARGINE_F5-ga:.2f} g")
ta = sum(v[0] for v in critici.values()); tb = sum(v[1] for v in critici.values())
for nome, (a, b) in critici.items():
    print(f"critico: {nome} | {a}-{b} h")
print(f"critici totale | {ta}-{tb} h | 8 h/g: {ta/8:.2f}-{tb/8:.2f} g | ritmo fase 2: {ta*RITMO:.2f}-{tb*RITMO:.2f} g (al massimo, se nessuno sta in un margine)")
