"""Quanto scambio fra FPGA nasconde la sovrapposizione di cicli consecutivi nel modello D (S3 Parte 0 e Parte 1).

Piano: docs/rtl-fpga/sovrapposizione/PIANO-misura.md (plan-eng-review e revisore: gstack/01-plan-eng-review.md).

Cosa si conta (unità: cicli del core a 475 MHz, interi; 1 µs = 475 cicli):
- Grafo G degli elementi di stato (registri e memorie del FNX-IR). Arco u -> v se u è letto nel cono di v (per una
  memoria v: nel cono delle sue terne di scrittura; una memr di u nel cono di v vale come lettura di u).
- d(u, v): numero massimo di istruzioni FNX-W (dopo legalizzazione e alberi bilanciati C5a, senza SET) su un cammino
  da u alla radice di v. Due modi: in avanti dalle sorgenti e all'indietro dai pozzi; devono coincidere.
- Peso w(u, v) = d(u, v) * 14 * m + L * [padrone(u) != padrone(v)], con m = 1, 2, 4 (sensibilità) e L lo scambio.
- RecMII = massimo sui cicli di G di (somma dei pesi) / (numero di archi). Due modi: Karp (esatto) e ricerca binaria
  con Bellman-Ford (precisione 0,01 µs). ResMII = C = (1000/47 µs) * q, con q misurato qui (Parte 0).
- P_min(L) = max(C, RecMII(L)); velocità = T_V / P_min con T_V = 1000/9,27 µs (Verilator su lr10, RIPORTATO da
  Parendi tab. 3, lab/rtl-fpga/dati/parendi_tab3.csv r. 24). È un limite basso del periodo (ottimista).

Uso: /home/claude/strumenti/venv/bin/python -I ricorrenze.py pico|rocket [--fir F --anno A --etichetta NOME]
     [--k 8] [--mosse 2000] [--uscita DIR]
"""
import argparse
import os
import resource
import subprocess
import sys
import time
from fractions import Fraction as Fr

import numpy as np

QUI = os.path.dirname(os.path.abspath(__file__))
ES = os.path.join(QUI, "..", "esecuzione-selettiva")
COMP = os.path.join(QUI, "..", "fase2", "compilatore")
sys.path[:0] = [ES, COMP]
import copia_d  # noqa: E402
import ribilancia_d  # noqa: E402
import legalizza  # noqa: E402
import bilancia  # noqa: E402

LAT = 14                     # latenza di ogni istruzione, cicli del core (contratti/isa.csv, ISA.md r. 41)
MHZ = 475                    # clock del core (Manticore)
L_US = (0, 2, 5, 10, 20, 38)
MULT = (1, 2, 4)
NEG = np.int64(-(1 << 60))


class Errore(SystemExit):
    pass


# ---------------------------------------------------------------------------------------------------------------
# Grafo degli elementi di stato
# ---------------------------------------------------------------------------------------------------------------

def stati(f):
    """Elementi di stato in ordine fisso: ("r", id) e ("m", id)."""
    return [("r", i) for i in f.regs] + [("m", m) for m in f.mems]


def archi_ir(P, idx):
    """Archi u -> v dai coni chiusi del FNX-IR (copia_d.Pozzi). idx: (tipo, id) -> indice in stati()."""
    f = P.f
    poz = [idx.get(p) for p in P.pozzi]           # None per le uscite: non sono stato
    archi = set()
    for i, msk in P.maschera.items():
        nome, _w, args, _int = f.nodi[i]
        srcs = [idx[("r", a)] for a in (args[1:] if nome == "memr" else args) if a in f.regs]
        if nome == "memr":
            srcs.append(idx[("m", args[0])])
        if not srcs:
            continue
        s = 0
        while msk:
            if msk & 1 and poz[s] is not None:
                for u in srcs:
                    archi.add((u, poz[s]))
            msk >>= 1
            s += 1
    for s, rad in enumerate(P.radici):            # radice che è direttamente un registro (next = u)
        if poz[s] is None:
            continue
        for x in rad:
            if x in f.regs:
                archi.add((idx[("r", x)], poz[s]))
    return archi


