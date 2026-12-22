"""Mutanti dell'opzione pacchi (PIANO-PACCHI.md, prova 6): ogni mutante cambia una parte di compila_pacchi.py, delle
parti nuove di a2/impacchetta.py o di a2/uguali.py, dentro questo processo (nessun file cambia), e prova_pacchi deve
dire SBAGLIATO (o fermarsi con un errore) su almeno un caso. Prima di tutto la prova deve passare senza mutanti.
Uso: /home/claude/strumenti/venv/bin/python -I mutanti_pacchi.py [N]   (N circuiti per prova, di difetto 150)
Esce con 0 se tutti i mutanti sono presi, con 1 se uno sfugge, con 2 se la prova non passa senza mutanti.
"""
import contextlib
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import prova_pacchi as P  # noqa: E402

CP, IP, U = P.CP, P.CP.IP, P.uguali


@contextlib.contextmanager
def cambia(modulo, nome, nuovo):
    vecchio = getattr(modulo, nome)
    setattr(modulo, nome, nuovo(vecchio))
    try:
        yield
    finally:
        setattr(modulo, nome, vecchio)


def tutta(n):
    P.prova_spenta(n)
    P.prova_contatori(n)
    P.casi_apposta()


def m_dove_ignorato(v):          # pacchi per bus intero, ognuno nella FPGA del suo primo contatore
    def imp(g, dove=None, escludi=frozenset(), ignora=frozenset()):
        return v(g, None, escludi, ignora)
    return imp


def m_padroni_primo(v):           # senza il controllo: la FPGA del primo contatore
    def pad(mappa, fpga_nome):
        out = {}
        for c, (p, j) in sorted(mappa.items(), key=lambda x: x[1]):
            out.setdefault(p, fpga_nome[c])
        return out
    return pad


@contextlib.contextmanager
def a_cavallo():
    """il mutante del revisore 01c/03c: pacchi per bus intero (dove ignorato) e ognuno nella FPGA del suo primo
    contatore, senza il controllo di padroni_pacchi: deve prenderlo la prova della FPGA giusta."""
    with cambia(IP, 'impacchetta', m_dove_ignorato), cambia(CP.MS, 'padroni_pacchi', m_padroni_primo):
        yield


def m_pacchi_in_zero(v):
    return lambda mappa, fpga_nome: {p: 0 for p in v(mappa, fpga_nome)}


def m_fpga_al_contrario(v):       # gruppi per FPGA dalla più alta
    def gr(g, dove=None, escludi=frozenset(), ignora=frozenset()):
        if dove is None:
            return v(g, dove, escludi, ignora)
        massimo = max(dove.values(), default=0)
        return v(g, {c: massimo - q for c, q in dove.items()}, escludi, ignora)
    return gr


def m_uguali_senza_dove(v):
    return lambda g, dove=None, escludi=frozenset(): v(g, None, escludi)


def m_niente_con_f48(v):          # niente pacchi quando F è 4 o 8 (06c, mutante A)
    def comp(f, F, *, pacchi=False, **kw):
        if pacchi and F in (4, 8):
            vecchio = CP.non_accettati
            CP.non_accettati = lambda f_, contatori: set(contatori)
            try:
                return v(f, F, pacchi=pacchi, **kw)
            finally:
                CP.non_accettati = vecchio
        return v(f, F, pacchi=pacchi, **kw)
    return comp


def m_solo_r1(v):                 # si impacchetta solo il contatore del caso R1 (06c, mutante B)
    return lambda f, contatori: set(contatori) - {'x/tl2axi4/count_1'}


def m_anticipa_per_nome(v):       # i registri anticipa/<n> abbinati per nome e non per ordine (06b, M2)
    def fissa(g, oggi, rinomina, pacchi):
        bp = oggi['blocco_pozzo']
        chiavi = [('r', d['nome']) for d in g.regs.values()] + [('m', d['nome']) for d in g.mems.values()] + \
                 [('o', j) for j in range(len(g.uscite))]
        m = {}
        for t, n in chiavi:
            base = rinomina.get(n, n) if t == 'r' else n
            if t == 'r' and base in pacchi:
                m[(t, n)] = pacchi[base]
            else:
                m[(t, n)] = bp.get((t, base), 0)
        return m
    return fissa


