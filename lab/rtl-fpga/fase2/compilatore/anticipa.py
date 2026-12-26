"""Letture anticipate (FRA-FPGA.md X1): trasformazione del FNX-IR prima della divisione fra FPGA.

Ogni lettura `d = memr M A` il cui indirizzo non dipende da un ingresso del chip (né da una lettura che non si
anticipa) diventa un registro interno `D` (valore iniziale 0: al ciclo 0 le memorie valgono 0, FNX-IR §1) con
next(D) = il dato della lettura del ciclo dopo:
  memr M A*, poi per ogni scrittura di M nell'ordine del testo
  dato = mux(en & (ind == A*) & (A* < profondità), dato_scritto, dato)
dove A* è il cono di A copiato con ogni registro sostituito dal suo `next` e ogni lettura anticipata dal `next` del
suo D (catene di memorie). La copia di ogni operazione si fa una volta sola e serve a tutte le letture. Gli indirizzi
di larghezza diversa si estendono con zeri; la costante della profondità e A* sono larghi quanto serve a contenerla.
Ogni uso di `d` diventa un uso di `D`. La prova è `test/test_anticipa.py` (interprete della fase 1).

Con `images` ({nome della memoria: Image}, il contenuto tolto da f all'ingresso del compilatore) il valore iniziale di D è la parola che
l'indirizzo iniziale legge lì: 0 se è fuori dalla memoria. Come rifarlo con un altro contenuto lo dice `derived.cones(f, letture)`.

anticipa(f, solo=None, images=None) -> (g, letture) con g il FNX-IR nuovo e letture = {id della lettura in f: nome del registro D
in g}. Con `solo` (FRA-FPGA.md X1 voce B) si anticipano solo quelle letture e le letture nella catena dei loro
indirizzi (servono al loro A*); le altre restano `memr`.
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import derived  # noqa: E402
import fnx  # noqa: E402

PREFISSO = 'anticipa/'


def anticipabili(f):
    """letture il cui indirizzo dipende solo da registri, costanti e letture anticipabili (in ordine topologico)."""
    ingressi = {i for i, _n, _w in f.ingressi}
    ok = {}
    for i, (op, _w, args, _int) in f.nodi.items():
        if op != 'memr':
            continue
        visti, pila, buono = set(), [args[1]], True
        while pila and buono:
            x = pila.pop()
            if x in visti:
                continue
            visti.add(x)
            if x in ingressi:
                buono = False
            elif x in f.nodi:
                o = f.nodi[x]
                if o[0] == 'memr':
                    buono = ok[x]                 # una lettura prima nell'ordine: già decisa
                else:
                    pila.extend(o[2])
        ok[i] = buono
    return [i for i, b in ok.items() if b]


def catena(f, letture):
    """le letture date e tutte le letture nei coni dei loro indirizzi (anche in catena)."""
    tutte, pila = set(), list(letture)
    while pila:
        i = pila.pop()
        if i in tutte:
            continue
        tutte.add(i)
        visti, q = set(), [f.nodi[i][2][1]]
        while q:
            x = q.pop()
            if x in visti or x not in f.nodi:
                continue
            visti.add(x)
            if f.nodi[x][0] == 'memr':
                pila.append(x)
            else:
                q.extend(f.nodi[x][2])
    return tutte


def iniziali(f, nomi, images):
    """{nome di D: valore iniziale}, dal contenuto delle memorie e dai valori iniziali dei registri."""
    regs = {d['nome']: d['init'] for d in f.regs.values()}
    larghezze = {d['nome']: d['larghezza'] for d in f.regs.values()}
    larghezze.update({n: f.nodi[i][1] for i, n in nomi.items()})
    return derived.values(derived.cones(f, nomi), regs, larghezze, lambda m, a: images[m].words.get(a, 0) if m in images else 0)


def anticipa(f, solo=None, images=None):
    ant = anticipabili(f)
    if solo is not None:
        scelte = catena(f, set(solo) & set(ant))
        ant = [i for i in ant if i in scelte]
    sono = set(ant)
    g = fnx.Fnx()
    g.nome, g.clock = f.nome, f.clock
    mp = {}
    for i, n, w in f.ingressi:
        mp[i] = g.ingresso(n, w)
    for i, d in f.regs.items():
        mp[i] = g.registro(d['nome'], d['larghezza'], d['init'], d['interno'])
    nomi = {}
    for i in ant:
        nome = f'{PREFISSO}{i}'
        while nome in g._nomi_stato:              # un registro del chip con lo stesso nome (non succede nei chip veri)
            nome += '_'
        nomi[i] = nome
        mp[i] = g.registro(nome, f.nodi[i][1], 0, True)
    if images:
        valori = iniziali(f, nomi, images)
        for i in ant:
            g.regs[mp[i]]['init'] = valori[nomi[i]]
    for i, d in f.mems.items():
        mp[i] = g.memoria(d['nome'], d['larghezza'], d['profondita'], d['vnome'])
    for i, (op, w, args, interi) in f.nodi.items():
        if i not in sono:
            mp[i] = g.op(op, w, [mp[a] for a in args], interi)
    dopo = {i: mp[d['next']] for i, d in f.regs.items()}     # valore del registro nel ciclo dopo
    dopo_d = {}                                               # lettura anticipata -> next del suo D
    copia = {}

    def stella(x):
        """x calcolato con i valori del ciclo dopo (copia condivisa fra tutte le letture)."""
        pila = [x]
        while pila:
            y = pila[-1]
            if y in copia:
                pila.pop()
            elif y in f.regs:
                copia[y] = dopo[y]
                pila.pop()
            elif f.nodi[y][0] == 'memr':
                copia[y] = dopo_d[y]                 # catena: è anticipabile, quindi viene prima ed è già fatta
                pila.pop()
            else:
                manca = [z for z in f.nodi[y][2] if z not in copia]
                if manca:
                    pila.extend(manca)
                else:
                    o = f.nodi[y]
                    copia[y] = g.op(o[0], o[1], [copia[z] for z in o[2]], o[3])
                    pila.pop()
        return copia[x]

    def estendi(x, w):
        wx = g.larghezze[x]
        return x if wx == w else g.op('concat', w, [g.op('const', w - wx, [], [0]), x])

    for i in ant:
        m, a = f.nodi[i][2]
        md = f.mems[m]
        a_dopo = stella(a)
        dato = g.op('memr', md['larghezza'], [mp[m], a_dopo])
        prof = md['profondita']
        wp = max(g.larghezze[a_dopo], prof.bit_length())
        dentro = g.op('ult', 1, [estendi(a_dopo, wp), g.op('const', wp, [], [prof])])
        for en, ind, dt in md['scritture']:                   # nell'ordine del testo: vince l'ultima
            wi = max(g.larghezze[mp[ind]], g.larghezze[a_dopo])
            uguale = g.op('eq', 1, [estendi(mp[ind], wi), estendi(a_dopo, wi)])
            c = g.op('and', 1, [g.op('and', 1, [mp[en], uguale]), dentro])
            dato = g.op('mux', md['larghezza'], [c, mp[dt], dato])
        dopo_d[i] = dato
    for i in f.regs:
        g.prossimo(mp[i], dopo[i])
    for i in ant:
        g.prossimo(mp[i], dopo_d[i])
    for i, d in f.mems.items():
        for en, ind, dt in d['scritture']:
            g.scrivi(mp[i], mp[en], mp[ind], mp[dt])
    for n, v in f.uscite:
        g.uscita(n, mp[v])
    return fnx.leggi_testo(g.testo()), nomi
