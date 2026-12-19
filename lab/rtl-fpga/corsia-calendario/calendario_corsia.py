"""Corsia veloce con il CALENDARIO VERO (non un limite). Usa da fuori, senza modificarli, il compilatore della fase 2
(`compila_fpga`, `compila`, `calendario.pianifica`) e il passo goloso del giro 4 (`luce-giro4/corsia/corsia.py`).

Cosa fa, per ogni FPGA (come corsia.py, dentro la compilazione, così il grafo non resta in memoria):
1. calendario di oggi (compilatore vero, L = 14): VCPL di oggi;
2. passo goloso di corsia.py sul grafo vero: l'insieme di nodi veloci della riga migliore (quello del giro 4);
3. le istruzioni di quei nodi (non LLD/LST, che restano nel core della loro memoria) vanno nella corsia: si rifà il
   grafo con `calendario.pianifica` (vero, con una divisione dove quelle istruzioni hanno il core della corsia),
   così invii, copie delle parole di stato e scritture nascono dalle regole vere del compilatore;
4. calendario a lista con latenza per core (`calendario_lista`): stesse regole di `calendario._calendario`
   (priorità = cammino fino alla fine, un nodo per ciclo per core, rete del toro con i collegamenti e gli arrivi),
   più: latenza Lf nei core veloci; la corsia ha `nf` posti di emissione per ciclo; invio fra corsia e core normali
   su un collegamento diretto di `salto` cicli (un arrivo per ciclo per core normale, `nf` per la corsia);
5. controllo indipendente del calendario (`verifica`): ogni arco rispettato, posti per ciclo, collegamenti, arrivi;
   e controllo che con la corsia vuota `calendario_lista` ridà ESATTAMENTE i tempi del compilatore.

Varianti (`--varianti corsia:invio,...`), invio:
- `isa`: ISA di oggi. Un valore che passa a un altro core (anche da/verso la corsia) è un'istruzione SEND nel core di
  chi lo produce: parte dopo la latenza del produttore (L o Lf) e arriva dopo L + salti + 1 (core normale) o
  Lf + salto + 1 (corsia).
- `fuso`: un SEND può partire il ciclo dopo il suo produttore nello stesso core (il risultato va in rete da un
  passaggio diretto della pipeline): da un nodo normale a un nodo veloce costa 1 + L + salto + 1, da veloce a normale
  1 + Lf + salto + 1 (il modello del giro 4 contava L + salto e Lf + salto). Cambia l'hardware: il confronto giusto è con il calendario di oggi
  rifatto anche lui con `fuso` (scritto nel `.json`: `vcpl_fuso_senza_corsia`).
Corsia: `gruppo` = nf core veloci che condividono i registri (un solo core largo nf, Lf fra due nodi
veloci qualunque, come il modello); `separati` = nf core veloci da 1 posto ciascuno, un valore fra due core veloci
diversi è un SEND (Lf + salto_ff + 1).

Uso: venv/python calendario_corsia.py CHIP.fnx F K USCITA.json [--Lf 2] [--nf 8] [--salto 2] [--salto-ff 1]
     [--varianti gruppo:isa,gruppo:fuso,separati:isa,separati:fuso] [--registri]
"""
import argparse
import collections
import hashlib
import heapq
import json
import os
import resource
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(QUI, '..')
F2 = os.path.join(RTL, 'fase2')
sys.path[:0] = [os.path.join(F2, 'compilatore'), os.path.join(F2, 'motore'), os.path.join(F2, 'analisi'),
                os.path.join(RTL, 'fase1', 'fnxir'), os.path.join(RTL, 'luce-giro4', 'corsia')]
import calendario  # noqa: E402
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import corsia as CORSIA  # noqa: E402
import fnx  # noqa: E402
from dividi import Divisione  # noqa: E402

MEMORIA = ('LLD', 'LST')
INVII = ('invio', 'copia')
ULTIMO = []


# ---------------------------------------------------------------- 2. insieme dei nodi veloci (passo del giro 4)

