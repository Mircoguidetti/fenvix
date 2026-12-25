"""Registri in due parti, anche con più FPGA (PIANO §3.6; ISA v2 §2 punto 5).

- parte della pipeline, 0 ... R − Rn − 1: risultati delle istruzioni, padroni delle parole di stato, ingressi e arrivi dalle altre FPGA
  (li scrive l'host o lo scambio, che possono scrivere ovunque);
- parte della rete, R − Rn ... R − 1: arrivi dei `SEND` e copie delle parole di stato;
- costanti: durante la corsa non le scrive nessuno, quindi stanno dove c'è posto, prima nella pipeline poi nella rete.
Un core sta se pipeline ≤ R − Rn, rete ≤ Rn e la somma con le costanti ≤ R.

sistema(W, div, L, esporta, R, Rn) -> (P, div, info): i tempi, e i registri già scelti. Se un core non sta, al più GIRI giri di:
(a) rete piena di arrivi: i `SEND` verso quel core partono più tardi, al più `margine` cicli prima della loro prima lettura;
(b) il resto: istruzioni spostate in core vicini, contando le due parti con due tetti in tutti i core toccati.
"""
import collections
import heapq

import percorsi  # noqa: F401
import calendario as CAL
import dividi as D
import registri as RG
import tempi as T
from legalizza import CAMPI_REG

GIRI = 8
MARGINI = (200, 60, 15, 0)          # cicli, al più quanto prima della prima lettura arriva un SEND ritardato
S, V = RG.S_SERIE, RG.V_SERIE       # istruzioni al più in un gruppo spostato, salti al più (quelli del riparto della fase 2)
INF = float('inf')


class ErroreParti(CAL.ErroreRegistri):
    """un core non sta in una delle due parti nemmeno con i rimedi."""


def _vite(P, W):
    """-> per core: fissi della pipeline, vite della pipeline, fissi della rete, vite della rete; prima e ultima lettura."""
    ultima, prima = {}, {}
    for z in P.nodi:
        for x in z.legge:
            q = (z.core, x)
            if z.t > ultima.get(q, -1):
                ultima[q] = z.t
            if z.t < prima.get(q, INF):
                prima[q] = z.t
    fp, fn, vp, vn = (collections.defaultdict(list) for _ in range(4))
    for x, o in P.padrone.items():
        fp[o].append(x)
        for c in P.copie[x]:
            fn[c].append(x)
    for c, xs in P.ingr.items():
        fp[c] += xs
    uscite = {x for _n, _w, xs in W.uscite for x in xs}
    for z in P.nodi:
        if z.tipo == 'op' and z.scrive is not None:
            fine = INF if z.scrive in uscite else max(z.t, ultima.get((z.core, z.scrive), -1))
            vp[z.core].append((z.t, z.scrive, fine))
        elif z.tipo == 'invio':
            vn[z.dest].append((z.t, z.x, ultima[(z.dest, z.x)]))
    return fp, vp, fn, vn, prima


def _scansione(vite, primo):
    """scansione lineare: un registro torna libero quando parte l'ultima lettura (chi lo riscrive parte da lì in poi, il suo effetto
    arriva dopo). -> ({valore: registro}, quanti)."""
    reg, liberi, occupati, prossimo = {}, [], [], primo
    for inizio, x, fine in sorted(vite, key=lambda v: (v[0], v[1])):
        while occupati and occupati[0][0] <= inizio:
            heapq.heappush(liberi, heapq.heappop(occupati)[1])
        if liberi:
            r = heapq.heappop(liberi)
        else:
            r, prossimo = prossimo, prossimo + 1
        reg[x] = r
        heapq.heappush(occupati, (fine, r))
    return reg, prossimo - primo


