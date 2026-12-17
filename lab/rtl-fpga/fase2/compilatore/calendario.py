"""Invii, calendario e registri dentro una FPGA (COMPILATORE.md C2, C3, C4).

Ogni istruzione FNX-W (non `SET`) è un nodo nel core che le dà `dividi.py`. In più:
- `invio`: un valore fatto in un core e usato in un altro: un `SEND` per (valore, core di arrivo) (C2);
- `scrivi`: la scrittura del padrone di una parola di stato, `OR stato, next, next`, dopo le letture nel suo core;
- `copia`: il `SEND` del valore nuovo a una copia della parola di stato, non prima dell'ultima lettura della copia;
- `xinvio`: l'`XSEND` del valore nuovo di una parola di stato letta da un'altra FPGA, nel core del padrone, verso la
  sua casella dello scambio di fine Vcycle (FRA-FPGA.md X3; solo con F > 1).
Il calendario è a lista su tutti i core insieme, ciclo per ciclo, con la rete del toro (ISA §4); poi i registri per
core con la scansione lineare sui tempi veri (ISA §2: un effetto in volo per registro, nessuna lettura in volo).
"""
import collections
import heapq

from dividi import costanti, produttori, salti
from legalizza import CAMPI_REG

INF = float('inf')


class ErroreCalendario(Exception):
    pass


class ErroreRegistri(ErroreCalendario):
    """Un core oltre 2.048 registri (REGISTRI.md §2 punto 1): si riconosce senza leggere il testo."""


class Nodo:
    __slots__ = ('n', 'tipo', 'core', 'k', 'x', 'dest', 'h', 'legge', 'scrive', 'succ', 'pred', 'prio', 't')

    def __init__(self, n, tipo, core, legge, scrive, k=None, x=None, dest=None, h=0):
        self.n, self.tipo, self.core, self.k, self.x, self.dest, self.h = n, tipo, core, k, x, dest, h
        self.legge, self.scrive = legge, scrive
        self.succ = []          # (nodo, contributo): il successore non parte prima di t + contributo
        self.pred = 0
        self.prio = 0
        self.t = None


class Piano:
    """Tutto quello che serve a `compila.py` per scrivere il programma."""

    def __init__(self):
        self.nodi = []
        self.padrone = {}       # parola di stato -> core
        self.copie = {}         # parola di stato -> [core]
        self.cost = {}          # core -> {valore: costante}
        self.ingr = {}          # core -> set di parole d'ingresso
        self.posto_uscita = {}  # valore d'uscita -> core
        self.reg = {}           # (core, valore) -> registro
        self.vcpl = 1
        self.registri_usati = {}


