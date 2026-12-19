"""Passo 4 del piano (`docs/rtl-fpga/corsia-calendario/registri/PIANO.md`): calendario a lista della corsia con i
vincoli dei banchi per chi scrive. Stesse regole di `calendario_corsia.calendario_lista` (copiate qui, il file non si
modifica) più, per ogni core della corsia:
- posto scelto all'emissione: un nodo che scrive un valore va nel posto s e il valore nel banco 8 + s (il banco con
  meno registri vivi fra i posti liberi); lo `scrivi` va nel posto del banco della sua parola di stato, fissato prima;
- porta d'arrivo scelta all'emissione del SEND (al ciclo di arrivo, al più un arrivo per porta); la `copia` nella
  porta del banco della sua copia di stato, fissato prima;
- valori fissi (stato, costanti, ingressi) in banchi scelti prima del calendario (il meno pieno, a turno);
- letture: per ogni campo (a, b, c, d sulle copie 0-3; con 2 copie a, c sulla 0 e b, d sulla 1) al più un indirizzo
  diverso per banco per ciclo; un nodo che lo violerebbe aspetta il ciclo dopo;
- tetto di `PROF` registri per banco (un registro si libera dopo l'ultima lettura nel core, come il compilatore):
  un nodo che lo supererebbe aspetta; se il calendario si ferma, errore (`ErroreTetto`).
Con 2 copie un'istruzione che legge due indirizzi diversi dello stesso banco su campi della stessa copia non si
potrebbe mai emettere: la si emette e si conta come "copia mancante" (servirebbe un'istruzione di copia in più, non
messa in calendario: il VCPL di quella variante è quindi un po' ottimista, ed è scritto).

`verifica_banchi` ricontrolla tutto da capo dal calendario finale (z.t, posti e porte), con un'altra strada.
"""
import collections
import heapq
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
import calendario_corsia as CC  # noqa: E402
import calendario  # noqa: E402
from porte import scansione  # noqa: E402

INF = float('inf')
PB = 8                                  # primo banco dei posti
CAMPI = 'abcd'


class ErroreTetto(Exception):
    pass


class Opzioni:
    ncop = 4
    prof = 256
    porte = 8                          # porte d'arrivo (e banchi degli arrivi) per core della corsia
    posti = 8                          # posti (e banchi dei posti) per core della corsia
    giri_morti = 2000                  # cicli senza emissioni con nodi in attesa: calendario fermo


OPZ = Opzioni()
ULTIMO = {}                             # id(P) -> assegnazione dell'ultimo calendario (posti, porte, banchi)


def letture(z):
    """[(campo, valore)] con i campi fisici (porte.py controlla l'ordine contro la codifica)"""
    if z.tipo == 'op':
        return list(zip(CAMPI, z.legge))
    if z.tipo == 'scrivi':
        return [('a', z.legge[0]), ('b', z.legge[0])]
    return [('a', z.legge[0])]


def copia(campo):
    i = CAMPI.index(campo)
    return i if OPZ.ncop == 4 else i % 2


