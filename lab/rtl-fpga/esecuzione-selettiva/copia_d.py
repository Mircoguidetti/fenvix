"""Quanta logica va copiata per l'alternativa D (un solo scambio per ciclo), piano: PIANO-copia-D.md.

Modello: ogni elemento di stato (registro, memoria, uscita) ha un pezzo padrone. Il pezzo p calcola da solo il cono
combinatorio dei suoi elementi (next dei registri, terne memw delle memorie, uscite); il cono si ferma a registri,
ingressi e memorie (una memr e il cono del suo indirizzo stanno nel cono). Al fronte, in un solo scambio, p riceve i
registri che legge e non possiede e le terne memw delle memorie che copia (memorie lette da p e possedute da altri).

Numeri (MISURATI): logica copiata, bit di memoria copiati, squilibrio q = max carico / (carico senza copie / k),
bit scambiati per ciclo. Divisioni: M1 (padroni dalla divisione di oggi), M2 (KaHyPar sugli elementi di stato, stile
RepCut) con peso diviso (somma = operazioni) e peso "1 + cono" (confronto).
Controlli (una violazione ferma il programma): (a) coni in due modi; (b) chiusura statica; (c) prova dinamica contro
l'interprete; (d) km1 di M2 = somma |ops(p)| - operazioni in almeno un cono.

Uso: /home/claude/strumenti/venv/bin/python -I copia_d.py pico|rocket [--fir F --anno A --etichetta NOME]
     [--k 8] [--cicli-prova 300] [--uscita DIR]
"""
import argparse
import os
import resource
import subprocess
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
F1 = os.path.join(QUI, "..", "fase1")
sys.path.insert(0, F1)
sys.path.insert(0, os.path.join(F1, "fnxir"))
sys.path.insert(0, os.path.join(F1, "banco"))
import divisore  # noqa: E402
import interprete  # noqa: E402
from ops import OPS  # noqa: E402
from prova_divisore import circuito  # noqa: E402


class Errore(SystemExit):
    pass


class Pozzi:
    """Elementi di stato (pozzi) e i loro coni chiusi."""

    def __init__(self, f):
        self.f = f
        self.pozzi = [("r", i) for i in f.regs] + [("m", m) for m in f.mems] + \
                     [("u", n) for n in range(len(f.uscite))]
        self.radici = []
        for tipo, x in self.pozzi:
            if tipo == "r":
                self.radici.append([f.regs[x]["next"]])
            elif tipo == "m":
                self.radici.append([y for t in f.mems[x]["scritture"] for y in t])
            else:
                self.radici.append([f.uscite[x][1]])
        self.pos = {i: n for n, i in enumerate(f.nodi)}
        # modo A: maschera dei pozzi nel cui cono cade ogni operazione, all'indietro in ordine topologico inverso
        m = {}
        for s, rad in enumerate(self.radici):
            for x in rad:
                if x in f.nodi:
                    m[x] = m.get(x, 0) | (1 << s)
        for i in reversed(list(f.nodi)):
            if i not in m:
                continue
            nome, _w, args, _int = f.nodi[i]
            for a in (args[1:] if nome == "memr" else args):
                if a in f.nodi:
                    m[a] = m.get(a, 0) | m[i]
        self.maschera = m
        self.vivi = len(m)

    def cono_insiemi(self, pozzi_p):
        """Modo B: visita all'indietro con insiemi dai pozzi dati."""
        f, visti, pila = self.f, set(), []
        for s in pozzi_p:
            pila.extend(x for x in self.radici[s] if x in f.nodi)
        while pila:
            i = pila.pop()
            if i in visti:
                continue
            visti.add(i)
            nome, _w, args, _int = f.nodi[i]
            for a in (args[1:] if nome == "memr" else args):
                if a in f.nodi and a not in visti:
                    pila.append(a)
        return visti


