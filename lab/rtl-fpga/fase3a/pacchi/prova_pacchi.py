"""Prove dell'opzione pacchi (docs/rtl-fpga/fase3a/pacchi/PIANO-PACCHI.md, sez. "Prove", 1, 3, 4; la 2 e la 5 sono
in prova_c64.py). Usa il compilatore della fase 2 da fuori, com'è.

1. spenta: compila_fpga_pacchi(pacchi=False) dà lo stesso sha256 (test_compila_fpga.sha) di compila_fpga sui circuiti a
   caso di test_anticipa (F 2, 3, 4, 8; KaHyPar e divisione a caso, un random.Random nuovo per ogni chiamata);
3. contatori: circuiti a caso con bus di contatori (`circuito_con_contatori`), F 1, 2, 4, 8, KaHyPar o divisione a
   caso (come funzione o come oggetto), catene e solo_tagliate accesi o spenti. Per ognuno:
   - programma scritto, riletto ed eseguito (modello_rif) uguale all'interprete sul FNX-IR di partenza a ogni ciclo:
     uscite e stato, ogni contatore impacchettato letto dal suo bit;
   - FPGA giusta: nel doc il padrone di ogni registro nuovo è nella FPGA di d0 di tutti i suoi contatori; ogni altro
     registro del FNX-IR di partenza, ogni memoria e ogni uscita nella FPGA di d0;
   - a2/uguali.py (struttura e simulazione) sul FNX-IR impacchettato, con la FPGA di ogni contatore presa da d0;
   più i casi fatti apposta (`casi_apposta`): contatore nell'indirizzo di una lettura con un altro contatore del bus
   che legge un'altra memoria in un'altra FPGA (giro 1, R1), contatore uscita, next diretto, scritto in memoria, bus
   con un buco; nei circuiti a caso anche contatori interni, indici con zeri davanti, indici doppi (count e
   count_0), nomi fuori regola, contatori con next = sé stesso o un altro contatore, e alfa diverso da 1 (con N da 100 in su la prova chiede che ognuno compaia almeno una volta);
4. senza contatori: pacchi=True dà lo stesso sha256 di pacchi=False.
Uso: /home/claude/strumenti/venv/bin/python -I prova_pacchi.py [N]   (N circuiti per prova, di difetto 300)
Esce con 0 se tutto passa, 1 alla prima differenza.
"""
import os
import random
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import compila_pacchi as CP  # noqa: E402
T2 = os.path.join(QUI, '..', '..', 'fase2', 'compilatore', 'test')
sys.path[:0] = [T2]
import test_anticipa as TA  # noqa: E402
import test_compila_fpga as TP  # noqa: E402
import uguali  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402
import modello_rif  # noqa: E402
import compila  # noqa: E402
import dividi_fpga as DF  # noqa: E402

TAB = TP.TAB
NON_STA = (compila.ErroreCompila, compila.ErroreCalendario, compila.ErroreDividi)


class Sbagliato(Exception):
    pass


