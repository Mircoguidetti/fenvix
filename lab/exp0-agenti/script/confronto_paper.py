# Mette i nostri numeri (esperimento 0) sulla stessa scala dei paper.
# Cosa si conta: fattore di riduzione della memoria = memoria prima / memoria dopo,
# e risparmio percentuale = 1 - dopo/prima. Fonti dei paper: docs/memos/agenti-modo-diverso.md
prima, dopo = 566, 193          # MB, exp0 (RAM + zram durante le attese)
print(f"exp0: fattore {prima/dopo:.2f}x, risparmio {100*(1-dopo/prima):.1f}%")
for nome, fattore in [("AgentZip (fino a)", 8.7), ("AgentZip config Linux", 2.1)]:
    print(f"{nome}: fattore {fattore}x = risparmio {100*(1-1/fattore):.1f}%")
print(f"SpecBox: risparmio 45.9% = fattore {1/(1-0.459):.2f}x (picco, misura diversa)")
lavoro_base, lavoro_sq = 8462, 9702   # ms, somma dei 20 turni di una prova, exp0
print(f"exp0 rallentamento lavoro: +{100*(lavoro_sq/lavoro_base-1):.1f}% (+{lavoro_sq-lavoro_base} ms in 20 turni, {(lavoro_sq-lavoro_base)/20:.0f} ms a turno)")

# Soglia per la "pulizia prima di comprimere" (memo agenti-pulizia-runtime.md):
# almeno il 20% di memoria in meno rispetto alla sola compressione dell'esperimento 0.
soglia = dopo * (1 - 0.20)
print(f"soglia pulizia: <= {soglia:.1f} MB (oggi {dopo} MB), risparmio totale {100*(1-soglia/prima):.1f}%")