def dividi_m2(P, k, peso, seme=1, epsilon=0.03):
    """KaHyPar sui pozzi: un iperarco per insieme di pozzi (operazioni con lo stesso insieme fuse, peso = quante)."""
    import kahypar
    archi = {}
    quanti = {}
    for msk in P.maschera.values():
        archi[msk] = archi.get(msk, 0) + 1
    n = len(P.pozzi)
    pesi_v = [0] * n
    for msk, c in archi.items():
        pin = _bit(msk)
        quanti[msk] = pin
        for s in pin:
            pesi_v[s] += (100 * c / len(pin)) if peso == "diviso" else c
    pesi_v = [100 + round(x) if peso == "diviso" else 1 + round(x) for x in pesi_v]
    multi = [(msk, c) for msk, c in archi.items() if len(quanti[msk]) > 1]
    indici, pin = [0], []
    for msk, _c in multi:
        pin.extend(quanti[msk])
        indici.append(len(pin))
    h = kahypar.Hypergraph(n, len(multi), indici, pin, k, [c for _m, c in multi], pesi_v)
    ctx = kahypar.Context()
    ctx.loadINIconfiguration(divisore.INI)
    ctx.setK(k)
    ctx.setEpsilon(epsilon)
    ctx.setSeed(seme)
    ctx.suppressOutput(True)
    t0 = time.time()
    kahypar.partition(h, ctx)
    return [h.blockID(s) for s in range(n)], kahypar.connectivityMinusOne(h), time.time() - t0, len(multi)


def _bit(msk):
    out, s = [], 0
    while msk:
        if msk & 1:
            out.append(s)
        msk >>= 1
        s += 1
    return out


class Schema:
    """Un'assegnazione dei pozzi ai pezzi e tutto quello che ne segue nel modello D."""

    def __init__(self, P, k, padrone):
        f = P.f
        self.P, self.k, self.padrone = P, k, padrone
        self.pozzi_p = [[s for s in range(len(P.pozzi)) if padrone[s] == p] for p in range(k)]
        maschera_p = [sum(1 << s for s in self.pozzi_p[p]) for p in range(k)]
        # (a) due modi
        self.ops = []
        for p in range(k):
            a = {i for i, msk in P.maschera.items() if msk & maschera_p[p]}
            b = P.cono_insiemi(self.pozzi_p[p])
            if a != b:
                raise Errore(f"(a) pezzo {p}: coni diversi nei due modi ({len(a)} contro {len(b)})")
            self.ops.append(sorted(a, key=P.pos.__getitem__))
        regs, ingressi = set(f.regs), {i for i, _n, _w in f.ingressi}
        self.regs_mie = [[x for t, x in (P.pozzi[s] for s in self.pozzi_p[p]) if t == "r"] for p in range(k)]
        self.mems_mie = [[x for t, x in (P.pozzi[s] for s in self.pozzi_p[p]) if t == "m"] for p in range(k)]
        self.mems = []
        self.regs_lette = []
        for p in range(k):
            ms, rs = set(self.mems_mie[p]), set()
            for i in self.ops[p]:
                nome, _w, args, _int = f.nodi[i]
                if nome == "memr":
                    ms.add(args[0])
                for a in (args[1:] if nome == "memr" else args):
                    if a in regs:
                        rs.add(a)
            for s in self.pozzi_p[p]:
                for x in P.radici[s]:
                    if x in regs:
                        rs.add(x)
            self.mems.append(ms)
            self.regs_lette.append(rs)
        # (b) chiusura statica
        for p in range(k):
            dentro = set(self.ops[p])
            for i in self.ops[p]:
                nome, _w, args, _int = f.nodi[i]
                if nome == "memr" and args[0] not in self.mems[p]:
                    raise Errore(f"(b) pezzo {p}: memr {i} su memoria non presente")
                for a in (args[1:] if nome == "memr" else args):
                    if not (a in dentro or a in regs or a in ingressi):
                        raise Errore(f"(b) pezzo {p}: argomento {a} di {i} non disponibile")
            for s in self.pozzi_p[p]:
                for x in P.radici[s]:
                    if not (x in dentro or x in regs or x in ingressi):
                        raise Errore(f"(b) pezzo {p}: radice {x} del pozzo {P.pozzi[s]} non disponibile")
        # numeri
        n_ops = len(f.nodi)
        self.somma_ops = sum(len(o) for o in self.ops)
        bit_m = {m: d["profondita"] * d["larghezza"] for m, d in f.mems.items()}
        self.bit_mem_tot = sum(bit_m.values())
        self.bit_mem_somma = sum(bit_m[m] for p in range(k) for m in self.mems[p])
        self.carico = [len(self.ops[p]) + len(self.regs_mie[p]) + len(self.mems[p]) for p in range(k)]
        self.carico_base = (n_ops + len(f.regs) + len(f.mems)) / k
        self.q = max(self.carico) / self.carico_base
        pad_reg = {x: padrone[s] for s, (t, x) in enumerate(P.pozzi) if t == "r"}
        pad_mem = {x: padrone[s] for s, (t, x) in enumerate(P.pozzi) if t == "m"}
        self.ricevi_reg = [sorted(r for r in self.regs_lette[p] if pad_reg[r] != p) for p in range(k)]
        self.ricevi_mem = [sorted(m for m in self.mems[p] if pad_mem[m] != p) for p in range(k)]
        L = f.larghezze
        self.bit_scambio = sum(f.regs[r]["larghezza"] for p in range(k) for r in self.ricevi_reg[p]) + \
            sum(L[x] for p in range(k) for m in self.ricevi_mem[p] for t in f.mems[m]["scritture"] for x in t)
        self.copiata = self.somma_ops / n_ops - 1
        self.copiata_vivi = self.somma_ops / P.vivi - 1

    def riga(self, nome):
        f = self.P.f
        return (f"{nome}: logica copiata {100 * self.copiata:.1f}% (sulle operazioni in almeno un cono "
                f"{100 * self.copiata_vivi:.1f}%); operazioni per pezzo {[len(o) for o in self.ops]}; carico per pezzo "
                f"{self.carico}; squilibrio q {self.q:.3f}; bit di memoria copiati "
                f"{100 * (self.bit_mem_somma / max(self.bit_mem_tot, 1) - 1):.1f}% ({self.bit_mem_somma} su "
                f"{self.bit_mem_tot}); bit scambiati per ciclo {self.bit_scambio} (registri ricevuti "
                f"{sum(len(r) for r in self.ricevi_reg)}, memorie copiate {sum(len(m) for m in self.ricevi_mem)})")


