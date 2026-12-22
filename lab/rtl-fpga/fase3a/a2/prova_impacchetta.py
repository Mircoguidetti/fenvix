"""Prova di a2/impacchetta.py e a2/uguali.py (docs/rtl-fpga/fase3a/a2/PIANO-A2.md, sez. 4, passo 3):
  1. caso fatto a mano: 17 contatori da 1 bit e uno da 4 bit in mezzo (indici 0-3 da 1 bit, il primo si chiama
     `count`; indice 4 da 4 bit; indici 5-17 da 1 bit) -> 2 registri nuovi (16 e 1 bit), quello da 4 bit com'è;
     uguali.py (struttura e simulazione) deve dire uguale;
  2. casi che devono fermare impacchetta.py: contatore interno, uscita, next diretto, scrittura di memoria, indice
     mancante, indice doppio;
  3. mutanti del FNX-IR nuovo che uguali.py deve prendere (ognuno da solo, sulla copia del caso a mano);
  4. sul 64 core vero (se si passa il file): 140 registri nuovi, struttura uguale, e due mutanti presi.
Uso: python3 -I prova_impacchetta.py [64core.fnx]   (esce con 0 se tutto va come atteso)
"""
import copy
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402
import impacchetta as ip  # noqa: E402
import uguali as ug  # noqa: E402

ok = True


def errore(msg):
    global ok
    ok = False
    print('ERRATO: ' + msg)


def caso(variante=None):
    """Il caso a mano, come testo FNX-IR. variante: uno dei casi che devono fermare impacchetta.py."""
    f = fnx.Fnx()
    f.nome, f.clock = 'mano', 'clk'
    rst = f.ingresso('reset', 1)
    sel = f.registro('sel', 5, 3)
    acc = f.registro('acc', 1, 0)
    w = f.registro('w', 1, 0) if variante == 'next' else None
    cont = {}
    for k in range(18):
        if variante == 'manca' and k == 9:
            continue
        nome = 'x/tl2axi4/count' if k == 0 else f'x/tl2axi4/count_{k}'
        cont[k] = f.registro(nome, 4 if k == 4 else 1, 2 if k == 4 else int(k % 3 == 0),
                             interno=(variante == 'interno' and k == 2))
    if variante == 'doppio':
        cont[99] = f.registro('x/tl2axi4/count_0', 1, 0)
    if variante == 'nome':                  # contiene tl2axi4/count ma non segue la regola dei nomi
        cont[97] = f.registro('x/tl2axi4/count_a', 1, 0)
    if variante == 'zeri':                  # indice con zeri davanti
        cont[98] = f.registro('x/tl2axi4/count_018', 1, 0)
    if variante == 'esiste':                # il nome di un registro nuovo esiste già (come memoria)
        f.memoria('x/tl2axi4/count_pacco_1', 1, 1, 'v')
    m = f.memoria('m', 4, 8, 'm_v')
    zero1, uno5 = f.op('const', 1, [], [0]), f.op('const', 5, [], [1])
    zero4, uno4 = f.op('const', 4, [], [0]), f.op('const', 4, [], [1])
    sb = [f.op('extract', 1, [sel], [b]) for b in range(5)]
    nx = {}
    for k, c in cont.items():
        if k == 4:
            v = f.op('add', 4, [c, uno4], [])
            nx[k] = f.op('mux', 4, [rst, zero4, v], [])
        else:
            v = f.op('xor', 1, [c, sb[k % 5]], [])
            nx[k] = f.op('mux', 1, [rst, zero1, v], [])
    uno = [k for k in sorted(cont) if k != 4]
    t = cont[uno[0]]
    for n, k in enumerate(uno[1:]):
        t = f.op('mux', 1, [sb[n % 5], cont[k], t], [])
    tre = f.op('const', 4, [], [3])
    e4 = f.op('eq', 1, [cont[4], tre], [])
    nacc = f.op('and', 1, [t, e4], [])
    ind = f.op('extract', 3, [sel], [0])
    rd = f.op('memr', 4, [m, ind], [])
    cinque = f.op('const', 4, [], [5])
    o = f.op('eq', 1, [rd, cinque], [])
    uno3 = f.op('const', 3, [], [1])
    nsel = f.op('add', 5, [sel, uno5], [])
    f.prossimo(sel, nsel)
    f.prossimo(acc, nacc)
    if w is not None:
        f.prossimo(w, cont[5])
    for k, c in cont.items():
        f.prossimo(c, nx[k])
    f.scrivi(m, cont[6] if variante == 'memw' else t, ind, cont[4])
    f.scrivi(m, acc, uno3, rd)
    f.uscita('o', o)
    f.uscita('q', t)
    if variante == 'uscita':
        f.uscita('z', cont[3])
    return f.testo()


