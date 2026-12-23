"""Lo scambio dentro la macchina con i lotti veri di un programma compilato (xrcv.py: FILE.txt.lotti): chi manda, a che ciclo, chi riceve.
scambio_a2.py di lab/rtl-fpga/core-v4 mette invece i core di arrivo a caso, e lì lo scambio viene più corto. Caricatore, RTL e banco del
core v4 si usano da fuori, come sono; il programma sull'RTL fa solo gli XSEND, ai cicli veri. La strada B userebbe la stessa raccolta e la
stessa consegna, quindi si misura qui anche lei. I posti di cassetta sono 1.024, per far stare anche i programmi senza tetto.
`voci` di un lotto = nell'ordine degli XSEND, con RIGHE righe aperte alla volta: un valore va nella prima riga da 32 che ha meno di 4
valori per lo stesso core (la consegna porta 8 valori per passo e uno solo per core). RIGHE = 1 è l'ordine degli XSEND e basta.
Con --entro Q i cicli degli XSEND si stringono in proporzione, così che l'ultimo parta al Q % di VCPL: è come sarebbe un ordine che manda presto.
Con --copie N ogni core e ogni valore diventano N: un chip N volte più grande, con lo stesso carico per core e più core per FPGA. Serve per lr10.
Se una FPGA ha più di 96 core (lr10 vero, 266 o 320) la griglia del core cresce da sola, a righe da 24, e valgono i limiti
del circuito (carica4.LIMITI: 1.024 righe con 2 lotti in volo, 256 posti di cassetta): se il programma non ci sta si ferma e lo dice.
Vale per un ciclo del chip in volo: con due un valore può partire dopo VCPL, e qui si ferma (l'adattamento è nei 14 giorni di CONFRONTO-D4-stime.md §4).
Con --conto 1 si ferma al conto del caricatore, senza RTL (pochi secondi).
Uso: python3 scambio_vero.py [--entro Q] [--copie N] [--conto 1] RIGHE FILE.lotti ...     (Verilator; circa un minuto per file, con --copie 3 circa un'ora e un quarto)"""
import collections
import os
import pickle
import sys

sys.dont_write_bytecode = True
LAB = os.path.join(os.path.dirname(os.path.abspath(__file__)), *['..'] * 4, 'lab', 'rtl-fpga', 'core-v4')
sys.path[:0] = [LAB, os.path.join(LAB, 'modello'), os.path.join(LAB, 'banco')]
import carica4  # noqa: E402
import prove4  # noqa: E402

F, X, RIGA, PER_CORE = 8, 2400, 32, 4


