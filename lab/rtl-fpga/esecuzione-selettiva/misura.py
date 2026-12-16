"""Misura dell'esecuzione selettiva (piano: docs/rtl-fpga/esecuzione-selettiva/PIANO-misura.md, revisore giro 1).

Per ogni k (pezzi del divisore della fase 1) e per ogni ciclo dopo il reset:
- metodo 1 (coni di stato): il pezzo p è quieto se nessun elemento di stato (ingresso, registro, memoria) nel suo cono
  combinatorio è cambiato rispetto al ciclo prima;
- metodo 2b (criterio di Lotus a un livello, solo nella finestra): p è quieto se tutti i valori che entrano in p
  (argomenti prodotti fuori da p, registri, risultati delle memr del pezzo, next e memw calcolati fuori) sono uguali al
  ciclo prima;
- controlli (0 violazioni ammesse): quieto(1) => quieto(2b); quieto(1) o quieto(2b) => operazioni, next e memw del
  pezzo uguali al ciclo prima;
- 2c: operazioni con tutti gli argomenti uguali al ciclo prima (memr: indirizzo uguale e memoria non cambiata).
Guadagno (correzione CRITICO del revisore): sum_cicli max_p peso(p) / sum_cicli max_p peso_attivo(p).

Uso: /home/claude/strumenti/venv/bin/python -I misura.py pico|rocket [--fir F --anno A] [--cicli N] [--finestra N]
     [--k 8,64,256] [--reset 20] [--etichetta NOME] [--uscita DIR]
Una sola violazione dei controlli ferma la misura (SystemExit). Il programma rifiuta di partire se misura.py o fase1 hanno
modifiche non salvate in git, così il commit scritto nel risultato è quello che ha prodotto i numeri.
"""
import argparse
import os
import resource
import statistics
import subprocess
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
OGNI_CONTROLLO_MEM = 1000  # cicli fra due controlli completi delle memorie
F1 = os.path.join(QUI, "..", "fase1")
sys.path.insert(0, F1)
sys.path.insert(0, os.path.join(F1, "fnxir"))
sys.path.insert(0, os.path.join(F1, "banco"))
import a_pezzi  # noqa: E402
import divisore  # noqa: E402
import interprete  # noqa: E402
from ops import OPS  # noqa: E402
from prova_divisore import circuito  # noqa: E402


def valuta_tutto(f, I, R, M):
    """Tutti i valori del ciclo (stesso codice del modo tabella dell'interprete), indicizzati per id."""
    v = dict(I)
    v.update(R)
    for i, (nome, w, args, interi) in f.nodi.items():
        if nome == "memr":
            mem = M[args[0]]
            ind = v[args[1]]
            v[i] = mem[ind] if ind < len(mem) else 0
        else:
            v[i] = OPS[nome][2](w, [f.larghezze[a] for a in args], [v[a] for a in args], interi)
    return v


