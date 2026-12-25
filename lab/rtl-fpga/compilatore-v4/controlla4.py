"""Controllo scritto a parte del programma finito (PIANO, P5). Rilegge il documento ISA v2 e le istruzioni decodificate, non le strutture del
compilatore, e li confronta con il FNX-W di ogni FPGA (quello con TUTTE le parole che arrivano, anche le non lette).

Ogni registro porta il nome del valore che contiene (un numero per espressione: codice, costanti, nomi degli operandi). Si seguono le istruzioni
ciclo per ciclo con le regole dell'ISA v2 (§2-§5) e alla fine del Vcycle si guarda che ogni posto contenga il valore giusto. Se è
così per un Vcycle, ed è giusto lo stato iniziale, è così per tutti: alla fine del Vcycle ogni registro letto prima di essere scritto contiene di nuovo il
valore del suo ruolo. Non esegue niente e non vede dati: la semantica delle istruzioni la provano il modello e l'interprete.

controlla(doc, istruzioni, Ws, N=None, tolte=True) -> (lista di errori, conti). Ws: {FPGA: FNX-W dopo le LUT}.
controlla_fpga(...) fa una FPGA sola: con programmi grandi si lavora una FPGA per processo.
"""
import collections

import percorsi  # noqa: F401
import isa as ISA
import split_memories

COPIA = 'x:'
REGISTRI = ('a', 'b', 'c', 'd')
CON_RIPORTO = {'ADDC': 'c', 'SUBB': 'c', 'GETC': 'a'}
FA_RIPORTO = {'ADD', 'ADDC', 'SUB', 'SUBB'}
MAX = 6                                                       # errori scritti per tipo


class _Nomi:
    """un numero per ogni valore diverso."""

    def __init__(self):
        self.n = {}

    def __call__(self, *chiave):
        return self.n.setdefault(chiave, len(self.n))


def _parola(v, j):
    return (v >> (16 * j)) & 0xFFFF


def atteso(W, nomi):
    """dal FNX-W: nome del valore di ogni `next` e di ogni uscita, e le scritture in memoria in ordine."""
    v = {}
    for s in W.stato.values():
        for j, x in enumerate(s['parole']):
            v[x] = nomi('stato', s['nome'], j)
    for d in W.ingressi.values():
        arriva = d['nome'].startswith(COPIA)
        for j, x in enumerate(d['parole']):
            v[x] = nomi('stato', d['nome'][len(COPIA):], j) if arriva else nomi('ingresso', d['nome'], j)
    tabella, scritture = getattr(W, 'tabella', [0] * 32), collections.defaultdict(list)
    for d in W.istr:
        nome, ops = d['nome'], [v[d[c]] for c in REGISTRI if c in d]
        if nome == 'SET':
            n = nomi('costante', d['v'])
        elif nome == 'LST':
            scritture[W.memorie[d['mem']]['nome']].append((d['i'], *ops))
            continue
        else:
            n = _nome(nomi, nome, d, ops, tabella, (W.memorie[d['mem']]['nome'], d['i']) if 'mem' in d else None)
        v[d['rd']] = n
    nxt = {(s['nome'], j): v[x] for s in W.stato.values() for j, x in enumerate(s['next'])}
    return nxt, {n: [v[x] for x in xs] for n, _w, xs in W.uscite}, scritture


def _nome(nomi, nome, campi, ops, tabella, memoria):
    """il nome del risultato di un'istruzione: codice, costanti (la tavola per le LUT, la memoria e la parola per LLD) e operandi."""
    if nome == 'OR' and ops[0] == ops[1]:                     # una copia: stesso valore
        return ops[0]
    if nome == 'LUT':
        return nomi('LUT', tabella[campi['f']], *ops)
    if nome == 'LLD':
        return nomi('LLD', *memoria, *ops)
    return nomi(nome, *((c, campi[c]) for c in sorted(campi) if c not in REGISTRI and c not in ('nome', 'rd', 'mem', 'i', 'base')), *ops)