def circuito_con_contatori(rnd, cattivi=True):
    """come test_anticipa.circuito, più 1-3 bus di contatori `b<n>/tl2axi4/count[_k]` (indici 0..N-1, quasi tutti da 1
    bit, qualcuno da 2) letti dal resto del circuito (anche negli indirizzi delle letture); il next di un contatore è
    un'operazione su un valore a caso (anche una lettura). Con cattivi=True a volte un contatore è un'uscita, il next
    diretto di un registro o il dato di una scrittura, e a volte un bus ha un buco."""
    f = fnx.Fnx()
    f.nome, f.clock = 'c', 'clk'
    ingressi = [f.ingresso(f'i{j}', rnd.choice([1, 3, 4, 8])) for j in range(rnd.randint(1, 3))]
    registri = [f.registro(f'r{j}', rnd.choice([1, 2, 3, 5, 8]), rnd.choice([0, 1, 2])) for j in range(rnd.randint(1, 4))]
    cont = []
    for b in range(rnd.randint(1, 3)):
        n = rnd.choice([1, 3, 16, 17, 20, 33])
        buco = cattivi and rnd.random() < 0.08
        for k in range(n + (1 if buco else 0)):
            if buco and k == n // 2:
                continue
            nome = f'b{b}/tl2axi4/count' if k == 0 and rnd.random() < 0.5 else f'b{b}/tl2axi4/count_{k}'
            cont.append(f.registro(nome, 2 if rnd.random() < 0.1 else 1, rnd.choice([0, 0, 1]),
                                   cattivi and rnd.random() < 0.02))          # a volte un contatore interno
        if cattivi and rnd.random() < 0.15:     # nomi strani (giro 3, 08b M1): zeri davanti, doppio, fuori regola
            strano = rnd.choice([f'b{b}/tl2axi4/count_0{n}', f'b{b}/tl2axi4/count_0' if n > 1 else None,
                                 f'b{b}/tl2axi4/countx', f'b{b}/tl2axi4/count_{n}_a'])
            if strano and strano not in {f.regs[c]['nome'] for c in cont}:
                cont.append(f.registro(strano, 1, 0))
    memorie = [f.memoria(f'm{j}', rnd.choice([1, 4, 8]), rnd.choice([2, 4, 8, 16]), f'm{j}')
               for j in range(rnd.randint(1, 3))]
    valori = ingressi + registri + cont
    con_ingressi = rnd.random() < 0.3

    def prendi(senza_ingressi=False):
        scelta = [v for v in valori if not (senza_ingressi and v in ingressi)]
        return rnd.choice(scelta)

    def adatta(x, w):
        wx = f.larghezze[x]
        if wx == w:
            return x
        if wx > w:
            return f.op('extract', w, [x], [rnd.randint(0, wx - w)])
        return f.op('concat', w, [f.op('const', w - wx, [], [0]), x])

    for _ in range(rnd.randint(8, 30)):
        if rnd.random() < 0.3:
            m = rnd.choice(memorie)
            a = adatta(prendi(senza_ingressi=not con_ingressi), rnd.choice([1, 2, 3, 4]))
            valori.append(f.op('memr', f.mems[m]['larghezza'], [m, a]))
        else:
            op = rnd.choice(['add', 'xor', 'and', 'or', 'mux', 'eq', 'concat', 'extract'])
            a = prendi()
            w = f.larghezze[a]
            if op in ('add', 'xor', 'and', 'or'):
                valori.append(f.op(op, w, [a, adatta(prendi(), w)]))
            elif op == 'mux':
                valori.append(f.op('mux', w, [adatta(prendi(), 1), a, adatta(prendi(), w)]))
            elif op == 'eq':
                valori.append(f.op(op, 1, [a, adatta(prendi(), w)]))
            elif op == 'concat':
                b = prendi()
                valori.append(f.op('concat', w + f.larghezze[b], [a, b]))
            elif w > 1:
                lo = rnd.randint(0, w - 1)
                valori.append(f.op('extract', rnd.randint(1, w - lo), [a], [lo]))
    # catene di mux lunghe (catene_mux le trasforma: da N_MIN = 8 in su) che usano anche i contatori, e a volte una
    # lettura il cui indirizzo è la catena: così le letture anticipate cambiano id fra f, catene e impacchettamento
    # (giro 2 sul codice, 06b M2)
    for _c in range(rnd.choice([0, 1, 1, 2])):
        w = rnd.choice([1, 2, 4])
        m = adatta(prendi(senza_ingressi=True), w)
        for _j in range(rnd.randint(8, 20)):
            m = f.op('mux', w, [adatta(prendi(senza_ingressi=True), 1), adatta(prendi(senza_ingressi=True), w), m])
        valori.append(m)
        if rnd.random() < 0.6:
            mm = rnd.choice(memorie)
            valori.append(f.op('memr', f.mems[mm]['larghezza'], [mm, adatta(m, rnd.choice([1, 2, 3]))]))
    for r in registri:
        if cattivi and cont and rnd.random() < 0.1:
            c = rnd.choice(cont)
            f.prossimo(r, adatta(c, f.larghezze[r]) if f.larghezze[c] != f.larghezze[r] else c)
        else:
            f.prossimo(r, adatta(prendi(), f.larghezze[r]))
    for c in cont:
        w = f.larghezze[c]
        k = rnd.random() if cattivi else 1.0
        if k < 0.03:                                  # next = sé stesso (giro 4, 10b M1)
            f.prossimo(c, c)
        elif k < 0.06:                                # next = un altro contatore largo uguale, preso diretto
            altri = [x for x in cont if x != c and f.larghezze[x] == w]
            f.prossimo(c, rnd.choice(altri) if altri else c)
        else:
            f.prossimo(c, f.op('xor', w, [c, adatta(prendi(), w)]))
    for m in memorie:
        for _ in range(rnd.randint(0, 2)):
            dato = adatta(prendi(), f.mems[m]['larghezza'])
            if cattivi and rnd.random() < 0.1:
                cs = [c for c in cont if f.larghezze[c] == f.mems[m]['larghezza']]
                dato = rnd.choice(cs) if cs else dato
            f.scrivi(m, adatta(prendi(), 1), adatta(prendi(), rnd.choice([1, 2, 3, 4])), dato)
    for j in range(rnd.randint(1, 3)):
        f.uscita(f'o{j}', prendi())
    if cattivi and rnd.random() < 0.1:
        f.uscita('oc', rnd.choice(cont))
    return fnx.leggi_testo(f.testo())


