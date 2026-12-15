"""Divisore v0 (S7, decisioni D1-D3 e D6 in docs/rtl-fpga/fase1/gstack/19-plan-eng-review-divisore.md).

Vertici: ogni operazione, ogni registro, ogni memoria insieme a tutte le sue letture `memr` (D1). Gli ingressi del
modulo non sono vertici (li dà l'host a tutti i pezzi). Pesi: 1 per operazione e registro, 1 + letture per la
memoria (D2). Iperarchi: uno per ogni valore usato da un altro vertice, pin = chi lo produce + chi lo usa, senza pin
ripetuti e senza iperarchi di un solo pin (D3, revisore giro 10). KaHyPar 1.3.7 (pip), obiettivo km1, seme fisso.

Uso: dividi(fnx, k, epsilon=0.03, ini=...) -> Divisione (pezzo di ogni valore, numeri D6).
"""
import os
import time

INI = os.path.join(os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti"), "dl", "km1_kKaHyPar_sea20.ini")


class Grafo:
    """Vertici e iperarchi di un FNX-IR (D1-D3)."""

    def __init__(self, fnx):
        self.f = fnx
        self.vertice = {}     # id FNX-IR (operazione, registro, memoria) -> numero del vertice
        self.pesi = []
        ingressi = {i for i, _n, _w in fnx.ingressi}
        lettura_di = {i: n[2][0] for i, n in fnx.nodi.items() if n[0] == "memr"}  # memr -> memoria
        for mid in fnx.mems:
            self.vertice[mid] = len(self.pesi)
            self.pesi.append(1 + sum(1 for m in lettura_di.values() if m == mid))
        for i in fnx.regs:
            self.vertice[i] = len(self.pesi)
            self.pesi.append(1)
        for i in fnx.nodi:
            if i in lettura_di:
                self.vertice[i] = self.vertice[lettura_di[i]]  # la lettura sta con la sua memoria
            else:
                self.vertice[i] = len(self.pesi)
                self.pesi.append(1)
        # chi usa ogni valore (in vertici)
        usi = {}

        def usa(valore, chi):
            if valore in ingressi:
                return
            usi.setdefault(valore, set()).add(chi)

        for i, (nome, _w, args, _int) in fnx.nodi.items():
            for a in (args[1:] if nome == "memr" else args):  # il primo argomento di memr è la memoria, non un valore
                usa(a, self.vertice[i])
        for i, d in fnx.regs.items():
            usa(d["next"], self.vertice[i])
        for mid, d in fnx.mems.items():
            for en, ind, dato in d["scritture"]:
                for x in (en, ind, dato):
                    usa(x, self.vertice[mid])
        self.archi = []       # (valore, [vertici]) con almeno due vertici diversi
        for valore, chi in usi.items():
            pin = sorted(chi | {self.vertice[valore]})
            if len(pin) >= 2:
                self.archi.append((valore, pin))


class Divisione:
    def __init__(self, grafo, k, blocchi, km1, secondi):
        self.grafo, self.k, self.km1, self.secondi = grafo, k, km1, secondi
        f = grafo.f
        self.pezzo = {x: blocchi[v] for x, v in grafo.vertice.items()}  # id FNX-IR -> pezzo
        peso = [0] * k
        for v, p in enumerate(grafo.pesi):
            peso[blocchi[v]] += p
        self.peso_pezzi = peso
        self.squilibrio = max(peso) / (sum(peso) / k) - 1
        self.valori_tagliati = sum(len({blocchi[v] for v in pin}) - 1 for _x, pin in grafo.archi)
        self.bit_tagliati = sum((len({blocchi[v] for v in pin}) - 1) * f.larghezze[x] for x, pin in grafo.archi)
        bit_mem = [0] * k
        for mid, d in f.mems.items():
            bit_mem[self.pezzo[mid]] += d["profondita"] * d["larghezza"]
        self.bit_memoria_pezzi = bit_mem


def dividi(fnx, k, epsilon=0.03, ini=INI, seme=1):
    import kahypar
    g = Grafo(fnx)
    indici, pin = [0], []
    for _x, p in g.archi:
        pin.extend(p)
        indici.append(len(pin))
    t0 = time.time()
    h = kahypar.Hypergraph(len(g.pesi), len(g.archi), indici, pin, k, [1] * len(g.archi), g.pesi)
    ctx = kahypar.Context()
    ctx.loadINIconfiguration(ini)
    ctx.setK(k)
    ctx.setEpsilon(epsilon)
    ctx.setSeed(seme)
    ctx.suppressOutput(True)
    kahypar.partition(h, ctx)
    secondi = time.time() - t0
    blocchi = [h.blockID(v) for v in range(len(g.pesi))]
    return Divisione(g, k, blocchi, kahypar.connectivityMinusOne(h), secondi)
