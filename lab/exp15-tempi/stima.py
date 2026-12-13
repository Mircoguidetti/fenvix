"""Stima in settimane fino al pilot (T0-T5) e fino al prodotto finito (T0-T8), con due macchine e due sessioni di
Claude che lavorano insieme (come oggi: più thread in parallelo, gratis).
Durate (min, max) per tappa: codice + misure + prove di caos. Dipendenze dal piano v1, sezione 3.
T4 è diviso: T4a (chart Helm, script per EKS/AKS/GKE, air-gapped, immagini firmate) va in parallelo a T3;
T4b (`kubectl fenvix stima`) usa la modalità osserva di T3, quindi viene dopo T3.
La Demo (sandbox per nodo con e senza fenvixd) va in parallelo a T5, dopo T4b.
Modo 1: somma della fila più lunga scritta a mano. Modo 2: cammino più lungo calcolato sul grafo delle dipendenze."""
D = {"T0": (1, 2), "T1": (1.5, 2.5), "T2": (1, 1.5), "T3": (1.5, 2), "T4a": (1.5, 2.5), "T4b": (0.5, 0.5),
     "T5": (1, 2), "Demo": (1, 2), "T6": (1, 2), "T7": (3, 5), "T8": (1, 2)}
DIP = {"T0": [], "T1": ["T0"], "T2": ["T1"], "T3": ["T2"], "T4a": ["T2"], "T4b": ["T3"],
       "T5": ["T3", "T4a", "T4b"], "Demo": ["T4a", "T4b"], "T6": ["T5"], "T7": ["T5"], "T8": ["T5"]}
PILOT = ["T0", "T1", "T2", "T3", "T4a", "T4b", "T5", "Demo"]
def modo1(i):
    t34 = max(D["T3"][i] + D["T4b"][i], D["T4a"][i])          # T3 poi T4b, in parallelo a T4a
    pilot = D["T0"][i] + D["T1"][i] + D["T2"][i] + t34 + max(D["T5"][i], D["Demo"][i])
    finito = pilot - max(D["T5"][i], D["Demo"][i]) + D["T5"][i] + max(D["T6"][i], D["T7"][i], D["T8"][i])
    return pilot, max(pilot, finito)
def fine(t, i, m):
    if t not in m: m[t] = D[t][i] + max([fine(p, i, m) for p in DIP[t]] or [0])
    return m[t]
def modo2(i):
    m = {}
    return max(fine(t, i, m) for t in PILOT), max(fine(t, i, m) for t in D)
for i, nome in [(0, "min"), (1, "max")]:
    a, b = modo1(i), modo2(i)
    assert a == b, (a, b)
    print(f"{nome}: pilot {a[0]} settimane, prodotto finito con microVM {a[1]} settimane")