def posti_con_memoria(NX, NY, N):
    """i core con memoria (O8), riscritti qui: k // N posti, il passo 2 per N 4 e 3 per N 8."""
    passo = {4: 2, 8: 3}.get(N, 1)
    ordine = sorted(range(NX * NY), key=lambda c: ((c % NX + passo * (c // NX)) % N != 0, c))
    return set(ordine[:NX * NY // N])


def controlla_fpga(doc, istruzioni, p, W, N=None, tab=None, tolte=True, scambi=None):
    """una FPGA. -> (errori, conti, {casella: nome testuale di che parola porta}). scambi: {(FPGA, casella): destinazioni}."""
    tab = tab or ISA.leggi_tabella()
    err, nomi = collections.defaultdict(list), _Nomi()
    NX, NY, R, Rn, L, vcpl, nP, W_core = (doc[x] for x in ('NX', 'NY', 'R', 'Rn', 'L', 'vcpl', 'P', 'W'))
    rete = R - Rn
    scambi = scambi if scambi is not None else {(s['fpga'], s['casella']): s['destinazioni'] for s in doc['scambi']}
    nxt, uscite, scritture = atteso(W, nomi)
    cores = {c['core']: c for c in doc['core'] if c['fpga'] == p}
    if any(not 0 <= c < NX * NY for c in cores):
        err['core outside the torus'].append(sorted(cores)[:MAX])
    if len(cores) != sum(c['fpga'] == p for c in doc['core']):
        err['core declared twice'].append(p)
    if any(len(c['tabella']) != 32 for c in cores.values()):
        err['a table without 32 entries'].append(p)

    # 1. che cosa deve esserci in ogni registro all'inizio del Vcycle, e i valori iniziali
    init = {(c, r): v for c, x in cores.items() for r, v in x['init']}
    if any(not 0 <= r < R for _c, r in init):
        err['registro oltre R'].append(p)
    ruolo = {}                                                # (core, registro) -> (nome del valore, valore iniziale o None)

    def assegna(posto, nome, valore, cosa):
        f, c, r = posto
        if f != p:
            return
        if (c, r) in ruolo and ruolo[c, r] != (nome, valore):
            err['due valori nello stesso registro'].append((c, r, cosa))
        ruolo[c, r] = (nome, valore)
        if not 0 <= r < R:
            err['registro oltre R'].append((c, r, cosa))
        if c not in cores:
            err['place in an undeclared core'].append((c, r, cosa))
        if valore is not None and init.get((c, r), 0) != valore:
            err['valore iniziale sbagliato'].append((c, r, cosa))
    for tutti, cosa in (([(s['nome'], s['w']) for s in W.stato.values()], 'registri'), ([(n, w) for n, w, _x in W.uscite], 'uscite'),
                        ([(d['nome'], d['w']) for d in W.ingressi.values() if not d['nome'].startswith(COPIA)], 'ingressi')):
        male = [n for n, w in tutti if doc[cosa].get(n, {}).get('w') != w]
        if male:
            err[f'larghezza sbagliata o nome mancante: {cosa}'].append(male[:MAX])
    init_di = {s['nome']: s['init'] for s in W.stato.values()}
    for n in init_di:
        if n not in doc['registri']:
            err['registro del chip non nel documento'].append(n)
    qui, padroni, copie = {}, [], []
    for n, v in doc['registri'].items():
        for j, posto in enumerate(v['padrone']):
            if posto[0] == p:
                assegna(posto, nomi('stato', n, j), _parola(init_di[n], j) if n in init_di else None, f'{n}/{j}')
                padroni.append((posto, (n, j)))
                if n not in init_di:
                    err['padrone nella FPGA sbagliata'].append((n, j))
        for copia in v['copie']:
            for j, posto in enumerate(copia):
                if posto[0] == p and posto != v['padrone'][j]:
                    if n in init_di:
                        assegna(posto, nomi('stato', n, j), _parola(init_di[n], j), f'copia di {n}/{j}')
                        copie.append((posto, (n, j)))
                    else:                                     # arriva da un'altra FPGA: il valore iniziale lo guarda `controlla`
                        assegna(posto, nomi('stato', n, j), None, f'arrivo di {n}/{j}')
                        qui[tuple(posto)] = (n, j)
    for (o, s), dest in scambi.items():
        for posto in dest:
            if posto[0] == p and tuple(posto) not in qui:
                err['casella verso un posto che non è una copia'].append((o, s, posto))
    host = set(qui)
    words = {d['nome']: len(d['parole']) for d in W.ingressi.values()}
    for n, v in doc['ingressi'].items():
        here = any(x[0] == p for places in v['parole'] for x in places)
        if (n in words or here) and len(v['parole']) != words.get(n):         # an input with other words, or that the chip does not have
            err['input with other words, or not in the chip'].append(n)
        for j, posti in enumerate(v['parole']):
            for posto in posti:
                nome = nomi('stato', n[len(COPIA):], j) if n.startswith(COPIA) else nomi('ingresso', n, j)
                assegna(posto, nome, None, n)
                host.add(tuple(posto))

    # 2. le istruzioni, in ordine di ciclo
    lista, lunghezza = [], collections.Counter()
    for (f, c), parole in istruzioni.items():
        if f != p:
            continue
        if c not in cores:
            err['istruzioni in un core non dichiarato'].append(c)
            continue
        q = 0
        for w in parole:
            nome, v = ISA.decodifica(tab, w)
            if nome != 'NOP':
                lista.append((q, c, nome, v))
            q += v['n'] if nome == 'NOP' else 1
        lunghezza[c] = len(parole)
        if len(parole) > nP:
            err['programma troppo lungo'].append((c, len(parole)))
        if q > vcpl:
            err['programma più lungo del Vcycle'].append((c, q))
    lista.sort(key=lambda x: x[:2])
    ora = {}                                                  # (core, registro) -> (valore, ha il riporto)
    volo = {}                                                 # (core, registro) -> (ciclo di partenza, ciclo d'arrivo, valore, riporto)
    presi, letti_host, fili, arrivi, mandate = {}, set(), set(), set(), {}
    basi = collections.defaultdict(list)
    memorie = split_memories.flat(doc['memorie'])            # nel FNX-W i pezzi di una memoria grande sono memorie, con questi nomi
    for n, d in memorie.items():
        if d['fpga'] == p:
            basi[d['core']].append((d['base'], d['base'] + d['parole_per_voce'] * d['profondita'], d['parole_per_voce'], n))
    core_mem = posti_con_memoria(NX, NY, N) if N and N > 1 and W.memorie else None
    for c, v in basi.items():
        v.sort()
        if any(a[1] > b[0] for a, b in zip(v, v[1:])) or v[-1][1] > W_core:
            err['memorie sovrapposte o fuori'].append(c)
        if c not in cores:
            err['memoria in un core non dichiarato'].append(c)
        if core_mem is not None and c not in core_mem:
            err['memoria in un core senza memoria'].append(c)
    if sorted(n for v in basi.values() for *_x, n in v) != sorted(d['nome'] for d in W.memorie.values()):
        err['memorie mancanti o in più'].append(p)
    for d in W.memorie.values():
        m = memorie.get(d['nome'])
        if m and (m['parole_per_voce'], m['profondita'], m['w']) != (d['n'], d['P'], d['w']):
            err['memoria con altre misure'].append(d['nome'])
    fatte, ultima_lld, prima_lst = collections.defaultdict(list), {}, {}
    picco_r, picco_p = collections.defaultdict(int), collections.defaultdict(int)

    def valore(c, r, t, riporto=False):
        q = volo.get((c, r))
        if q and t > q[0]:
            if t < q[1]:
                err['lettura con una scrittura in volo'].append((t, c, r))
            ora[c, r] = q[2:]
            del volo[c, r]
        x = ora.get((c, r))
        if x is None:                                         # non ancora scritto: il valore dell'inizio del Vcycle
            if (c, r) in ruolo:
                x = (ruolo[c, r][0], False)
                if (p, c, r) in host:
                    letti_host.add((p, c, r))
            else:
                x = (nomi('costante', init.get((c, r), 0)), False)
            presi[c, r] = x[0]
        if riporto and not x[1]:
            err['riporto letto da un registro che non lo ha'].append((t, c, r))
        return x[0]

    def scrivi(c, r, t, arrivo, v, riporto):
        q = volo.get((c, r))
        if q:
            if q[1] > t:
                err['due scritture in volo'].append((t, c, r))
            ora[c, r] = q[2:]
        if arrivo > vcpl:
            err['effetto dopo la fine del Vcycle'].append((t, c, r))
        if (c, r) not in ora:
            presi.setdefault((c, r), None)                    # scritto senza essere mai stato letto prima
        volo[c, r] = (t, arrivo, v, riporto)
        if r < rete:
            picco_p[c] = max(picco_p[c], r + 1)
        else:
            picco_r[c] = max(picco_r[c], r - rete + 1)
    for t, c, nome, v in lista:
        if any(v[x] >= R for x in ISA.REGISTRI if x in v):
            err['registro oltre R'].append((t, c, nome))
        ops = [valore(c, v[x], t, CON_RIPORTO.get(nome) == x) for x in REGISTRI if x in v]
        if nome == 'SEND':
            if v['core'] not in cores or v['core'] >= NX * NY:          # prima di seguire i salti: verso un core che non c'è non finiscono
                err['SEND verso un core non dichiarato'].append((t, c, v['core']))
                continue
            x, y, xd, yd, q = c % NX, c // NX, v['core'] % NX, v['core'] // NX, t + L
            while (x, y) != (xd, yd):
                filo = (x, y, x != xd, q)
                if filo in fili:
                    err['scontro su un collegamento'].append((t, c, filo))
                fili.add(filo)
                x, y, q = ((x + 1) % NX, y, q + 1) if x != xd else (x, (y + 1) % NY, q + 1)
            if (v['core'], q) in arrivi:
                err['due arrivi insieme'].append((v['core'], q))
            arrivi.add((v['core'], q))
            if v['rd'] < rete:
                err['SEND nella parte della pipeline'].append((t, c, v['rd']))
            scrivi(v['core'], v['rd'], t, q + 1, ops[0], False)
        elif nome == 'XSEND':
            if v['slot'] in mandate:
                err['casella scritta due volte'].append(v['slot'])
            if t + L > vcpl:
                err['effetto dopo la fine del Vcycle'].append((t, c, 'XSEND'))
            mandate[v['slot']] = ops[0]
        elif nome in ('LLD', 'LST'):
            dove = [(b, n, ppv) for b, fine, ppv, n in basi.get(c, ()) if b <= v['base'] < min(fine, b + ppv)]
            if not dove:
                err['indirizzo di base fuori da ogni memoria'].append((t, c, v['base']))
                continue
            b, m, _ppv = dove[0]
            if nome == 'LST':
                fatte[m].append((v['base'] - b, *ops))
                prima_lst.setdefault(m, t)
                if t + L > vcpl:
                    err['effetto dopo la fine del Vcycle'].append((t, c, 'LST'))
            else:
                ultima_lld[m] = t
                if v['rd'] >= rete:
                    err['pipeline nella parte della rete'].append((t, c, v['rd']))
                scrivi(c, v['rd'], t, t + L, _nome(nomi, nome, v, ops, None, (m, v['base'] - b)), False)
        else:
            if v['rd'] >= rete:
                err['pipeline nella parte della rete'].append((t, c, v['rd']))
            n = nomi('costante', v['v']) if nome == 'SET' else _nome(nomi, nome, v, ops, cores[c]['tabella'], None)
            scrivi(c, v['rd'], t, t + L, n, nome in FA_RIPORTO)
    for m, t in prima_lst.items():
        if ultima_lld.get(m, -1) >= t:
            err['LLD dopo una LST'].append(m)
    for m in set(fatte) | set(scritture):
        if fatte.get(m, []) != scritture.get(m, []):
            err['scritture in memoria diverse o in altro ordine'].append(m)

    # 3. fine del Vcycle
    for (c, r), q in volo.items():
        ora[c, r] = q[2:]

    def fine(c, r):
        if (c, r) in ora:
            return ora[c, r][0]
        return ruolo[c, r][0] if (c, r) in ruolo else nomi('costante', init.get((c, r), 0))
    stato = set()
    for lista_, cosa in ((padroni, 'padrone'), (copie, 'copia')):
        for (_f, c, r), nj in lista_:
            stato.add((c, r))
            if nj in nxt and fine(c, r) != nxt[nj]:
                err[f'{cosa} senza il suo next a fine Vcycle'].append((c, r, nj))
    if {nj for _x, nj in padroni} != set(nxt):
        err['parole di stato senza padrone'].append(len(set(nxt) - {nj for _x, nj in padroni}))
    for (c, r), v in presi.items():                           # letto prima di essere scritto: deve tornare com'era
        if v is not None and (c, r) not in stato and (p, c, r) not in host and fine(c, r) != v:
            err['costante persa a fine Vcycle'].append((c, r))
    for n, attesi in uscite.items():
        if n in doc['uscite'] and len(doc['uscite'][n]['parole']) != len(attesi):
            err['uscita sbagliata'].append((n, len(doc['uscite'][n]['parole']), len(attesi)))
        for j, (posto, v) in enumerate(zip(doc['uscite'].get(n, {'parole': []})['parole'], attesi)):
            if posto[0] != p or fine(posto[1], posto[2]) != v:
                err['uscita sbagliata'].append((n, j))
            elif posto[1] not in cores:
                err['place in an undeclared core'].append((*posto[1:], n))
            elif not 0 <= posto[2] < R:
                err['registro oltre R'].append((*posto[1:], n))
    if {n for n, v in doc['uscite'].items() if any(x[0] == p for x in v['parole'])} != set(uscite):
        err['uscite in più o in meno'].append(p)
    che = collections.defaultdict(set)                        # nome del valore -> parole di stato con quel next
    for nj, v in nxt.items():
        che[v].add(nj)
    mie = {s for o, s in scambi if o == p}
    if set(mandate) != mie:
        err['caselle mai scritte o fuori tabella'].append(sorted(set(mandate) ^ mie)[:MAX])
    if tolte:
        letti_host |= {tuple(x) for n in uscite if n in doc['uscite'] for x in doc['uscite'][n]['parole']}     # una parola che è anche un'uscita del chip
        letti_posti = {x for x in qui if x in letti_host}
        if len(letti_posti) != len(qui):
            err['parola che arriva e nessuno legge'].append(sorted(set(qui) - letti_posti)[:MAX])
    conti = {'istruzioni': len(lista), 'pipeline': max(picco_p.values(), default=0), 'rete': max(picco_r.values(), default=0),
             'programma': max(lunghezza.values(), default=0), 'valori': len(nomi.n)}
    porta = {s: che.get(v, set()) for s, v in mandate.items()}
    return {k: v[:MAX] for k, v in err.items()}, conti, porta


def controlla_scambi(doc, porta, stati, tolte=True):
    """fra le FPGA: ogni casella porta il `next` della parola che la mappa del documento dà a chi la riceve, col valore iniziale giusto.
    porta: {FPGA: {casella: parole di stato con quel next}}; stati: {registro: valore iniziale}. Se la mappa sbaglia numero di parola nello
    stesso modo del programma, se ne accorge `controlla_fpga` di chi legge: lì il valore voluto viene dal FNX-W."""
    err = collections.defaultdict(list)
    di_chi = {}
    where = [c['fpga'] for c in doc['core']] + [m['fpga'] for m in split_memories.flat(doc['memorie']).values()] + [s['fpga'] for s in doc['scambi']]
    where += [x[0] for v in doc['registri'].values() for places in [v['padrone'], *v['copie']] for x in places]
    where += [x[0] for v in doc['uscite'].values() for x in v['parole']] + [x[0] for v in doc['ingressi'].values() for places in v['parole'] for x in places]
    if any(not 0 <= f < doc['F'] for f in where):
        err['FPGA that does not exist'].append(sorted(set(where) - set(range(doc['F'])))[:MAX])
    if len({(s['fpga'], s['casella']) for s in doc['scambi']}) != len(doc['scambi']):
        err['slot listed twice'].append(len(doc['scambi']))
    for n, v in doc['registri'].items():
        for copia in v['copie']:
            for j, x in enumerate(copia):
                if x != v['padrone'][j]:
                    di_chi[tuple(x)] = (n, j)
    init = {(c['fpga'], c['core'], r): v for c in doc['core'] for r, v in c['init']}
    for s in doc['scambi']:
        o, k = s['fpga'], s['casella']
        if tolte and not s['destinazioni']:
            err['casella che non va a nessuno'].append((o, k))
        if len(set(map(tuple, s['destinazioni']))) != len(s['destinazioni']):
            err['slot with the same place twice'].append((o, k))
        for x in s['destinazioni']:
            nj = di_chi.get(tuple(x))
            if nj is None or nj not in porta.get(o, {}).get(k, ()):
                err['casella con la parola sbagliata'].append((o, k, nj))
            elif init.get(tuple(x), 0) != _parola(stati[nj[0]], nj[1]):
                err['valore iniziale di un arrivo sbagliato'].append((o, k, nj))
    ricevuti = {tuple(x) for s in doc['scambi'] for x in s['destinazioni']}
    mancano = [x for x, (n, j) in di_chi.items() if x[0] != doc['registri'][n]['padrone'][j][0] and x not in ricevuti]
    if mancano:
        err['copia in un\'altra FPGA che nessuna casella riempie'].append(mancano[:MAX])
    return {k: v[:MAX] for k, v in err.items()}


def controlla(doc, istruzioni, Ws, N=None, tolte=True, tab=None):
    """tutto il programma. Ws: {FPGA: FNX-W}. -> ({FPGA o 'scambi': errori}, conti per FPGA)."""
    tab = tab or ISA.leggi_tabella()
    scambi = {(s['fpga'], s['casella']): s['destinazioni'] for s in doc['scambi']}
    errori, conti, porta, stati = {}, {}, {}, {}
    for p, W in Ws.items():
        e, conti[p], porta[p] = controlla_fpga(doc, istruzioni, p, W, N, tab, tolte, scambi)
        stati.update({s['nome']: s['init'] for s in W.stato.values()})
        if e:
            errori[p] = e
    vuote = {f for f, _c in istruzioni} - set(Ws)
    if vuote:
        errori['istruzioni in FPGA vuote'] = sorted(vuote)
    e = controlla_scambi(doc, porta, stati, tolte)
    if e:
        errori['scambi'] = e
    return errori, conti
