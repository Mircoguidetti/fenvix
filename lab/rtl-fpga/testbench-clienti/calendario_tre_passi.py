# Effetto dei tre passi aggiunti il 17/12/2026 sul calendario di PIANO-v4 (STIMATO).
# Conta: ore di lavoro dei tre passi, divise fra lavori nel margine (prima della prova finale
# della fase 5) e lavori sul cammino critico, convertite in giorni del piano in due modi:
# 8 h = 1 giorno, oppure il ritmo della fase 2 (66 h per 33,5 giorni del piano, PROGETTO-fase2.md r. 231).
MARGINE_F5 = 13.5            # giorni, PIANO-v4 sezione 4 (sì alla fase 5)
RITMO = 33.5 / 66            # giorni del piano per ora di lavoro
# G0-K2 (fase 5, prima della prova finale) e parte 1 (F4.1, 3 g di margine verso F4.2; S5 dipende da F4.1)
# consumano tutti e due il margine della fase 5 (13,5 g): si contano insieme.
nel_margine = {"G0-K2 + parte 1 (margine della fase 5)": (42 + 6, 67 + 10)}
MARGINE_F41 = 3.0            # F4.1 finisce al 44,0, F4.2 parte al 47,0 (risultato_calendario.txt)
critici = {
    "regola ISA (fase 2)": (2, 3),
    "parte 2 nel core (F3.1, margine 0,5 g)": (6, 10),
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
a, b = 6, 10
print(f"parte 1 oltre i 3 g prima di spostare F4.2 (la fine si sposta solo oltre 10 g) | 8 h/g: {max(0,a/8-MARGINE_F41):.2f}-{max(0,b/8-MARGINE_F41):.2f} g | ritmo fase 2: {max(0,a*RITMO-MARGINE_F41):.2f}-{max(0,b*RITMO-MARGINE_F41):.2f} g")
