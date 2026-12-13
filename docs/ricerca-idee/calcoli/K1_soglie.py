#!/usr/bin/env python3
"""K1 - Seconda passata su I2: quanto deve essere grande UN compito perche' il modello piccolo
addestrato sugli esiti valga la pena, ai prezzi REALI di dicembre 2026.

Cosa vendiamo e a chi (una riga): a un'azienda che manda un compito di decisione ripetitivo
(classificare / instradare / estrarre) a un modello di punta, un modello piccolo addestrato sugli esiti
del suo sistema (ticket chiuso, campo corretto), pagato con una percentuale del risparmio verificato.

Si conta SOLO la bolletta del modello per quel compito. Non si conta: lavoro, dati, qualita'.

Due metodi indipendenti:
  M1 = aritmetica dei token per decisione (689 in / 15 out, misurati da Alhena [I2029]) con prezzi
       di listino [I2029, E047] e prezzo effettivo pagato dalle aziende secondo Ramp [K1022].
  M2 = costi per milione di decisioni dichiarati direttamente da Alhena [I2029] ($1.528 Sol, $76 Luna,
       H100 $3.210/mese a pieno $2,65/M) e da Braintrust per Jev [K1042] ($0,44 per 10.000 controlli).
"""

MIN_MONTH = 43_800          # minuti in un mese (Alhena [I2029])
DAYS = 30
TOK_IN, TOK_OUT = 689, 15   # Alhena [I2029], una decisione

# $/M token
PRICES = {
    "Opus 5.5 listino (4/20) [E047]": (4.00, 20.00),
    "GPT-6.2 Sol listino (2/10) [I2029]": (2.00, 10.00),
    "Haiku 5.5 / GPT-6 Luna listino (0,10/0,50) [E047,I2029]": (0.10, 0.50),
}
RAMP_EFFECTIVE = {  # $/M token misti, prezzo effettivo pagato (cache incluso) ottobre 2026 [K1022]
    "Opus 5.5 effettivo Ramp 0,33 [K1022]": 0.33,
    "Sonnet 5.5 effettivo Ramp 0,20 [K1022]": 0.20,
}
JEV_PER_DECISION = 0.44 / 10_000          # [K1042]
H100_MONTH = 3_210                         # 1 H100 sempre accesa [I2029]
H100_DPS = 461                             # decisioni/s sotto carico, Qwen3.5-2B [I2029]


def per_decision_m1():
    out = {}
    for k, (pi, po) in PRICES.items():
        out[k] = (TOK_IN * pi + TOK_OUT * po) / 1e6
    for k, p in RAMP_EFFECTIVE.items():
        out[k] = (TOK_IN + TOK_OUT) * p / 1e6
    out["Jev (decisioni tipizzate) [K1042]"] = JEV_PER_DECISION
    return out


def per_decision_m2():
    return {
        "GPT-6.2 Sol (Alhena) [I2029]": 1528 / 1e6,
        "GPT-6 Luna (Alhena) [I2029]": 76 / 1e6,
        "Jev (Braintrust) [K1042]": 0.44 / 10_000,
    }


def threshold_rows(cost_per_dec):
    """Decisioni/giorno perche' la bolletta di QUEL compito arrivi a 10.000 $/mese,
    e pareggio con 1 H100 propria (come Alhena: r* = G / (c*M))."""
    d10k = 10_000 / cost_per_dec / DAYS
    breakeven_per_min = H100_MONTH / (cost_per_dec * MIN_MONTH)
    return d10k, breakeven_per_min * 60 * 24


if __name__ == "__main__":
    print(f"Decisione tipo: {TOK_IN} token in, {TOK_OUT} out [I2029].\n")
    for name, table in (("M1 (token x prezzo)", per_decision_m1()), ("M2 (costi dichiarati)", per_decision_m2())):
        print(name)
        print(f"{'modello':58} {'$/decisione':>12} {'dec/giorno per 10k$/mese':>26} {'pareggio 1 H100 dec/giorno':>28}")
        for k, c in table.items():
            d10k, be = threshold_rows(c)
            print(f"{k:58} {c:12.7f} {d10k:26,.0f} {be:28,.0f}")
        print()

    cap_day = H100_DPS * 86400
    print(f"Capacita' 1 H100 (Qwen3.5-2B, misurata Alhena): {cap_day:,.0f} decisioni/giorno a pieno carico.")

    # Valore per noi: 20% del risparmio su un compito che costa esattamente 10.000 $/mese,
    # se il modello piccolo costa 1 H100 (3.210 $/mese) e la base e' il modello di punta.
    for base in (10_000, 30_000, 100_000):
        sav = base - H100_MONTH
        print(f"Bolletta compito {base:>7,} $/mese -> risparmio {sav:>7,} -> 20% a noi {0.2*sav:>7,.0f} $/mese")

    # Controllo incrociato M1 vs M2 sullo stesso modello (Sol listino)
    m1 = per_decision_m1()["GPT-6.2 Sol listino (2/10) [I2029]"]
    m2 = per_decision_m2()["GPT-6.2 Sol (Alhena) [I2029]"]
    print(f"\nControllo: Sol M1 {m1*1e6:,.0f} $/M decisioni, M2 {m2*1e6:,.0f} $/M decisioni (devono coincidere).")
    # Controllo pareggio con il numero pubblicato da Alhena (48/min contro Sol, 970/min contro Luna)
    for k, pub in (("GPT-6.2 Sol (Alhena) [I2029]", 48), ("GPT-6 Luna (Alhena) [I2029]", 970)):
        c = per_decision_m2()[k]
        print(f"Pareggio {k}: calcolato {H100_MONTH/(c*MIN_MONTH):,.0f}/min, pubblicato {pub}/min")