def esegui(f, doc, prog, mappa, cicli, seme):
    """programma scritto, riletto ed eseguito contro l'interprete sul FNX-IR di partenza f."""
    with tempfile.TemporaryDirectory() as d:
        nome = os.path.join(d, 'chip')
        modello_rif.scrivi_file(nome, doc, prog, TAB)
        p = modello_rif.Programma.da_file(nome, TAB)
    m = modello_rif.Macchina(p)
    rif = interprete.Interprete(f)
    r = random.Random(seme)
    for c in range(cicli):
        val = {n: r.getrandbits(w) for _i, n, w in f.ingressi}
        rif.imposta(val)
        atteso = rif.valuta()
        rif.fronte()
        stato = rif.stato()
        if val:
            m.scrivi_ingressi(val)
        s = m.vcycle()
        if s['uscite'] != atteso:
            raise Sbagliato(f'ciclo {c}: uscite diverse')
        for n, v in stato.items():
            if n in mappa:
                pacco, j = mappa[n]
                x = (s['registri'][pacco] >> j) & 1
            else:
                x = s['registri'].get(n, s['memorie'].get(n))
            if x != v:
                raise Sbagliato(f'ciclo {c}: {n} {x}, atteso {v}')


def fpga_giusta(f, doc, info, F):
    """ogni registro nuovo nella FPGA di d0 di tutti i suoi contatori; il resto nella FPGA di d0."""
    p = info['pacchi']
    fn, bp = p['fpga_nome'], p['blocco_pozzo']
    dove = lambda nome: doc['registri'][nome]['padrone'][0][0]
    pacchi = {}
    for c, (pacco, _j) in p['mappa'].items():
        pacchi.setdefault(pacco, set()).add(fn[c])
    if set(p['fpga_pacco']) != set(pacchi):             # info['pacchi']['fpga_pacco'] dice il vero (12b B2)
        raise Sbagliato(f"fpga_pacco: registri {sorted(set(p['fpga_pacco']) ^ set(pacchi))[:3]} in più o mancanti")
    for pacco, fs in pacchi.items():
        if p['fpga_pacco'][pacco] != next(iter(fs)):
            raise Sbagliato(f"fpga_pacco di {pacco}: {p['fpga_pacco'][pacco]}, i suoi contatori in {fs}")
        if len(fs) != 1:
            raise Sbagliato(f'{pacco}: contatori in FPGA {sorted(fs)} in d0')
        if pacco not in doc['registri']:
            raise Sbagliato(f'{pacco}: non è nel doc')
        if dove(pacco) != next(iter(fs)):
            raise Sbagliato(f'{pacco}: nella FPGA {dove(pacco)}, i suoi contatori in {fs}')
    if F == 1:
        return
    for d in f.regs.values():
        n = d['nome']
        if n in p['mappa'] or n not in doc['registri']:
            continue
        if dove(n) != bp[('r', n)]:
            raise Sbagliato(f'registro {n}: FPGA {dove(n)}, in d0 {bp[("r", n)]}')
    for d in f.mems.values():
        n = d['nome']
        if n in doc['memorie'] and doc['memorie'][n]['fpga'] != bp[('m', n)]:
            raise Sbagliato(f'memoria {n}: FPGA {doc["memorie"][n]["fpga"]}, in d0 {bp[("m", n)]}')
    for j, (n, _v) in enumerate(f.uscite):
        fs = {x[0] for x in doc['uscite'][n]['parole']}
        if fs != {bp[('o', j)]}:
            raise Sbagliato(f'uscita {n}: FPGA {sorted(fs)}, in d0 {bp[("o", j)]}')