def fnx_w(f):
    """Il programma FNX-W come lo compila la fase 2: legalizzazione e alberi bilanciati (C5a), senza LUT."""
    W = legalizza.legalizza(f)
    W, _b = bilancia.bilancia(W)
    return W


def _sorgenti_pozzi(W, idx):
    """Parole di stato (sorgenti a profondità 0), LLD (sorgente della memoria, contano 1), next e LST (pozzi)."""
    parola_src = {}
    for r, d in W.stato.items():
        for x in d["parole"]:
            parola_src[x] = idx[("r", r)]
    next_di = {}
    for r, d in W.stato.items():
        for x in d["next"]:
            next_di.setdefault(x, []).append(idx[("r", r)])
    return parola_src, next_di


def cammini_avanti(W, idx):
    """d[u, v] in avanti: per ogni valore, vettore (int16) della profondità massima da ogni sorgente."""
    S = len(idx)
    parola_src, next_di = _sorgenti_pozzi(W, idx)
    neg = np.int16(-30000)
    vuoto = np.full(S, neg, dtype=np.int16)
    dist = {}
    for x, s in parola_src.items():
        v = vuoto.copy()
        v[s] = 0
        dist[x] = v
    D = np.full((S, S), -1, dtype=np.int32)
    for d in W.istr:
        args = [d[c] for c in legalizza.CAMPI_REG if c in d]
        acc = vuoto.copy()
        for a in args:
            if a in dist:
                np.maximum(acc, dist[a], out=acc)
        if d["nome"] == "SET":
            out = acc
        else:
            out = np.where(acc > neg, acc + 1, neg).astype(np.int16)
            if d["nome"] == "LLD":
                out[idx[("m", d["mem"])]] = max(out[idx[("m", d["mem"])]], 1)
        if d["nome"] == "LST":
            v = idx[("m", d["mem"])]
            col = np.where(out > neg, out, -1)
            D[:, v] = np.maximum(D[:, v], col)
        if d["rd"] is not None:
            dist[d["rd"]] = out
    for x, vs in next_di.items():
        if x in dist:
            col = np.where(dist[x] > neg, dist[x], -1)
            for v in vs:
                D[:, v] = np.maximum(D[:, v], col)
    if int(D.max()) > 30000 - 2:
        raise Errore("profondità oltre int16")
    return D


def cammini_indietro(W, idx):
    """d[u, v] all'indietro: per ogni valore, vettore della profondità massima verso ogni pozzo (secondo modo)."""
    S = len(idx)
    parola_src, next_di = _sorgenti_pozzi(W, idx)
    neg = np.int16(-30000)
    vuoto = np.full(S, neg, dtype=np.int16)
    back = {}

    def alza(x, vett):
        if x in back:
            np.maximum(back[x], vett, out=back[x])
        else:
            back[x] = vett.copy()
    for x, vs in next_di.items():
        v = vuoto.copy()
        v[vs] = 0
        alza(x, v)
    D = np.full((S, S), -1, dtype=np.int32)
    for d in reversed(W.istr):
        args = [d[c] for c in legalizza.CAMPI_REG if c in d]
        b = back.get(d["rd"], vuoto) if d["rd"] is not None else vuoto.copy()
        if d["nome"] == "LST":
            b = b.copy()
            b[idx[("m", d["mem"])]] = max(b[idx[("m", d["mem"])]], 0)
        if d["nome"] == "SET":
            pass_b = b
        else:
            pass_b = np.where(b > neg, b + 1, neg).astype(np.int16)
        if d["nome"] == "LLD":
            u = idx[("m", d["mem"])]
            D[u, :] = np.maximum(D[u, :], np.where(pass_b > neg, pass_b, -1))
        for a in args:
            alza(a, pass_b)
    for x, s in parola_src.items():
        if x in back:
            D[s, :] = np.maximum(D[s, :], np.where(back[x] > neg, back[x], -1))
    return D


# ---------------------------------------------------------------------------------------------------------------
# Componenti fortemente connesse, Karp, Bellman-Ford
# ---------------------------------------------------------------------------------------------------------------

