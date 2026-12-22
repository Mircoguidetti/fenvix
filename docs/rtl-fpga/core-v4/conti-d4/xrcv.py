"""Quanto allungano il programma le XRCV della v4 (CONFRONTO-D4.md §2): il Rocket a 64 core con A2, 8 FPGA, ricompilato con una XRCV
per ogni parola ricevuta da un'altra FPGA, dentro il calendario (un ciclo di emissione, valore pronto dopo L).
Il compilatore della fase 2 e misura.py di A2 si usano da fuori, come sono: si cambiano quattro punti di `pianifica`, qui in memoria.
Modi:
  propria   ogni core che legge la parola ha la sua XRCV (come i posti degli ingressi di oggi);
  sparsa T  un core tiene al più T XRCV; le altre parole entrano nel core con meno istruzioni e arrivano con un SEND
            (ISA-v4.md §9: "un valore che serve a più core può entrare in uno solo e girare con i SEND").
In v2 al posto della XRCV c'è una copia del registro su sé stesso: stesso posto nel calendario, programma ancora eseguibile.
Uso: python -I xrcv.py MODO T FNX K ID --divisione-oggi FILE.pkl --uscita FILE.txt     (python con KaHyPar; circa 15 min e 7 GB)
     python -I xrcv.py prova: circuiti a caso su più FPGA, eseguiti sul motore della fase 2 contro il FNX-IR"""
import collections
import inspect
import os
import sys

sys.dont_write_bytecode = True
LAB = os.path.join(os.path.dirname(os.path.abspath(__file__)), *['..'] * 4, 'lab', 'rtl-fpga')
sys.path[:0] = [os.path.join(LAB, 'fase3a', 'a2'), os.path.join(LAB, 'fase2', 'compilatore'), os.path.join(LAB, 'fase2', 'motore'),
                os.path.join(LAB, 'fase1', 'fnxir')]
import calendario as CA  # noqa: E402
import compila as CO  # noqa: E402
import registri as RE  # noqa: E402

PUNTI = (("    fatto = {}   ", "    attese = {}\n    fatto = {}   "),
         ("            ingr[c].add(x)\n        elif x in stato_di:", "            ingr[c].add(x)\n            attese.setdefault((x, c), []).append(chi)\n        elif x in stato_di:"),
         ("    letti = set().union", "    ricevi(P, W, attese, ingr, nodo, collega, L, NX, NY, k_core=div.k)\n    letti = set().union"),
         ("    _calendario(P, NX, NY, L)\n", "    _calendario(P, NX, NY, L)\n    chiudi(P)\n"))
ORIGINALE = inspect.getsource(CA.pianifica)
CONTI = []                                  # un calendario per riga: VCPL, XRCV, al massimo in un core, spostate, registri della rete vivi


def fai_ricevi(tetto):
    def ricevi(P, W, attese, ingr, nodo, collega, L, NX, NY, k_core):
        esterni = {x for d in W.ingressi.values() if d['nome'].startswith('x:') for x in d['parole']}
        ferme = {x for _n, _w, xs in W.uscite for x in xs}              # parole che escono dal chip: restano dove sono
        carico = collections.Counter(z.core for z in P.nodi)
        posti, dove, spostate = collections.Counter(), {}, 0
        chieste = sorted((x, c) for x, c in attese if x in esterni)
        for x, c in sorted(chieste, key=lambda v: (v[0] not in ferme, -len(attese[v]), v)):    # prima chi la legge di più
            if tetto is None or x in ferme or posti[c] < tetto:
                m = c
            else:
                m = dove[x] if x in dove else min((q for q in range(k_core) if posti[q] < tetto), key=lambda q: (carico[q], q), default=c)
            if m != c:
                spostate += 1
                ingr[c].discard(x)
                ingr[m].add(x)
                carico[m] += 1
            if (x, m) not in dove:
                z = dove[(x, m)] = nodo('xrcv', m, [], x, x=x)
                dove.setdefault(x, m)
                posti[m] += 1
                carico[m] += 1
            z = dove[(x, m)]
            if m != c:
                h = CA.salti(m, c, NX, NY)
                s = nodo('invio', m, [x], None, x=x, dest=c, h=h)
                collega(z, s, L)
                z, ritardo = s, L + h + 1
            else:
                ritardo = L
            for chi in attese[(x, c)]:
                collega(z, chi, ritardo)
        P.ricevute = (posti, spostate)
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
    posti, spostate = P.ricevute
    CONTI.append((P.vcpl, sum(posti.values()), max(posti.values(), default=0), spostate, vivi))
    for z in P.nodi:
        if z.tipo == 'xrcv':
            z.tipo, z.legge = 'scrivi', [z.x]


def innesta(tetto):
    testo = ORIGINALE
    for prima, dopo in PUNTI:
        if testo.count(prima) != 1:
            sys.exit(f'calendario.py è cambiato: {prima!r}')
        testo = testo.replace(prima, dopo)
    CA.ricevi, CA.chiudi = fai_ricevi(tetto), chiudi
    exec(compile(testo, 'pianifica con XRCV', 'exec'), CA.__dict__)
    CO.pianifica = CA.pianifica


def main():
    if sys.argv[1:] == ['prova']:
        sys.path.insert(0, os.path.join(LAB, 'fase2', 'compilatore', 'test'))
        import test_compila_fpga as T
        for tetto in (None, 2, 0):
            innesta(tetto)
            CONTI.clear()
            uguali, parole, _a, _b = T.casuali(120, 7)
            print(f'tetto {tetto}: {uguali} programmi su 120 uguali all\'interprete; XRCV {sum(c[1] for c in CONTI)}, spostate {sum(c[3] for c in CONTI)}')
        return
    modo, tetto = sys.argv[1], int(sys.argv[2])
    innesta(None if modo == 'propria' else tetto)
    fnx, k, id_ = sys.argv[3:6]
    uscita = sys.argv[sys.argv.index('--uscita') + 1]
    sys.argv = ['misura.py', fnx, 'A2', k, 'a', id_] + sys.argv[6:]
    import misura
    misura.main()
    vcpl = [int(x) for r in open(uscita) if r.startswith('vcpl_fpga ') for x in r.split()[1:]]
    with open(uscita, 'a') as f:
        f.write(f'modo {modo} {tetto}\n')
        for p, v in enumerate(vcpl):
            c = next(c for c in reversed(CONTI) if c[0] == v)
            f.write(f'fpga_{p} vcpl {v} xrcv {c[1]} al_massimo_in_un_core {c[2]} spostate {c[3]} registri_rete_vivi {c[4]}\n')


if __name__ == '__main__':
    main()
