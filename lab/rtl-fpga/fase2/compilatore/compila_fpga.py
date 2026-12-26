"""Compilatore per F FPGA (FRA-FPGA.md X1-X6): FNX-IR -> un programma con F > 1 e la tabella degli scambi.

1. X1: letture anticipate (`anticipa.py`), tutte quelle che si possono anticipare.
2. X2: divisione fra FPGA con copia (`dividi_fpga.py`). Poi X1 voce B (`solo_tagliate`, di serie): si rifà X1 solo per
   le letture il cui registro D è letto in un'altra FPGA (e la catena dei loro indirizzi), con la stessa divisione dei
   pozzi: le altre restano `memr` nella FPGA della memoria, perché anticipare allunga il cammino critico (Rocket
   piccolo, k = 32: cammino 83 -> 122 istruzioni, VCPL 1.531 -> 1.978, MISURATO).
3. X3: per ogni FPGA un FNX-IR suo (`pezzo`): le sue operazioni (copie comprese), i suoi registri, memorie e uscite;
   ogni registro letto ma con il padrone in un'altra FPGA diventa un ingresso `x:NOME`; compilato con la catena di
   oggi (legalizzazione, bilanciamento, `compila.compila` con le LUT) e `esporta` per i registri letti altrove.
4. X4: unione (`unisci`): stessi NX, NY (stesso k), VCPL e W i più grandi, core con la FPGA, `scambi` = per (FPGA del
   padrone, casella) i posti di `x:NOME` nelle altre FPGA, copie fra FPGA con il valore iniziale del registro.
5. X5: k della serie fino a 256, uguale per tutte le FPGA, il più piccolo con VCPL al più 1,05 volte il migliore
   (di ogni k si tiene solo il VCPL; il k scelto si compila una seconda volta: meno memoria, più tempo).

0. (T6, CATENE-MUX.md) con `catene=True` (di serie) le catene di priorità di `mux` diventano alberi (`catene_mux.py`)
   prima di tutto il resto, con F = 1 e con F > 1; `catene=False` dà il compilatore di prima.

compila_fpga(f, F, k=None, L=14, ...) -> (doc, prog, info). Con F = 1: `prepara` (catene, legalizzazione, C5a), poi
`compila.compila`.
Con sposta (di serie): con F = 1 lo fa `compila.compila`; con F > 1 la scansione dei k resta senza spostamento e
poi si spostano le FPGA più lente (`sposta_piu_lente`, docs/rtl-fpga/fase2/SPOSTA.md §4).
"""
import collections
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, '..', 'motore'))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import anticipa as ANT  # noqa: E402
import bilancia  # noqa: E402
import catene_mux  # noqa: E402
import compila  # noqa: E402
import dividi_fpga as DF  # noqa: E402
import fnx  # noqa: E402
import isa as ISA  # noqa: E402
import legalizza  # noqa: E402
import derived  # noqa: E402
import program_images  # noqa: E402
import split_memories  # noqa: E402

COPIA = 'x:'                 # prefisso degli ingressi che portano un registro di un'altra FPGA


class ErroreCompilaFpga(Exception):
    pass


def pezzo(g, d, p):
    """X3: il FNX-IR della FPGA p, e i nomi dei registri che legge da altre FPGA."""
    h = fnx.Fnx()
    h.nome, h.clock = f'{g.nome}_fpga{p}', g.clock
    mp, esterni = {}, []
    for i, n, w in g.ingressi:                  # gli ingressi del chip che legge; la FPGA 0 li ha tutti (rilievo 4)
        if p == 0 or i in d.letti[p]:
            mp[i] = h.ingresso(n, w)
    for i, r in g.regs.items():
        if d.fpga_reg[i] == p:
            mp[i] = h.registro(r['nome'], r['larghezza'], r['init'], r['interno'])
    for i, r in g.regs.items():
        if d.fpga_reg[i] != p and i in d.letti[p]:
            mp[i] = h.ingresso(COPIA + r['nome'], r['larghezza'])   # nessun ingresso del chip comincia con COPIA
            esterni.append(r['nome'])
    for m, md in g.mems.items():
        if d.fpga_mem[m] == p:
            mp[m] = h.memoria(md['nome'], md['larghezza'], md['profondita'], md['vnome'])
    for i, (op, w, args, interi) in g.nodi.items():   # in ordine topologico
        if i in d.ops[p]:
            mp[i] = h.op(op, w, [mp[a] for a in args], interi)
    for i, r in g.regs.items():
        if d.fpga_reg[i] == p:
            h.prossimo(mp[i], mp[r['next']])
    for m, md in g.mems.items():
        if d.fpga_mem[m] == p:
            for en, ind, dt in md['scritture']:
                h.scrivi(mp[m], mp[en], mp[ind], mp[dt])
    for j, (n, v) in enumerate(g.uscite):
        if d.fpga_uscita[j] == p:
            h.uscita(n, mp[v])
    return fnx.leggi_testo(h.testo()), esterni