def scegli(P, W, R, Rn):
    """sceglie i registri di ogni core: P.reg dove il core sta; P.parti {core: (pipeline, rete, costanti)}; P.picco {core: arrivi e
    risultati vivi insieme}; P.prima. -> i core che non stanno."""
    fp, vp, fn, vn, P.prima = _vite(P, W)
    P.reg, P.parti, P.picco, fuori = {}, {}, {}, []
    Rp = R - Rn
    for c in sorted(set(fp) | set(vp) | set(fn) | set(vn) | set(P.cost)):
        a, b, k = sorted(fp.get(c, ())), sorted(fn.get(c, ())), sorted(P.cost.get(c, ()))
        reg = {x: i for i, x in enumerate(a)}
        rp, up = _scansione(vp.get(c, ()), len(a))
        reg.update({x: Rp + i for i, x in enumerate(b)})
        rn, un = _scansione(vn.get(c, ()), Rp + len(b))
        if len(reg) != len(a) + len(b) or len(rp.keys() | rn.keys() | reg.keys() | set(k)) != len(rp) + len(rn) + len(reg) + len(k):
            raise CAL.ErroreCalendario(f'core {c}: un valore in due parti del banco')
        P.picco[c] = (up, un)
        up, un = up + len(a), un + len(b)
        P.parti[c] = (up, un, len(k))
        if up > Rp or un > Rn or up + un + len(k) > R:
            fuori.append(c)
            continue
        liberi = list(range(up, Rp)) + list(range(Rp + un, R))
        reg.update(rp)
        reg.update(rn)
        reg.update(zip(k, liberi))
        for x, r in reg.items():
            P.reg[(c, x)] = r
    P.registri_usati = {c: sum(v) for c, v in P.parti.items()}
    return fuori