def una(f, F, k, L, seme, modo, catene=True, solo_tagliate=True, cicli=25, alfa=1.0):
    """compila con pacchi=True e fa i tre controlli; ritorna info o None se non sta in k core."""
    import anticipa as ANT
    import catene_mux
    kw = dict(k=k, L=L, tab=TAB, catene=catene, solo_tagliate=solo_tagliate)
    if alfa != 1.0:
        kw['alfa'] = alfa
    g0, _l = ANT.anticipa(catene_mux.catene_mux(f)[0] if catene else f)
    attesa = None                         # la divisione d0 che l'opzione deve usare
    if modo == 'funzione':
        kw['divisione'] = (lambda g: DF.dividi_fpga(g, F, a_caso=random.Random(seme)))
        attesa = DF.dividi_fpga(g0, F, a_caso=random.Random(seme)) if F > 1 else None
    elif modo == 'oggetto':
        kw['divisione'] = DF.dividi_fpga(g0, F, a_caso=random.Random(seme))
        attesa = kw['divisione'] if F > 1 else None
    elif F > 1:
        attesa = DF.dividi_fpga(g0, F, alfa=alfa)
    try:
        doc, prog, info = CP.compila_fpga_pacchi(f, F, pacchi=True, **kw)
    except NON_STA:
        return None
    p = info['pacchi']
    if attesa is not None and p['blocco_pozzo'] != dict(attesa.blocco_pozzo):
        raise Sbagliato(f'd0 non è la divisione attesa ({modo})')
    esegui(f, doc, prog, p['mappa'], cicli, seme)
    fpga_giusta(f, doc, info, F)
    h = fnx.leggi_testo(CP.IP.impacchetta(f, dove={c: p['fpga_nome'][c] for c in p['mappa']},
                                          escludi=frozenset(p['lasciati']), ignora=frozenset(p['bus_ignorati']))[0].testo())
    dove = {c: p['fpga_nome'][c] for c in p['mappa']}
    try:
        uguali.struttura(f, h, dove, frozenset(p['lasciati']))
        uguali.simula(f, h, 2, 6, 'tabella', lambda t: None, dove, frozenset(p['lasciati']))
    except uguali.Diverso as e:
        raise Sbagliato(f'uguali: {e}') from e
    return info


