"""Ribilancia l'alternativa D sul carico vero (piano: docs/rtl-fpga/esecuzione-selettiva/PIANO-ribilancia-D.md).

Parte dai padroni di M2 con peso diviso (copia_d.dividi_m2) e fa una ricerca locale golosa: sposta un pozzo (o un
gruppo di pozzi che condividono il cono) dal pezzo più carico al pezzo che rende più basso il nuovo massimo. Carico e
squilibrio q come in copia_d.Schema. Controlli (una violazione ferma il programma): carichi di p e t ricalcolati da
zero dopo ogni mossa; vettore finale dei carichi uguale a copia_d.Schema (che rifà i controlli a e b); prova dinamica
di copia_d (300 cicli); prova delle memorie (ogni pozzo di memoria spostato su un altro pezzo, carichi previsti uguali
a quelli ricalcolati da zero).

Uso: /home/claude/strumenti/venv/bin/python -I ribilancia_d.py rocket --fir F --anno A --etichetta NOME
     [--k 8] [--mosse 2000] [--cicli-prova 300] [--uscita DIR]
"""
import argparse
import os
import resource
import subprocess
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import copia_d  # noqa: E402


class Errore(SystemExit):
    pass


class Bilancia:
    def __init__(self, P, k, padrone):
        f = P.f
        self.P, self.k, self.pad = P, k, list(padrone)
        n = len(P.pozzi)
        self.cono = [[] for _ in range(n)]
        for op, msk in P.maschera.items():
            for s in copia_d._bit(msk):
                self.cono[s].append(op)
        self.cono_set = [set(c) for c in self.cono]
        self.mem_di = {i: nd[2][0] for i, nd in f.nodi.items() if nd[0] == "memr"}
        self.tipo = [t for t, _x in P.pozzi]
        self.mem_pozzo = {s: x for s, (t, x) in enumerate(P.pozzi) if t == "m"}
        self.cnt = [dict() for _ in range(k)]
        self.memr = [dict() for _ in range(k)]
        self.nreg = [0] * k
        self.mie = [set() for _ in range(k)]
        for s in range(n):
            self._aggiungi(s, self.pad[s])
        self.base = (len(f.nodi) + len(f.regs) + len(f.mems)) / k

    def _aggiungi(self, s, p):
        c, mr = self.cnt[p], self.memr[p]
        for op in self.cono[s]:
            v = c.get(op, 0)
            if v == 0 and op in self.mem_di:
                m = self.mem_di[op]
                mr[m] = mr.get(m, 0) + 1
            c[op] = v + 1
        if self.tipo[s] == "r":
            self.nreg[p] += 1
        elif self.tipo[s] == "m":
            self.mie[p].add(self.mem_pozzo[s])

    def _togli(self, s, p):
        c, mr = self.cnt[p], self.memr[p]
        for op in self.cono[s]:
            v = c[op] - 1
            if v == 0:
                del c[op]
                if op in self.mem_di:
                    m = self.mem_di[op]
                    mr[m] -= 1
                    if mr[m] == 0:
                        del mr[m]
            else:
                c[op] = v
        if self.tipo[s] == "r":
            self.nreg[p] -= 1
        elif self.tipo[s] == "m":
            self.mie[p].discard(self.mem_pozzo[s])

    def carico(self, p):
        return len(self.cnt[p]) + self.nreg[p] + len(self.mie[p] | set(self.memr[p]))

    def carico_da_zero(self, p):
        """Ricalcolo indipendente dai contatori: unione dei coni dei pozzi di p."""
        ops, regs, mems = set(), 0, set()
        for s in range(len(self.pad)):
            if self.pad[s] != p:
                continue
            ops |= self.cono_set[s]
            if self.tipo[s] == "r":
                regs += 1
            elif self.tipo[s] == "m":
                mems.add(self.mem_pozzo[s])
        mems |= {self.mem_di[op] for op in ops if op in self.mem_di}
        return len(ops) + regs + len(mems)

    def prevedi(self, G, p, t):
        """Carichi di p e t dopo lo spostamento del gruppo G da p a t, senza cambiare lo stato."""
        gc = {}
        for s in G:
            for op in self.cono[s]:
                gc[op] = gc.get(op, 0) + 1
        cp, ct = self.cnt[p], self.cnt[t]
        lascia = [op for op, v in gc.items() if cp[op] == v]
        entra = [op for op in gc if op not in ct]
        nreg_g = sum(1 for s in G if self.tipo[s] == "r")
        mem_g = {self.mem_pozzo[s] for s in G if self.tipo[s] == "m"}
        mr_p = dict(self.memr[p])
        for op in lascia:
            if op in self.mem_di:
                m = self.mem_di[op]
                mr_p[m] -= 1
                if mr_p[m] == 0:
                    del mr_p[m]
        mem_p = (self.mie[p] - mem_g) | set(mr_p)
        mr_t = set(self.memr[t]) | {self.mem_di[op] for op in entra if op in self.mem_di}
        mem_t = self.mie[t] | mem_g | mr_t
        lp = len(cp) - len(lascia) + self.nreg[p] - nreg_g + len(mem_p)
        lt = len(ct) + len(entra) + self.nreg[t] + nreg_g + len(mem_t)
        return lp, lt

    def sposta(self, G, p, t):
        for s in G:
            self._togli(s, p)
            self.pad[s] = t
            self._aggiungi(s, t)

    def gruppi(self, p, singoli):
        mie = [s for s in range(len(self.pad)) if self.pad[s] == p]
        if singoli:
            return [[s] for s in mie]
        out = []
        for s in mie:
            c = self.cono_set[s]
            if not c:
                continue
            G = [x for x in mie if x == s or len(c & self.cono_set[x]) * 2 >= len(c)]
            if len(G) > 1:
                out.append(G)
        return out

    def passo(self, singoli):
        carichi = [self.carico(p) for p in range(self.k)]
        p = max(range(self.k), key=carichi.__getitem__)
        migliore = None
        for G in self.gruppi(p, singoli):
            for t in range(self.k):
                if t == p:
                    continue
                lp, lt = self.prevedi(G, p, t)
                chiave = (max(lp, lt), lp + lt)
                if max(lp, lt) < carichi[p] and (migliore is None or chiave < migliore[0]):
                    migliore = (chiave, G, t, lp, lt)
        if migliore is None:
            return None
        _c, G, t, lp, lt = migliore
        self.sposta(G, p, t)
        for x, atteso in ((p, lp), (t, lt)):
            if self.carico(x) != atteso or self.carico_da_zero(x) != atteso:
                raise Errore(f"mossa {G} da {p} a {t}: carico di {x} previsto {atteso}, contatori {self.carico(x)}, "
                             f"da zero {self.carico_da_zero(x)}")
        return p, t, len(G)