def mutanti(h, g):
    """Copie di h con un errore ciascuna: (nome, h2)."""
    rn = {d['nome']: i for i, d in h.regs.items()}
    p0 = rn['x/tl2axi4/count_pacco_0']
    cat = h.regs[p0]['next']
    estr = [i for i, (op, w, a, n) in h.nodi.items() if op == 'extract' and a == [p0]]
    out = []

    def m(nome, fn):
        h2 = copy.deepcopy(h)
        fn(h2)
        out.append((nome, h2))

    def scambia_concat(x):
        op, w, a, n = x.nodi[cat]
        a = list(a)
        a[3], a[4] = a[4], a[3]
        x.nodi[cat] = (op, w, a, n)
    m('due bit scambiati nel concat', scambia_concat)

    def bit_sbagliato(x):
        op, w, a, n = x.nodi[estr[5]]
        x.nodi[estr[5]] = (op, w, a, [n[0] ^ 1])
    m('extract sul bit sbagliato in una foglia', bit_sbagliato)
    m('valore iniziale del registro nuovo con un bit sbagliato',
      lambda x: x.regs[p0].__setitem__('init', x.regs[p0]['init'] ^ 4))
    mm = next(iter(h.mems))
    m('due memw scambiate', lambda x: x.mems[mm]['scritture'].reverse())
    e3 = next(i for i, (op, w, a, n) in h.nodi.items() if op == 'extract' and w == 3)

    def intero(x):
        op, w, a, n = x.nodi[e3]
        x.nodi[e3] = (op, w, a, [1])
    m('un intero cambiato', intero)
    acc = rn['acc']
    altro = next(i for i, (op, w, a, n) in h.nodi.items() if w == 1 and i != h.regs[acc]['next'] and op == 'eq')
    m('next di un registro normale cambiato', lambda x: x.regs[acc].__setitem__('next', altro))

    def copia_morta(x):
        v = x.regs[acc]['next']             # and(albero, eq): copia giusta in più, morta; quello usato diventa or
        op, w, a, n = x.nodi[v]
        x.nodi[max(x.larghezze) + 1] = (op, w, list(a), list(n))
        x.larghezze[max(x.larghezze) + 1] = w
        x.nodi[v] = ('or', w, a, n)
    m('copia giusta ma morta, quella usata sbagliata', copia_morta)
    m('profondità di una memoria cambiata', lambda x: x.mems[mm].__setitem__('profondita', 16))
    m('uscita su un altro nodo', lambda x: x.uscite.__setitem__(0, (x.uscite[0][0], x.uscite[1][1])))
    m("operazione di un nodo cambiata", lambda x: x.nodi.__setitem__(
        x.regs[acc]['next'], ('xor',) + tuple(x.nodi[x.regs[acc]['next']][1:])))
    e4 = next(i for i, (op, w, a, n) in h.nodi.items() if op == 'add' and w == 5)
    m('larghezza di un nodo cambiata', lambda x: x.nodi.__setitem__(e4, (x.nodi[e4][0], 6) + tuple(x.nodi[e4][2:])))
    sel = rn['sel']
    m('larghezza di un registro normale cambiata', lambda x: x.regs[sel].__setitem__('larghezza', 6))
    m('valore iniziale di un registro normale cambiato', lambda x: x.regs[sel].__setitem__('init', 4))
    m('registro normale diventato interno', lambda x: x.regs[sel].__setitem__('interno', True))
    m('nome del clock cambiato', lambda x: setattr(x, 'clock', 'altro'))
    m('nome del modulo cambiato', lambda x: setattr(x, 'nome', 'altro_modulo'))
    return out