def ordina(voci, aperte):
    """voci: [(ciclo, core che manda, casella, [core che ricevono])] in ordine di ciclo."""
    quante = -(-len(voci) // RIGA)
    capienza = [RIGA] * quante
    capienza[-1] = len(voci) - RIGA * (quante - 1)
    righe, conti = [[] for _ in range(quante)], [collections.Counter() for _ in range(quante)]
    vive, prossima = list(range(min(aperte, quante))), min(aperte, quante)
    for v in voci:
        peso = lambda r: max(conti[r][c] for c in v[3])
        r = next((r for r in vive if peso(r) < PER_CORE), None)
        if r is None:
            r = min(vive, key=peso)
        righe[r].append(v)
        conti[r].update(v[3])
        if len(righe[r]) == capienza[r]:
            vive.remove(r)
            if prossima < quante:
                vive.append(prossima)
                prossima += 1
    return [v for r in righe for v in r]


def programma(lotti, conf, aperte, vcpl, Q=4):
    L, nc = conf['L'], conf['NX'] * conf['NY']
    numero = [{} for _ in range(F)]                         # i core usati di ogni FPGA, rinumerati da 0
    for (o, g), voci in sorted(lotti.items()):
        for _t, c, _s, cc in voci:
            for f, x in [(o, c)] + [(g, x) for x in cc]:
                numero[f].setdefault(x, len(numero[f]))
    if max(map(len, numero)) > nc:
        sys.exit(f'{max(map(len, numero))} core, il massimo è {nc}')
    istr, regs, init, quando = collections.defaultdict(list), {}, {}, {}
    for f in range(F):
        manda = collections.defaultdict(set)
        for (o, _g), voci in lotti.items():
            if o == f:
                for t, c, s, _cc in voci:
                    manda[numero[f][c]].add((t, s))
        for c in range(nc):
            miei = sorted(manda[c])
            init[f, c], libero = [[1, 1]], len(miei) + L    # prima si incrementano i valori, poi partono ai loro cicli
            for i, (t, s) in enumerate(miei):
                r, t = 100 + i, max(libero, t)
                init[f, c].append([r, s * 7 + f & 0xFFFF])
                istr[f, c] += [(i, 'ADD', dict(rd=r, a=r, b=1)), (t, 'XSEND', dict(slot=s, a=r))]
                regs[f'r{f}_{s}'], quando[f, s], libero = dict(w=16, padrone=[[f, c, r]], copie=[]), t, t + 1
    vcpl = max(vcpl, max(quando.values()) + L)              # quello vero; gli incrementi all'inizio possono spostare qualche XSEND
    cassetta, posto, docs = collections.defaultdict(list), collections.Counter(), []
    for (o, g), voci in sorted(lotti.items()):
        voci = sorted((quando[o, s], numero[o][c], s, sorted(numero[g][x] for x in cc)) for _t, c, s, cc in voci)
        fuori = []
        for _t, _c, s, cc in ordina(voci, aperte):
            posti = []
            for c in cc:
                posti.append([c, posto[g, c]])
                cassetta[g, c].append([posto[g, c], s * 7 + o & 0xFFFF])
                posto[g, c] += 1
            fuori.append(dict(casella=s, stato=[f'r{o}_{s}', 0], posti=posti))
        docs.append(dict(tipo='stato', da=o, a=g, scadenza=max(0, max(v[0] for v in voci) + L + X - vcpl), voci=fuori))
    for g in range(F):
        c = next(c for c in range(nc) if posto[g, c] and all(t != vcpl - L for t, *_x in istr[g, c]))
        istr[g, c].append((vcpl - L, 'XRCV', dict(rd=20, posto=0)))
    doc, parole = prove4.a_mano(conf, istr, docs, X=X, Q=Q, F=F, vcpl=vcpl, registri=regs, cassetta=cassetta)
    for k in doc['core']:
        k['init'] = init[k['fpga'], k['core']]
    return dict(doc, Cp=1024), parole, max(posto.values())


def stringi(lotti, entro):
    ultimo = max(v[0] for vv in lotti.values() for v in vv)
    return {k: [(t * entro // ultimo, *resto) for t, *resto in vv] for k, vv in lotti.items()}


def copia(lotti, n):
    return {k: [(t, c * n + j, s * n + j, [x * n + j for x in cc]) for t, c, s, cc in vv for j in range(n)] for k, vv in lotti.items()}


def main():
    import rtl4
    arg, opz = sys.argv[1:], {'--entro': 0, '--copie': 1, '--conto': 0}
    while arg[0] in opz:
        opz[arg[0]], arg = int(arg[1]), arg[2:]
    entro, copie, aperte = opz['--entro'], opz['--copie'], int(arg[0])
    for nome in arg[1:]:
        lotti, righe = pickle.load(open(nome, 'rb')), [r.split() for r in open(nome.removesuffix('.lotti'))]
        vcpl, k = (next(int(r[1]) for r in righe if r[0] == x) for x in ('vcpl', 'k'))
        core = max(k, *(len({x for (o, g), vv in lotti.items() for v in vv for x in ([v[1]] if o == f else []) + (v[3] if g == f else [])}) for f in range(F)))
        conf = prove4.GRANDE if copie == 1 and core <= 96 else dict(prove4.GRANDE, NX=24, NY=max(4 * copie, -(-core * copie // 24)))
        vero = copie == 1 and core > 96
        limiti = dict(prove4.limiti(conf), **({} if vero else dict(CP=1024)), **(dict(NRIGHE=4096) if copie > 1 else {}))
        if max(v[0] for vv in lotti.values() for v in vv) >= vcpl:
            sys.exit(f'{nome}: un XSEND parte dopo VCPL ({vcpl}), è un programma per due cicli in volo: qui lo scambio uscirebbe troppo corto')
        if entro:
            lotti = stringi(lotti, vcpl * entro // 100)
        doc, parole, posti = programma(copia(lotti, copie), conf, aperte, vcpl, 2 if vero else 4)
        if vero and posti > 256:
            sys.exit(f'{nome}: {posti} posti in un core, la cassetta del circuito ne ha 256')
        if vero:
            doc['Cp'] = 256
        car = carica4.Caricatore(doc, parole, limiti)
        if not opz['--conto']:
            prove4.valida(car, 1)
            m = rtl4.Macchina(car, 1, DP=conf['DP'], ritardo=(1, 1))
            m.corsa(2)
        caso = os.path.basename(nome).split('.')[0] + f', copie {copie}' * (copie > 1) + (f', ultimo XSEND al {entro} % di VCPL' if entro else '')
        print(f'{caso}, righe aperte {aperte}: al più {posti} posti in un core; passi di raccolta al più {max(map(len, car.raccolta.values()))}, '
              f'di consegna {max(map(len, car.consegna.values()))}; conto del caricatore senza trasporto {car.scambio_massimo(0, conf["DP"])}'
              + ('' if opz['--conto'] else f'; misurato sull\'RTL {m.conti["scambio_max"]} (trasporto 1 compreso), pause {m.conti["pause"]}'), flush=True)


if __name__ == '__main__':
    main()