class Struttura:
    """Pezzi, pesi, coni di stato (metodo 1), valori in entrata (metodo 2b) per una divisione."""

    def __init__(self, f, d):
        self.f, self.k = f, d.k
        pezzo = d.pezzo
        self.peso = d.peso_pezzi
        ingressi = [i for i, _n, _w in f.ingressi]
        stato = ingressi + list(f.regs) + list(f.mems)
        self.bit = {x: 1 << n for n, x in enumerate(stato)}
        cono = dict(self.bit)
        for i, (nome, _w, args, _int) in f.nodi.items():
            c = 0
            if nome == "memr":
                c = self.bit[args[0]] | cono[args[1]]
            else:
                for a in args:
                    c |= cono[a]
            cono[i] = c
        self.cono_pezzo = [0] * self.k
        self.ops_pezzo = [[] for _ in range(self.k)]
        self.regs_pezzo = [[] for _ in range(self.k)]
        self.mems_pezzo = [[] for _ in range(self.k)]
        entra = [set() for _ in range(self.k)]
        regs, mems = set(f.regs), set(f.mems)

        def fuori(x, p):  # valore che entra in p: stato di inizio ciclo, ingresso, o prodotto da un altro pezzo
            return x in regs or x in ingressi or pezzo.get(x) != p

        for i, (nome, _w, args, _int) in f.nodi.items():
            p = pezzo[i]
            self.ops_pezzo[p].append(i)
            self.cono_pezzo[p] |= cono[i]
            if nome == "memr":
                entra[p].add(i)  # il valore letto dipende dalla memoria (stato): entra come valore (rilievo 3)
                if fuori(args[1], p):
                    entra[p].add(args[1])
            else:
                for a in args:
                    if fuori(a, p):
                        entra[p].add(a)
        for i, dd in f.regs.items():
            p = pezzo[i]
            self.regs_pezzo[p].append(i)
            self.cono_pezzo[p] |= cono[dd["next"]]
            if fuori(dd["next"], p):
                entra[p].add(dd["next"])
        for mid, dd in f.mems.items():
            p = pezzo[mid]
            self.mems_pezzo[p].append(mid)
            for t in dd["scritture"]:
                for x in t:
                    self.cono_pezzo[p] |= cono[x]
                    if fuori(x, p):
                        entra[p].add(x)
        self.entra = [sorted(e) for e in entra]
        self.entra_bit = [sum(f.larghezze[x] for x in e) for e in self.entra]
        # lavoro per pezzo e per giro, come i giri di a_pezzi.valuta (_giri_statici): livello = attraversamenti fra
        # pezzi sul cammino; un giro in più per il fronte (next e memw, peso dei registri e delle memorie)
        livello = {}
        for i, (nome, _w, args, _int) in f.nodi.items():
            liv = 0
            for a in (args[1:] if nome == "memr" else args):
                if a in livello:
                    liv = max(liv, livello[a] + (1 if pezzo[a] != pezzo[i] else 0))
            livello[i] = liv
        # stessa regola di a_pezzi._giri_statici (controllato in misura() contro APezzi.giri_statici)
        self.giri = 1 + max(livello.values()) if livello else 0
        self.lavoro = [[0] * (self.giri + 1) for _ in range(self.k)]
        for i in f.nodi:
            self.lavoro[pezzo[i]][livello[i]] += 1
        for i in f.regs:
            self.lavoro[pezzo[i]][self.giri] += 1
        for mid in f.mems:
            self.lavoro[pezzo[mid]][self.giri] += 1
        self.base = sum(max(self.lavoro[p][g] for p in range(self.k)) for g in range(self.giri + 1))

    def tempo(self, quieti):
        """Tempo di calcolo del ciclo: somma sui giri del pezzo attivo più lento; e giri con lavoro."""
        t = giri = 0
        for g in range(self.giri + 1):
            m = max((0 if quieti[p] else self.lavoro[p][g]) for p in range(self.k))
            t += m
            giri += 1 if (m and g < self.giri) else 0
        return t, giri