def main():
    g = fnx.leggi_testo(caso())
    h, mappa = ip.impacchetta(g)
    h = fnx.leggi_testo(h.testo())        # come sul disco: riletto e ricontrollato
    nuovi = sorted(d['nome'] for d in h.regs.values() if 'pacco' in d['nome'])
    if nuovi != ['x/tl2axi4/count_pacco_0', 'x/tl2axi4/count_pacco_1']:
        errore(f'registri nuovi {nuovi}')
    lar = {d['nome']: d['larghezza'] for d in h.regs.values()}
    if lar.get('x/tl2axi4/count_pacco_0') != 16 or lar.get('x/tl2axi4/count_pacco_1') != 1:
        errore(f'larghezze dei registri nuovi {lar}')
    if lar.get('x/tl2axi4/count_4') != 4:
        errore('il contatore da 4 bit non è rimasto com\'è')
    if mappa.get('x/tl2axi4/count_5') != ('x/tl2axi4/count_pacco_0', 4) or \
            mappa.get('x/tl2axi4/count_17') != ('x/tl2axi4/count_pacco_1', 0) or \
            mappa.get('x/tl2axi4/count') != ('x/tl2axi4/count_pacco_0', 0):
        errore(f'posti dei bit sbagliati: {mappa}')
    try:
        ug.struttura(g, h)
        ug.simula(g, h, 20, 20, 'tabella', lambda t: None)
        print('caso a mano: 2 registri nuovi (16 e 1 bit), uguali per struttura e per 20 semi x 20 cicli')
    except ug.Diverso as e:
        errore(f'caso a mano diverso: {e}')
    for v in ('interno', 'uscita', 'next', 'memw', 'manca', 'doppio', 'nome', 'zeri', 'esiste'):
        try:
            ip.impacchetta(fnx.leggi_testo(caso(v)))
            errore(f'impacchetta non si ferma con il caso "{v}"')
        except ip.ErroreA2 as e:
            print(f'si ferma ({v}): {e}')
    for nome, h2 in mutanti(h, g):
        try:
            ug.struttura(g, h2)
            errore(f'mutante non preso dalla struttura: {nome}')
        except ug.Diverso as e:
            print(f'preso ({nome}): {str(e)[:100]}')
    # misura.py: un registro nuovo con i contatori in FPGA diverse la ferma; con una FPGA sola no
    import misura
    mp = {'c0': ('p', 0), 'c1': ('p', 1), 'd0': ('q', 0)}
    if misura.padroni_pacchi(mp, {'c0': 3, 'c1': 3, 'd0': 6}) != {'p': 3, 'q': 6}:
        errore('padroni_pacchi sbagliato con i padroni giusti')
    try:
        misura.padroni_pacchi(mp, {'c0': 3, 'c1': 5, 'd0': 6})
        errore('misura non si ferma con due padroni nello stesso registro nuovo')
    except misura.ErroreMisura as e:
        print(f'misura si ferma (due padroni): {e}')
    # la simulazione da sola deve prendere almeno i bit scambiati nel concat (stato con un 1 al posto s mod 16)
    try:
        ug.simula(g, mutanti(h, g)[0][1], 20, 20, 'tabella', lambda t: None)
        errore('la simulazione non vede i bit scambiati nel concat')
    except ug.Diverso as e:
        print(f'preso anche dalla simulazione (bit scambiati): {e}')
    if len(sys.argv) > 1:
        g = fnx.leggi_testo(open(sys.argv[1]).read())
        h, _ = ip.impacchetta(g)
        n = sum(1 for d in h.regs.values() if 'count_pacco_' in d['nome'])
        if n != 140:
            errore(f'64 core: {n} registri nuovi invece di 140')
        try:
            ug.struttura(g, h)
            print(f'64 core: {n} registri nuovi, struttura uguale')
        except ug.Diverso as e:
            errore(f'64 core diverso: {e}')
        for nome, h2 in mutanti_grandi(h):
            try:
                ug.struttura(g, h2)
                errore(f'64 core, mutante non preso: {nome}')
            except ug.Diverso as e:
                print(f'64 core, preso ({nome}): {str(e)[:100]}')
    print('PROVA IMPACCHETTA: ' + ('OK' if ok else 'FALLITA'))
    sys.exit(0 if ok else 1)


def mutanti_grandi(h):
    """Due mutanti sul 64 core, cambiati sul posto e rimessi a posto uno dopo l'altro (niente copia da GB)."""
    rn = {d['nome']: i for i, d in h.regs.items()}
    p = rn['ldut/sbus/coupler_to_port_named_mmio_port_axi4/tl2axi4/count_pacco_11']
    cat = h.regs[p]['next']
    op, w, a, n = h.nodi[cat]
    a2 = list(a)
    a2[0], a2[15] = a2[15], a2[0]
    h.nodi[cat] = (op, w, a2, n)
    yield 'bit 0 e 15 scambiati nell\'ultimo registro di sbus', h
    h.nodi[cat] = (op, w, a, n)
    e = next(i for i, (o, w_, a_, n_) in h.nodi.items() if o == 'extract' and a_ == [p] and n_ == [7])
    vecchio = h.nodi[e]
    h.nodi[e] = (vecchio[0], vecchio[1], vecchio[2], [8])
    yield 'extract del bit 8 al posto del 7', h
    h.nodi[e] = vecchio


if __name__ == '__main__':
    main()
