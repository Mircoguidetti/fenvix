"""Tema F: ore di triage CVE kernel per una linea di prodotto (stima, NON verificata sul campo).
Cosa si conta: CVE del kernel Linux che restano da valutare a mano dopo il filtro automatico
(Kconfig/file usati), per UNA configurazione kernel di un prodotto, in un anno.
Dati:
 - CVE kernel 1a meta 2026: 2308 [F032]; ~60/settimana nel 2024-25 [F011]
 - filtro automatico CIP: 90-95% "non rilevanti" [F011] -> residuo 5-10%
 - ore per decisione: 2-4 h [F035, numero di un venditore AppSec, non kernel: NON verificato]
 - costo orario: 84 $/h [F035, numero venditore USA]
"""
h1 = 2308
modo1_anno = h1 * 2                 # modo 1: raddoppio del semestre
modo2_anno = 60 * 52                # modo 2: tasso settimanale 2024-25 (piu' basso, dato vecchio)
for nome, anno in (("modo1 (semestre x2)", modo1_anno), ("modo2 (60/sett x52)", modo2_anno)):
    for resid in (0.05, 0.10):
        for ore in (2, 4):
            n = anno * resid
            h = n * ore
            print(f"{nome}: CVE/anno={anno} residuo={resid:.0%} -> {n:.0f} CVE, {ore}h ciascuna -> {h:.0f} h = {h*84:,.0f} $")
