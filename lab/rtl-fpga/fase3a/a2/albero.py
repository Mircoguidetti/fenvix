"""A2, passo 1 (misura, non cambia niente): com'è fatto l'albero che legge i contatori `tl2axi4/count*` del 64 core.
Serve a scegliere la variante di A2 (docs/rtl-fpga/fase3a/a2/PIANO-A2.md). Si guarda il FNX-IR così com'è, con il
lettore della fase 1 usato da fuori (nessun file della fase 1 o 2 cambia).

Cosa si conta:
  1. i contatori (registri con `tl2axi4/count` nel nome): quanti, larghezze;
  2. l'albero: le operazioni raggiungibili dai contatori passando solo per `mux` (come dato, non come selettore),
     `extract`, `concat`, `pad`/`zext` se ci sono; il resto sono i "lettori" dell'albero;
  3. i lettori: tipo di operazione, se il secondo argomento è una costante, e se usano l'albero come dato o come
     selettore; chi li usa (next di registri, scritture di memoria, uscite);
  4. i selettori dei `mux` dell'albero: da quali registri e ingressi dipendono (cono all'indietro fino ai registri);
  5. dove va il risultato: i registri il cui next dipende da un lettore dell'albero (cono in avanti fino ai registri).
Uso: python3 -I albero.py FILE.fnx
"""
import collections
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402

CONTATORE = 'tl2axi4/count'
PASSANTI = {'extract', 'concat', 'pad', 'zext', 'sext'}   # portano il valore del contatore così com'è (o un pezzo)


def main():
    g = fnx.leggi_testo(open(sys.argv[1]).read())
    cont = {i for i, d in g.regs.items() if CONTATORE in d['nome']}
    larg = collections.Counter(g.regs[i]['larghezza'] for i in cont)
    print(f'contatori: {len(cont)} registri, larghezze {dict(larg)}')
    usi = collections.defaultdict(list)         # id -> [(id dell'operazione, posizione dell'argomento)]
    for i, (op, w, args, interi) in g.nodi.items():
        for k, a in enumerate(args):
            usi[a].append((i, k))
    next_di = collections.defaultdict(list)     # valore -> registri di cui è il next
    for r, d in g.regs.items():
        next_di[d['next']].append(r)
    uscite = collections.Counter(v for _, v in g.uscite)
    memw = collections.Counter()
    for m, d in g.mems.items():
        for en, ind, dato in d['scritture']:
            for v in (en, ind, dato):
                memw[v] += 1
    # albero: dai contatori, in avanti, solo attraverso mux (come dato) e operazioni passanti
    albero, coda = set(cont), list(cont)
    lettori = collections.Counter()
    esempi = {}
    selettori = set()
    usi_fuori = collections.Counter()           # valori dell'albero usati come next, memw o uscita
    while coda:
        v = coda.pop()
        if next_di.get(v) and v not in cont:
            usi_fuori['next di registro'] += 1
        if memw.get(v):
            usi_fuori['scrittura di memoria'] += 1
        if uscite.get(v):
            usi_fuori['uscita'] += 1
        for i, k in usi[v]:
            op, w, args, interi = g.nodi[i]
            if (op == 'mux' and k in (1, 2)) or op in PASSANTI:
                if op == 'mux':
                    selettori.add(args[0])
                if i not in albero:
                    albero.add(i)
                    coda.append(i)
                continue
            altro = [a for j, a in enumerate(args) if j != k]
            costanti = all(a in g.nodi and g.nodi[a][0] == 'const' for a in altro)
            chiave = (op, 'selettore' if op == 'mux' and k == 0 else 'dato',
                      'con costante' if altro and costanti else 'senza costante' if altro else 'da solo',
                      'dal contatore' if v in cont else "dall'albero")
            lettori[chiave] += 1
            esempi.setdefault(chiave, (i, g.nodi[i], [g.nodi[a] if a in g.nodi else ('reg' if a in g.regs else 'in')
                                                       for a in altro][:2]))
    print(f"albero: {len(albero) - len(cont)} operazioni oltre ai contatori "
          f"({dict(collections.Counter(g.nodi[i][0] for i in albero if i in g.nodi))})")
    print(f"valori dell'albero usati direttamente come next, scrittura o uscita: {dict(usi_fuori)}")
    print('lettori (operazione, come, altro argomento, da dove), quanti:')
    for c, n in lettori.most_common():
        print(f'  {c}: {n}; esempio {esempi[c]}')
    # selettori: cono all'indietro fino a registri e ingressi
    def cono_indietro(radici):
        visti, coda, regs, ins = set(), list(radici), set(), set()
        nomi_in = {i for i, _, _ in g.ingressi}
        while coda:
            v = coda.pop()
            if v in visti:
                continue
            visti.add(v)
            if v in g.regs:
                regs.add(v)
            elif v in nomi_in:
                ins.add(v)
            elif v in g.nodi:
                coda.extend(g.nodi[v][2])
        return regs, ins, len(visti)
    regs, ins, n = cono_indietro(selettori - albero)
    print(f'selettori dei mux dell\'albero: {len(selettori)}; il loro cono all\'indietro: {n} valori, {len(regs)} '
          f'registri ({len(regs & cont)} contatori), {len(ins)} ingressi')
    pref = collections.Counter('/'.join(g.regs[r]['nome'].split('/')[:3]) for r in regs)
    print(f'  registri dei selettori per prefisso del nome (i 15 più frequenti): {pref.most_common(15)}')
    # dove va: registri il cui next dipende da un lettore dell'albero (cono in avanti, fermo ai registri)
    radici = set()
    for i in albero:
        for j, k in usi[i]:
            if j not in albero:
                radici.add(j)
    visti, coda, dest = set(), list(radici), set()
    while coda:
        v = coda.pop()
        if v in visti:
            continue
        visti.add(v)
        for r in next_di.get(v, []):
            dest.add(r)
        for j, _ in usi[v]:
            coda.append(j)
    pref = collections.Counter('/'.join(g.regs[r]['nome'].split('/')[:3]) for r in dest)
    print(f'registri il cui next dipende dai lettori dell\'albero: {len(dest)} ({len(dest & cont)} contatori); '
          f'per prefisso (i 15 più frequenti): {pref.most_common(15)}')
    print(f'operazioni nel cono in avanti dei lettori: {len(visti)}')


if __name__ == '__main__':
    main()
