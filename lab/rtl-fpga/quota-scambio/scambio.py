"""Lo scambio con V = 1 fra le 8 FPGA: lotti, scadenze, fasi, periodo (PIANO.md §2 e §3, passo 3).

Regola (ISA-v4 §5.4 e §5.2): per ogni lotto l dalla FPGA o alla FPGA g
    fase(o) + s(l) + L + X  <=  fase(g) + P + r(l)
s = ultimo XSEND del lotto, r = primo XRCV (la scadenza), P = periodo. Le fasi ci sono perché le FPGA si aspettano solo con i lotti
(ISA-v4 §2.1): una può stare sempre un po' avanti. Con le fasi a 0 è la regola del contratto per scegliere X.
"""
import collections
from concurrent.futures import ThreadPoolExecutor

import numpy as np

from rete import COPIA, GIRA, INVIO, L

F = 8
FILI = ThreadPoolExecutor(4)
MENO = -10 ** 9
RETE = 256                      # registri di rete di un core v4 (ISA-v4 §2.2)
PESO = 2600                     # istruzioni di un core oltre le quali le parole che gli arrivano le prende un core più scarico


def periodo_fasi(w, minimo):
    """il P più piccolo >= minimo per cui esistono le fasi: w[o][g] <= P + fase(g) - fase(o). Torna (P, fasi >= 0)."""
    def fasi(P):
        d = np.zeros(F, np.int64)                    # d[g] >= d[o] + w[o][g] - P: cammini più lunghi
        for _ in range(F + 1):
            nuovo = np.maximum(d, (d[:, None] + w - P).max(axis=0))
            if (nuovo == d).all():
                return d
            d = nuovo
        return None
    lo, hi = minimo, max(minimo, int(w.max()))
    while lo < hi:
        m = (lo + hi) // 2
        if fasi(m) is None:
            lo = m + 1
        else:
            hi = m
    return lo, fasi(lo)


def entrate(f, modo, peso_max=None):
    """per ogni parola che arriva, i core che la prendono con XRCV (gli altri la ricevono con un SEND dal primo).
    'tutti': ogni core che la legge. 'uno': un core solo, quello meno carico fra chi la legge, o il più scarico della FPGA se tutti
    i lettori hanno già più lavoro di `peso_max`; il carico tiene conto delle XRCV e dei SEND già dati."""
    carico, veri = collections.Counter(f.carico), sorted(f.carico)       # solo i core con lavoro: il toro 10 x 10 ha 4 posti vuoti
    posti = collections.Counter()
    out = {}
    for x in sorted(f.lettori, key=lambda x: (len(f.lettori[x]), x)):
        chi = f.lettori[x]
        if modo == 'tutti':
            scelti = sorted(chi, key=lambda c: (carico[c], c))
        else:
            costo = lambda c: carico[c] + 1 + len(chi) - (c in chi)
            c = min(chi, key=lambda c: (posti[c] >= 250, costo(c), c))
            if peso_max is not None and (costo(c) > peso_max or posti[c] >= 250):
                c = min(veri, key=lambda c: (posti[c] >= 250, costo(c), c))
            scelti = [c]
        for c in scelti:
            carico[c] += 1
            posti[c] += 1
        carico[scelti[0]] += sum(c not in scelti for c in chi)
        out[x] = scelti
    return out


def registri_rete(g, t):
    """per core, quanti registri di rete servono insieme: dal SEND all'ultima lettura (come verifica.py), più uno fisso per copia."""
    n = np.where(np.isin(g.tipo, (INVIO, GIRA)))[0]
    ultima = np.zeros(g.n, np.int64)
    np.maximum.at(ultima, g.da, t[g.succ])
    quando = np.concatenate([t[n], np.maximum(t[n] + 1, ultima[n])])
    core, segno = np.tile(g.dest[n], 2), np.repeat([1, -1], len(n))
    o = np.lexsort((segno, quando, core))
    core, segno = core[o], segno[o]
    vivi = np.cumsum(segno)                                     # ogni core finisce a zero: la somma riparte da sola
    out = np.zeros(g.f.NX * g.f.NY, np.int64)
    np.maximum.at(out, core, vivi)
    return out + np.bincount(g.dest[g.tipo == COPIA], minlength=len(out))


