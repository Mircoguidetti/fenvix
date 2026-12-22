"""Opzione "si divide prima di impacchettare, poi si impacchetta dentro ogni FPGA" (docs/rtl-fpga/fase3a/pacchi/
PIANO-PACCHI.md), fuori dal compilatore della fase 2: nessun suo file cambia, lo si usa com'è.

compila_fpga_pacchi(f, F, *, pacchi=False, **kw) -> (doc, prog, info), con gli argomenti di compila_fpga.compila_fpga
  (tutti per nome: il terzo argomento posizionale di compila_fpga è k, qui non si accetta per non confonderlo).
  - pacchi=False: compila_fpga(f, F, **kw) e basta, lo stesso programma di oggi.
  - pacchi=True:
    1. divide il FNX-IR com'è come lo dividerebbe compila_fpga: g0 = anticipa(catene_mux(f)) (anticipa(f) con
       catene=False), d0 = la divisione data (funzione o DivisioneFpga, con il controllo dell'impronta come
       compila_fpga r. 218) o dividi_fpga(g0, F, alfa);
    2. impacchetta i contatori da 1 bit `tl2axi4/count*` dentro ogni FPGA di d0 (a2/impacchetta.py con dove=...),
       16 per registro. Restano registri da 1 bit, come oggi:
       - i contatori nel cono dell'indirizzo di una lettura anticipabile (giro 1 del piano, R1: il calcolo in anticipo
         userebbe il next di tutto il pacco e potrebbe unire vertici che d0 mette in FPGA diverse);
       - i contatori che impacchetta.py non accetta (interni, next diretto di un registro, uscita, scritti in una
         memoria) e i bus che non seguono la regola dei nomi (giro 2 del piano, M1/N5): l'opzione non si ferma;
    3. compila il FNX-IR impacchettato con d0 fissata (a2/misura.py: padroni_pacchi e fissa_per): ogni registro
       nuovo nella FPGA dei suoi contatori, tutto il resto dove era in d0.
    info['pacchi'] = {'mappa': {contatore: (registro nuovo, bit)}, 'lasciati': nomi dei registri con tl2axi4/count
    non impacchettati, 'nell_indirizzo', 'non_accettati', 'bus_ignorati', 'fpga_pacco': {registro nuovo: FPGA},
    'blocco_pozzo': d0.blocco_pozzo (FPGA di ogni pozzo del FNX-IR di partenza), 'fpga_nome': {registro: FPGA}}.
    Con F = 1 non c'è divisione: tutto nella FPGA 0.
Errori: ErrorePacchi (mai un programma sbagliato), o quelli di compila_fpga. Su circuiti validi ErrorePacchi viene
dai nomi riservati, che nel 64 core non ci sono: un registro o una memoria del chip che comincia con `anticipa/` (il
prefisso dei registri che anticipa.py crea) con F > 1, o un registro o una memoria che ha già il nome di un registro
nuovo (`<bus>/tl2axi4/count_pacco_<n>`); lì si usa pacchi=False. Gli altri ErrorePacchi (pacchi, divisione
fissata) sono controlli che nelle prove non sono mai scattati.
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
A2 = os.path.join(QUI, '..', 'a2')
F2 = os.path.join(QUI, '..', '..', 'fase2')
sys.path[:0] = [A2, os.path.join(F2, 'compilatore'), os.path.join(F2, 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import fnx  # noqa: E402
import impacchetta as IP  # noqa: E402
import misura as MS  # noqa: E402
import compila_fpga as CF  # noqa: E402
import dividi_fpga as DF  # noqa: E402
import anticipa as ANT  # noqa: E402
import catene_mux  # noqa: E402


class ErrorePacchi(Exception):
    pass


def bus_ignorati(f):
    """nomi dei registri con tl2axi4/count da non guardare: nomi fuori regola, e tutti i registri dei bus con indici
    doppi, con zeri davanti o con buchi (gli stessi controlli di impacchetta.gruppi)."""
    ign, bus = set(), {}
    for d in f.regs.values():
        n = d['nome']
        if IP.CONTATORE not in n:
            continue
        m = IP.NOME.fullmatch(n)
        if not m:
            ign.add(n)
            continue
        bus.setdefault(m.group(1), []).append((m.group(2), n))
    for _pref, xs in bus.items():
        idx = [0 if k is None else int(k) for k, _n in xs]
        zeri = any(k is not None and k != str(int(k)) for k, _n in xs)
        if zeri or len(set(idx)) != len(idx) or sorted(idx) != list(range(len(idx))):
            ign |= {n for _k, n in xs}
    return ign


def non_accettati(f, contatori):
    """contatori (nomi) che impacchetta.py rifiuterebbe: interni, next diretto di un registro, uscite, scritti in una
    memoria."""
    ids = {i for i, d in f.regs.items() if d['nome'] in contatori}
    no = {i for i in ids if f.regs[i]['interno']}
    no |= {d['next'] for d in f.regs.values() if d['next'] in ids}
    no |= {v for _n, v in f.uscite if v in ids}
    for d in f.mems.values():
        for w in d['scritture']:
            no |= ids & set(w)
    return {f.regs[i]['nome'] for i in no}


def nell_indirizzo(fc):
    """nomi dei registri letti nel cono dell'indirizzo di una lettura anticipabile di fc (il FNX-IR che compila_fpga
    passa ad anticipa). Il cono si ferma ai registri e alle letture: una lettura in catena è anticipabile anche lei
    (anticipa.py r. 44-45) e il suo indirizzo si guarda da sé."""
    letti = set()
    for i in ANT.anticipabili(fc):
        visti, pila = set(), [fc.nodi[i][2][1]]
        while pila:
            x = pila.pop()
            if x in visti:
                continue
            visti.add(x)
            if x in fc.regs:
                letti.add(fc.regs[x]['nome'])
            elif x in fc.nodi and fc.nodi[x][0] != 'memr':
                pila.extend(fc.nodi[x][2])
    return letti


def compila_fpga_pacchi(f, F, *, pacchi=False, **kw):
    if not pacchi:
        return CF.compila_fpga(f, F, **kw)
    riservati = [d['nome'] for d in list(f.regs.values()) + list(f.mems.values()) if d['nome'].startswith(ANT.PREFISSO)]
    if riservati and F > 1:
        raise ErrorePacchi(f'registri o memorie del chip con il prefisso {ANT.PREFISSO!r}, riservato alle letture '
                           f'anticipate: {riservati[:3]}; usare pacchi=False')
    catene, alfa = kw.get('catene', True), kw.get('alfa', 1.0)
    divisione = kw.pop('divisione', None)
    contatori = {d['nome'] for d in f.regs.values() if IP.CONTATORE in d['nome']}
    ign = bus_ignorati(f)
    fc = catene_mux.catene_mux(f)[0] if catene else f
    indir = nell_indirizzo(fc) & contatori
    rifiutati = non_accettati(f, contatori - ign)
    escl = (indir | rifiutati) - ign
    if F == 1:
        d0 = None
        fpga_nome = {d['nome']: 0 for d in f.regs.values()}
    else:
        g0, _l = ANT.anticipa(fc)
        if divisione is None:
            d0 = DF.dividi_fpga(g0, F, alfa=alfa)
        elif callable(divisione):
            d0 = divisione(g0)
        else:
            d0 = divisione
        if divisione is not None and d0.impronta != DF.impronta(g0):
            raise CF.ErroreCompilaFpga('la divisione data è fatta su un altro FNX-IR (impronta diversa): va fatta su '
                                       '`anticipa(catene_mux(f))`, o su `anticipa(f)` con catene=False')
        fpga_nome = {g0.regs[i]['nome']: d0.fpga_reg[i] for i in g0.regs}
    try:
        dove = {n: fpga_nome[n] for n in contatori - ign}
        h, mappa = IP.impacchetta(f, dove=dove, escludi=frozenset(escl), ignora=frozenset(ign))
    except (KeyError, IP.ErroreA2) as e:
        raise ErrorePacchi(f'impacchettamento: {e}') from e
    h = fnx.leggi_testo(h.testo())
    info_p = {'mappa': mappa, 'lasciati': sorted(contatori - set(mappa)), 'nell_indirizzo': sorted(indir),
              'non_accettati': sorted(rifiutati), 'bus_ignorati': sorted(ign), 'fpga_nome': fpga_nome}
    if F == 1:
        doc, prog, info = CF.compila_fpga(h, F, **kw)
        info_p.update(fpga_pacco={p: 0 for p, _j in mappa.values()}, blocco_pozzo=None)
        info['pacchi'] = info_p
        return doc, prog, info
    ant = [b for _n, b in sorted((int(n[1].split('/')[1]), b) for n, b in d0.blocco_pozzo.items()
                                 if n[0] == 'r' and n[1].startswith(ANT.PREFISSO))]
    oggi = {'blocco_pozzo': dict(d0.blocco_pozzo), 'anticipa': ant}
    try:
        fpga_pacco = MS.padroni_pacchi(mappa, fpga_nome)
    except MS.ErroreMisura as e:
        raise ErrorePacchi(f'pacchi: {e}') from e

    def divisione_fissa(g):
        try:
            fissa = MS.fissa_per(g, oggi, {}, fpga_pacco)
        except MS.ErroreMisura as e:
            raise ErrorePacchi(f'divisione fissata: {e}') from e
        return DF.dividi_fpga(g, F, alfa=alfa, fissa=fissa)
    doc, prog, info = CF.compila_fpga(h, F, divisione=divisione_fissa, **kw)
    info_p.update(fpga_pacco=fpga_pacco, blocco_pozzo=dict(d0.blocco_pozzo))
    info['pacchi'] = info_p
    return doc, prog, info
