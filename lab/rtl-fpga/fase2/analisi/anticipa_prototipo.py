"""Prototipo (revisione del piano FRA-FPGA, giro 1): letture anticipate X1 come trasformazione del FNX-IR, con il cono A* condiviso.
Non e' il codice del progetto: serve solo a provare che la regola scritta nel piano e' giusta."""
import sys
sys.path.insert(0, '/home/claude/fenvix/lab/rtl-fpga/fase1/fnxir')
import fnx


def anticipabili(f):
    ingressi = {i for i, _n, _w in f.ingressi}
    ok = {}
    for i, (op, w, args, _int) in f.nodi.items():          # ordine topologico
        if op != 'memr':
            continue
        vis, st, buono = set(), [args[1]], True
        while st:
            x = st.pop()
            if x in vis:
                continue
            vis.add(x)
            if x in ingressi:
                buono = False; break
            if x in f.nodi:
                o = f.nodi[x]
                if o[0] == 'memr':
                    if not ok.get(x, False):
                        buono = False; break
                    continue                                 # dato di una lettura anticipata: non si scende
                st.extend(o[2])
        ok[i] = buono
    return {i for i, b in ok.items() if b}


def anticipa(f, guasto=None):
    """Restituisce (g, D) con D = {id lettura originale -> id registro D in g}."""
    ant = anticipabili(f)
    g = fnx.Fnx(); g.nome = f.nome; g.clock = f.clock or 'clk'
    mp = {}
    for i, n, w in f.ingressi:
        mp[i] = g.ingresso(n, w)
    for i, d in f.regs.items():
        mp[i] = g.registro(d['nome'], d['larghezza'], d['init'], d['interno'])
    D = {}
    for i in sorted(ant):
        w = f.nodi[i][1]
        D[i] = g.registro(f'anticipa/{i}', w, 1 if guasto == 'init1' else 0, True)
        mp[i] = D[i]                                         # ogni uso di d diventa un uso di D
    for i, d in f.mems.items():
        mp[i] = g.memoria(d['nome'], d['larghezza'], d['profondita'], d['vnome'])
    for i, (op, w, args, interi) in f.nodi.items():
        if i in ant:
            continue
        mp[i] = g.op(op, w, [mp[a] for a in args], interi)
    # next dei registri originali (in g, valori a inizio... calcolati nel ciclo k)
    nxt = {i: mp[d['next']] for i, d in f.regs.items()}
    nextD = {}
    cp = {}

    def est(x, w):
        wx = g.larghezze[x]
        if wx == w:
            return x
        return g.op('concat', w, [g.op('const', w - wx, [], [0]), x])

    for i in sorted(ant, key=lambda z: list(f.nodi).index(z)):     # topologico
        m, a = f.nodi[i][2]
        # copia del cono dell'indirizzo con registri -> next, letture anticipate -> next(D)
        pass

        def copia(x):
            st = [x]
            while st:
                y = st[-1]
                if y in cp:
                    st.pop(); continue
                if y in f.regs:
                    cp[y] = mp[y] if guasto == 'reg_non_next' else nxt[y]; st.pop(); continue
                o = f.nodi[y]
                if o[0] == 'memr':
                    cp[y] = (mp[y] if guasto == 'catena' else nextD[y]); st.pop(); continue
                manca = [z for z in o[2] if z not in cp]
                if manca:
                    st.extend(manca); continue
                cp[y] = g.op(o[0], o[1], [cp[z] for z in o[2]], o[3]); st.pop()
            return cp[x]
        astar = copia(a)
        md = f.mems[m]
        dato = g.op('memr', md['larghezza'], [mp[m], astar])
        scr = list(md['scritture'])
        if guasto == 'ordine_inverso':
            scr = scr[::-1]
        prof = md['profondita']
        for en, ind, dt in scr:
            wmax = max(g.larghezze[mp[ind]], g.larghezze[astar], prof.bit_length())
            if guasto == 'tronca':
                wmax = min(g.larghezze[mp[ind]], g.larghezze[astar])
                ia = g.op('extract', wmax, [mp[ind]], [0]) if g.larghezze[mp[ind]] > wmax else mp[ind]
                aa = g.op('extract', wmax, [astar], [0]) if g.larghezze[astar] > wmax else astar
                ug = g.op('eq', 1, [ia, aa])
            else:
                ug = g.op('eq', 1, [est(mp[ind], wmax), est(astar, wmax)])
            c = g.op('and', 1, [mp[en], ug])
            if guasto != 'senza_misura':
                wm2 = max(g.larghezze[astar], prof.bit_length())
                dentro = g.op('ult', 1, [est(astar, wm2), g.op('const', wm2, [], [prof])])
                c = g.op('and', 1, [c, dentro])
            dato = g.op('mux', md['larghezza'], [c, mp[dt], dato])
        nextD[i] = dato
    for i, d in f.regs.items():
        g.prossimo(mp[i], nxt[i])
    for i in D:
        g.prossimo(D[i], nextD[i])
    for i, d in f.mems.items():
        for en, ind, dt in d['scritture']:
            g.scrivi(mp[i], mp[en], mp[ind], mp[dt])
    for n, v in f.uscite:
        g.uscita(n, mp[v])
    return fnx.leggi_testo(g.testo()), {i: D[i] for i in D}, mp
