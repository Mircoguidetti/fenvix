"""A2, passo 2: impacchetta i contatori `tl2axi4/count*` da 1 bit, 16 per registro, così nello scambio fra le FPGA
viaggiano 16 contatori in una parola invece di uno (docs/rtl-fpga/fase3a/a2/PIANO-A2.md, sez. 2). Trasforma il FNX-IR
da fuori, prima della divisione, usando fase1/fnxir/fnx.py com'è: nessun file della fase 1 o 2 cambia.

Regole (sez. 2 del piano):
  - un contatore è un registro che si chiama <prefisso>/tl2axi4/count oppure <prefisso>/tl2axi4/count_<n>; il bus è il
    <prefisso>. `count` vale come indice 0. Per ogni bus gli indici di TUTTI i suoi contatori (anche quelli più
    larghi) devono essere 0, 1, ..., N-1, senza buchi e senza doppi (count e count_0 insieme sono un doppio);
  - si impacchettano solo quelli da 1 bit, presi in ordine di indice, 16 per volta: il bit j del registro n del bus è
    il contatore da 1 bit numero 16 n + j nell'elenco dei contatori da 1 bit del bus. Un gruppo finale più corto dà un
    registro più stretto. Quelli più larghi restano come sono;
  - registro nuovo: <prefisso>/tl2axi4/count_pacco_<n>; valore iniziale = i valori iniziali al loro bit; next =
    concat dei next, con il bit più alto per primo (in FNX-IR il primo argomento di concat sono i bit alti);
  - ogni lettura di un contatore impacchettato diventa extract del suo bit;
  - il programma si ferma (ErroreA2, uscita 2) se un contatore da impacchettare è `interno`, è il next diretto di un
    registro (anche di sé stesso), è un'uscita o entra in una scrittura di memoria; se un nome contiene
    `tl2axi4/count` ma non segue la regola dei nomi; se un nome nuovo esiste già.
  - il resto del FNX-IR resta com'è: stessi id, stesso ordine. Gli extract vanno subito prima delle operazioni, i
    concat subito dopo; i registri nuovi in fondo ai registri. fnx.py ricontrolla tutto quando si rilegge il testo.

Uso: python3 -I impacchetta.py ENTRATA.fnx USCITA.fnx   (stampa quanti registri nuovi e quanti contatori per bus)
"""
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402

CONTATORE = 'tl2axi4/count'
NOME = re.compile(r'(.+)/tl2axi4/count(?:_([0-9]+))?')
LARGO = 16


class ErroreA2(Exception):
    pass


def nome_pacco(prefisso, n):
    return f'{prefisso}/tl2axi4/count_pacco_{n}'


def gruppi(g, dove=None, escludi=frozenset(), ignora=frozenset()):
    """Ritorna {prefisso: [[id dei contatori da 1 bit del registro 0], [... del registro 1], ...]} e i contatori più
    larghi lasciati come sono. Controlla nomi e indici.
    Per l'opzione del compilatore (fase3a/pacchi, PIANO-PACCHI.md passo 2), con i valori di difetto tutto come prima:
      - ignora: nomi di registri che non si guardano affatto (né contatori né controlli: restano come sono);
      - escludi: nomi di contatori da 1 bit che non si impacchettano (restano registri da 1 bit), dopo i controlli;
      - dove: {nome del contatore: FPGA}; i contatori da 1 bit di un bus si dividono per FPGA, dalla più bassa alla
        più alta, e dentro ogni FPGA si prendono in ordine di indice, 16 per volta; i registri nuovi del bus si
        numerano di seguito in quest'ordine. Con dove=None una FPGA sola: come prima."""
    bus = {}
    for i, d in g.regs.items():
        if CONTATORE not in d['nome'] or d['nome'] in ignora:
            continue
        m = NOME.fullmatch(d['nome'])
        if not m:
            raise ErroreA2(f"{d['nome']}: contiene {CONTATORE} ma non segue la regola dei nomi")
        indice = 0 if m.group(2) is None else int(m.group(2))
        if m.group(2) is not None and m.group(2) != str(indice):
            raise ErroreA2(f"{d['nome']}: indice con zeri davanti")
        b = bus.setdefault(m.group(1), {})
        if indice in b:
            raise ErroreA2(f"{d['nome']}: indice {indice} doppio nel bus {m.group(1)}")
        b[indice] = i
    out, larghi = {}, []
    for pref, b in sorted(bus.items()):
        if sorted(b) != list(range(len(b))):
            mancano = sorted(set(range(max(b) + 1)) - set(b))
            raise ErroreA2(f'bus {pref}: indici mancanti {mancano[:5]}')
        uno = [b[k] for k in range(len(b)) if g.regs[b[k]]['larghezza'] == 1 and g.regs[b[k]]['nome'] not in escludi]
        larghi += [b[k] for k in range(len(b)) if g.regs[b[k]]['larghezza'] != 1]
        per_fpga = {}
        for c in uno:
            per_fpga.setdefault(0 if dove is None else dove[g.regs[c]['nome']], []).append(c)
        out[pref] = [xs[s:s + LARGO] for _q, xs in sorted(per_fpga.items()) for s in range(0, len(xs), LARGO)]
    return out, larghi