def insieme_veloce(nodi, L, Lf, nf, salto):
    """Rifà `corsia.analizza` (non modificato) e ricostruisce l'insieme di nodi veloci della riga migliore: l'insieme
    cresce soltanto (veloce.update), quindi basta segnare cosa entra a ogni passo (`Modello.imposta`)."""
    aggiunte, visti = [], set()
    originale = CORSIA.Modello.imposta

    def segna(self, veloce):
        nuovi = [n for n in veloce if n not in visti]
        visti.update(nuovi)
        aggiunte.append(nuovi)
        return originale(self, veloce)
    CORSIA.Modello.imposta = segna
    try:
        righe, carico0, fermata = CORSIA.analizza(nodi, L, Lf, nf, salto)
    finally:
        CORSIA.Modello.imposta = originale
    i = min(range(len(righe)), key=lambda j: righe[j]['limite'])     # come corsia.py: il primo minimo
    veloce = set()
    for a in aggiunte[:i + 1]:
        veloce.update(a)
    assert len(veloce) == righe[i]['veloci'], (len(veloce), righe[i])
    return veloce, righe[i], righe[0], fermata, len(righe)


# ---------------------------------------------------------------- 3. grafo vero con la corsia

def piano_senza_calendario(W, div, L, esporta):
    """`calendario.pianifica` vero, senza il suo calendario e i registri (li fa `calendario_lista`)."""
    cal, reg = calendario._calendario, calendario._registri
    calendario._calendario = lambda P, NX, NY, L: None
    calendario._registri = lambda P, W: None
    try:
        return calendario.pianifica(W, div, L, esporta)
    finally:
        calendario._calendario, calendario._registri = cal, reg


def divisione_con_corsia(W, div, nodi, veloce, modo, nf):
    """Divisione nuova: le istruzioni dei nodi veloci (op, non LLD/LST) nella corsia. Core della corsia: NX*NY (gruppo)
    o NX*NY + j (separati, j scelto da `assegna_separati`)."""
    base = div.NX * div.NY
    I = W.istr
    ks = [nodi[n].k for n in veloce if nodi[n].tipo == 'op' and I[nodi[n].k]['nome'] not in MEMORIA]
    tolti = {'scrivi': sum(1 for n in veloce if nodi[n].tipo == 'scrivi'),
             'memoria': sum(1 for n in veloce if nodi[n].tipo == 'op' and I[nodi[n].k]['nome'] in MEMORIA)}
    core = dict(div.core)
    if modo == 'gruppo':
        for k in ks:
            core[k] = base
    else:
        for k, j in assegna_separati(nodi, veloce, ks, nf).items():
            core[k] = base + j
    d2 = Divisione(core, div.mem_core, div.NX, div.NY, div.k, div.km1, div.secondi)
    return d2, len(ks), tolti


def assegna_separati(nodi, veloce, ks, nf):
    """Core veloce di ogni istruzione veloce (variante `separati`): in ordine topologico, il core del predecessore
    veloce più vicino se non è troppo carico (1,25 × la media finale), altrimenti il meno carico."""
    kset = set(ks)
    per_k = {z.k: z for z in nodi if z.tipo == 'op' and z.k in kset}
    pred = collections.defaultdict(list)
    for z in nodi:
        for s, _c in z.succ:
            pred[s.n].append(z)
    tetto = 1.25 * len(ks) / nf + 1
    carico = [0] * nf
    dove = {}
    for z in CORSIA.ordine_topologico(nodi):
        if z.tipo != 'op' or z.k not in kset:
            continue
        cand = []
        for p in pred[z.n]:                       # predecessore diretto o tramite un invio
            q = p
            if p.tipo == 'invio':
                q = next((r for r in pred[p.n]), None)
            if q is not None and q.tipo == 'op' and q.k in dove:
                cand.append(dove[q.k])
        cand = [j for j in cand if carico[j] < tetto]
        j = collections.Counter(cand).most_common(1)[0][0] if cand else min(range(nf), key=lambda x: carico[x])
        dove[z.k] = j
        carico[j] += 1
    assert set(dove) == kset and set(per_k) == kset
    return dove