def calendario_vincolato(P, R, modo, extra=None):
    nodi = P.nodi
    succ = R.succ
    corsie = sorted({z.core for z in nodi if R.veloce(z.core)})
    if not corsie:
        return ORIGINALE(P, R, modo, extra)
    cset = set(corsie)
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
    # ---- valori fissi nei banchi, prima del calendario
    banco = {}                                        # (corsia, valore) -> banco
    vivi = collections.Counter()                      # (corsia, banco) -> registri occupati
    for lc in corsie:
        st_p = sorted(x for x, o in P.padrone.items() if o == lc)
        st_c = sorted(x for x, cs in P.copie.items() if lc in cs)
        host = sorted(P.cost.get(lc, {})) + sorted(P.ingr.get(lc, ()))
        for x in st_c:
            b = min(range(OPZ.porte), key=lambda j: (vivi[(lc, j)], j))
            banco[(lc, x)] = b
            vivi[(lc, b)] += 1
        for x in st_p + host:
            b = min(range(PB, PB + OPZ.posti), key=lambda j: (vivi[(lc, j)], j))
            banco[(lc, x)] = b
            vivi[(lc, b)] += 1
    resta = collections.Counter()                     # (corsia, valore) -> letture nella corsia non ancora emesse
    for z in nodi:
        if z.core in cset:
            for x in {x for _f, x in letture(z)}:
                resta[(z.core, x)] += 1
    uscite = set(P.posto_uscita)
    posto, porta = {}, {}
    pronto = [0] * len(nodi)
    manca = [z.pred for z in nodi]
    attesa = [(0, -z.prio, z.n) for z in nodi if z.pred == 0]
    heapq.heapify(attesa)
    libero = collections.defaultdict(list)
    collegamenti = set()
    arrivi = collections.Counter()
    porte_usate = set()                               # (ciclo di arrivo, corsia, porta)
    copie_mancanti = 0
    fatti, t, morti = 0, 0, 0
    while fatti < len(nodi):
        while attesa and attesa[0][0] <= t:
            _r, p, n = heapq.heappop(attesa)
            heapq.heappush(libero[nodi[n].core], (p, n))
        n_prima = fatti
        for c in list(libero):
            h = libero[c]
            scartati, emessi = [], []
            posti = R.posti(c, modo)
            in_corsia = c in cset
            slot_liberi = set(range(OPZ.posti)) if in_corsia else None
            usati = {}                                # (banco, copia) -> valore letto in questo ciclo
            while h and len(emessi) < posti:
                p, n = heapq.heappop(h)
                z = nodi[n]
                scelta = {}
                if in_corsia:
                    # letture
                    ok, nuovi, manc = True, {}, 0
                    for f, x in letture(z):
                        b = banco[(c, x)]
                        key = (b, copia(f))
                        prima = usati.get(key, nuovi.get(key))
                        if prima is not None and prima != x:
                            if key in nuovi and key not in usati:
                                manc += 1             # solo con 2 copie: due campi della stessa copia
                                continue
                            ok = False
                            break
                        nuovi[key] = x
                    if not ok:
                        scartati.append((p, n))
                        continue
                    # posto
                    if z.tipo == 'scrivi':
                        s = banco[(c, z.scrive)] - PB
                        if s not in slot_liberi:
                            scartati.append((p, n))
                            continue
                    elif z.tipo == 'op' and z.scrive is not None:
                        cand = [s for s in slot_liberi if vivi[(c, PB + s)] < OPZ.prof]
                        if not cand:
                            scartati.append((p, n))
                            continue
                        s = min(cand, key=lambda s: (vivi[(c, PB + s)], s))
                    else:
                        s = min(slot_liberi)
                    scelta['posto'] = s
                    scelta['letture'] = nuovi
                    scelta['mancanti'] = manc
                if z.tipo in CC.INVII:
                    if R.toro(z):
                        via = calendario._percorso(z.core, z.dest, R.NX, R.NY)
                        usa = {(t + R.L + i, nodo, d) for i, (nodo, d) in enumerate(via)}
                        arr = (t + R.L + len(via), z.dest)
                        if usa & collegamenti or arrivi[arr] >= 1:
                            scartati.append((p, n))
                            continue
                        collegamenti |= usa
                    else:
                        arr = (t + R.pipe(z.core) + z.h, z.dest)
                        if z.dest in cset:
                            if z.tipo == 'copia':
                                j = banco[(z.dest, z.x)]
                                if (arr[0], z.dest, j) in porte_usate:
                                    scartati.append((p, n))
                                    continue
                            else:
                                cand = [j for j in range(OPZ.porte) if (arr[0], z.dest, j) not in porte_usate
                                        and vivi[(z.dest, j)] < OPZ.prof]
                                if not cand:
                                    scartati.append((p, n))
                                    continue
                                j = min(cand, key=lambda j: (vivi[(z.dest, j)], j))
                            scelta['porta'] = (arr[0], z.dest, j)
                        elif arrivi[arr] >= R.arrivi(z.dest, modo):
                            scartati.append((p, n))
                            continue
                    arrivi[arr] += 1
                # accettato: registra le scelte
                if 'posto' in scelta:
                    s = scelta['posto']
                    slot_liberi.discard(s)
                    posto[z.n] = s
                    usati.update(scelta['letture'])
                    copie_mancanti += scelta['mancanti']
                    if z.tipo == 'op' and z.scrive is not None:
                        banco[(c, z.scrive)] = PB + s
                        vivi[(c, PB + s)] += 1
                    for x in {x for _f, x in letture(z)}:
                        resta[(c, x)] -= 1
                        if resta[(c, x)] == 0 and x not in uscite and not _fisso(P, c, x):
                            vivi[(c, banco[(c, x)])] -= 1
                if 'porta' in scelta:
                    tc, lc, j = scelta['porta']
                    porte_usate.add(scelta['porta'])
                    porta[z.n] = j
                    if z.tipo == 'invio':
                        banco[(lc, z.x)] = j
                        vivi[(lc, j)] += 1
                emessi.append(z)
            for x in scartati:
                heapq.heappush(h, x)
            if not h:
                del libero[c]
            for e in emessi:
                e.t = t
                fatti += 1
            for e in emessi:
                for s2, contributo in succ[e.n]:
                    pronto[s2.n] = max(pronto[s2.n], t + contributo)
                    manca[s2.n] -= 1
                    if manca[s2.n] == 0:
                        heapq.heappush(attesa, (max(pronto[s2.n], t + 1 if s2.core == e.core else t), -s2.prio, s2.n))
        morti = 0 if fatti > n_prima else morti + 1
        if morti > OPZ.giri_morti:
            raise ErroreTetto(f'calendario fermo al ciclo {t}: {len(nodi) - fatti} nodi non emessi')
        if libero:
            t += 1
        elif attesa:
            t = max(t + 1, attesa[0][0])
        elif fatti < len(nodi):
            raise RuntimeError('nodi mai pronti')
    ULTIMO[id(P)] = {'posto': posto, 'porta': porta, 'banco': banco, 'copie_mancanti': copie_mancanti}
    return max([1] + [z.t + R.durata(z) for z in nodi])


