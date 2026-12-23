"""I valori che arrivano dalle altre FPGA, per la strada B e per la v4 (CONFRONTO-D4-stime.md §2): quanto allungano il programma e in quali core
arrivano. Rocket a 64 core con A2, 8 FPGA. Il compilatore della fase 2 e misura.py di A2 si usano da fuori, come sono: si cambiano quattro
punti di `pianifica`, qui in memoria.
  STRADA v4  ogni valore ricevuto costa una XRCV nel calendario (un ciclo di emissione, pronto dopo L); al più 256 posti di cassetta per core
  STRADA B   il valore è già nel registro a inizio ciclo (contratti/ISA.md §2): niente istruzioni in più
  TETTO T    di uno stesso lotto (valori da una FPGA all'altra) un core riceve al più T valori; gli altri entrano nel core con meno istruzioni
             e arrivano con un SEND (ISA-v4.md §9). 0 = nessun tetto: ogni core che legge un valore lo riceve da solo
In v2 al posto della XRCV c'è una copia del registro su sé stesso: stesso posto nel calendario, programma ancora eseguibile.
Uso: python -I xrcv.py STRADA T FNX K ID --divisione-oggi FILE.pkl --uscita FILE.txt     (python con KaHyPar; circa 13 min e 7 GB)
     scrive anche FILE.txt.lotti, che scambio_vero.py passa all'RTL
     python -I xrcv.py prova: circuiti a caso su più FPGA, eseguiti sul motore della fase 2 contro il FNX-IR"""
import collections
import inspect
import os
import pickle
import sys

sys.dont_write_bytecode = True
LAB = os.path.join(os.path.dirname(os.path.abspath(__file__)), *['..'] * 4, 'lab', 'rtl-fpga')
sys.path[:0] = [os.path.join(LAB, 'fase3a', 'a2'), os.path.join(LAB, 'fase2', 'compilatore'), os.path.join(LAB, 'fase2', 'motore'),
                os.path.join(LAB, 'fase1', 'fnxir')]
import calendario as CA  # noqa: E402
import compila as CO  # noqa: E402
import compila_fpga as CF  # noqa: E402
import isa as ISA  # noqa: E402

PUNTI = (("    fatto = {}   ", "    attese = {}\n    fatto = {}   "),
         ("            ingr[c].add(x)\n        elif x in stato_di:", "            ingr[c].add(x)\n            attese.setdefault((x, c), []).append(chi)\n        elif x in stato_di:"),
         ("    letti = set().union", "    ricevi(P, W, attese, ingr, nodo, collega, L, NX, NY)\n    letti = set().union"),
         ("    _calendario(P, NX, NY, L)\n", "    _calendario(P, NX, NY, L)\n    chiudi(P)\n"))
ORIGINALE, PEZZO, UNISCI = inspect.getsource(CA.pianifica), CF.pezzo, CF.unisci
POSTI = 256                                 # posti di cassetta per core nel core costruito
CONTI = []                                  # un calendario per riga: nomi dei valori, VCPL, posti, al massimo in un core, SEND in più, registri della rete vivi
DA = {}                                     # nome del registro -> FPGA che lo manda
LOTTI = {}


def fai_ricevi(strada, tetto):
    def ricevi(P, W, attese, ingr, nodo, collega, L, NX, NY):
        da = {x: DA[d['nome'][2:]] for d in W.ingressi.values() if d['nome'].startswith('x:') for x in d['parole']}
        ferme = {x for _n, _w, xs in W.uscite for x in xs}              # parole che escono dal chip: restano dove sono
        carico = collections.Counter(z.core for z in P.nodi)
        usati = sorted(carico)
        posti, per_lotto, primo, qui, inviati = collections.Counter(), collections.Counter(), {}, {}, 0

        def sta(x, c):
            return not tetto or per_lotto[da[x], c] < tetto and (strada == 'B' or posti[c] < POSTI)
        for x, c in sorted(((x, c) for x, c in attese if x in da), key=lambda v: (v[0] not in ferme, -len(attese[v]), v)):   # prima chi la legge di più
            if x in ferme or sta(x, c):
                m = c
            elif x in primo:
                m = primo[x]
            else:
                m = min((q for q in usati if sta(x, q)), key=lambda q: (carico[q], q), default=c)
            if (x, m) not in qui:
                qui[x, m] = nodo('xrcv', m, [], x, x=x) if strada == 'v4' else None
                primo.setdefault(x, m)
                posti[m] += 1
                per_lotto[da[x], m] += 1
                carico[m] += strada == 'v4'
            z, ritardo = qui[x, m], L
            if m != c:
                inviati += 1
                ingr[c].discard(x)
                ingr[m].add(x)
                carico[m] += 1
                h = CA.salti(m, c, NX, NY)
                s = nodo('invio', m, [x], None, x=x, dest=c, h=h)
                if z:
                    collega(z, s, L)
                z, ritardo = s, L + h + 1
            for chi in attese[x, c] if z else ():
                collega(z, chi, ritardo)
        P.ricevute = (frozenset(d['nome'] for d in W.ingressi.values()), posti, inviati)
    return ricevi