def assegna_da_gruppo(Pg, Rg, nf):
    """Piano B 3 per `separati`: il calendario `gruppo` (nf posti, registri in comune) emette al massimo nf istruzioni
    della corsia per ciclo; qui le si dà, ciclo per ciclo, a nf core veloci separati, preferendo il core dove sta già
    un produttore veloce dei suoi operandi (meno SEND fra core veloci). Rende {istruzione: core veloce j}."""
    op = {z.n for z in Pg.nodi if z.tipo == 'op' and Rg.veloce(z.core)}
    pred = collections.defaultdict(list)
    for z in Pg.nodi:
        if z.n in op:
            for s, _c in Rg.succ[z.n]:
                if s.n in op:
                    pred[s.n].append(z)
    per_t = collections.defaultdict(list)
    for n in op:
        per_t[Pg.nodi[n].t].append(Pg.nodi[n])
    dove, carico = {}, [0] * nf
    for t in sorted(per_t):
        liberi = set(range(nf))
        for z in sorted(per_t[t], key=lambda z: (-z.prio, z.n)):
            pref = collections.Counter(dove[p.k] for p in pred[z.n] if p.k in dove)
            j = next((j for j, _c in pref.most_common() if j in liberi), None)
            if j is None:
                j = min(liberi, key=lambda x: (carico[x], x))
            liberi.discard(j)
            dove[z.k] = j
            carico[j] += 1
    return dove


def divisione_da_gruppo(div, dove):
    base = div.NX * div.NY
    core = dict(div.core)
    for k, j in dove.items():
        core[k] = base + j
    return Divisione(core, div.mem_core, div.NX, div.NY, div.k, div.km1, div.secondi)


# ---------------------------------------------------------------- 4. calendario a lista con latenza per core

class Regole:
    """Latenze e posti di un piano (grafo di `pianifica`) con la corsia. Gli archi del grafo vero sono di tre tipi
    (calendario.py): dato (contributo L: il valore è nel registro dopo la pipeline di chi lo produce), arrivo di un
    invio/copia (L + h + 1) e ordine (0 o 1). Qui si ricalcolano con la latenza del core di chi produce."""

    def __init__(self, P, NX, NY, L, Lf, nf, salto, invio, salto_ff):
        self.NX, self.NY, self.L, self.Lf, self.nf = NX, NY, L, Lf, nf
        self.base = NX * NY
        self.salto, self.invio, self.salto_ff = salto, invio, salto_ff
        nodi = P.nodi
        for z in nodi:                                    # h vero degli invii (pianifica usa salti() sul toro)
            if z.tipo in INVII:
                z.h = self.h(z.core, z.dest)
        self.succ = []
        for z in nodi:
            v = []
            for s, c in z.succ:
                if c in (0, 1):
                    v.append((s, c))
                elif c == L:                              # dato
                    if self.invio == 'fuso' and s.tipo in INVII and s.core == z.core:
                        v.append((s, 1))
                    else:
                        v.append((s, self.pipe(z.core)))
                else:                                     # arrivo di un invio/copia (pianifica: L + h_toro + 1)
                    assert z.tipo == 'invio', (z.tipo, c)
                    v.append((s, self.durata(z)))
            self.succ.append(v)

    def veloce(self, c):
        return c >= self.base

    def pipe(self, c):
        return self.Lf if self.veloce(c) else self.L

    def h(self, a, b):
        if self.veloce(a) and self.veloce(b):
            return self.salto_ff
        if self.veloce(a) or self.veloce(b):
            return self.salto
        return calendario.salti(a, b, self.NX, self.NY)

    def durata(self, z):
        """dal ciclo di emissione a quando il risultato si può usare (come `calendario._calendario` per il VCPL)"""
        if z.tipo in INVII:
            return self.pipe(z.core) + z.h + 1
        return self.pipe(z.core)

    def posti(self, c, modo):
        return self.nf if (self.veloce(c) and modo == 'gruppo') else 1

    def arrivi(self, c, modo):
        return self.nf if (self.veloce(c) and modo == 'gruppo') else 1

    def toro(self, z):
        return not self.veloce(z.core) and not self.veloce(z.dest)