class Scambio:
    """grafi: 8 Grafo con gli XRCV. lotto: {(FPGA che manda, casella, FPGA che riceve): numero del lotto}; None = uno per coppia."""

    def __init__(self, grafi, lotto=None):
        self.g = grafi
        # solo le parole lette da qualche istruzione: le altre (circa 1 su 6) il compilatore di oggi le manda lo stesso
        voci = sorted({(*g.f.arrivi[x], g.f.p) for g in grafi for x in g.f.lettori})
        self.voci = voci
        if lotto is None:
            lotto = {(o, s, g): o * F + g for o, s, g in voci}
        self.rinumera(lotto)

    def rinumera(self, lotto):
        ids = {x: i for i, x in enumerate(sorted(set(lotto.values())))}
        self.lotto = {v: ids[x] for v, x in lotto.items()}
        self.n = len(ids)
        self.da, self.a = np.zeros(self.n, int), np.zeros(self.n, int)
        for (o, _s, g), i in self.lotto.items():
            self.da[i], self.a[i] = o, g
        # per ogni FPGA: (posizione nell'elenco degli XSEND, lotto) e, per ogni XRCV, il suo lotto
        verso = collections.defaultdict(list)
        for (o, s, _g), i in self.lotto.items():
            verso[o, s].append(i)
        self.manda, self.prende = [], []
        for g in self.g:
            q = [(j, i) for j, s in enumerate(g.casella.tolist()) for i in verso[g.f.p, s]]
            self.manda.append(np.array(q, int).reshape(-1, 2))
            self.prende.append(np.array([self.lotto[o, s, g.f.p] for o, s in g.xr_parola], int))

    def code(self, p, scad, X, fase):
        """(testa, coda) dei nodi della FPGA p con queste scadenze e fasi."""
        g, q = self.g[p], self.manda[p]
        coda, testa = g.dura.copy(), np.zeros(g.n, np.int32)
        if len(q):
            k = L + X[q[:, 1]] + fase[p] - fase[self.a[q[:, 1]]] - scad[q[:, 1]]
            c = np.full(len(g.xs), L)
            np.maximum.at(c, q[:, 0], k)
            coda[g.xs] = c
        if len(self.prende[p]):
            testa[g.xr] = scad[self.prende[p]]
        return testa, coda

    def calendari(self, scad, X, fase, quali=range(F)):
        """rifà il calendario delle FPGA `quali` con le scadenze date: torna {p: tempi}."""
        def una(p):
            return self.g[p].calendario(*self.code(p, scad, X, fase))
        return dict(zip(quali, FILI.map(una, quali)))        # lista.cpp lascia libero Python: le FPGA vanno insieme

    def sfoltisci(self, r, X, detto=print):
        """dove un core terrebbe più di RETE registri di rete, i SEND verso quel core partono più tardi: arrivano al più
        `margine` cicli prima della prima lettura che hanno nel calendario di adesso. Tiene il margine più largo che basta; torna il risultato di `tratta` corretto."""
        P, scad, t, m, giro = r
        X = np.broadcast_to(np.asarray(X), (self.n,)).astype(np.int64)
        t = dict(t)
        for p in range(F):
            g, viva = self.g[p], registri_rete(self.g[p], t[p])
            if viva.max() <= RETE:
                continue
            testa, coda = self.code(p, scad, X, m['fase_usata'])
            prio, pieni, meglio, n_rete = g.priorita(coda), set(), None, np.isin(g.tipo, (INVIO, GIRA))
            base = t[p]
            for margine in (400, 200, 100, 50) + (100, 50, 25) * 4:
                pieni |= set(np.where(viva > RETE)[0].tolist())
                n = np.where(n_rete & np.isin(g.dest, list(pieni)))[0]
                prima = np.full(g.n, -MENO, np.int64)           # la prima lettura di ogni valore nel calendario di partenza
                np.minimum.at(prima, g.da, base[g.succ])
                piu_tardi = testa.copy()
                piu_tardi[n] = np.maximum(testa[n], prima[n] - g.dura[n] - margine)
                nuovo = g.calendario(piu_tardi, coda, prio)
                m2, ora = self.periodo({**t, p: nuovo}, X), registri_rete(g, nuovo)
                detto(f'   FPGA {p}: core {sorted(pieni)} con troppi registri di rete; margine {margine}: {ora.max()}, P {m2["P"]}')
                if ora.max() <= RETE and (meglio is None or m2['P'] < meglio[0]):
                    meglio = m2['P'], nuovo
                if meglio and meglio[0] <= P:
                    break
                if ora.max() < viva.max():                      # si riparte dal calendario migliore trovato
                    base = nuovo
                viva = ora if ora.max() < viva.max() else viva
            if meglio is None:                                  # il numero non vale: lo ferma anche controlla.py
                detto(f'   FPGA {p}: NON STA, registri di rete sopra {RETE} in ogni prova')
                continue
            t[p] = meglio[1]
            P = max(P, meglio[0])
        m2 = self.periodo(t, X)
        return m2['P'], scad, t, {**m2, 'fase_usata': m['fase_usata']}, giro

    def leggi(self, t):
        """dai tempi: fine di ogni FPGA, ultimo XSEND e primo XRCV di ogni lotto."""
        fine = np.array([int((t[p] + self.g[p].dura).max()) for p in range(F)])
        s, r = np.full(self.n, MENO), np.full(self.n, -MENO)
        for p in range(F):
            q = self.manda[p]
            np.maximum.at(s, q[:, 1], t[p][self.g[p].xs[q[:, 0]]])
            if len(self.g[p].xr):
                np.minimum.at(r, self.prende[p], t[p][self.g[p].xr])
            else:                                       # senza XRCV (il core di oggi) i valori servono dal ciclo 0
                r[self.a == p] = 0
        return fine, s, r

    def con_non_lette(self, t, m, X):
        """il periodo se si mandano anche le parole che nessuna istruzione legge (come fa il compilatore di oggi), nei lotti già fatti:
        ognuna nel primo lotto della sua coppia che parte dopo di lei, o nell'ultimo, che allora parte più tardi. Torna (P, parole)."""
        s, quante = m['s'].copy(), 0
        for g in self.g:
            for x, (o, casella) in g.f.arrivi.items():
                if x in g.f.lettori:
                    continue
                quante += 1
                suoi = np.where((self.da == o) & (self.a == g.f.p))[0]
                quando = int(t[o][self.g[o].xs[self.g[o].casella == casella][0]])
                ultimo = suoi[m['s'][suoi].argmax()]
                s[ultimo] = max(s[ultimo], quando)
        return periodo_fasi(self.matrice(s, m['r'], X), int(m['fine'].max()))[0], quante

    def matrice(self, s, r, X):
        w = np.full((F, F), MENO, np.int64)
        np.maximum.at(w, (self.da, self.a), s + L + X - r)
        return w

    def periodo(self, t, X):
        """(P con le fasi, P senza fasi, fasi, fine per FPGA, s, r)."""
        fine, s, r = self.leggi(t)
        w = self.matrice(s, r, X)
        P, fase = periodo_fasi(w, int(fine.max()))
        return dict(P=P, P0=max(int(fine.max()), int(w.max())), fase=fase, fine=fine, s=s, r=r, w=w)

    def raggruppa(self, m, scad, quanti):
        """da un risultato con un lotto per parola (m, scad di `tratta`) al più `quanti` lotti per coppia di FPGA: insieme le parole pronte
        e lette negli stessi momenti. Per ogni coppia sceglie i tagli con la programmazione dinamica: la più piccola possibile delle
        attese peggiori (ultimo XSEND meno prima lettura). Cambia i lotti e torna le scadenze da cui ripartire."""
        coppie, lotto, nuove, n = collections.defaultdict(list), {}, {}, 0
        for v, i in self.lotto.items():
            coppie[v[0], v[2]].append((int(m['s'][i]), int(scad[i]), v))
        for _c, q in sorted(coppie.items()):
            q.sort()
            N = len(q)
            s, r = [z[0] for z in q], [z[1] for z in q]
            prima = [[MENO] + [-MENO] * N]                      # prima[k][j]: attesa peggiore delle prime j parole in k lotti
            taglio = []
            for _k in range(min(quanti, N)):
                ora, da = [MENO] + [-MENO] * N, [0] * (N + 1)
                for j in range(1, N + 1):
                    basso = -MENO
                    for i in range(j - 1, -1, -1):              # l'ultimo lotto è q[i:j]
                        basso = min(basso, r[i])
                        if s[j - 1] - basso > ora[j]:           # allungarlo ancora può solo peggiorare
                            break
                        x = max(prima[-1][i], s[j - 1] - basso)
                        if x < ora[j]:
                            ora[j], da[j] = x, i
                prima.append(ora)
                taglio.append(da)
            j, k = N, min(range(1, len(prima)), key=lambda k: (prima[k][N], k))
            while k:
                i = taglio[k - 1][j]
                for z in q[i:j]:
                    lotto[z[2]] = n
                nuove[n] = min(r[i:j])
                n, j, k = n + 1, i, k - 1
        self.rinumera(lotto)
        return np.array([nuove[i] for i in range(n)], np.int64)

    def tratta(self, X, giri=40, fasi=True, detto=None, scad=None, fase=None):
        """scadenze decise trattando fra chi manda e chi riceve. Ogni giro: la scadenza di un lotto si mette a metà fra il minimo che
        serve a chi manda (dal suo calendario di adesso) e quella del giro prima, e si tiene il giro con il P più piccolo.
        Si parte da `scad` e `fase` se ci sono, se no da 0. Torna (P, scadenze, tempi, misure, giro)."""
        X = np.broadcast_to(np.asarray(X), (self.n,)).astype(np.int64)
        scad = np.zeros(self.n, np.int64) if scad is None else scad.copy()
        fase = np.zeros(F, np.int64) if fase is None else fase
        meglio = None
        for giro in range(giri):
            t = self.calendari(scad, X, fase)
            m = {**self.periodo(t, X), 'fase_usata': fase}
            chiave = m['P'] if fasi else m['P0']
            if meglio is None or chiave < meglio[0]:
                meglio = (chiave, scad.copy(), t, m, giro)
            if detto:
                detto(giro, m)
            if fasi:
                fase = m['fase']
            if m['P0' if not fasi else 'P'] <= m['fine'].max():
                obiettivo = int(m['fine'].max() * .99)
            else:
                obiettivo = int(.5 * m['fine'].max() + .5 * chiave)
            serve = m['s'] + L + X + fase[self.da] - fase[self.a] - obiettivo      # la scadenza che servirebbe a chi manda
            scad = np.maximum(0, (scad + np.maximum(0, serve)) // 2)
        return meglio