def misura(f, nuovo_banco, ks, cicli, finestra, reset):
    strutture = {}
    for k in ks:
        d = divisore.dividi(f, k)
        strutture[k] = Struttura(f, d)
        gs = a_pezzi.APezzi(f, d).giri_statici
        if strutture[k].giri != gs:
            raise SystemExit(f"k={k}: giri {strutture[k].giri} diversi da a_pezzi.giri_statici {gs}")
    ref = interprete.Interprete(f, "generato")
    banco = nuovo_banco()
    ingr_id = {nome: i for i, nome, _w in f.ingressi}
    S = {k: {"tot": 0, "att": 0, "frazioni": [], "tot2": 0, "att2": 0, "frazioni2": [], "giri": [],
             "giri2": [], "tot1f": 0, "att1f": 0, "frazioni1f": []}
         for k in ks}
    ops_ferme, ops_tot = 0, 0
    nodi_ok = [i for i, n in f.nodi.items() if n[0] != "const"]
    v_prec, I_prec = None, None
    cambiate = 0  # maschera degli elementi di stato cambiati fra l'inizio del ciclo prima e questo
    t0 = time.time()
    controlli_mem = 0
    for c in range(cicli):
        ing = banco.ingressi(c)
        ref.imposta(ing)
        I_now = dict(ref.I)
        if I_prec is not None:
            for i in I_now:
                if I_now[i] != I_prec[i]:
                    cambiate |= strutture[ks[0]].bit[i]
        uscite = ref.valuta()
        banco.osserva(c, uscite)
        dentro = c >= reset + 1   # cicli del reset (e il primo dopo) esclusi dalle medie
        nella_finestra = dentro and c < reset + 1 + finestra
        v = valuta_tutto(f, ref.I, ref.R, ref.M) if (nella_finestra or c == reset) else None
        if v is not None:
            _u, prossimi, scritture = ref._ultimo
            atteso = [v[d["next"]] for d in f.regs.values()]
            atteso_mw = [(mid, v[en], v[ind], v[dato]) for mid, d in f.mems.items() for en, ind, dato in d["scritture"]]
            if atteso != prossimi or atteso_mw != scritture:
                raise SystemExit(f"ciclo {c}: valutazione tabella diversa dall'interprete (next o memw)")
        if dentro:
            for k, st in strutture.items():
                s = S[k]
                quieti1 = [(st.cono_pezzo[p] & cambiate) == 0 for p in range(st.k)]
                tq, gq = st.tempo(quieti1)
                s["tot"] += st.base
                s["att"] += tq
                s["giri"].append(gq)
                s["frazioni"].append(sum(st.peso[p] for p in range(st.k) if quieti1[p]) / sum(st.peso))
                if nella_finestra and v_prec is not None:
                    # metodo 1 anche sui soli cicli della finestra, per confrontarlo col 2b sugli stessi cicli
                    s["tot1f"] += st.base
                    s["att1f"] += tq
                    s["frazioni1f"].append(s["frazioni"][-1])
                    quieti2 = [all(v[x] == v_prec[x] for x in st.entra[p]) for p in range(st.k)]
                    tq2, gq2 = st.tempo(quieti2)
                    s["tot2"] += st.base
                    s["att2"] += tq2
                    s["giri2"].append(gq2)
                    s["frazioni2"].append(sum(st.peso[p] for p in range(st.k) if quieti2[p]) / sum(st.peso))
                    for p in range(st.k):
                        if quieti1[p] and not quieti2[p]:
                            raise SystemExit(f"ciclo {c}, k={k}, pezzo {p}: quieto(1) ma non quieto(2b)")
                        if quieti1[p] or quieti2[p]:
                            uguali = all(v[i] == v_prec[i] for i in st.ops_pezzo[p]) and \
                                all(v[f.regs[r]["next"]] == v_prec[f.regs[r]["next"]] for r in st.regs_pezzo[p]) and \
                                all(v[x] == v_prec[x] for m in st.mems_pezzo[p] for t in f.mems[m]["scritture"]
                                    for x in t)
                            if not uguali:
                                raise SystemExit(f"ciclo {c}, k={k}, pezzo {p}: quieto ma operazioni/next/memw cambiati")
            if nella_finestra and v_prec is not None:
                for i in nodi_ok:
                    nome, _w, args, _int = f.nodi[i]
                    if nome == "memr":
                        ferma = v[args[1]] == v_prec[args[1]] and \
                            (cambiate & strutture[ks[0]].bit[args[0]]) == 0
                    else:
                        ferma = all(v[a] == v_prec[a] for a in args)
                    ops_ferme += ferma
                    ops_tot += 1
        # fronte: cosa cambia fra l'inizio di questo ciclo e l'inizio del prossimo
        bit = strutture[ks[0]].bit
        _u, prossimi, scritture = ref._ultimo
        nuove = 0
        for n, (i, _d) in enumerate(f.regs.items()):
            if prossimi[n] != ref.R[i]:
                nuove |= bit[i]
        for mid, en, ind, dato in scritture:
            if en and ind < len(ref.M[mid]) and ref.M[mid][ind] != dato:
                nuove |= bit[mid]
        copia = {m: list(ref.M[m]) for m in f.mems} if c % OGNI_CONTROLLO_MEM == 0 else None
        I_prec = I_now
        ref.fronte()
        if copia is not None:  # controllo completo delle memorie contro la copia fatta prima del fronte
            controlli_mem += 1
            for m in f.mems:
                if copia[m] != ref.M[m] and not (nuove & bit[m]):
                    raise SystemExit(f"ciclo {c}: memoria {m} cambiata senza scrittura rilevata")
        cambiate = nuove
        v_prec = v
    return strutture, S, ops_ferme, ops_tot, time.time() - t0, controlli_mem