def calendario_lista(P, R, modo, extra=None):
    """Come `calendario._calendario` (stesso ordine dei core, stessa priorità, stessa regola "+1 dopo un nodo dello
    stesso core", stessa rete del toro), con latenze per core (`R`), più posti nella corsia e collegamenti diretti
    corsia <-> core normali (`salto` cicli, arrivi contati per core). Scrive z.t e rende il VCPL."""
    nodi = P.nodi
    succ = R.succ
    ordine, pred = [], [z.pred for z in nodi]
    pronti = [z for z in nodi if z.pred == 0]
    while pronti:
        z = pronti.pop()
        ordine.append(z)
        for s, _c in z.succ:
            pred[s.n] -= 1
            if pred[s.n] == 0:
                pronti.append(s)
    assert len(ordine) == len(nodi), 'dipendenze in cerchio'
    for z in reversed(ordine):
        z.prio = max([R.durata(z) + (extra.get(z.n, 0) if extra else 0)] + [c + s.prio for s, c in succ[z.n]])
    pronto = [0] * len(nodi)
    manca = [z.pred for z in nodi]
    attesa = [(0, -z.prio, z.n) for z in nodi if z.pred == 0]
    heapq.heapify(attesa)
    libero = collections.defaultdict(list)
    collegamenti = set()
    arrivi = collections.Counter()                   # (ciclo, core di arrivo) -> arrivi
    fatti, t = 0, 0
    while fatti < len(nodi):
        while attesa and attesa[0][0] <= t:
            _r, p, n = heapq.heappop(attesa)
            heapq.heappush(libero[nodi[n].core], (p, n))
        for c in list(libero):
            h = libero[c]
            scartati, emessi = [], []
            posti = R.posti(c, modo)
            while h and len(emessi) < posti:
                p, n = heapq.heappop(h)
                z = nodi[n]
                if z.tipo in INVII:
                    if R.toro(z):
                        via = calendario._percorso(z.core, z.dest, R.NX, R.NY)
                        usa = {(t + R.L + i, nodo, d) for i, (nodo, d) in enumerate(via)}
                        arr = (t + R.L + len(via), z.dest)
                        if usa & collegamenti or arrivi[arr] >= 1:
                            scartati.append((p, n))
                            continue
                        collegamenti |= usa
                    else:                            # collegamento diretto corsia <-> core normale (o fra core veloci)
                        arr = (t + R.pipe(z.core) + z.h, z.dest)
                        if arrivi[arr] >= R.arrivi(z.dest, modo):
                            scartati.append((p, n))
                            continue
                    arrivi[arr] += 1
                emessi.append(z)
            for x in scartati:
                heapq.heappush(h, x)
            if not h:
                del libero[c]
            for e in emessi:
                e.t = t
                fatti += 1
            for e in emessi:
                for s, contributo in succ[e.n]:
                    pronto[s.n] = max(pronto[s.n], t + contributo)
                    manca[s.n] -= 1
                    if manca[s.n] == 0:
                        heapq.heappush(attesa, (max(pronto[s.n], t + 1 if s.core == e.core else t), -s.prio, s.n))
        if libero:
            t += 1
        elif attesa:
            t = max(t + 1, attesa[0][0])
        elif fatti < len(nodi):
            raise RuntimeError('nodi mai pronti')
    return max([1] + [z.t + R.durata(z) for z in nodi])