def chiudi(P):
    """dopo il calendario: conti di questa FPGA, e le XRCV diventano copie del registro su sé stesso."""
    fine = {}
    for z in P.nodi:
        for x in z.legge:
            fine[z.core, x] = max(fine.get((z.core, x), 0), z.t)
    eventi = collections.defaultdict(list)                      # registri della rete vivi insieme: SEND, più una copia di stato fissa
    for z in P.nodi:
        if z.tipo == 'invio':
            eventi[z.dest] += [(z.t, 1), (max(z.t, fine[z.dest, z.x]) + 1, -1)]
    copie = collections.Counter(z.dest for z in P.nodi if z.tipo == 'copia')
    vivi = max(copie.values(), default=0)
    for c, e in eventi.items():
        n = copie[c]
        for _t, d in sorted(e):
            n += d
            vivi = max(vivi, n)
    nomi, posti, inviati = P.ricevute
    CONTI.append((nomi, P.vcpl, sum(posti.values()), max(posti.values(), default=0), inviati, vivi))
    for z in P.nodi:
        if z.tipo == 'xrcv':
            z.tipo, z.legge = 'scrivi', [z.x]


def pezzo(g, d, p):
    DA.update({r['nome']: d.fpga_reg[i] for i, r in g.regs.items()})
    return PEZZO(g, d, p)


def fai_unisci(strada):
    """dal programma finito, senza usare i conti di sopra: i lotti {(da, a): [(ciclo dell'XSEND, core che manda, casella, [core che
    ricevono])]} con le sole parole lette. Con la v4 controlla che ogni parola letta abbia la sua XRCV, e che nessuno la legga prima di L."""
    def unisci(g, d, pezzi, risultati, caselle):
        doc, prog, scambi = UNISCI(g, d, pezzi, risultati, caselle)
        tab, letture, xsend = ISA.leggi_tabella(), {}, {}
        for (p, c), parole in prog.items():
            t = 0
            for w in parole:
                nome, v = ISA.decodifica(tab, w)[:2]
                if nome == 'XSEND':
                    xsend[p, v['slot']] = (t, c)
                for r in {v[f] for f in CA.CAMPI_REG if f in v}:
                    letture.setdefault((p, c, r), []).append((t, nome == 'OR' and v['rd'] == r))
                t += v['n'] if nome == 'NOP' else 1
        uscite = {tuple(x) for u in doc['uscite'].values() for x in u['parole']}
        LOTTI.clear()
        for s in doc['scambi']:
            arrivi = collections.defaultdict(list)
            for p, c, r in s['destinazioni']:
                ll = letture.get((p, c, r), [])
                if ll:
                    arrivi[p].append(c)
                    if strada == 'v4' and not (ll[0][1] and all(t >= ll[0][0] + doc['L'] for t, _x in ll[1:])):
                        sys.exit(f'FPGA {p} core {c} registro {r}: letto senza la sua XRCV')
                elif (p, c, r) in uscite:
                    arrivi[p].append(c)
            for p, cc in arrivi.items():
                LOTTI.setdefault((s['fpga'], p), []).append((*xsend[s['fpga'], s['casella']], s['casella'], sorted(cc)))
        return doc, prog, scambi
    return unisci


def innesta(strada, tetto):
    testo = ORIGINALE
    for prima, dopo in PUNTI:
        if testo.count(prima) != 1:
            sys.exit(f'calendario.py è cambiato: {prima!r}')
        testo = testo.replace(prima, dopo)
    CA.ricevi, CA.chiudi = fai_ricevi(strada, tetto), chiudi
    exec(compile(testo, 'pianifica con XRCV', 'exec'), CA.__dict__)
    CO.pianifica, CF.pezzo, CF.unisci = CA.pianifica, pezzo, fai_unisci(strada)


def main():
    if sys.argv[1:] == ['prova']:
        sys.path.insert(0, os.path.join(LAB, 'fase2', 'compilatore', 'test'))
        import test_compila_fpga as T
        for strada in ('v4', 'B'):
            for tetto in (0, 2, 1):
                innesta(strada, tetto)
                CONTI.clear()
                uguali, _p, _a, _b = T.casuali(120, 7)
                print(f'{strada}, tetto {tetto}: {uguali} programmi su 120 uguali all\'interprete; valori ricevuti {sum(c[2] for c in CONTI)}, SEND in più {sum(c[4] for c in CONTI)}')
        return
    strada, tetto = sys.argv[1], int(sys.argv[2])
    if strada not in ('v4', 'B'):
        sys.exit('STRADA: v4 o B')
    innesta(strada, tetto)
    fnx, k, id_ = sys.argv[3:6]
    uscita = sys.argv[sys.argv.index('--uscita') + 1]
    sys.argv = ['misura.py', fnx, 'A2', k, 'a', id_] + sys.argv[6:]
    import misura
    nomi = []
    dentro = CF.unisci

    def unisci(g, d, pezzi, risultati, caselle):
        nomi[:] = [({'x:' + n for n in e}, r[2]['vcpl']) for (_h, e), r in zip(pezzi, risultati)]
        return dentro(g, d, pezzi, risultati, caselle)
    CF.unisci = unisci
    misura.main()
    with open(uscita, 'a') as f:
        f.write(f'strada {strada} tetto {tetto}\n')
        for p, (n, v) in enumerate(nomi):                     # il calendario tenuto di questa FPGA: stesso VCPL e stessi arrivi del programma finito
            arrivi = sum(len(cc) for (_da, a), voci in LOTTI.items() if a == p for *_x, cc in voci)
            c = next((c for c in CONTI if c[1:3] == (v, arrivi) and {x for x in c[0] if x.startswith('x:')} <= n), None)
            if not c:
                sys.exit(f'FPGA {p}: nessun calendario con VCPL {v} e {arrivi} valori ricevuti')
            f.write(f'fpga_{p} vcpl {v} valori {c[2]} al_massimo_in_un_core {c[3]} send_in_piu {c[4]} registri_rete_vivi {c[5]}\n')
    pickle.dump(LOTTI, open(uscita + '.lotti', 'wb'))


if __name__ == '__main__':
    main()