def prova_dinamica(f, nuovo_banco, S, cicli):
    """(c) ogni pezzo valuta solo le sue operazioni con le sue copie; un solo scambio al fronte."""
    ref = interprete.Interprete(f, "generato")
    banco = nuovo_banco()
    k = S.k
    R = [{r: ref.R[r] for r in S.regs_lette[p] | set(S.regs_mie[p])} for p in range(k)]
    M = [{m: list(ref.M[m]) for m in S.mems[p]} for p in range(k)]
    usc_p = {n: S.padrone[s] for s, (t, n) in enumerate(S.P.pozzi) if t == "u"}
    for c in range(cicli):
        ref.imposta(banco.ingressi(c))
        uscite = ref.valuta()
        banco.osserva(c, uscite)
        nuovi_r, terne = {}, {}
        for p in range(k):
            v = dict(ref.I)
            v.update(R[p])
            for i in S.ops[p]:
                nome, w, args, interi = f.nodi[i]
                if nome == "memr":
                    mem = M[p][args[0]]
                    ind = v[args[1]]
                    v[i] = mem[ind] if ind < len(mem) else 0
                else:
                    v[i] = OPS[nome][2](w, [f.larghezze[a] for a in args], [v[a] for a in args], interi)
            for r in S.regs_mie[p]:
                nuovi_r[r] = v[f.regs[r]["next"]]
            for m in S.mems_mie[p]:
                terne[m] = [(v[en], v[ind], v[dato]) for en, ind, dato in f.mems[m]["scritture"]]
            for n, (_n, x) in enumerate(f.uscite):
                if usc_p[n] == p and v[x] != uscite[f.uscite[n][0]]:
                    raise Errore(f"(c) ciclo {c}: uscita {f.uscite[n][0]} diversa nel pezzo {p}")
        ref.fronte()
        for p in range(k):
            for r in R[p]:
                R[p][r] = nuovi_r[r]
            for m in M[p]:
                for en, ind, dato in terne[m]:
                    if en and ind < len(M[p][m]):
                        M[p][m][ind] = dato
            for r in S.regs_mie[p]:
                if R[p][r] != ref.R[r]:
                    raise Errore(f"(c) ciclo {c}: registro {r} del pezzo {p} diverso dall'interprete")
            for m in M[p]:
                if M[p][m] != ref.M[m]:
                    raise Errore(f"(c) ciclo {c}: memoria {m} nel pezzo {p} diversa dall'interprete")
    return cicli