def limite(P, R, modo):
    """Limite sotto il quale nessun calendario di QUESTO grafo con QUESTE regole può scendere (come
    `limite_calendario.py`, con le latenze vere di `R`): cammino più lungo; per ogni core la regola di Jackson
    (posti per ciclo, teste e code dal grafo; con nf posti: testa minima + ceil(n / nf) - 1 + coda minima, valido
    ma debole).
    La rete non è contata. Rende (limite, cammino, core peggiore: valore)."""
    nodi = P.nodi
    ordine = CORSIA.ordine_topologico(nodi)
    testa = [0] * len(nodi)
    for z in ordine:
        for s, c in R.succ[z.n]:
            testa[s.n] = max(testa[s.n], testa[z.n] + c)
    coda = [0] * len(nodi)
    for z in reversed(ordine):
        coda[z.n] = max([R.durata(z)] + [c + coda[s.n] for s, c in R.succ[z.n]])
    cammino = max(coda)
    per_core = collections.defaultdict(list)
    for z in nodi:
        per_core[z.core].append((testa[z.n], coda[z.n]))
    peggiore, val = None, 0
    for c, v in per_core.items():
        w = R.posti(c, modo)
        if w == 1:
            j = CORSIA.jackson_uno(v)
        else:                        # w posti: n nodi chiedono almeno ceil(n / w) cicli dopo la testa più piccola
            j = min(t for t, _q in v) + -(-len(v) // w) - 1 + min(q for _t, q in v)
        if j > val:
            peggiore, val = c, j
    return max(cammino, val), cammino, {'core': peggiore - R.base if R.veloce(peggiore) else peggiore,
                                        'corsia': R.veloce(peggiore), 'valore': val}


def catena_critica(P, R):
    """Dal nodo che finisce per ultimo, all'indietro per il predecessore che lo rende pronto più tardi: rende la lista
    (nodo, cicli di attesa dopo che era pronto)."""
    nodi = P.nodi
    pred = collections.defaultdict(list)
    for z in nodi:
        for s, c in R.succ[z.n]:
            pred[s.n].append((z, c))
    z = max(nodi, key=lambda z: z.t + R.durata(z))
    out = []
    while pred[z.n]:
        p, c = max(pred[z.n], key=lambda pc: pc[0].t + pc[1])
        out.append((z, z.t - (p.t + c)))
        z = p
    out.append((z, z.t))
    return out


def migliora(P, R, modo, giri):
    """Piano B del calendario a lista (la priorità "cammino fino alla fine" non vede quando un nodo diventa pronto):
    a ogni giro, ai nodi della catena critica che hanno aspettato un posto si aggiunge l'attesa alla priorità (che
    passa ai predecessori), e si rifà il calendario. Si tiene il migliore (rifatto alla fine, così z.t è il suo).
    Rende (VCPL migliore, VCPL a ogni giro)."""
    extra = collections.Counter()
    storia = []
    migliore, extra_m = None, None
    for _ in range(giri + 1):
        v = calendario_lista(P, R, modo, extra)
        storia.append(v)
        if migliore is None or v < migliore:
            migliore, extra_m = v, dict(extra)
        for z, att in catena_critica(P, R):
            if att > 0:
                extra[z.n] += att
    v = calendario_lista(P, R, modo, extra_m)
    assert v == migliore
    return v, storia


def affina(W, div, L, esporta, P0, veloce, modo, invio, a, partenza):
    """Piano B 2: l'insieme dei nodi veloci scelto dal modello non sa i costi veri (SEND, rete, posti). A ogni passo si
    mettono nella corsia le istruzioni dei core normali sulla catena critica del calendario vero (non LLD/LST), si rifà
    il grafo con `pianifica` e il calendario (con `migliora`, `a.migliora_affina` giri); si tiene il migliore. Si ferma
    dopo `a.affina` passi o quando il migliore (con gli stessi giri) non scende da `a.pazienza` passi o non resta niente
    da spostare. Rende (VCPL migliore, istruzioni nella corsia, storia, piano e regole del migliore); storia[0] è la
    partenza con `a.migliora` giri, storia[1] la stessa con `a.migliora_affina` giri."""
    I = W.istr
    nodo_di = {z.k: z.n for z in P0.nodi if z.tipo == 'op'}
    ks = {P0.nodi[n].k for n in veloce if P0.nodi[n].tipo == 'op' and I[P0.nodi[n].k]['nome'] not in MEMORIA}
    P, R, v, giri0 = partenza
    migliore = (v, set(ks), P, R, giri0)
    # la fermata confronta calendari fatti con gli stessi giri di `migliora` (la partenza ne ha di più)
    pari, _st = migliora(P, R, modo, a.migliora_affina)
    storia, fermi = [v, pari], 0
    for _ in range(a.affina):
        nuovi = {z.k for z, _att in catena_critica(P, R)
                 if z.tipo == 'op' and not R.veloce(z.core) and I[z.k]['nome'] not in MEMORIA} - ks
        if not nuovi:
            break
        ks |= nuovi
        d2, _n, _t = divisione_con_corsia(W, div, P0.nodi, {nodo_di[k] for k in ks}, modo, a.nf)
        P = piano_senza_calendario(W, d2, L, esporta)
        R = Regole(P, div.NX, div.NY, L, a.Lf, a.nf, a.salto, invio, a.salto_ff)
        v, _st = migliora(P, R, modo, a.migliora_affina)
        storia.append(v)
        if v < migliore[0]:
            migliore = (v, set(ks), P, R, a.migliora_affina)
        if v < pari:
            pari, fermi = v, 0
        else:
            fermi += 1
            if fermi >= a.pazienza:
                break
    v, ks, P, R, giri = migliore
    # rifà il calendario del migliore (z.t del migliore, per la verifica), con gli stessi giri di `migliora`
    v2, _st = migliora(P, R, modo, giri)
    assert v2 == v, (v2, v)
    return v, len(ks), storia, P, R


# ---------------------------------------------------------------- 5. controllo indipendente

def verifica(P, R, modo, vcpl):
    """Ricontrolla da capo il calendario scritto in z.t, senza usare il codice del calendario: ogni arco, i posti per
    ciclo e per core, i collegamenti del toro, gli arrivi per ciclo e per core, il VCPL. Rende il numero di errori."""
    nodi = P.nodi
    err = collections.Counter()
    for z in nodi:
        for s, c in R.succ[z.n]:
            if s.t < z.t + c:
                err['arco'] += 1
            if s.core == z.core and s.t <= z.t:
                err['stesso core, stesso ciclo'] += 1
    usati = collections.Counter((z.core, z.t) for z in nodi)
    for (c, _t), n in usati.items():
        if n > R.posti(c, modo):
            err['posti'] += 1
    link, arr = collections.Counter(), collections.Counter()
    for z in nodi:
        if z.tipo not in INVII:
            continue
        if R.toro(z):
            x, y = z.core % R.NX, z.core // R.NX
            i = 0
            for direz, passi in (('x', (z.dest % R.NX - x) % R.NX), ('y', (z.dest // R.NX - y) % R.NY)):
                for _ in range(passi):
                    link[(z.t + R.L + i, y * R.NX + x, direz)] += 1
                    i += 1
                    if direz == 'x':
                        x = (x + 1) % R.NX
                    else:
                        y = (y + 1) % R.NY
            assert i == z.h
            arr[(z.t + R.L + i, z.dest)] += 1
        else:
            arr[(z.t + R.pipe(z.core) + z.h, z.dest)] += 1
    err['collegamenti'] = sum(1 for v in link.values() if v > 1)
    err['arrivi'] = sum(1 for (t, d), v in arr.items() if v > R.arrivi(d, modo))
    if vcpl != max([1] + [z.t + R.durata(z) for z in nodi]):
        err['vcpl'] += 1
    return {k: v for k, v in err.items() if v}


# ---------------------------------------------------------------- tutto insieme, per una FPGA

def misura_fpga(W, div, L, esporta, P0, a):
    """P0: il piano vero del compilatore (con i tempi). Rende un dizionario con tutti i numeri della FPGA, una voce per
    ogni variante (corsia:invio) in `varianti`."""
    t0 = time.time()
    out = {'vcpl_oggi': P0.vcpl, 'nodi_oggi': len(P0.nodi)}
    # controllo: corsia vuota -> gli stessi tempi del compilatore
    Pv = piano_senza_calendario(W, div, L, esporta)
    Rv = Regole(Pv, div.NX, div.NY, L, a.Lf, a.nf, a.salto, 'isa', a.salto_ff)
    v0 = calendario_lista(Pv, Rv, 'gruppo')
    uguali = v0 == P0.vcpl and len(Pv.nodi) == len(P0.nodi) and all(x.t == y.t for x, y in zip(Pv.nodi, P0.nodi))
    out['controllo_senza_corsia'] = 'ok' if uguali else f'DIVERSO: {v0} contro {P0.vcpl}'
    assert uguali, out['controllo_senza_corsia']
    if a.migliora:                                    # il piano B vale anche per il calendario di oggi: confronto giusto
        vm, storia = migliora(Pv, Rv, 'gruppo', a.migliora)
        out['oggi_migliorato'] = {'vcpl': vm, 'giri': storia, 'verifica': verifica(Pv, Rv, 'gruppo', vm)}
    if any(v.endswith(':fuso') for v in a.varianti):
        Rf = Regole(Pv, div.NX, div.NY, L, a.Lf, a.nf, a.salto, 'fuso', a.salto_ff)
        out['vcpl_fuso_senza_corsia'] = calendario_lista(Pv, Rf, 'gruppo')
        out['verifica_fuso_senza_corsia'] = verifica(Pv, Rf, 'gruppo', out['vcpl_fuso_senza_corsia'])
        if a.migliora:
            vm, storia = migliora(Pv, Rf, 'gruppo', a.migliora)
            out['fuso_senza_corsia_migliorato'] = {'vcpl': vm, 'giri': storia, 'verifica': verifica(Pv, Rf, 'gruppo', vm)}
    del Pv, Rv
    # insieme veloce del giro 4
    veloce, riga, riga0, fermata, passi = insieme_veloce(P0.nodi, L, a.Lf, a.nf, a.salto)
    out.update(modello_limite_oggi=riga0['limite'], modello_riga=riga, modello_fermata=fermata, modello_passi=passi,
               modello_trovato=round(P0.vcpl / riga['limite'], 3), nodi_veloci_modello=len(veloce))
    out['varianti'] = {}
    finale_gruppo = {}
    for var in a.varianti:
        modo, invio = var.split(':')
        d2, n_istr, tolti = divisione_con_corsia(W, div, P0.nodi, veloce, modo, a.nf)
        P = piano_senza_calendario(W, d2, L, esporta)
        R = Regole(P, div.NX, div.NY, L, a.Lf, a.nf, a.salto, invio, a.salto_ff)
        v = calendario_lista(P, R, modo)
        m = {'istruzioni_corsia': n_istr, 'tolti': tolti, 'verifica': verifica(P, R, modo, v)}
        ULTIMO[:] = [P, R, v]                                 # per prova_verifica.py
        tipi = collections.Counter((z.tipo, 'corsia' if R.veloce(z.core) else 'normale') for z in P.nodi)
        m['nodi'] = {f'{t} {c}': n for (t, c), n in sorted(tipi.items())}
        m['vcpl_corsia'] = v
        lim, _c, peg = limite(P, R, modo)           # limite del grafo con queste regole (non dipende dal calendario)
        m['limite'], m['limite_core_peggiore'] = lim, peg
        m['distacco'] = round(v / lim, 3)
        assert v >= lim, (v, lim)
        if a.migliora:
            vm, storia = migliora(P, R, modo, a.migliora)
            assert vm >= lim, (vm, lim)
            m['migliorato'] = {'vcpl': vm, 'guadagno': round(P0.vcpl / vm, 3), 'giri': storia,
                               'guadagno_contro_oggi_migliorato': round(out['oggi_migliorato']['vcpl'] / vm, 3),
                               'verifica': verifica(P, R, modo, vm)}
            if invio == 'fuso':
                m['migliorato']['guadagno_contro_fuso_senza_corsia_migliorato'] = round(
                    out['fuso_senza_corsia_migliorato']['vcpl'] / vm, 3)
        m['guadagno'] = round(P0.vcpl / v, 3)
        if invio == 'fuso':
            m['guadagno_contro_fuso_senza_corsia'] = round(out['vcpl_fuso_senza_corsia'] / v, 3)
        carico = collections.Counter(z.core for z in P.nodi)
        m['carico_max_normale'] = max(n for c, n in carico.items() if not R.veloce(c))
        m['carico_corsia_max'] = max([0] + [n for c, n in carico.items() if R.veloce(c)])   # 0: corsia vuota
        m['cammino'] = _c                                     # cammino più lungo con le latenze vere (da `limite`)
        if a.registri:
            calendario._conta_registri(P, W)
            m['registri_corsia'] = {c - R.base: n for c, n in P.registri_usati.items() if R.veloce(c)}
            m['registri_max_normale'] = max(n for c, n in P.registri_usati.items() if not R.veloce(c))
        if a.affina:
            va, nk, storia, Pa, Ra = affina(W, div, L, esporta, P0, veloce, modo, invio, a,
                                            (P, R, m['migliorato']['vcpl'] if a.migliora else v, a.migliora))
            m['affinato'] = {'vcpl': va, 'istruzioni_corsia': nk, 'passi': storia, 'verifica': verifica(Pa, Ra, modo, va),
                             'limite': limite(Pa, Ra, modo)[0]}
            assert va >= m['affinato']['limite'], (va, m['affinato']['limite'])
            base_o = out['oggi_migliorato']['vcpl'] if a.migliora else P0.vcpl
            m['affinato']['guadagno_contro_oggi_migliorato'] = round(base_o / va, 3)
            if invio == 'fuso' and a.migliora:
                m['affinato']['guadagno_contro_fuso_senza_corsia_migliorato'] = round(
                    out['fuso_senza_corsia_migliorato']['vcpl'] / va, 3)
            if modo == 'gruppo' and a.da_gruppo:
                finale_gruppo[invio] = (Pa, Ra)
            del Pa, Ra
        out['varianti'][var] = m
        del P, R
    for invio, (Pg, Rg) in sorted(finale_gruppo.items()):     # piano B 3: separati dal calendario gruppo migliore
        dove = assegna_da_gruppo(Pg, Rg, a.nf)
        del Pg, Rg
        P = piano_senza_calendario(W, divisione_da_gruppo(div, dove), L, esporta)
        R = Regole(P, div.NX, div.NY, L, a.Lf, a.nf, a.salto, invio, a.salto_ff)
        v = calendario_lista(P, R, 'separati')
        lim = limite(P, R, 'separati')[0]
        vm, storia = migliora(P, R, 'separati', a.migliora)
        assert vm >= lim, (vm, lim)
        base = (out['fuso_senza_corsia_migliorato']['vcpl'] if invio == 'fuso' else out['oggi_migliorato']['vcpl'])
        out['varianti'][f'separati_da_gruppo:{invio}'] = {
            'istruzioni_corsia': len(dove), 'vcpl_corsia': v, 'limite': lim, 'vcpl_migliorato': vm, 'giri': storia,
            'verifica': verifica(P, R, 'separati', vm), 'carico_corsia': collections.Counter(dove.values()),
            'guadagno_migliorato': round(base / vm, 3)}
        del P, R
    finale_gruppo.clear()
    out['secondi'] = round(time.time() - t0, 1)
    out['memoria_max_mb'] = round(resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1024)
    return out


def main(argv=None):
    p = argparse.ArgumentParser()
    p.add_argument('fnx')
    p.add_argument('F', type=int)
    p.add_argument('k', type=int)
    p.add_argument('uscita')
    p.add_argument('--L', type=int, default=14)
    p.add_argument('--Lf', type=int, default=2)
    p.add_argument('--nf', type=int, default=8)
    p.add_argument('--salto', type=int, default=2)
    p.add_argument('--salto-ff', dest='salto_ff', type=int, default=1)
    p.add_argument('--varianti', default='gruppo:isa', help='corsia:invio separati da virgole; corsia gruppo o '
                   'separati, invio isa o fuso')
    p.add_argument('--migliora', type=int, default=0, help='giri del piano B del calendario (`migliora`)')
    p.add_argument('--affina', type=int, default=0, help='passi del piano B 2 (`affina`)')
    p.add_argument('--migliora-affina', dest='migliora_affina', type=int, default=5)
    p.add_argument('--pazienza', type=int, default=8)
    p.add_argument('--da-gruppo', dest='da_gruppo', action='store_true',
                   help='piano B 3: separati assegnati dal calendario gruppo migliore (serve --affina e --migliora)')
    p.add_argument('--registri', action='store_true', help='conta i registri usati (corsia e core normali)')
    a = p.parse_args(argv)
    a.varianti = a.varianti.split(',')
    if a.da_gruppo and not (a.affina and a.migliora and any(v.startswith('gruppo:') for v in a.varianti)):
        p.error('--da-gruppo serve con --affina, --migliora e una variante gruppo:')
    assert all(v in ('gruppo:isa', 'gruppo:fuso', 'separati:isa', 'separati:fuso') for v in a.varianti), a.varianti
    testo = open(a.fnx).read()
    sha = hashlib.sha256(testo.encode()).hexdigest()[:16]
    f = fnx.leggi_testo(testo)
    del testo
    misure = []
    originale = compila.pianifica

    def avvolta(W, div, L, esporta=None, solo_conto=False):
        P0 = originale(W, div, L, esporta, solo_conto)
        if not solo_conto:
            m = misura_fpga(W, div, L, esporta, P0, a)
            misure.append(m)
            print(json.dumps({x: y for x, y in m.items() if x not in ('modello_riga',)}), flush=True)
        return P0
    compila.pianifica = avvolta
    _d, _p, info = compila_fpga.compila_fpga(f, a.F, k=a.k, L=a.L, catene=True, sposta=False)
    compila.pianifica = originale
    out = dict(chip=a.fnx, sha=sha, F=a.F, k=a.k, L=a.L, Lf=a.Lf, nf=a.nf, salto=a.salto, salto_ff=a.salto_ff,
               varianti=a.varianti, vcpl_compilatore=info['vcpl'], fpga=misure)
    json.dump(out, open(a.uscita, 'w'), indent=1)


if __name__ == '__main__':
    main()