def componenti(n, U, V):
    """Tarjan iterativo. Restituisce la lista delle componenti con almeno un arco interno (anelli compresi)."""
    adj = [[] for _ in range(n)]
    for u, v in zip(U.tolist(), V.tolist()):
        adj[u].append(v)
    indice, basso, sulla, pila, comp = [-1] * n, [0] * n, [False] * n, [], []
    cont = 0
    for r in range(n):
        if indice[r] >= 0:
            continue
        lavoro = [(r, 0)]
        while lavoro:
            x, i = lavoro.pop()
            if i == 0:
                indice[x] = basso[x] = cont
                cont += 1
                pila.append(x)
                sulla[x] = True
            fatto = True
            while i < len(adj[x]):
                y = adj[x][i]
                i += 1
                if indice[y] < 0:
                    lavoro.append((x, i))
                    lavoro.append((y, 0))
                    fatto = False
                    break
                if sulla[y]:
                    basso[x] = min(basso[x], indice[y])
            if not fatto:
                continue
            if basso[x] == indice[x]:
                c = []
                while True:
                    y = pila.pop()
                    sulla[y] = False
                    c.append(y)
                    if y == x:
                        break
                comp.append(c)
            if lavoro:
                p = lavoro[-1][0]
                basso[p] = min(basso[p], basso[x])
    anelli = set(u for u, v in zip(U.tolist(), V.tolist()) if u == v)
    return [c for c in comp if len(c) > 1 or c[0] in anelli]


def _sottografo(c, U, V, Wt):
    pos = {x: i for i, x in enumerate(c)}
    m = np.array([u in pos and v in pos for u, v in zip(U.tolist(), V.tolist())], dtype=bool)
    u = np.array([pos[x] for x in U[m].tolist()], dtype=np.int64)
    v = np.array([pos[x] for x in V[m].tolist()], dtype=np.int64)
    return u, v, Wt[m].astype(np.int64)


def karp(n, u, v, w):
    """Media massima dei cicli (esatta, Fraction) di un grafo fortemente connesso con n nodi."""
    ordine = np.argsort(v, kind="stable")
    u, v, w = u[ordine], v[ordine], w[ordine]
    inizi = np.flatnonzero(np.r_[True, v[1:] != v[:-1]])
    nodi = v[inizi]
    if len(nodi) != n:
        raise Errore("componente con un nodo senza archi entranti")
    F = np.full((n + 1, n), NEG, dtype=np.int64)
    F[0, 0] = 0
    for k in range(1, n + 1):
        prev = F[k - 1][u]
        cand = np.where(prev > NEG, prev + w, NEG)
        F[k, nodi] = np.maximum.reduceat(cand, inizi)
    migliore = None
    for x in range(n):
        if F[n, x] <= NEG:
            continue
        ks = np.flatnonzero(F[:n, x] > NEG)
        rapp = (F[n, x] - F[ks, x]) / (n - ks)
        j = ks[int(np.argmin(rapp))]
        val = Fr(int(F[n, x] - F[j, x]), int(n - j))
        if migliore is None or val > migliore:
            migliore = val
    return migliore


def ciclo_positivo(n, u, v, w, P):
    """Bellman-Ford sul massimo: esiste un ciclo con somma di (w - P) > 0? P Fraction. Pesi scalati a interi."""
    a, b = P.numerator, P.denominator
    ordine = np.argsort(v, kind="stable")
    u, v, ww = u[ordine], v[ordine], w[ordine] * b - a
    inizi = np.flatnonzero(np.r_[True, v[1:] != v[:-1]])
    nodi = v[inizi]
    dist = np.zeros(n, dtype=np.int64)
    for _ in range(n):
        nuovo = dist.copy()
        nuovo[nodi] = np.maximum(nuovo[nodi], np.maximum.reduceat(dist[u] + ww, inizi))
        if np.array_equal(nuovo, dist):
            return False
        dist = nuovo
    return True


def binaria(n, u, v, w, passo=Fr(MHZ, 100)):
    """RecMII per ricerca binaria su P con Bellman-Ford, precisione `passo` cicli (0,01 µs). Restituisce (lo, hi)."""
    lo, hi = Fr(int(w.min())), Fr(int(w.max()))
    if ciclo_positivo(n, u, v, w, hi) or not ciclo_positivo(n, u, v, w, lo - 1):
        raise Errore("ricerca binaria: estremi non validi")
    lo = lo - 1
    while hi - lo > passo:
        mid = (lo + hi) / 2
        if ciclo_positivo(n, u, v, w, mid):
            lo = mid
        else:
            hi = mid
    return lo, hi