def caso_r1():
    """giro 1, R1, il controesempio del revisore 01c (gstack/01c-plan-eng-review.md, diretto.py): bus x con count e
    count_1; y = memr mA[0, count] (anticipabile), z = memr mB[i] (non anticipabile); next count_1 = z xor 0.
    Senza l'esclusione, A* di y userebbe il next di tutto il pacco, che legge mB."""
    f = fnx.Fnx()
    f.nome, f.clock = 'r1', 'clk'
    i = f.ingresso('i', 2)
    ma = f.memoria('mA', 1, 4, 'mA')
    mb = f.memoria('mB', 1, 4, 'mB')
    c0 = f.registro('x/tl2axi4/count', 1, 0)
    c1 = f.registro('x/tl2axi4/count_1', 1, 0)
    y = f.op('memr', 1, [ma, f.op('concat', 2, [f.op('const', 1, [], [0]), c0])])
    z = f.op('memr', 1, [mb, i])
    f.prossimo(c0, f.op('xor', 1, [c0, f.op('const', 1, [], [1])]))
    f.prossimo(c1, f.op('xor', 1, [z, f.op('const', 1, [], [0])]))
    f.scrivi(ma, f.op('const', 1, [], [1]), i, f.op('extract', 1, [i], [0]))
    f.scrivi(mb, f.op('const', 1, [], [1]), i, f.op('extract', 1, [i], [1]))
    f.uscita('o', f.op('xor', 1, [y, f.op('const', 1, [], [0])]))
    return fnx.leggi_testo(f.testo())


def divisione_r1(g):
    """la divisione del controesempio del revisore 01c (gstack/01c-plan-eng-review.md): mA, i registri anticipa/<n> e
    le uscite nella FPGA 0, tutto il resto (contatori e mB) nella FPGA 1."""
    fissa = {}
    for k in [('r', d['nome']) for d in g.regs.values()] + [('m', d['nome']) for d in g.mems.values()] + \
            [('o', j) for j in range(len(g.uscite))]:
        fissa[k] = 0 if (k[1] == 'mA' or str(k[1]).startswith('anticipa/') or k[0] == 'o') else 1
    return DF.dividi_fpga(g, 2, fissa=fissa)


def casi_apposta():
    """caso R1 con la divisione del controesempio (catene e solo_tagliate accesi e spenti): compila, è giusto ed
    esclude count_0; più circuiti a caso con contatori non accettati, bus con un buco o nomi fuori regola: compilano
    (l'opzione non si ferma) e sono giusti."""
    f = caso_r1()
    fatti = 0
    for catene in (True, False):
        for solo in (True, False):
            kw = dict(k=1, L=3, tab=TAB, catene=catene, solo_tagliate=solo, divisione=divisione_r1)
            CP.CF.compila_fpga(f, 2, **kw)                 # senza pacchi la stessa divisione compila
            doc, prog, info = CP.compila_fpga_pacchi(f, 2, pacchi=True, **kw)
            esegui(f, doc, prog, info['pacchi']['mappa'], 25, 0)
            fpga_giusta(f, doc, info, 2)
            if info['pacchi']['nell_indirizzo'] != ['x/tl2axi4/count']:
                raise Sbagliato(f"caso R1: esclusi {info['pacchi']['nell_indirizzo']}")
            if list(info['pacchi']['mappa']) != ['x/tl2axi4/count_1']:      # l'altro si impacchetta davvero
                raise Sbagliato(f"caso R1: impacchettati {sorted(info['pacchi']['mappa'])}")
            fatti += 1
    # non accettati e bus ignorati: ognuno compila (non si ferma) ed è giusto
    cattivi = 0
    for s in range(300):
        rnd = random.Random(50_000 + s)
        f = circuito_con_contatori(rnd, cattivi=True)
        F = rnd.choice([2, 4])
        try:
            info = una(f, F, 2, 3, s, 'kahypar')
        except CP.ErrorePacchi as e:
            raise Sbagliato(f'cattivi, seme {s}: si ferma ({e})') from e
        if info and (info['pacchi']['non_accettati'] or info['pacchi']['bus_ignorati']):
            cattivi += 1
    # una divisione fatta su un altro FNX-IR (come test_compila_fpga.divisione_sbagliata): si ferma, funzione o oggetto
    import anticipa as ANT
    f = caso_r1()
    altro = fnx.leggi_testo(f.testo().replace('xor', 'or'))
    g_altro, _l = ANT.anticipa(altro)
    for div in (DF.dividi_fpga(g_altro, 2), lambda g: DF.dividi_fpga(g_altro, 2)):
        try:
            CP.compila_fpga_pacchi(f, 2, pacchi=True, k=1, L=3, tab=TAB, catene=False, divisione=div)
        except CP.CF.ErroreCompilaFpga:
            continue
        raise Sbagliato('divisione di un altro FNX-IR accettata')
    # nomi riservati: si ferma con ErrorePacchi (mai un altro errore, mai un programma sbagliato)
    for nome, mem in (('anticipa/x', False), ('x/tl2axi4/count_pacco_0', False), ('anticipa/22', True),
                      ('x/tl2axi4/count_pacco_0', True)):
        g = fnx.leggi_testo(f.testo())
        if mem:
            m = g.memoria(nome, 1, 2, 'mr')
            g.uscita('or', g.op('memr', 1, [m, g.op('const', 1, [], [0])]))
        else:
            r = g.registro(nome, 1, 0)
            g.prossimo(r, r)
            g.uscita('or', r)
        g = fnx.leggi_testo(g.testo())
        try:
            CP.compila_fpga_pacchi(g, 2, pacchi=True, k=1, L=3, tab=TAB)
        except CP.ErrorePacchi:
            CP.CF.compila_fpga(g, 2, k=1, L=3, tab=TAB)              # spenta compila
            continue
        raise Sbagliato(f'nome riservato {nome}: non si ferma con ErrorePacchi')
    # con F = 1 un registro `anticipa/...` non è riservato (non c'è divisione): compila ed è giusto (10b B2)
    g = fnx.leggi_testo(f.testo())
    r = g.registro('anticipa/x', 1, 0)
    g.prossimo(r, g.op('xor', 1, [r, g.op('const', 1, [], [1])]))
    g.uscita('or', r)
    g = fnx.leggi_testo(g.testo())
    if una(g, 1, 1, 3, 0, 'kahypar') is None:
        raise Sbagliato('anticipa/x con F 1: non compila')
    return fatti, cattivi