class _Conti:
    """quanto occupa ogni core, aggiornato spostando gruppi di istruzioni. I valori fissi (stato, ingressi, costanti) si contano giusti;
    risultati e arrivi, che vivono solo un po', con la loro media: quanti ne sono vivi insieme oggi in quella FPGA su quanti ce ne sono."""

    def __init__(self, W, g, P, core, R, Rn):
        self.W, self.g, self.core, self.P = W, g, core, P
        self.next_di = {x: n for s in W.stato.values() for x, n in zip(s['parole'], s['next'])}
        self.prod = D.produttori(W)
        self.parole_del = collections.defaultdict(list)                 # next -> parole di stato
        for x, n in self.next_di.items():
            self.parole_del[n].append(x)
        self.uscite = {x for _n, _w, xs in W.uscite for x in xs}
        self.kost = D.costanti(W)
        self.ingressi = {x for d in W.ingressi.values() for x in d['parole']}
        self.lettori = collections.defaultdict(collections.Counter)     # valore -> core -> istruzioni che lo leggono
        for q, d in enumerate(W.istr):
            if d['nome'] != 'SET':
                for x in {d[c] for c in CAMPI_REG if c in d}:
                    self.lettori[x][core[q]] += 1
        self.padrone = dict(P.padrone)
        self.usa = {c: list(v) for c, v in P.parti.items()}
        n_op, n_inv = sum(1 for z in P.nodi if z.tipo == 'op'), sum(1 for z in P.nodi if z.tipo == 'invio')
        self.peso_op = sum(a for a, _b in P.picco.values()) / max(1, n_op)
        self.peso_inv = sum(b for _a, b in P.picco.values()) / max(1, n_inv)
        self.tetti = (R - Rn - max(1, (R - Rn) // 32), Rn - max(1, Rn // 32), R - max(1, R // 32))

    def eccesso(self, u):
        a, b, k = u
        return max(0, a - self.tetti[0]) + max(0, b - self.tetti[1]) + max(0, a + b + k - self.tetti[2])

    def _posti(self, x, lettori, padrone):
        """dove il valore x occupa un registro: {core: (parte, quanto)}."""
        if x in self.kost:
            return {c: (2, 1) for c in lettori}
        if x in self.ingressi:
            return {c: (0, 1) for c in lettori}
        if x in self.next_di:
            return {**{c: (1, 1) for c in lettori if c != padrone}, padrone: (0, 1)}
        return {c: (1, self.peso_inv) for c in lettori if c != padrone}      # risultato di un'istruzione: un SEND per core che lo legge

    def delta(self, istr, arrivo):
        """{core: [pipeline, rete, costanti]} se le istruzioni date vanno nel core `arrivo`."""
        out = collections.defaultdict(lambda: [0, 0, 0])
        meno, scritti = collections.defaultdict(collections.Counter), {}
        for q in istr:
            d, c = self.W.istr[q], self.core[q]
            for x in {d[f] for f in CAMPI_REG if f in d}:
                meno[x][c] += 1
            if d['rd'] is not None:
                scritti[d['rd']] = c
                peso = 1 if d['rd'] in self.uscite else self.peso_op
                out[c][0] -= peso
                out[arrivo][0] += peso
        toccati = set(meno) | set(scritti)
        for n in scritti:
            toccati.update(self.parole_del.get(n, ()))
        for x in toccati:
            prima = self.lettori[x]
            dopo = prima
            if x in meno:
                dopo = collections.Counter(prima)
                for c, q in meno[x].items():
                    dopo[c] -= q
                    if not dopo[c]:
                        del dopo[c]
                dopo[arrivo] += sum(meno[x].values())
            if x in self.next_di:
                o = self.padrone[x]
                o2 = arrivo if self.next_di[x] in scritti else o
            else:
                o = scritti.get(x, self.core.get(self.prod.get(x)))
                o2 = arrivo if x in scritti else o
            for c, (p, q) in self._posti(x, prima, o).items():
                out[c][p] -= q
            for c, (p, q) in self._posti(x, dopo, o2).items():
                out[c][p] += q
        return out

    def dopo(self, c, d):
        return [a + b for a, b in zip(self.usa.get(c, (0, 0, 0)), d)]

    def sposta(self, istr, arrivo, delta):
        for c, d in delta.items():
            self.usa[c] = self.dopo(c, d)
        for q in istr:
            d, c = self.W.istr[q], self.core[q]
            for x in {d[f] for f in CAMPI_REG if f in d}:
                self.lettori[x][c] -= 1
                if not self.lettori[x][c]:
                    del self.lettori[x][c]
                self.lettori[x][arrivo] += 1
            for y in self.parole_del.get(d['rd'], ()) if d['rd'] is not None else ():
                self.padrone[y] = arrivo
            self.core[q] = arrivo


def _gruppi(W, g, P, c, con_mem):
    """gruppi di vertici da provare a portare via dal core c, o a portarci dentro: (vertici, core d'arrivo o None = da scegliere)."""
    out = [(frozenset(vs), None) for _r, vs in RG._candidati(P.nodi, c, g, con_mem, S)]
    next_di = {x: n for s in W.stato.values() for x, n in zip(s['parole'], s['next'])}
    prod = D.produttori(W)
    chi = collections.defaultdict(set)
    for z in P.nodi:
        if z.core == c and z.tipo == 'op':
            for x in z.legge:
                if x in next_di:
                    chi[x].add(g.vertice[z.k])
    for x, o in P.padrone.items():
        q = prod.get(next_di[x])
        if q is None or q not in g.vertice:
            continue
        v = g.vertice[q]
        if o == c:                                                        # chi scrive la parola insieme a chi la legge qui
            out.append((frozenset({v} | chi[x]), None))
        elif c in P.copie[x]:                                             # una copia qui: o viene qui chi la scrive, o se ne va chi la legge
            out.append((frozenset({v}), c))
            out.append((frozenset(chi[x]), None))
    visti, buoni = set(), []
    for vs, a in out:
        if vs and (vs, a) not in visti and not vs & con_mem and sum(len(g.gruppi[v]) for v in vs) <= S:
            visti.add((vs, a))
            buoni.append((vs, a))
    return buoni


def _riparti(W, g, P, div, male, R, Rn):
    """rimedio (b): divisione nuova, e quante istruzioni si sono mosse (0: nessuno spostamento aiuta)."""
    con_mem, NX, NY = set(g.memoria_di.values()), div.NX, div.NY
    C = _Conti(W, g, P, dict(div.core), R, Rn)
    mosse, mossi = 0, set()
    for c in sorted(male, key=lambda c: (-C.eccesso(P.parti[c]), c)):
        gruppi = _gruppi(W, g, P, c, con_mem)
        istr = [sorted(q for v in vs for q in g.gruppi[v]) for vs, _a in gruppi]
        vicini = [d for d in range(NX * NY) if d != c and D.salti(c, d, NX, NY) <= V]

        def guadagno(i):
            """quanto scende l'eccesso del core c; portar via si stima con un core d'arrivo che non c'è (-1)."""
            d = C.delta(istr[i], gruppi[i][1] if gruppi[i][1] is not None else -1)
            return C.eccesso(C.usa[c]) - C.eccesso(C.dopo(c, d[c]))
        coda = [(-guadagno(i), len(istr[i]), i) for i in range(len(gruppi))]
        heapq.heapify(coda)
        while coda and C.eccesso(C.usa[c]) > 0:
            ng, quante, i = heapq.heappop(coda)
            vs, arrivo = gruppi[i]
            if vs & mossi:
                continue
            ora = guadagno(i)
            if ora <= 1e-9:
                continue
            if ora < -ng - 1e-9:                                          # meno buono di quando l'avevo contato: torna in coda
                heapq.heappush(coda, (-ora, quante, i))
                continue
            scelta = None
            for d in ([arrivo] if arrivo is not None else vicini):
                delta = C.delta(istr[i], d)
                if any(C.eccesso(C.dopo(a, v)) > C.eccesso(C.usa.get(a, (0, 0, 0))) + 1e-9 for a, v in delta.items() if a != c):
                    continue                                              # un altro core andrebbe (più) fuori
                if C.eccesso(C.dopo(c, delta[c])) >= C.eccesso(C.usa[c]) - 1e-9:
                    continue
                u = C.dopo(d, delta[d])
                q = (max(u[0] / (R - Rn), u[1] / Rn, sum(u) / R), d)
                if scelta is None or q < scelta[0]:
                    scelta = (q, d, delta)
            if scelta is None:
                continue
            C.sposta(istr[i], scelta[1], scelta[2])
            mossi |= vs
            mosse += len(istr[i])
    if not mosse:
        return div, 0
    nuova = D.Divisione(C.core, dict(div.mem_core), NX, NY, div.k, div.km1, div.secondi)
    return nuova, mosse


def sistema(W, div, L, esporta, R=2048, Rn=256, riparti=True, giri=GIRI, exchange=0):
    """riparti=False: solo il rimedio (a) (lo spostamento di alberi non deve trovarsi la divisione cambiata sotto)."""
    g, info = None, {'giri': 0, 'ritardi': 0, 'spostate': 0, 'registri_prima': None}
    margine, testa, passo = {}, None, 0
    P = T.nodi(W, div, L, esporta, exchange)
    while True:
        T.tempi(P, div.NX, div.NY, L, testa)
        fuori = scegli(P, W, R, Rn)
        if info['registri_prima'] is None:
            info['registri_prima'] = {c: P.parti[c] for c in fuori}
        if not fuori:
            info['registri'] = max(P.parti.values(), key=sum, default=(0, 0, 0))
            info['massimi'] = tuple(max((v[i] for v in P.parti.values()), default=0) for i in range(3))
            return P, div, info
        if passo == giri:
            raise ErroreParti(f'registri: dopo {giri} giri non stanno i core {[(c, P.parti[c]) for c in fuori[:4]]}')
        passo += 1
        info['giri'] = passo
        da_ripartire, nuovi = [], False
        for c in fuori:
            a, b, k = P.parti[c]
            copie = b - P.picco[c][1]
            solo_rete = b > Rn and a <= R - Rn and a + k + Rn <= R
            m = margine.get(c, -1)
            if solo_rete and copie < Rn and m + 1 < len(MARGINI):
                margine[c] = m + 1
                nuovi = True
            else:
                da_ripartire.append(c)
        if da_ripartire and riparti:
            g = g or D.Grafo(W)
            div2, mosse = _riparti(W, g, P, div, da_ripartire, R, Rn)
            if mosse:
                info['spostate'] += mosse
                nuovi = True
                prima = P.prima
                P, div = T.nodi(W, div2, L, esporta, exchange), div2
                P.prima = prima
        if not nuovi:
            raise ErroreParti(f'registri: nessun rimedio per i core {[(c, P.parti[c]) for c in da_ripartire[:4]] if P.parti else da_ripartire[:4]}')
        testa = {}
        for z in P.nodi:
            if z.tipo == 'invio' and z.dest in margine and (z.dest, z.x) in P.prima:
                testa[z.n] = max(0, P.prima[(z.dest, z.x)] - T.durata(z, L) - MARGINI[margine[z.dest]])
        info['ritardi'] = len(margine)