def recmii(comp, U, V, Wt, modo="karp"):
    best = None
    for c in comp:
        u, v, w = _sottografo(c, U, V, Wt)
        if modo == "karp":
            r = karp(len(c), u, v, w)
        else:
            lo, hi = binaria(len(c), u, v, w)
            r = (lo, hi)
        if best is None or (r > best if modo == "karp" else r[1] > best[1]):
            best = r
    return best


def tutti_i_cicli(n, archi):
    """Enumerazione dei cicli semplici (partenza = nodo più piccolo); restituisce la media massima, o None se troppi."""
    adj = [[] for _ in range(n)]
    for (x, y), w in archi.items():
        adj[x].append((y, w))
    migliore, contati = None, 0
    for s in range(n):
        pila = [(s, 0, 0, [s])]
        while pila:
            x, peso, lung, cam = pila.pop()
            for y, w in adj[x]:
                if y == s:
                    val = Fr(peso + w, lung + 1)
                    contati += 1
                    if contati > 2_000_000:
                        return None
                    if migliore is None or val > migliore:
                        migliore = val
                elif y > s and y not in cam:
                    pila.append((y, peso + w, lung + 1, cam + [y]))
    return migliore


# ---------------------------------------------------------------------------------------------------------------
# Programma
# ---------------------------------------------------------------------------------------------------------------

def pesi(D, U, V, cross, m, L_cicli):
    return D[U, V].astype(np.int64) * LAT * m + L_cicli * cross


def prova_piccola(D, U, V, cross, comp, righe):
    """Sottografo di al massimo 12 nodi della componente più grande: Karp = binaria = enumerazione."""
    c = max(comp, key=len)
    pos = set(c)
    adj = {}
    for x, y in zip(U.tolist(), V.tolist()):
        if x in pos and y in pos:
            adj.setdefault(x, []).append(y)
    for quanti in range(12, 3, -1):
        scelti, coda = [c[0]], [c[0]]
        while coda and len(scelti) < quanti:
            x = coda.pop(0)
            for y in adj.get(x, []):
                if y not in scelti and len(scelti) < quanti:
                    scelti.append(y)
                    coda.append(y)
        sel = np.array([x in scelti and y in scelti for x, y in zip(U.tolist(), V.tolist())], dtype=bool)
        u0, v0, cr0 = U[sel], V[sel], cross[sel]
        w0 = pesi(D, u0, v0, cr0, 1, 10 * MHZ)
        sub = componenti(len(idx_loc := {x: i for i, x in enumerate(scelti)}),
                         np.array([idx_loc[x] for x in u0.tolist()]), np.array([idx_loc[x] for x in v0.tolist()]))
        if not sub:
            continue
        uu = np.array([idx_loc[x] for x in u0.tolist()], dtype=np.int64)
        vv = np.array([idx_loc[x] for x in v0.tolist()], dtype=np.int64)
        archi = {(a, b): int(w) for a, b, w in zip(uu.tolist(), vv.tolist(), w0.tolist())}
        tutti = tutti_i_cicli(len(scelti), archi)
        if tutti is None:
            continue
        k = recmii(sub, uu, vv, w0.astype(np.int64))
        lo, hi = recmii(sub, uu, vv, w0.astype(np.int64), "binaria")
        if k != tutti or not (lo <= k <= hi):
            raise Errore(f"prova piccola ({len(scelti)} nodi): Karp {k}, enumerazione {tutti}, binaria [{lo}, {hi}]")
        righe.append(f"prova piccola: {len(scelti)} nodi, {len(archi)} archi, L = 10 µs: Karp = enumerazione = "
                     f"{float(k) / MHZ:.4f} µs, binaria [{float(lo) / MHZ:.4f}, {float(hi) / MHZ:.4f}]: ok")
        return
    raise Errore("prova piccola: nessun sottografo enumerabile")


