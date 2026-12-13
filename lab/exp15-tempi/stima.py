"""Stima in settimane fino al pilot (T0-T5) e fino al prodotto finito (T0-T8), con due macchine.
Durate (min, max) per tappa: codice + misure + prove di caos. Dipendenze dal piano v1, sezione 3.
Modo 1: somma della fila critica scritta a mano. Modo 2: cammino più lungo calcolato sul grafo delle dipendenze."""
D = {"T0": (1, 2), "T1": (1.5, 2.5), "T2": (1, 1.5), "T3": (1.5, 2), "T4": (1, 1),
     "T5": (1, 2), "T6": (1, 2), "T7": (3, 5), "T8": (1, 2)}
DIP = {"T0": [], "T1": ["T0"], "T2": ["T1"], "T3": ["T2"], "T4": ["T2"],  # T4 sulla seconda macchina, in parallelo a T3
       "T5": ["T3", "T4"], "T6": ["T5"], "T7": ["T5"], "T8": ["T5"]}  # T6 e T8 in parallelo a T7
def modo1(i):
    pilot = sum(D[t][i] for t in ["T0", "T1", "T2", "T3", "T5"])
    return pilot, pilot + D["T7"][i]
def fine(t, i, m={}):
    k = (t, i)
    if k not in m: m[k] = D[t][i] + max([fine(p, i) for p in DIP[t]] or [0])
    return m[k]
def modo2(i): return fine("T5", i), max(fine(t, i) for t in D)
for i, nome in [(0, "min"), (1, "max")]:
    a, b = modo1(i), modo2(i)
    assert a == b, (a, b)
    print(f"{nome}: pilot {a[0]} settimane, prodotto finito con microVM {a[1]} settimane")
