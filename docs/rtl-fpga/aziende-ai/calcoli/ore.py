"""Somma delle ore STIMATE delle prove della §5 (ANALISI.md §6 punto 2). Uso: python3 -I ore.py
Si conta: I7 passo 0 e 1, I1 passo 1 e 2, I5, I2, I3 (piano B, il più corto), I6. Secondo modo: ore.awk su ore.dati (stessi numeri scritti a mano una seconda volta)."""
prove = {"I7 passo 0": (1, 2), "I1 passo 1": (5, 7), "I5": (5, 8), "I1 passo 2": (3, 7), "I2": (5, 10),
         "I3 piano B": (4, 6), "I6": (4, 7), "I7 passo 1": (8, 15)}
print("minimo", sum(a for a, b in prove.values()), "massimo", sum(b for a, b in prove.values()))