def pianifica(W, div, L, esporta=None, solo_conto=False):
    """solo_conto (REGISTRI.md §2 punto 1): registri contati per core in P.registri_usati senza fermarsi oltre 2.048
    (il Piano non va usato per un programma)."""
    I = W.istr
    prod = produttori(W)
    kost = costanti(W)
    NX, NY = div.NX, div.NY
    P = Piano()
    stato_di = {}                                   # parola di stato -> (id del registro, indice della parola)
    for i, s in W.stato.items():
        for j, x in enumerate(s['parole']):
            stato_di[x] = (i, j)
    next_di = {x: n for s in W.stato.values() for x, n in zip(s['parole'], s['next'])}
    ingresso = {x for d in W.ingressi.values() for x in d['parole']}
    core_di = div.core
    cores = sorted(set(core_di.values())) or [0]
    c0 = cores[0]
    cost = collections.defaultdict(dict)
    ingr = collections.defaultdict(set)
    nodi = P.nodi

    def nodo(*a, **kw):
        z = Nodo(len(nodi), *a, **kw)
        nodi.append(z)
        return z
    fatto = {}                                       # valore (risultato di un'istruzione) -> nodo che lo scrive
    letture_stato = collections.defaultdict(list)    # (parola di stato, core) -> nodi che la leggono
    invio = {}                                       # (valore, core di arrivo) -> nodo SEND
    lld = collections.defaultdict(list)              # memoria -> nodi LLD
    ultima_lst = {}

    def collega(a, b, contributo):
        a.succ.append((b, contributo))
        b.pred += 1

    def serve(x, c, chi):
        """il valore x serve al nodo chi nel core c: costante, ingresso, stato, locale o con un invio."""
        if x in kost:
            cost[c][x] = kost[x]
        elif x in ingresso:
            ingr[c].add(x)
        elif x in stato_di:
            letture_stato[(x, c)].append(chi)
        else:
            src = fatto[x]
            if src.core == c:
                collega(src, chi, L)
            else:
                if (x, c) not in invio:
                    h = salti(src.core, c, NX, NY)
                    s = nodo('invio', src.core, [x], None, x=x, dest=c, h=h)
                    collega(src, s, L)
                    invio[(x, c)] = s
                s = invio[(x, c)]
                collega(s, chi, L + s.h + 1)
    for k, d in enumerate(I):                         # in ordine topologico
        if d['nome'] == 'SET':
            continue
        c = core_di[k]
        legge = [d[f] for f in CAMPI_REG if f in d]
        z = nodo('op', c, legge, d['rd'], k=k)
        for x in dict.fromkeys(legge):
            serve(x, c, z)
        if d['rd'] is not None:
            fatto[d['rd']] = z
        if d['nome'] == 'LLD':
            lld[d['mem']].append(z)
        elif d['nome'] == 'LST':
            for a in lld[d['mem']]:
                collega(a, z, 1)
            if d['mem'] in ultima_lst:
                collega(ultima_lst[d['mem']], z, 1)
            ultima_lst[d['mem']] = z
    # padroni e copie delle parole di stato (C2)
    lettori = collections.defaultdict(collections.Counter)
    for (x, c), zs in letture_stato.items():
        lettori[x][c] += len(zs)
    for x in stato_di:
        n = next_di[x]
        if n in fatto:
            o = fatto[n].core
        elif lettori[x]:
            o = max(sorted(lettori[x]), key=lambda c: lettori[x][c])
        else:
            o = c0
        P.padrone[x] = o
        P.copie[x] = sorted(c for c in lettori[x] if c != o)
        w = nodo('scrivi', o, [n], x, x=x)
        serve(n, o, w)
        for r in letture_stato.get((x, o), ()):
            collega(r, w, 1)
        for c in P.copie[x]:
            h = salti(o, c, NX, NY)
            s = nodo('copia', o, [n], None, x=x, dest=c, h=h)
            serve(n, o, s)
            for r in letture_stato[(x, c)]:
                collega(r, s, 0)
    for x, casella in sorted((esporta or {}).items()):   # FRA-FPGA.md X3: il valore nuovo va allo scambio
        o = P.padrone[x]
        z = nodo('xinvio', o, [next_di[x]], None, x=x, dest=casella)
        serve(next_di[x], o, z)
    for _nome, _w, xs in W.uscite:                   # un'uscita costante o ingresso sta nel core c0
        for x in xs:
            if x in fatto:
                P.posto_uscita[x] = fatto[x].core
            else:
                P.posto_uscita[x] = c0
                if x in kost:
                    cost[c0][x] = kost[x]
                elif x in ingresso:
                    ingr[c0].add(x)
                else:
                    raise ErroreCalendario(f'uscita %{x} senza un posto')
    letti = set().union(*ingr.values()) if ingr else set()
    for x in ingresso - letti:                       # ingresso che nessuno legge: un posto comunque (ISA §6)
        ingr[c0].add(x)
    P.cost, P.ingr = dict(cost), dict(ingr)
    _calendario(P, NX, NY, L)
    if solo_conto:
        _conta_registri(P, W)
    else:
        _registri(P, W)
    return P


def _priorita(nodi, L):
    ordine, pred = [], [z.pred for z in nodi]
    pronti = [z for z in nodi if z.pred == 0]
    while pronti:
        z = pronti.pop()
        ordine.append(z)
        for s, _c in z.succ:
            pred[s.n] -= 1
            if pred[s.n] == 0:
                pronti.append(s)
    if len(ordine) != len(nodi):
        raise ErroreCalendario('dipendenze in cerchio')
    for z in reversed(ordine):
        proprio = L + z.h + 1 if z.tipo in ('invio', 'copia') else L
        z.prio = max([proprio] + [c + s.prio for s, c in z.succ])