def _fisso(P, c, x):
    return (P.padrone.get(x) == c or c in P.copie.get(x, ()) or x in P.cost.get(c, {}) or x in P.ingr.get(c, ()))


def verifica_banchi(P, R):
    """Ricontrolla dal calendario finale: posti unici per ciclo e scrittori nel banco del loro posto, porte uniche per
    ciclo di arrivo, ogni lettura con un indirizzo per banco e copia per ciclo, registri per banco <= PROF (scansione
    come il compilatore). Rende (errori, registri per banco, copie mancanti)."""
    A = ULTIMO[id(P)]
    posto, porta, banco = A['posto'], A['porta'], A['banco']
    nodi = P.nodi
    corsie = {z.core for z in nodi if R.veloce(z.core)}
    err = collections.Counter()
    occ = collections.Counter()
    for z in nodi:
        if z.core in corsie:
            occ[(z.core, z.t, posto[z.n])] += 1
            if z.tipo in ('scrivi',) or (z.tipo == 'op' and z.scrive is not None):
                if banco[(z.core, z.scrive)] != PB + posto[z.n]:
                    err['scrittore fuori dal suo banco'] += 1
    err['posto doppio'] = sum(1 for v in occ.values() if v > 1)
    occ = collections.Counter()
    for z in nodi:
        if z.tipo in CC.INVII and z.dest in corsie:
            ta = z.t + R.pipe(z.core) + z.h
            occ[(z.dest, ta, porta[z.n])] += 1
            if banco[(z.dest, z.x)] != porta[z.n]:
                err['arrivo fuori dal suo banco'] += 1
    err['porta doppia'] = sum(1 for v in occ.values() if v > 1)
    lett = collections.defaultdict(list)            # (core, ciclo, banco, copia) -> [(nodo, campo, valore)]
    for z in nodi:
        if z.core in corsie:
            for f, x in letture(z):
                lett[(z.core, z.t, banco[(z.core, x)], copia(f))].append((z.n, CAMPI.index(f), x))
    mancanti = 0
    for v in lett.values():
        per_nodo = collections.defaultdict(list)
        for n, i_f, x in sorted(v):
            per_nodo[n].append(x)
        # con 2 copie, un nodo che legge due indirizzi diversi sulla stessa copia ha una copia mancante: la copia
        # serve il primo campo, gli altri valori diversi arrivano dall'istruzione di copia (non in calendario)
        primi = {xs[0] for xs in per_nodo.values()}
        mancanti += sum(len(set(xs)) - 1 for xs in per_nodo.values())
        if len(primi) > 1:
            err['letture oltre il vincolo'] += len(primi) - 1
    if mancanti != A['copie_mancanti']:
        err['copie mancanti contate diverse'] += 1
    # registri per banco, con la regola del compilatore (vite dall'emissione di chi scrive all'ultima lettura)
    fine = collections.defaultdict(lambda: -1)
    for z in nodi:
        if z.core in corsie:
            for _f, x in letture(z):
                fine[(z.core, x)] = max(fine[(z.core, x)], z.t)
    vite, fissi = collections.defaultdict(list), collections.defaultdict(list)
    for z in nodi:
        if z.core in corsie and z.tipo == 'op' and z.scrive is not None:
            f = INF if z.scrive in P.posto_uscita else max(fine[(z.core, z.scrive)], z.t)
            vite[(z.core, banco[(z.core, z.scrive)])].append((z.t, f, z.scrive))
        elif z.tipo == 'invio' and z.dest in corsie:
            vite[(z.dest, banco[(z.dest, z.x)])].append((z.t, fine[(z.dest, z.x)], z.x))
    for (c, x), b in banco.items():
        if _fisso(P, c, x):
            fissi[(c, b)].append(x)
    regs = {}
    for key in set(vite) | set(fissi):
        _r, n = scansione(vite[key], sorted(fissi[key]))
        regs[f'{key[0] - R.base}:{key[1]}'] = n
        if n > OPZ.prof:
            err['banco oltre il tetto'] += 1
    return {k: v for k, v in err.items() if v}, regs, A['copie_mancanti']


ORIGINALE = CC.calendario_lista