def _parole(w, v):
    return [(v >> (16 * j)) & 0xFFFF for j in range(-(-w // 16))]


def unisci(g, d, pezzi, risultati, caselle):
    """X4. pezzi[p] = (h, esterni); risultati[p] = (doc, prog, info) o None (FPGA vuota);
    caselle[p] = {(nome del registro, parola): casella}."""
    F = len(pezzi)
    docs = [r[0] for r in risultati if r]
    NX, NY = docs[0]['NX'], docs[0]['NY']
    if any((x['NX'], x['NY']) != (NX, NY) for x in docs):
        raise ErroreCompilaFpga('FPGA con toro diverso')
    reg_di = {r['nome']: r for r in g.regs.values()}
    padrone = {r['nome']: d.fpga_reg[i] for i, r in g.regs.items()}

    def con_f(p, posto):
        return [p, posto[1], posto[2]]
    core, prog, registri, ingressi, uscite, memorie = [], {}, {}, {}, {}, {}
    init = collections.defaultdict(dict)                     # (p, c) -> {registro: valore}
    scambi = collections.defaultdict(list)                   # (FPGA, casella) -> destinazioni
    copie_esterne = collections.defaultdict(list)            # nome -> copie in altre FPGA
    for p, r in enumerate(risultati):
        if not r:
            continue
        doc, pr, _info = r
        for (_z, c), parole in pr.items():
            prog[(p, c)] = parole
        for cd in doc['core']:
            init[(p, cd['core'])].update({a: b for a, b in cd['init']})
        for nome, v in doc['ingressi'].items():
            if nome.startswith(COPIA):
                rn = nome[len(COPIA):]
                o = padrone[rn]
                valori = _parole(v['w'], reg_di[rn]['init'])
                per_core = collections.defaultdict(dict)
                for j, posti in enumerate(v['parole']):
                    for posto in posti:
                        scambi[(o, caselle[o][(rn, j)])].append(con_f(p, posto))
                        if valori[j]:
                            init[(p, posto[1])][posto[2]] = valori[j]
                        per_core[posto[1]][j] = con_f(p, posto)
                copie_esterne[rn] += [(p, c, ws) for c, ws in sorted(per_core.items())]
            else:
                e = ingressi.setdefault(nome, {'w': v['w'], 'parole': [[] for _ in v['parole']]})
                for j, posti in enumerate(v['parole']):
                    e['parole'][j] += [con_f(p, x) for x in posti]
        for nome, v in doc['registri'].items():
            registri[nome] = {'w': v['w'], 'padrone': [con_f(p, x) for x in v['padrone']],
                              'copie': [[con_f(p, x) for x in cp] for cp in v['copie']]}
        for nome, v in doc['uscite'].items():
            uscite[nome] = {'w': v['w'], 'parole': [con_f(p, x) for x in v['parole']]}
        for nome, v in doc['memorie'].items():
            memorie[nome] = dict(v, fpga=p)
        for cd in doc['core']:
            core.append({'fpga': p, 'core': cd['core'], 'tabella': cd['tabella']})
    for nome, lista in copie_esterne.items():                # copie fra FPGA, completate con i posti del padrone
        pad = registri[nome]['padrone']
        for _p, _c, ws in lista:
            registri[nome]['copie'].append([ws.get(j, pad[j]) for j in range(len(pad))])
    for cd in core:
        cd['init'] = sorted([a, b] for a, b in init[(cd['fpga'], cd['core'])].items())
    nuovi = {(p, c) for p, c in init} - {(cd['fpga'], cd['core']) for cd in core}
    if nuovi:
        raise ErroreCompilaFpga(f'core con valori iniziali ma senza programma: {sorted(nuovi)[:3]}')
    doc = {'isa': 1, 'F': F, 'NX': NX, 'NY': NY, 'R': docs[0]['R'], 'W': max(x['W'] for x in docs),
           'P': docs[0]['P'], 'L': docs[0]['L'], 'vcpl': max(x['vcpl'] for x in docs),
           'core': core,
           'scambi': [{'fpga': o, 'casella': s, 'destinazioni': dest} for (o, s), dest in sorted(scambi.items())],
           'registri': registri, 'ingressi': ingressi, 'uscite': uscite, 'memorie': memorie}
    return doc, prog, scambi


def sposta_piu_lente(Ws, risultati, k, L, tab, lut, compila_=None):
    """SPOSTA.md §4, F > 1: la FPGA più lenta si ricompila con lo spostamento di alberi (stesso W, `compila` rifà
    `LUT.fondi` e `dividi`, deterministici: la divisione rifatta deve essere quella del risultato senza spostamento);
    se il suo VCPL scende si tiene e si passa alla nuova più lenta; ci si ferma quando la più lenta è già stata
    spostata o non scende. Cambia `risultati` sul posto; restituisce [(FPGA, info['sposta'], tenuto)]."""
    compila_ = compila_ or compila.compila
    fatte, spostate = set(), []
    while True:
        vivi = [p for p, r in enumerate(risultati) if r]
        if not vivi:
            return spostate
        p = max(vivi, key=lambda p: (risultati[p][2]['vcpl'], -p))
        if p in fatte:
            return spostate
        fatte.add(p)
        W, e = Ws[p]
        r2 = compila_(W, k=k, L=L, tab=tab, lut=lut, esporta=e, sposta=True)
        prima = risultati[p][2]
        if r2[2]['sposta']['core_dividi'] != prima['div'].core or r2[2]['km1'] != prima['km1']:
            raise ErroreCompilaFpga(f'FPGA {p}: la divisione rifatta per lo spostamento non è quella della scansione')
        tenuto = r2[2]['vcpl'] < prima['vcpl']
        r2[2]['sposta']['applicato'] = tenuto              # passi tenuti solo sul minimo di Jackson: non applicati
        spostate.append((p, r2[2]['sposta'], tenuto))
        if not tenuto:
            return spostate
        risultati[p] = r2


def prepara(f, catene=True, bil=True, split=False):
    """FNX-IR -> programma legalizzato: catene di mux ad albero (se catene), legalizzazione, C5a (se bil).
    split=True: le memorie più grandi di un core si tagliano in pezzi; chi lo chiede deve riunirli nel documento (`split_memories.join`). Se no
    `legalizza` si ferma."""
    if catene:
        f, _i = catene_mux.catene_mux(f)
    if split:
        f = split_memories.split(f)
    W = legalizza.legalizza(f)
    if bil:
        W, _b = bilancia.bilancia(W)
    return W


def compila_fpga(f, F, k=None, L=14, tab=None, k_max=compila.K_MAX, tolleranza=compila.TOLLERANZA, alfa=1.0,
                 lut=True, bil=True, divisione=None, solo_tagliate=True, catene=True, sposta=True):
    """divisione: una funzione g -> DivisioneFpga (le prove dividono anche a caso) o una DivisioneFpga già fatta sul
    FNX-IR con TUTTE le letture anticipate dopo le catene: `anticipa.anticipa(catene_mux.catene_mux(f)[0])` (con
    catene=False: `anticipa.anticipa(f)`); se None, X2. Una divisione fatta su un altro FNX-IR dà errore (impronta).
    Con memorie che hanno un contenuto iniziale va bene solo la funzione: l'impronta dipende dal contenuto."""
    tab = tab or ISA.leggi_tabella()
    f, images = f.take_images()                              # il contenuto delle memorie torna nel documento alla fine
    if F == 1:
        doc, prog, info = compila.compila(prepara(f, catene, bil, split=True), k=k, L=L, tab=tab, k_max=k_max, tolleranza=tolleranza, lut=lut,
                                          sposta=sposta)
        doc['memorie'] = split_memories.join(doc['memorie'], split_memories.big(f))
        doc = program_images.attach(doc, images, [])
        program_images.check(doc, f, images, {})
        return doc, prog, info
    nomi_x = [n for _i, n, _w in f.ingressi if n.startswith(COPIA)]
    if nomi_x:
        raise ErroreCompilaFpga(f'ingressi del chip con il prefisso {COPIA!r}, riservato alle copie fra FPGA: {nomi_x[:3]}')
    t0 = time.time()
    n_originale = len(f.nodi)
    info_catene = {'catene': 0, 'mux': 0, 'piu_lunga': 0}
    if catene:
        f, info_catene = catene_mux.catene_mux(f)
    g, letture = ANT.anticipa(f, images=images)
    t1 = time.time()
    if divisione is None:
        d = DF.dividi_fpga(g, F, alfa=alfa)
    elif callable(divisione):
        d = divisione(g)
    else:
        d = divisione
    if divisione is not None and d.impronta != DF.impronta(g):
        raise ErroreCompilaFpga('la divisione data è fatta su un altro FNX-IR (impronta diversa): va fatta su '
                                '`anticipa(catene_mux(f))`, o su `anticipa(f)` con catene=False')
    n_anticipabili = len(letture)
    metodo = d.metodo
    if solo_tagliate:                                        # X1 voce B
        nome_d = {n: i for i, n in letture.items()}
        id_d = {r['nome']: i for i, r in g.regs.items()}
        tagliate = [nome_d[n] for n in nome_d
                    if any(id_d[n] in d.letti[p] for p in range(F) if p != d.fpga_reg[id_d[n]])]
        g, letture = ANT.anticipa(f, solo=tagliate, images=images)
        d = DF.dividi_fpga(g, F, alfa=alfa, fissa=d.blocco_pozzo)
    t2 = time.time()
    pezzi = [pezzo(g, d, p) for p in range(F)]
    letto_da = collections.defaultdict(set)                  # registro -> FPGA che lo leggono come copia
    for p, (_h, esterni) in enumerate(pezzi):
        for n in esterni:
            letto_da[n].add(p)
    caselle = [dict() for _ in range(F)]
    for i, r in g.regs.items():
        if letto_da[r['nome']]:
            o = d.fpga_reg[i]
            for j in range(-(-r['larghezza'] // 16)):
                caselle[o][(r['nome'], j)] = len(caselle[o])
    if max(len(c) for c in caselle) > 0x10000:
        raise ErroreCompilaFpga('più di 65.536 caselle in una FPGA')
    Ws = []
    for p, (h, _e) in enumerate(pezzi):
        if not (h.nodi or h.regs or h.mems or h.uscite or h.ingressi):
            Ws.append(None)
            continue
        W = legalizza.legalizza(split_memories.split(h))
        if bil:
            W, _b = bilancia.bilancia(W)
        esporta = {}
        for s in W.stato.values():
            for j, x in enumerate(s['parole']):
                if (s['nome'], j) in caselle[p]:
                    esporta[x] = caselle[p][(s['nome'], j)]
        Ws.append((W, esporta))

    def tutte(kk):
        return [compila.compila(W, k=kk, L=L, tab=tab, lut=lut, esporta=e, sposta=False) if W is not None else None
                for W, e in ((x if x else (None, None)) for x in Ws)]
    if k is not None:
        risultati = tutte(k)
    else:
        vcpl, errori, kk = {}, [], 1        # di ogni k si tiene solo il VCPL (memoria), poi si ricompila il k scelto
        while kk <= k_max:
            try:
                vcpl[kk] = max(r[2]['vcpl'] for r in tutte(kk) if r)
            except (compila.ErroreCompila, compila.ErroreCalendario, compila.ErroreDividi) as e:
                errori.append((kk, str(e)[:200]))
            kk *= 2
        if not vcpl:
            raise ErroreCompilaFpga(f'nessun k fino a {k_max} sta: {errori}')
        k = compila.scegli_k(vcpl, tolleranza)
        risultati = tutte(k)
    spostate = sposta_piu_lente(Ws, risultati, k, L, tab, lut) if sposta else []
    t3 = time.time()
    doc, prog, scambi = unisci(g, d, pezzi, risultati, caselle)
    doc['memorie'] = split_memories.join(doc['memorie'], split_memories.big(f))
    doc = program_images.attach(doc, images, derived.cones(f, letture) if images else [])
    program_images.check(doc, f, images, letture)
    coppie = collections.Counter()
    for (o, s), dest in scambi.items():
        for p in {x[0] for x in dest}:
            coppie[(o, p)] += 1
    ops_f = [len(x) for x in d.ops]
    info = {'F': F, 'k': k, 'vcpl': doc['vcpl'], 'vcpl_fpga': [r[2]['vcpl'] if r else 0 for r in risultati],
            'operazioni': n_originale, 'dopo_catene': len(f.nodi), 'catene': info_catene, 'dopo_anticipa': len(g.nodi), 'letture_anticipate': len(letture), 'letture_anticipabili': n_anticipabili,
            'operazioni_fpga': ops_f, 'copie': sum(ops_f) - len(g.nodi), 'vertici': d.vertici,
            'vertice_piu_grande': d.piu_grande, 'km1': d.km1, 'divisione': metodo,
            'parole_scambiate': sum(coppie.values()), 'coppie': dict(coppie),
            'istruzioni': {(p, c): len(x) for (p, c), x in prog.items()},
            'secondi': {'anticipa': t1 - t0, 'dividi': t2 - t1, 'compila': t3 - t2},
            'sposta': spostate,
            'riparto_registri': {p: r[2]['riparto_registri'] for p, r in enumerate(risultati)
                                 if r and 'riparto_registri' in r[2]},     # REGISTRI.md §2 punto 8
            'fnx': g.with_images({n: x.fixed() for n, x in images.items()})}     # il FNX-IR compilato (letture anticipate), riferimento delle prove
    return doc, prog, info