def m_bus_senza_zeri(v):          # bus_ignorati senza il controllo degli zeri davanti (08b M1)
    def bi(f):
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
        for _p, xs in bus.items():
            idx = [0 if k is None else int(k) for k, _n in xs]
            if len(set(idx)) != len(idx) or sorted(idx) != list(range(len(idx))):
                ign |= {n for _k, n in xs}
        return ign
    return bi


def m_fuori_regola_non_ignorati(v):   # i nomi fuori regola non vanno in ign (08b M1)
    def bi(f):
        fuori = {d['nome'] for d in f.regs.values() if IP.CONTATORE in d['nome'] and not IP.NOME.fullmatch(d['nome'])}
        return v(f) - fuori
    return bi


def m_interni_accettati(v):       # non_accettati senza il controllo `interno` (08b M1)
    def na(f, contatori):
        ids = {i for i, d in f.regs.items() if d['nome'] in contatori}
        no = {d['next'] for d in f.regs.values() if d['next'] in ids}
        no |= {x for _n, x in f.uscite if x in ids}
        for d in f.mems.values():
            for w in d['scritture']:
                no |= ids & set(w)
        return {f.regs[i]['nome'] for i in no}
    return na


def m_alfa_ignorato(v):           # alfa dato non usato per d0 (08b B1)
    def comp(f, F, *, pacchi=False, **kw):
        if pacchi:
            kw.pop('alfa', None)
        return v(f, F, pacchi=pacchi, **kw)
    return comp


def m_next_se_stesso(v):          # non_accettati salta i registri il cui next è sé stessi (10b M1)
    def na(f, contatori):
        ids = {i for i, d in f.regs.items() if d['nome'] in contatori}
        no = {i for i in ids if f.regs[i]['interno']}
        no |= {d['next'] for i0, d in f.regs.items() if d['next'] in ids and d['next'] != i0}
        no |= {x for _n, x in f.uscite if x in ids}
        for d in f.mems.values():
            for w in d['scritture']:
                no |= ids & set(w)
        return {f.regs[i]['nome'] for i in no}
    return na


def m_riservati_anche_f1(v):      # anticipa/ riservato anche con F = 1 (10b B2)
    def comp(f, F, *, pacchi=False, **kw):
        if pacchi and F == 1 and any(d['nome'].startswith('anticipa/') for d in f.regs.values()):
            raise CP.ErrorePacchi('mutante: anticipa/ riservato anche con F 1')
        return v(f, F, pacchi=pacchi, **kw)
    return comp


def m_fpga_pacco_sbagliato(v):    # info['pacchi']['fpga_pacco'] guastato (12b B2)
    def comp(f, F, *, pacchi=False, **kw):
        doc, prog, info = v(f, F, pacchi=pacchi, **kw)
        if pacchi and info['pacchi']['fpga_pacco']:
            info['pacchi']['fpga_pacco'] = {p: (q + 1) % max(F, 2) for p, q in info['pacchi']['fpga_pacco'].items()}
        return doc, prog, info
    return comp


def m_tutti(v):
    return lambda f, contatori: set(contatori)


def m_niente(v):
    return lambda *a, **k: set()


def m_divisione_libera(v):        # il secondo passo non fissa d0
    def comp(f, F, divisione=None, **kw):
        if callable(divisione) and getattr(divisione, '__name__', '') == 'divisione_fissa':
            return v(f, F, divisione=None, **kw)
        return v(f, F, divisione=divisione, **kw)
    return comp


def m_oggetto_ignorato(v):        # divisione data come oggetto: si rifà con KaHyPar
    def comp(f, F, pacchi=False, **kw):
        if 'divisione' in kw and not callable(kw['divisione']):
            kw = dict(kw)
            del kw['divisione']
        return v(f, F, pacchi=pacchi, **kw)
    return comp