def impacchetta(g, dove=None, escludi=frozenset(), ignora=frozenset()):
    """g: un fnx.Fnx. Ritorna (h, mappa): h è il FNX-IR nuovo (fnx.Fnx), mappa è {nome del contatore: (nome del
    registro nuovo, bit)}. dove, escludi, ignora: vedi gruppi (di difetto come prima)."""
    grp, _ = gruppi(g, dove, escludi, ignora)
    pacchi = [(pref, n, ids) for pref, gs in grp.items() for n, ids in enumerate(gs)]
    dentro = {c for _, _, ids in pacchi for c in ids}
    # controlli: interno, next diretto, uscita, scrittura di memoria
    for c in sorted(dentro):
        if g.regs[c]['interno']:
            raise ErroreA2(f"{g.regs[c]['nome']}: contatore interno")
    for r, d in g.regs.items():
        if d['next'] in dentro:
            raise ErroreA2(f"{g.regs[d['next']]['nome']}: è il next diretto di {d['nome']}")
    for nome, v in g.uscite:
        if v in dentro:
            raise ErroreA2(f"{g.regs[v]['nome']}: è l'uscita {nome}")
    for m, d in g.mems.items():
        for w in d['scritture']:
            if dentro & set(w):
                raise ErroreA2(f"un contatore entra in una scrittura della memoria {d['nome']}")
    nomi = {d['nome'] for d in g.regs.values()} | {d['nome'] for d in g.mems.values()}
    for pref, n, _ in pacchi:
        if nome_pacco(pref, n) in nomi:
            raise ErroreA2(f'{nome_pacco(pref, n)}: il nome esiste già')

    h = fnx.Fnx()
    h.nome, h.clock = g.nome, g.clock
    nuovo = [max([g.prossimo_id] + [i + 1 for i in g.larghezze] + [i + 1 for i in g.mems])]   # id nuovi: dopo tutti

    def prendi():
        i = nuovo[0]
        nuovo[0] += 1
        h.prossimo_id = i
        return i

    def con_id(i):
        h.prossimo_id = i

    for i, nome, w in g.ingressi:
        con_id(i)
        h.ingresso(nome, w)
    for i, d in g.regs.items():
        if i not in dentro:
            con_id(i)
            h.registro(d['nome'], d['larghezza'], d['init'], d['interno'])
    id_pacco, mappa = {}, {}
    for pref, n, ids in pacchi:
        init = sum(g.regs[c]['init'] << j for j, c in enumerate(ids))
        prendi()
        id_pacco[(pref, n)] = h.registro(nome_pacco(pref, n), len(ids), init)
        for j, c in enumerate(ids):
            mappa[g.regs[c]['nome']] = (nome_pacco(pref, n), j)
    for i, d in g.mems.items():
        con_id(i)
        h.memoria(d['nome'], d['larghezza'], d['profondita'], d['vnome'])
    # letture: un extract per contatore, prima di tutte le operazioni
    sost = {}
    for pref, n, ids in pacchi:
        for j, c in enumerate(ids):
            prendi()
            sost[c] = h.op('extract', 1, [id_pacco[(pref, n)]], [j])
    s = lambda a: sost.get(a, a)
    for i, (op, w, args, interi) in g.nodi.items():
        con_id(i)
        h.op(op, w, [s(a) for a in args], interi)
    # next: concat dei next, bit alto per primo
    for pref, n, ids in pacchi:
        prendi()
        v = h.op('concat', len(ids), [s(g.regs[c]['next']) for c in reversed(ids)])
        h.prossimo(id_pacco[(pref, n)], v)
    for i, d in g.regs.items():
        if i not in dentro:
            h.prossimo(i, s(d['next']))
    for i, d in g.mems.items():
        for en, ind, dato in d['scritture']:
            h.scrivi(i, en, ind, dato)
    for nome, v in g.uscite:
        h.uscita(nome, v)
    return h, mappa


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        sys.exit(2)
    try:
        g = fnx.leggi_testo(open(sys.argv[1]).read())
        h, mappa = impacchetta(g)
        testo = h.testo()
        fnx.leggi_testo(testo)          # ricontrollo completo (ordine topologico, larghezze, nomi)
    except (ErroreA2, fnx.ErroreFnx) as e:
        print(f'IMPACCHETTA SI FERMA: {e}')
        sys.exit(2)
    open(sys.argv[2], 'w').write(testo)
    grp, larghi = gruppi(g)
    for pref, gs in grp.items():
        print(f'{pref}: {sum(len(x) for x in gs)} contatori da 1 bit in {len(gs)} registri '
              f'(larghezze {sorted({len(x) for x in gs})})')
    print(f'lasciati come sono: {len(larghi)} contatori più larghi di 1 bit')
    print(f'registri: {len(g.regs)} -> {len(h.regs)}; operazioni: {len(g.nodi)} -> {len(h.nodi)}')


if __name__ == '__main__':
    main()