def prova_spenta(n):
    """circuiti di test_anticipa (semi pari e dispari) e, un seme su 3, con catene lunghe di test_catene_mux (come
    test_compila_fpga.con_catene), così anche le catene contano."""
    import test_catene_mux as TCM
    import catene_mux
    stessi = 0
    for s in range(n):
        if s % 3 == 2:
            f, _a = TCM.circuito(random.Random(s), catene_mux.N_MIN)
        else:
            f = TA.circuito(random.Random(s))
        r = random.Random(s)
        F, k, L = r.choice([2, 3, 4, 8]), r.choice([1, 2, 4]), r.choice([1, 3, 14])
        div = (lambda: (lambda g: DF.dividi_fpga(g, F, a_caso=random.Random(s)))) if s % 2 else (lambda: None)
        try:
            a = TP.sha(*CP.CF.compila_fpga(f, F, k=k, L=L, tab=TAB, divisione=div())[:2])
        except NON_STA:
            continue
        b = TP.sha(*CP.compila_fpga_pacchi(f, F, pacchi=False, k=k, L=L, tab=TAB, divisione=div())[:2])
        if a != b:
            raise Sbagliato(f'spenta, seme {s}: sha diverso')
        c = TP.sha(*CP.compila_fpga_pacchi(f, F, pacchi=True, k=k, L=L, tab=TAB, divisione=div())[:2])
        if a != c:
            raise Sbagliato(f'senza contatori, seme {s}: pacchi=True dà un altro programma')
        stessi += 1
    return stessi