def main():
    a_p = argparse.ArgumentParser()
    a_p.add_argument("circuito", choices=["pico", "rocket"])
    a_p.add_argument("--fir")
    a_p.add_argument("--anno")
    a_p.add_argument("--etichetta", default="")
    a_p.add_argument("--k", type=int, default=8)
    a_p.add_argument("--cicli-prova", type=int, default=300)
    a_p.add_argument("--reset", type=int, default=20)
    a_p.add_argument("--lavoro", default="/tmp/copia_d")
    a_p.add_argument("--uscita", default=os.path.join(QUI, "risultati"))
    a = a_p.parse_args()
    if a.circuito == "rocket" and (not a.fir or not a.anno or not a.etichetta):
        a_p.error("rocket vuole --fir, --anno e --etichetta")
    st = subprocess.run(["git", "-C", QUI, "status", "--porcelain", "--", os.path.abspath(__file__), F1],
                        capture_output=True, text=True)
    if st.returncode != 0:
        a_p.error("git status non funziona: il programma va eseguito dentro il repo")
    sporco = st.stdout.strip()
    if sporco:
        a_p.error("copia_d.py o fase1 hanno modifiche non salvate in git\n" + sporco)
    commit = subprocess.run(["git", "-C", QUI, "rev-parse", "--short", "HEAD"], capture_output=True,
                            text=True).stdout.strip()
    os.makedirs(a.lavoro, exist_ok=True)
    t0 = time.time()
    f, nuovo_banco = circuito(a)
    P = Pozzi(f)
    k = a.k
    r = [f"# {a.circuito} {a.etichetta}: {len(f.nodi)} operazioni ({P.vivi} in almeno un cono), {len(f.regs)} "
         f"registri, {len(f.mems)} memorie, {len(f.uscite)} uscite; k={k}; codice {commit}; comando: "
         f"{' '.join(sys.argv)}"]
    # M1
    d = divisore.dividi(f, k)
    pad1 = []
    for t, x in P.pozzi:
        if t == "u":
            y = f.uscite[x][1]
            pad1.append(d.pezzo.get(y, 0))
        else:
            pad1.append(d.pezzo[x])
    S1 = Schema(P, k, pad1)
    r.append(S1.riga("M1 (padroni dalla divisione di oggi)"))
    schemi = {"M1": S1}
    for peso in ("diviso", "cono"):
        pad, km1, sec, n_archi = dividi_m2(P, k, peso)
        S2 = Schema(P, k, pad)
        if km1 != S2.somma_ops - P.vivi:
            raise Errore(f"(d) M2 {peso}: km1 {km1} diverso da somma ops(p) - vivi {S2.somma_ops - P.vivi}")
        r.append(S2.riga(f"M2 peso {peso}") + f"; km1 {km1} = controllo (d) ok; iperarchi {n_archi}; KaHyPar "
                 f"{sec:.1f} s")
        schemi[f"M2 {peso}"] = S2
    for S in schemi.values():
        if a.cicli_prova:
            prova_dinamica(f, nuovo_banco, S, a.cicli_prova)
    r.append(f"controlli: (a) coni uguali nei due modi, (b) chiusura statica, (c) {a.cicli_prova} cicli uguali "
             f"all'interprete (registri posseduti, memorie e uscite) per {len(schemi)} schemi, (d) km1: tutti ok")
    r.append(f"tempo {time.time() - t0:.0f} s; memoria massima "
             f"{resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1e6:.2f} GB (MISURATO)")
    testo = "\n".join(r) + "\n"
    print(testo)
    os.makedirs(a.uscita, exist_ok=True)
    nome = f"copia_d_{a.circuito}" + (f"_{a.etichetta}" if a.etichetta else "") + ".txt"
    with open(os.path.join(a.uscita, nome), "w") as fh:
        fh.write(testo)


if __name__ == "__main__":
    main()