def prova_memorie(B):
    """Ogni pozzo di memoria spostato sul pezzo dopo: carichi previsti uguali al ricalcolo da zero; poi si torna."""
    n = 0
    for s, m in B.mem_pozzo.items():
        p = B.pad[s]
        t = (p + 1) % B.k
        lp, lt = B.prevedi([s], p, t)
        B.sposta([s], p, t)
        if (B.carico_da_zero(p), B.carico_da_zero(t)) != (lp, lt) or (B.carico(p), B.carico(t)) != (lp, lt):
            raise Errore(f"prova memorie: memoria {m} da {p} a {t}, previsto {(lp, lt)}, da zero "
                         f"{(B.carico_da_zero(p), B.carico_da_zero(t))}")
        B.sposta([s], t, p)
        n += 1
    return n


def prova_gruppi(B, quanti=200, seme=1):
    """Previsione delle mosse di gruppo contro il ricalcolo da zero (review: le mosse di gruppo non erano mai provate).
    Gruppi veri di gruppi() sul pezzo più carico più gruppi a caso; ogni mossa si fa davvero e poi si annulla."""
    import random
    rnd = random.Random(seme)
    carichi = [B.carico(p) for p in range(B.k)]
    p = max(range(B.k), key=carichi.__getitem__)
    mie = [s for s in range(len(B.pad)) if B.pad[s] == p]
    casi = B.gruppi(p, singoli=False)[:quanti // 2]
    while len(casi) < quanti and mie:
        casi.append(rnd.sample(mie, min(len(mie), rnd.randint(1, 30))))
    for G in casi:
        t = rnd.choice([x for x in range(B.k) if x != p])
        lp, lt = B.prevedi(G, p, t)
        B.sposta(G, p, t)
        vero = (B.carico_da_zero(p), B.carico_da_zero(t))
        B.sposta(G, t, p)
        if vero != (lp, lt):
            raise Errore(f"prova gruppi: gruppo di {len(G)} pozzi da {p} a {t}, previsto {(lp, lt)}, da zero {vero}")
    return len(casi)


def ribilancia(B, massimo):
    """La ricerca locale: mosse singole, poi di gruppo, finché una mossa migliora (al più `massimo`). Cambia B.pad."""
    mosse = gruppo = 0
    while mosse < massimo:
        r = B.passo(singoli=True)
        if r is None:
            r = B.passo(singoli=False)
            if r is None:
                break
            gruppo += 1
        mosse += 1
    return mosse, gruppo


def main():
    a_p = argparse.ArgumentParser()
    a_p.add_argument("circuito", choices=["pico", "rocket"])
    a_p.add_argument("--fir")
    a_p.add_argument("--anno")
    a_p.add_argument("--etichetta", default="")
    a_p.add_argument("--k", type=int, default=8)
    a_p.add_argument("--mosse", type=int, default=2000)
    a_p.add_argument("--cicli-prova", type=int, default=300)
    a_p.add_argument("--reset", type=int, default=20)
    a_p.add_argument("--lavoro", default="/tmp/ribilancia_d")
    a_p.add_argument("--uscita", default=os.path.join(QUI, "risultati"))
    a = a_p.parse_args()
    if a.circuito == "rocket" and (not a.fir or not a.anno or not a.etichetta):
        a_p.error("rocket vuole --fir, --anno e --etichetta")
    st = subprocess.run(["git", "-C", QUI, "status", "--porcelain", "--", QUI + "/ribilancia_d.py",
                         QUI + "/copia_d.py", copia_d.F1], capture_output=True, text=True)
    if st.returncode != 0:
        a_p.error("git status non funziona: il programma va eseguito dentro il repo")
    if st.stdout.strip():
        a_p.error("ribilancia_d.py, copia_d.py o fase1 hanno modifiche non salvate in git\n" + st.stdout)
    commit = subprocess.run(["git", "-C", QUI, "rev-parse", "--short", "HEAD"], capture_output=True,
                            text=True).stdout.strip()
    os.makedirs(a.lavoro, exist_ok=True)
    t0 = time.time()
    f, nuovo_banco = copia_d.circuito(a)
    P = copia_d.Pozzi(f)
    pad, _km1, _sec, _n = copia_d.dividi_m2(P, a.k, "diviso")
    S0 = copia_d.Schema(P, a.k, pad)
    B = Bilancia(P, a.k, pad)
    if [B.carico(p) for p in range(a.k)] != S0.carico:
        raise Errore(f"carichi iniziali diversi: contatori {[B.carico(p) for p in range(a.k)]}, Schema {S0.carico}")
    n_mem = prova_memorie(B)
    n_gruppi = prova_gruppi(B)
    if B.pad != pad:
        raise Errore("le prove delle memorie e dei gruppi non hanno rimesso i padroni come prima")
    t1 = time.time()
    mosse, gruppo = ribilancia(B, a.mosse)
    sec_mosse = time.time() - t1
    S1 = copia_d.Schema(P, a.k, B.pad)
    finali = [B.carico(p) for p in range(a.k)]
    if finali != S1.carico:
        raise Errore(f"carichi finali diversi: contatori {finali}, Schema {S1.carico}")
    if a.cicli_prova:
        copia_d.prova_dinamica(f, nuovo_banco, S1, a.cicli_prova)
    r = [f"# {a.circuito} {a.etichetta}: k={a.k}; codice {commit}; comando: {' '.join(sys.argv)}",
         S0.riga("prima (M2 peso diviso)"),
         S1.riga("dopo il ribilanciamento"),
         f"mosse {mosse} (di gruppo {gruppo}), {sec_mosse:.1f} s; q da {S0.q:.4f} a {S1.q:.4f}; carico massimo "
         f"{max(S1.carico)}, carico senza copie / k {S1.carico_base:.3f}",
         f"controlli: carichi di p e t ricalcolati da zero a ogni mossa; vettore dei carichi uguale a Schema prima e "
         f"dopo (con i controlli a e b); prova memorie su {n_mem} pozzi di memoria; prova gruppi su {n_gruppi} "
         f"mosse di gruppo; " + (f"prova dinamica {a.cicli_prova} cicli" if a.cicli_prova else "prova dinamica NON FATTA") +
         ": tutti ok",
         f"nota: il ribilanciamento cambia anche la logica copiata (da {100 * S0.copiata:.1f}% a {100 * S1.copiata:.1f}%) e "
         f"i bit scambiati per ciclo (da {S0.bit_scambio} a {S1.bit_scambio}, {100 * (S1.bit_scambio / S0.bit_scambio - 1):+.0f}%); "
         f"conti_velocita.py dà allo scambio lo stesso tempo qualunque sia la sua dimensione",
         f"tempo {time.time() - t0:.0f} s; memoria massima "
         f"{resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1e6:.2f} GB (MISURATO)"]
    testo = "\n".join(r) + "\n"
    print(testo)
    os.makedirs(a.uscita, exist_ok=True)
    with open(os.path.join(a.uscita, f"ribilancia_d_{a.circuito}_{a.etichetta}.txt"), "w") as fh:
        fh.write(testo)


if __name__ == "__main__":
    main()