def prova_contatori(n):
    conti = {'compilati': 0, 'pacchi': 0, 'bus_divisi': 0, 'lasciati': 0, 'nell_indirizzo': 0, 'non_accettati': 0,
             'bus_ignorati': 0, 'con_catene': 0, 'interni': 0, 'zeri': 0, 'doppi': 0, 'fuori_regola': 0, 'alfa': 0,
             'next_diretto': 0}
    import re
    per_f = {}                            # F -> (compilati, registri nuovi): l'opzione deve impacchettare a ogni F
    for s in range(n):
        rnd = random.Random(10_000 + s)
        f = circuito_con_contatori(rnd)
        F, k, L = rnd.choice([1, 2, 4, 8]), rnd.choice([1, 2, 4]), rnd.choice([1, 3, 14])
        modo = ['kahypar', 'funzione', 'oggetto'][s % 3]
        catene, solo = s % 4 != 3, s % 5 != 4
        alfa = 1.0 if s % 7 else rnd.choice([0.25, 3.0])      # giro 3, 08b B1: alfa diverso da 1 con KaHyPar
        nomi = [d['nome'] for d in f.regs.values()]
        conti['interni'] += sum(1 for d in f.regs.values() if d['interno'] and 'tl2axi4/count' in d['nome'])
        conti['zeri'] += sum(1 for n in nomi if re.fullmatch(r'.+/tl2axi4/count_0[0-9]+', n))
        conti['doppi'] += sum(1 for n in nomi if n.endswith('/tl2axi4/count_0') and n[:-2] in nomi)
        conti['fuori_regola'] += sum(1 for n in nomi if 'tl2axi4/count' in n and not CP.IP.NOME.fullmatch(n))
        conti['next_diretto'] += sum(1 for d in f.regs.values()
                                     if 'tl2axi4/count' in d['nome'] and 'tl2axi4/count' in f.regs.get(d['next'], {}).get('nome', ''))
        try:
            info = una(f, F, k, L, s, modo, catene, solo, alfa=alfa)
        except Sbagliato as e:
            raise Sbagliato(f'contatori, seme {s} (F {F}, {modo}, catene {catene}, solo_tagliate {solo}): {e}') from e
        if info is None:
            continue
        p = info['pacchi']
        conti['compilati'] += 1
        conti['alfa'] += alfa != 1.0 and modo == 'kahypar' and F > 1
        npacchi = len({x[0] for x in p['mappa'].values()})
        conti['pacchi'] += npacchi
        c, q = per_f.get(F, (0, 0))
        per_f[F] = (c + 1, q + npacchi)
        conti['con_catene'] += info.get('catene', {}).get('catene', 0) > 0       # F = 1: compila senza info
        bus = {}
        for c in p['mappa']:
            bus.setdefault(c.split('/')[0], set()).add(p['fpga_nome'][c])
        conti['bus_divisi'] += sum(len(v) > 1 for v in bus.values())
        for x in ('lasciati', 'nell_indirizzo', 'non_accettati', 'bus_ignorati'):
            conti[x] += len(p[x])
    # l'opzione impacchetta davvero: a ogni F almeno un registro nuovo ogni 2 circuiti compilati, qualche bus diviso,
    # e qualche circuito con catene trasformate (giro 2 sul codice, 06c M1/B1 e 06b M2)
    if n >= 100:                          # con pochi circuiti i conti non dicono niente (08c B1, 10c B1)
        for F, (c, q) in sorted(per_f.items()):
            if 2 * q < c:
                raise Sbagliato(f'prova 3, F {F}: {q} registri nuovi su {c} circuiti compilati')
        for x in ('bus_divisi', 'con_catene', 'interni', 'zeri', 'doppi', 'fuori_regola', 'alfa', 'next_diretto'):
            if conti[x] == 0:
                raise Sbagliato(f'prova 3: nessun caso di {x}')
    conti['per_F'] = per_f
    return conti


def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    try:
        stessi = prova_spenta(n)
        print(f'prova 1 e 4 (spenta; senza contatori pacchi=True): {stessi} circuiti con lo stesso sha256')
        conti = prova_contatori(n)
        print(f'prova 3 (contatori): {conti}')
        fatti, cattivi = casi_apposta()
        print(f'prova 3 (casi fatti apposta): caso R1 giusto su {fatti} divisioni; {cattivi} circuiti con contatori '
              'non accettati o bus ignorati compilati e giusti')
    except Sbagliato as e:
        print(f'SBAGLIATO: {e}')
        sys.exit(1)
    print('PROVA PACCHI: OK')


if __name__ == '__main__':
    main()