def main():
    a_p = argparse.ArgumentParser()
    a_p.add_argument("circuito", choices=["pico", "rocket"])
    a_p.add_argument("--fir")
    a_p.add_argument("--anno")
    a_p.add_argument("--etichetta", default="")
    a_p.add_argument("--k", type=int, default=8)
    a_p.add_argument("--mosse", type=int, default=2000)
    a_p.add_argument("--reset", type=int, default=20)
    a_p.add_argument("--lavoro", default="/tmp/ricorrenze")
    a_p.add_argument("--uscita", default=os.path.join(QUI, "risultati"))
    a = a_p.parse_args()
    if a.circuito == "rocket" and (not a.fir or not a.anno or not a.etichetta):
        a_p.error("rocket vuole --fir, --anno e --etichetta")
    st = subprocess.run(["git", "-C", QUI, "status", "--porcelain", "--", QUI, ES, COMP, copia_d.F1],
                        capture_output=True, text=True)
    if st.returncode != 0 or st.stdout.strip():
        a_p.error("modifiche non salvate in git (o git non funziona):\n" + st.stdout)
    commit = subprocess.run(["git", "-C", QUI, "rev-parse", "--short", "HEAD"], capture_output=True,
                            text=True).stdout.strip()
    os.makedirs(a.lavoro, exist_ok=True)
    t0 = time.time()
    righe = [f"# {a.circuito} {a.etichetta}: k={a.k}; codice {commit}; comando: {' '.join(sys.argv)}"]

    # Parte 0: D ribilanciato come in ribilancia_d.py
    f, _banco = copia_d.circuito(a)
    P = copia_d.Pozzi(f)
    pad, _km1, _sec, _n = copia_d.dividi_m2(P, a.k, "diviso")
    B = ribilancia_d.Bilancia(P, a.k, pad)
    mosse, gruppo = ribilancia_d.ribilancia(B, a.mosse)
    S = copia_d.Schema(P, a.k, B.pad)
    tot = sum(S.carico)
    base = len(f.nodi) + len(f.regs) + len(f.mems)
    copia, squil = Fr(tot, base), Fr(max(S.carico) * a.k, tot)
    q = Fr(max(S.carico) * a.k, base)
    righe.append(f"Parte 0: {S.riga('D ribilanciato')}")
    righe.append(f"Parte 0: mosse {mosse} (di gruppo {gruppo}); carichi {S.carico}; q = {float(q):.4f} = copia "
                 f"{float(copia):.4f} x squilibrio {float(squil):.4f} (MISURATO)")

    # Grafo
    elem = stati(f)
    idx = {e: i for i, e in enumerate(elem)}
    padrone = np.array([B.pad[P.pozzi.index(e)] for e in elem], dtype=np.int64)
    E_ir = archi_ir(P, idx)
    W = fnx_w(f)
    D = cammini_avanti(W, idx)
    D2 = cammini_indietro(W, idx)
    if not np.array_equal(D, D2):
        diff = np.argwhere(D != D2)[:5].tolist()
        raise Errore(f"d in avanti e all'indietro diversi, per esempio {diff}")
    E_w = set(map(tuple, np.argwhere(D >= 0).tolist()))
    if E_w != E_ir:
        raise Errore(f"archi diversi: solo FNX-IR {len(E_ir - E_w)}, solo FNX-W {len(E_w - E_ir)}; esempi "
                     f"{sorted(E_ir - E_w)[:3]} {sorted(E_w - E_ir)[:3]}")
    UV = np.array(sorted(E_w), dtype=np.int64)
    U, V = UV[:, 0], UV[:, 1]
    cross = (padrone[U] != padrone[V]).astype(np.int64)
    comp = componenti(len(elem), U, V)
    dmax = int(D[U, V].max())
    righe.append(f"grafo: {len(elem)} elementi di stato ({len(f.regs)} registri, {len(f.mems)} memorie), {len(U)} "
                 f"archi (uguali dal FNX-IR e dal FNX-W), {int(cross.sum())} attraversano FPGA; {len(comp)} "
                 f"componenti con cicli, la più grande {max(map(len, comp))} nodi; FNX-W {len(W.istr)} istruzioni; "
                 f"d massimo {dmax} istruzioni = {dmax * LAT / MHZ:.3f} µs; d uguale in avanti e all'indietro "
                 f"(MISURATO)")
    prova_piccola(D, U, V, cross, comp, righe)

    # Parte 1
    C = Fr(1000, 47) * q * MHZ                      # cicli del core
    TV = Fr(100000, 927) * MHZ
    righe.append(f"C = ResMII = {float(C / MHZ):.2f} µs (1000/47 µs x q, STIMATO); T_V = {float(TV / MHZ):.2f} µs")
    righe.append("| δ | L (µs) | RecMII Karp (µs) | RecMII binaria (µs) | P_min (µs) | C + L (µs) | in coda | "
                 "sovrapposto | scambio nascosto |")
    righe.append("|---|---|---|---|---|---|---|---|---|")
    for m in MULT:
        for L in L_US:
            w = pesi(D, U, V, cross, m, L * MHZ)
            k = recmii(comp, U, V, w)
            lo, hi = recmii(comp, U, V, w, "binaria")
            if not (lo <= k <= hi):
                raise Errore(f"Karp {k} fuori dall'intervallo della binaria [{lo}, {hi}] (m={m}, L={L})")
            pm = max(C, k)
            coda = C + L * MHZ
            nascosto = "tutto" if L == 0 or pm == C else f"{float((coda - pm) / (L * MHZ)):.0%}"
            righe.append(f"| {m} x 29,47 ns | {L} | {float(k / MHZ):.3f} | [{float(lo / MHZ):.3f}, "
                         f"{float(hi / MHZ):.3f}] | {float(pm / MHZ):.2f} | {float(coda / MHZ):.2f} | "
                         f"{float(TV / coda):.2f}x | {float(TV / pm):.2f}x | {nascosto} |")
    # soglie
    def rec(m_num, m_den, Lc):
        w = D[U, V].astype(np.int64) * LAT * m_num + Lc * m_den * cross
        return recmii(comp, U, V, w) / m_den
    lo_m, hi_m = 1, 4096                             # m = p / 16
    if rec(lo_m, 16, 10 * MHZ) > C:
        righe.append("soglia δ: anche con δ / 16 lo scambio da 10 µs non si nasconde tutto")
    else:
        while hi_m - lo_m > 1:
            mid = (lo_m + hi_m) // 2
            lo_m, hi_m = (mid, hi_m) if rec(mid, 16, 10 * MHZ) <= C else (lo_m, mid)
        righe.append(f"soglia δ: con L = 10 µs lo scambio si nasconde tutto finché δ <= {lo_m / 16:.4g} x 29,47 ns "
                     f"(passo 1/16)")
    lo_L, hi_L = 0, 200 * MHZ
    while hi_L - lo_L > 1:
        mid = (lo_L + hi_L) // 2
        lo_L, hi_L = (mid, hi_L) if rec(1, 1, mid) <= C else (lo_L, mid)
    righe.append(f"soglia L: con δ = 29,47 ns lo scambio si nasconde tutto finché L <= {lo_L / MHZ:.2f} µs")
    # guasto: senza attraversamenti il risultato a L = 38 deve cambiare (la misura dipende dai padroni)
    w0 = pesi(D, U, V, cross * 0, 1, 38 * MHZ)
    w1 = pesi(D, U, V, cross, 1, 38 * MHZ)
    k0, k1 = recmii(comp, U, V, w0), recmii(comp, U, V, w1)
    if k0 == k1:
        raise Errore("guasto: togliere gli attraversamenti non cambia RecMII a L = 38 µs")
    righe.append(f"guasto: senza attraversamenti RecMII(38) = {float(k0 / MHZ):.3f} µs contro {float(k1 / MHZ):.3f}: "
                 f"preso")
    righe.append(f"tempo {time.time() - t0:.0f} s; memoria massima "
                 f"{resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1e6:.2f} GB (MISURATO)")
    testo = "\n".join(righe) + "\n"
    print(testo)
    os.makedirs(a.uscita, exist_ok=True)
    with open(os.path.join(a.uscita, f"ricorrenze_{a.circuito}_{a.etichetta or 'k' + str(a.k)}.txt"), "w") as fh:
        fh.write(testo)


if __name__ == "__main__":
    main()