def m_spenta_catene(v):           # pacchi=False con le catene spente
    def comp(f, F, pacchi=False, **kw):
        if not pacchi:
            kw = dict(kw, catene=False)
        return v(f, F, pacchi=pacchi, **kw)
    return comp


def m_senza_impronta(v):          # pacchi=True senza il controllo dell'impronta: la divisione data si usa com'è
    import dividi_fpga as DF
    vera = DF.impronta

    def comp(f, F, pacchi=False, **kw):
        if not pacchi:
            return v(f, F, pacchi=pacchi, **kw)
        DF.impronta = lambda g: None
        try:
            div = kw.get('divisione')
            if div is not None and not callable(div):
                div.impronta = None
            return v(f, F, pacchi=pacchi, **kw)
        finally:
            DF.impronta = vera
    return comp


MUTANTI = [
    ('dove ignorato (pacchi a cavallo di FPGA)', IP, 'impacchetta', m_dove_ignorato),
    ('a cavallo, nella FPGA del primo contatore, senza controllo', None, None, a_cavallo),
    ('registri nuovi nella FPGA 0', CP.MS, 'padroni_pacchi', m_pacchi_in_zero),
    ('FPGA in ordine al contrario', IP, 'gruppi', m_fpga_al_contrario),
    ('uguali senza FPGA', U, 'attesi', m_uguali_senza_dove),
    ('esclusione degli indirizzi tolta', CP, 'nell_indirizzo', m_niente),
    ('non accettati non esclusi', CP, 'non_accettati', m_niente),
    ('bus fuori regola non ignorati', CP, 'bus_ignorati', m_niente),
    ('divisione non fissata', CP.CF, 'compila_fpga', m_divisione_libera),
    ('divisione oggetto ignorata', CP, 'compila_fpga_pacchi', m_oggetto_ignorato),
    ('spenta con catene spente', CP, 'compila_fpga_pacchi', m_spenta_catene),
    ('controllo dell impronta tolto', CP, 'compila_fpga_pacchi', m_senza_impronta),
    ('niente impacchettato (tutti non accettati)', CP, 'non_accettati', m_tutti),
    ('niente pacchi con F 4 o 8', CP, 'compila_fpga_pacchi', m_niente_con_f48),
    ('solo il contatore del caso R1', CP, 'non_accettati', m_solo_r1),
    ('anticipa/<n> abbinati per nome', CP.MS, 'fissa_per', m_anticipa_per_nome),
    ('zeri davanti non controllati', CP, 'bus_ignorati', m_bus_senza_zeri),
    ('nomi fuori regola non ignorati', CP, 'bus_ignorati', m_fuori_regola_non_ignorati),
    ('contatori interni accettati', CP, 'non_accettati', m_interni_accettati),
    ('alfa ignorato', CP, 'compila_fpga_pacchi', m_alfa_ignorato),
    ('next = sé stesso accettato', CP, 'non_accettati', m_next_se_stesso),
    ('anticipa/ riservato anche con F 1', CP, 'compila_fpga_pacchi', m_riservati_anche_f1),
    ('fpga_pacco di info sbagliato', CP, 'compila_fpga_pacchi', m_fpga_pacco_sbagliato),
]


def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 150
    try:
        tutta(n)
    except Exception as e:          # noqa: BLE001
        print(f'FERMO: la prova non passa senza mutanti: {type(e).__name__}: {e}')
        sys.exit(2)
    print('senza mutanti: la prova passa')
    presi = 0
    for nome, mod, attr, fn in MUTANTI:
        with (fn() if mod is None else cambia(mod, attr, fn)):
            try:
                tutta(n)
                esito = 'SFUGGE'
            except Exception as e:  # noqa: BLE001
                esito = f'PRESO  ({type(e).__name__}: {str(e)[:90]})'
                presi += 1
        print(f'{esito.split()[0]:6} {nome}  {esito[6:].strip()}', flush=True)
    print(f'mutanti presi: {presi} su {len(MUTANTI)}')
    sys.exit(0 if presi == len(MUTANTI) else 1)


if __name__ == '__main__':
    main()