def main():
    p = argparse.ArgumentParser()
    p.add_argument("circuito", choices=["pico", "rocket"])
    p.add_argument("--fir")
    p.add_argument("--anno")
    p.add_argument("--cicli", type=int, default=12000)
    p.add_argument("--finestra", type=int, default=2000)
    p.add_argument("--k", default="8,64,256")
    p.add_argument("--reset", type=int, default=20)
    p.add_argument("--lavoro", default="/tmp/misura_selettiva")
    p.add_argument("--uscita", default=os.path.join(QUI, "risultati"))
    p.add_argument("--etichetta", default="")
    a = p.parse_args()
    if a.circuito == "rocket" and (not a.fir or not a.anno or not a.etichetta):
        p.error("rocket vuole --fir, --anno e --etichetta (piccolo/grande, per non sovrascrivere i risultati)")
    if a.cicli <= a.reset + 2 or a.finestra < 1:
        p.error("--cicli deve superare --reset + 2 e --finestra deve essere almeno 1")
    sporco = subprocess.run(["git", "-C", QUI, "status", "--porcelain", "--", os.path.abspath(__file__), F1], capture_output=True,
                            text=True).stdout.strip()
    if sporco:
        p.error("misura.py o fase1 hanno modifiche non salvate in git: fare il commit prima della misura\n" + sporco)
    os.makedirs(a.lavoro, exist_ok=True)
    ks = [int(x) for x in a.k.split(",")]
    f, nuovo_banco = circuito(a)
    st, S, of, ot, sec, cm = misura(f, nuovo_banco, ks, a.cicli, a.finestra, a.reset)
    commit = subprocess.run(["git", "-C", QUI, "rev-parse", "--short", "HEAD"], capture_output=True,
                            text=True).stdout.strip()
    r = [f"# {a.circuito} {a.etichetta}: {len(f.nodi)} operazioni, {len(f.regs)} registri, {len(f.mems)} memorie; "
         f"{a.cicli} cicli (reset {a.reset}, esclusi i primi {a.reset + 1}); finestra metodo 2: {a.finestra} cicli; "
         f"codice {commit}; comando: {' '.join(sys.argv)}"]
    for k in ks:
        s, t = S[k], st[k]
        fr = s["frazioni"]
        q = sorted(fr)
        r.append(f"k={k}: metodo 1 (coni di stato): frazione saltabile media {statistics.mean(fr):.4f}, mediana "
                 f"{statistics.median(fr):.4f}, 10o percentile {q[len(q) // 10]:.4f}; guadagno sul calcolo "
                 f"(somma sui giri del pezzo attivo più lento) {s['tot'] / max(s['att'], 1e-9):.3f}x; giri con lavoro per "
                 f"ciclo media {statistics.mean(s['giri']):.2f} su {t.giri} statici")
        if s["frazioni2"]:
            fr2 = s["frazioni2"]
            r.append(f"k={k}: metodo 2b (valori in entrata, finestra): frazione media {statistics.mean(fr2):.4f}, "
                     f"mediana {statistics.median(fr2):.4f}; guadagno {s['tot2'] / max(s['att2'], 1e-9):.3f}x; giri con lavoro "
                     f"media {statistics.mean(s['giri2']):.2f}; violazioni dei controlli: 0 (una sola avrebbe "
                     f"fermato la misura)")
            fr1 = s["frazioni1f"]
            r.append(f"k={k}: metodo 1 sugli stessi cicli della finestra: frazione media {statistics.mean(fr1):.4f}; "
                     f"guadagno {s['tot1f'] / max(s['att1f'], 1e-9):.3f}x")
        r.append(f"k={k}: costo della decisione: valori in entrata per pezzo media "
                 f"{statistics.mean(len(e) for e in t.entra):.1f}, massimo {max(len(e) for e in t.entra)}; bit in "
                 f"entrata media {statistics.mean(t.entra_bit):.0f}; peso medio del pezzo "
                 f"{statistics.mean(t.peso):.1f}")
    r.append(f"2c (singole operazioni, finestra): {of}/{ot} = {of / max(ot, 1):.4f} con argomenti fermi")
    r.append(f"controlli completi delle memorie: {cm}, nessuna differenza non rilevata; tempo {sec:.0f} s; memoria "
             f"massima {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1e6:.2f} GB (MISURATO)")
    testo = "\n".join(r) + "\n"
    print(testo)
    os.makedirs(a.uscita, exist_ok=True)
    nome = f"risultato_{a.circuito}" + (f"_{a.etichetta}" if a.etichetta else "") + ".txt"
    with open(os.path.join(a.uscita, nome), "w") as fh:
        fh.write(testo)


if __name__ == "__main__":
    main()