def _percorso(a, b, NX, NY):
    """collegamenti (nodo, direzione) nell'ordine dei salti: prima x, poi y (ISA §4)."""
    x, y = a % NX, a // NX
    out = []
    for direz, passi in (('x', (b % NX - x) % NX), ('y', (b // NX - y) % NY)):
        for _ in range(passi):
            out.append((y * NX + x, direz))
            if direz == 'x':
                x = (x + 1) % NX
            else:
                y = (y + 1) % NY
    return out


def _calendario(P, NX, NY, L):
    nodi = P.nodi
    _priorita(nodi, L)
    pronto = [0] * len(nodi)
    manca = [z.pred for z in nodi]
    attesa = [(0, -z.prio, z.n) for z in nodi if z.pred == 0]    # (pronto dal ciclo, priorità, nodo)
    heapq.heapify(attesa)
    libero = collections.defaultdict(list)                       # core -> heap di (priorità, nodo) pronti
    collegamenti, arrivi = set(), set()
    fatti, t = 0, 0
    while fatti < len(nodi):
        while attesa and attesa[0][0] <= t:
            _r, p, n = heapq.heappop(attesa)
            heapq.heappush(libero[nodi[n].core], (p, n))
        for c in list(libero):
            h = libero[c]
            scartati, emesso = [], None
            while h:
                p, n = heapq.heappop(h)
                z = nodi[n]
                if z.tipo in ('invio', 'copia'):
                    via = _percorso(z.core, z.dest, NX, NY)
                    usa = {(t + L + i, nodo, d) for i, (nodo, d) in enumerate(via)}
                    arr = (t + L + len(via), z.dest)
                    if usa & collegamenti or arr in arrivi:
                        scartati.append((p, n))
                        continue
                    collegamenti |= usa
                    arrivi.add(arr)
                emesso = z
                break
            for x in scartati:
                heapq.heappush(h, x)
            if not h:
                del libero[c]
            if emesso is None:
                continue
            emesso.t = t
            fatti += 1
            for s, contributo in emesso.succ:
                pronto[s.n] = max(pronto[s.n], t + contributo)
                manca[s.n] -= 1
                if manca[s.n] == 0:
                    heapq.heappush(attesa, (max(pronto[s.n], t + 1 if s.core == emesso.core else t), -s.prio, s.n))
        if libero:
            t += 1
        elif attesa:
            t = max(t + 1, attesa[0][0])
        elif fatti < len(nodi):
            raise ErroreCalendario('nodi mai pronti')
    v = 1
    for z in nodi:
        v = max(v, z.t + (L + z.h + 1 if z.tipo in ('invio', 'copia') else L))
    P.vcpl = v


def _registri(P, W):
    """C4: scansione lineare per core sui tempi veri; fissi stato, ingressi, costanti; uscite fino alla fine."""
    _alloca(P, W, True)


def _conta_registri(P, W):
    """Come `_registri`, senza fermarsi oltre 2.048 (REGISTRI.md §2 punto 1)."""
    _alloca(P, W, False)


def _alloca(P, W, ferma):
    nodi = P.nodi
    fine_lettura = collections.defaultdict(lambda: -1)          # (core, valore) -> ultima emissione che lo legge
    for z in nodi:
        for x in z.legge:
            fine_lettura[(z.core, x)] = max(fine_lettura[(z.core, x)], z.t)
    stato = collections.defaultdict(set)
    for x, o in P.padrone.items():
        stato[o].add(x)
        for c in P.copie[x]:
            stato[c].add(x)
    vite = collections.defaultdict(list)                        # core -> (inizio, fine, valore)
    uscite = {x for _n, _w, xs in W.uscite for x in xs}
    for z in nodi:
        if z.tipo == 'op' and z.scrive is not None:
            fine = INF if z.scrive in uscite else fine_lettura[(z.core, z.scrive)]
            vite[z.core].append((z.t, max(fine, z.t), z.scrive))
        elif z.tipo == 'invio':
            vite[z.dest].append((z.t, fine_lettura[(z.dest, z.x)], z.x))
    tutti = set(vite) | set(stato) | set(P.cost) | set(P.ingr)
    for c in sorted(tutti):
        reg = {}
        fissi = list(sorted(stato.get(c, ()))) + sorted(P.cost.get(c, {})) + sorted(P.ingr.get(c, ()))
        for x in fissi:
            reg[x] = len(reg)
        prossimo = len(reg)
        liberi, occupati = [], []                              # heap di registri; heap di (fine, registro)
        for inizio, fine, x in sorted(vite[c], key=lambda v: (v[0], v[2])):
            while occupati and occupati[0][0] <= inizio:
                heapq.heappush(liberi, heapq.heappop(occupati)[1])
            if liberi:
                r = heapq.heappop(liberi)
            else:
                r, prossimo = prossimo, prossimo + 1
            reg[x] = r
            heapq.heappush(occupati, (fine, r))
        n = max(reg.values(), default=-1) + 1
        P.registri_usati[c] = n
        if n > 2048:
            if ferma:
                raise ErroreRegistri(f'core {c}: {n} registri, più di 2.048')
        for x, r in reg.items():
            P.reg[(c, x)] = r
