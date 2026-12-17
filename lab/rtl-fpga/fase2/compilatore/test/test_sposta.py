"""Prove dello spostamento di alberi fra core (`sposta.py`, docs/rtl-fpga/fase2/SPOSTA.md §4, prove 1-6).

1. 300 circuiti a caso compilati con lo spostamento (di serie) uguali all'interprete; con sposta=False programma e
   documento uguali bit per bit al compilatore del commit BASE (prima dello spostamento);
1b. alberi di MUX con una divisione di partenza sbilanciata (l'albero tutto in un core, un'istruzione in ognuno degli
   altri): lo spostamento vero gira, il programma è uguale all'interprete, e almeno 30 casi hanno un passo tenuto;
2. 300 divisioni legali a caso (gruppi interi messi a caso fra i core usati) uguali all'interprete;
3. l'albero di 255 MUX in un core scende di VCPL; la regressione sulle FPGA salvate è in
   `analisi/sposta_regressione.py` (pickle fuori dal repo);
4. regole: gruppi interi, `mem_core` uguale, core solo fra quelli usati, divisione di partenza non toccata;
5. deterministico; bordi: k = 1, circuito senza istruzioni, passo con errore di calendario o di compilazione buttato,
   P_MAX piccolo rispettato, V = 0 rifiutato;
6. F > 1: la scansione dei k non sposta (chiamate allo spostamento al più F) e il risultato è uguale all'interprete.
I casi della fase 1 con lo spostamento acceso sono in `test_compila_fase1.py` (sposta è di serie).

Uso (da compilatore/, venv con KaHyPar): /home/claude/strumenti/venv/bin/python test/test_sposta.py
"""
import collections
import importlib.util
import os
import random
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import test_legalizza as T  # noqa: E402  (mette compilatore/, motore/ e fase1/fnxir nel percorso)
import test_compila as TC  # noqa: E402
import test_compila_fpga as TCF  # noqa: E402
import compila  # noqa: E402
import dividi as D  # noqa: E402
import interprete  # noqa: E402
import lut  # noqa: E402
import modello_rif  # noqa: E402
import sposta as SP  # noqa: E402

BASE = 'dd28282'           # ultimo commit prima dello spostamento nel compilatore
SP_ = SP                   # i guasti (test_guasti_sposta.py) cambiano invece una copia dei file sorgente
COMP = compila


def vecchio_compila():
    """compila.py del commit BASE, caricato come modulo a parte."""
    testo = subprocess.run(['git', 'show', f'{BASE}:lab/rtl-fpga/fase2/compilatore/compila.py'],
                           cwd=os.environ.get('SPOSTA_REPO', QUI),
                           capture_output=True, text=True, check=True).stdout
    d = tempfile.mkdtemp()
    nome = os.path.join(d, 'compila_base.py')
    with open(nome, 'w') as fh:
        fh.write(testo)
    spec = importlib.util.spec_from_file_location('compila_base', nome)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def gira(f, doc, prog, cicli=8, seme=0):
    """esegue il programma nel modello e lo confronta a ogni ciclo con l'interprete."""
    m = modello_rif.Macchina(modello_rif.Programma(doc, prog, T.TAB))
    rif = interprete.Interprete(f)
    r = random.Random(seme)
    for c in range(cicli):
        val = {n: r.getrandbits(w) for _i, n, w in f.ingressi}
        rif.imposta(val)
        atteso = rif.valuta()
        rif.fronte()
        if val:
            m.scrivi_ingressi(val)
        s = m.vcycle()
        assert s['uscite'] == atteso, f'ciclo {c}: uscite {s["uscite"]} invece di {atteso}'
        for n, v in rif.stato().items():
            got = s['registri'].get(n, s['memorie'].get(n))
            assert got == v, f'ciclo {c}: {n} = {got} invece di {v}'


def albero(r, foglie, w=16, altro=True, somme=False):
    """un albero di MUX su `foglie` ingressi e un registro; con altro, un po' di logica a caso accanto; con somme
    (e w > 16), un nodo su quattro è una somma, cioè una catena di riporto (un gruppo di più istruzioni)."""
    f = T.nuovo()
    xs = [f.ingresso(f'i{j}', w) for j in range(foglie)]
    sel = [f.ingresso(f's{j}', 1) for j in range(8)]
    reg = f.registro('r', w, r.getrandbits(w))
    xs.append(reg)
    while len(xs) > 1:
        a, b = xs.pop(0), xs.pop(0)
        xs.append(f.op('add', w, [a, b]) if somme and r.random() < 0.25 else f.op('mux', w, [r.choice(sel), a, b]))
    f.prossimo(reg, xs[0])
    f.uscita('o', xs[0])
    if altro:
        x = f.op('add', w, [reg, f.ingresso('j', w)])
        f.uscita('p', f.op('xor', w, [x, reg]))
    return f


def sbilanciata(W, k, solo=None):
    """la divisione di KaHyPar con tutte le istruzioni nel core 0 tranne il primo gruppo senza memoria di ogni altro
    core usato (che resta dov'era): il core 0 diventa il collo. Con solo, restano usati solo i primi `solo` altri
    core (gli altri core del toro restano vuoti: lo spostamento non deve usarli)."""
    div = D.dividi(W, k, compila.parole_per_core(W))
    g = D.Grafo(W)
    con_mem = set(g.memoria_di.values())
    usati = sorted(set(div.core.values()) - {0})[:solo]
    core = {i: 0 for i in div.core}
    tenuti = set()
    for v, ist in enumerate(g.gruppi):
        c = div.core.get(ist[0]) if ist else None
        if c in usati and c not in tenuti and v not in con_mem:
            tenuti.add(c)
            for i in ist:
                core[i] = c
    mem = {m: (div.mem_core[m] if div.mem_core[m] in tenuti | {0} else 0) for m in div.mem_core}
    for m, v in g.memoria_di.items():           # il gruppo della memoria sta nel core della memoria
        for i in g.gruppi[v]:
            core[i] = mem[m]
    return D.Divisione(core, mem, div.NX, div.NY, div.k, div.km1, div.secondi)


def spostando(W, div, L=14):
    return COMP.compila_spostando(W, div, L, T.TAB, None)


def controlla_regole(W, div0, core0, info):
    """prova 4."""
    div2 = info['div']
    assert div0.core == core0, 'la divisione di partenza è cambiata'
    assert div2.mem_core == div0.mem_core, 'una memoria si è spostata'
    usati = set(core0.values()) | set(div0.mem_core.values())
    assert set(div2.core.values()) <= usati, f'core fuori da quelli usati: {set(div2.core.values()) - usati}'
    assert set(div2.core) == set(core0), 'istruzioni perse o aggiunte'
    g = D.Grafo(W)
    for ist in g.gruppi:
        cs = {div2.core[i] for i in ist if i in div2.core}
        assert len(cs) <= 1, f'gruppo spezzato fra i core {cs}'
    for m, v in g.memoria_di.items():
        for i in g.gruppi[v]:
            assert div2.core[i] == core0[i], 'il gruppo di una memoria si è spostato'
    s = info['sposta']
    assert s['passi_buttati'] <= 1 and (s['fine'] == 'primo passo buttato') == (s['passi_buttati'] == 1), s
    assert s['core_dividi'] == core0
    assert s['vcpl_dopo'] <= s['vcpl_prima'] and info['vcpl'] == s['vcpl_dopo']


def prova_casuali(n=300):
    vecchio = vecchio_compila()
    r = random.Random(23)
    tenuti = 0
    for i in range(n):
        f = T.circuito_a_caso(r)
        k, L = [(2, 1), (4, 14), (8, 14), (2, 14), (4, 1), (8, 1)][i % 6]
        con_lut = i % 2 == 1
        _W, doc, info = TC.confronta(f, k, L, lut=con_lut)   # sposta di serie
        tenuti += info['sposta']['passi_tenuti'] > 0
        W = T.LEG.legalizza(f)
        a = COMP.compila(W, k=k, L=L, tab=T.TAB, lut=con_lut, sposta=False)
        b = vecchio.compila(W, k=k, L=L, tab=T.TAB, lut=con_lut)
        assert a[0] == b[0] and a[1] == b[1], f'circuito {i}: sposta=False diverso dal compilatore di {BASE}'
        if i % 10 == 0:                             # anche la scansione dei k (mgen --senza-sposta)
            a = COMP.compila(W, L=L, tab=T.TAB, lut=con_lut, k_max=8, sposta=False)
            b = vecchio.compila(W, L=L, tab=T.TAB, lut=con_lut, k_max=8)
            assert a[0] == b[0] and a[1] == b[1], f'circuito {i}: scansione con sposta=False diversa da {BASE}'
    print(f'test_sposta: {n} circuiti a caso uguali all\'interprete con lo spostamento ({tenuti} con un passo tenuto); '
          f'con sposta=False uguali bit per bit al commit {BASE} (k dato, e 30 con la scansione dei k)')


def prova_alberi(n=60):
    r = random.Random(5)
    tenuti, scesi_255, catene = 0, None, 0
    for i in range(n):
        foglie = 255 if i == 0 else r.choice([16, 64, 200, 300, 500])
        k = [4, 8, 16][i % 3]
        f = albero(r, foglie, altro=i % 2 == 0, w=32 if i % 3 == 1 else 16, somme=i % 3 == 1)
        W = T.LEG.legalizza(f)
        if i % 4 == 3:
            W = lut.fondi(W)[0]
        div0 = sbilanciata(W, k, solo=2 if i % 5 == 4 else None)
        core0 = dict(div0.core)
        doc, prog, info = spostando(W, div0)
        controlla_regole(W, div0, core0, info)
        gira(f, doc, prog, seme=i)
        tenuti += info['sposta']['passi_tenuti'] > 0
        g = D.Grafo(W)                              # catene di riporto spostate: la regola dei gruppi interi conta
        catene += sum(1 for ist in g.gruppi if len(ist) > 1 and info['div'].core[ist[0]] != core0[ist[0]])
        if i == 0:
            scesi_255 = (info['sposta']['vcpl_prima'], info['sposta']['vcpl_dopo'])
    assert scesi_255[1] < scesi_255[0], f'l\'albero di 255 MUX non scende: {scesi_255}'
    assert tenuti >= 30, f'solo {tenuti} alberi su {n} con un passo tenuto: la prova non esercita lo spostamento'
    assert catene >= 20, f'solo {catene} catene di riporto spostate: la prova non esercita i gruppi interi'
    print(f'test_sposta: {n} alberi di MUX da una divisione sbilanciata uguali all\'interprete, {tenuti} con un passo '
          f'tenuto, {catene} catene di riporto spostate intere; albero di 255 MUX: VCPL {scesi_255[0]} -> {scesi_255[1]}')


def prova_scansione_f1():
    """F = 1 con k scelto dalla scansione: si sposta il k scelto e si tiene il risultato spostato se scende (le
    divisioni sono rese sbilanciate apposta, così lo spostamento ha qualcosa da fare)."""
    r = random.Random(17)
    vera = COMP.dividi
    COMP.dividi = lambda W, k, Wc, disposizione='migliore': sbilanciata(W, k)
    try:
        f = albero(r, 300)
        W = T.LEG.legalizza(f)
        doc, prog, info = COMP.compila(W, L=14, tab=T.TAB, lut=False, k_max=8, tolleranza=1.0)
    finally:
        COMP.dividi = vera
    s = info['sposta']
    assert info['vcpl'] == s['vcpl_dopo'] < s['vcpl_prima'] == info['provati'][info['k']], (info['provati'], s)
    assert s['applicato'], s
    gira(f, doc, prog)
    print(f'test_sposta: F = 1 con la scansione dei k: k {info["k"]}, VCPL {s["vcpl_prima"]} -> {s["vcpl_dopo"]}')


def prova_divisioni_a_caso(n=300):
    r = random.Random(31)
    fatte = 0
    for i in range(n):
        f = T.circuito_a_caso(r) if i % 3 else albero(r, r.choice([8, 16, 40]))
        W = T.LEG.legalizza(f)
        k = r.choice([2, 4, 8])
        div = D.dividi(W, k, compila.parole_per_core(W))
        g = D.Grafo(W)
        con_mem = set(g.memoria_di.values())
        usati = sorted(set(div.core.values()) | set(div.mem_core.values()))
        core = dict(div.core)
        for v, ist in enumerate(g.gruppi):
            if v not in con_mem and ist and r.random() < 0.5:
                c = r.choice(usati)
                for x in ist:
                    core[x] = c
        d2 = D.Divisione(core, dict(div.mem_core), div.NX, div.NY, div.k, div.km1, div.secondi)
        try:
            doc, prog, _info = compila._compila_divisione(W, d2, r.choice([1, 14]), T.TAB, None)
        except (compila.ErroreCompila, compila.ErroreCalendario):
            continue
        gira(f, doc, prog, seme=i)
        fatte += 1
    assert fatte >= n * 0.9, f'solo {fatte} divisioni a caso compilate su {n}'
    print(f'test_sposta: {fatte} divisioni legali a caso uguali all\'interprete')


def prova_determinismo_e_bordi():
    r = random.Random(9)
    f = albero(r, 128)
    W = T.LEG.legalizza(f)
    fg = albero(random.Random(0), 300, w=32, somme=True)   # un caso in cui lo spostamento tiene dei passi
    Wg = T.LEG.legalizza(fg)
    a = spostando(Wg, sbilanciata(Wg, 8))
    b = spostando(Wg, sbilanciata(Wg, 8))
    assert a[2]['sposta']['passi_tenuti'] > 0, a[2]['sposta']
    assert a[0] == b[0] and a[1] == b[1], 'due spostamenti dello stesso circuito danno programmi diversi'
    # k = 1: nessun core di arrivo, nessun passo
    doc, prog, info = COMP.compila(W, k=1, L=14, tab=T.TAB, lut=False)
    assert info['sposta']['passi_tenuti'] == 0 and info['sposta']['fine'] == 'nessun sottoalbero', info['sposta']
    gira(f, doc, prog)
    # circuito senza istruzioni: un registro che tiene il suo valore
    f0 = T.nuovo()
    x = f0.registro('r', 8, 5)
    f0.prossimo(x, x)
    f0.uscita('o', x)
    W0 = T.LEG.legalizza(f0)
    doc, prog, info = COMP.compila(W0, k=2, L=14, tab=T.TAB, lut=False)
    gira(f0, doc, prog)
    # un passo con errore (di calendario o di compilazione) si butta e ci si ferma
    for err in (compila.ErroreCalendario, compila.ErroreCompila):
        div0 = sbilanciata(W, 8)
        chiamate = []

        def prova(d, err=err):
            chiamate.append(d)
            if len(chiamate) > 1:
                raise err('finto')
            return compila._compila_divisione(W, d, 14, T.TAB, None, con_piano=True)
        div2, ris, inf = SP_.sposta(W, div0, prova, errori=(compila.ErroreCompila, compila.ErroreCalendario))
        assert inf['passi_buttati'] == 1 and inf['passi_tenuti'] == 0 and 'finto' in inf['errore'], inf
        assert div2 is div0 and ris[2]['vcpl'] == inf['vcpl_prima'] == inf['vcpl_dopo']
    # un passo oltre P_MAX si butta, con il controllo vero di `_compila_divisione`: P_MAX si abbassa dopo la prova
    # della divisione di partenza (sul caso grande i passi tengono e accorciano i programmi: 611 -> 423 parole)
    div0 = sbilanciata(Wg, 8)
    vecchio_pmax, chiamate = compila.P_MAX, []

    def prova_corta(d):
        chiamate.append(d)
        if len(chiamate) == 2:
            compila.P_MAX = 300
        return compila._compila_divisione(Wg, d, 14, T.TAB, None, con_piano=True)
    try:
        div2, ris, inf = SP_.sposta(Wg, div0, prova_corta, errori=(compila.ErroreCompila, compila.ErroreCalendario))
    finally:
        compila.P_MAX = vecchio_pmax
    assert inf['passi_tenuti'] == 0 and inf['passi_buttati'] == 1 and 'programmi oltre 300' in inf['errore'], inf
    assert div2 is div0 and ris[2]['vcpl'] == inf['vcpl_prima'] == inf['vcpl_dopo']
    # V = 0 non si usa (regola di fermata misurata solo con V > 0)
    try:
        SP_.sposta(W, div0, lambda d: None, V=0)
    except ValueError:
        pass
    else:
        raise AssertionError('V = 0 accettato')
    print('test_sposta: deterministico; bordi (k = 1, senza istruzioni, passi con errore, P_MAX piccolo, V = 0) ok')


def prova_fpga(n=12):
    """F > 1: la scansione non sposta; più 4 alberi grandi (32 bit con somme, F 2 e 4) in cui lo spostamento viene
    tenuto: il risultato tenuto è quello unito nel programma (vcpl_fpga) e il programma è uguale all'interprete."""
    chiamate = collections.Counter()
    vera = compila.compila_spostando

    def contata(*a, **kw):
        chiamate['n'] += 1
        return vera(*a, **kw)
    compila.compila_spostando = contata
    try:
        r = random.Random(41)
        for i in range(n):
            f = albero(r, r.choice([32, 64, 128]))
            F = [2, 4, 8][i % 3]
            chiamate['n'] = 0
            info = TCF.confronta(f, F, None, 14, seme=i)          # scansione dei k, poi spostamento
            vive = sum(1 for x in info['operazioni_fpga'] if x)
            assert 1 <= chiamate['n'] <= vive, f'F = {F}: {chiamate["n"]} spostamenti con {vive} FPGA vive'
            assert len(info['sposta']) == chiamate['n']
            primo = info['sposta'][0]                          # la prima spostata è la più lenta della scansione
            spostate = {p for p, _s, _t in info['sposta']}
            prima = [x for p, x in enumerate(info['vcpl_fpga']) if p not in spostate]
            prima += [s['vcpl_prima'] for _p, s, _t in info['sposta']]
            assert primo[1]['vcpl_prima'] == max(prima), (info['sposta'], info['vcpl_fpga'])
            for j, (_p, s, t) in enumerate(info['sposta']):    # tenuta solo se scende; dopo una non tenuta ci si ferma
                assert t == (s['vcpl_dopo'] < s['vcpl_prima']) and (t or j == len(info['sposta']) - 1), info['sposta']
                assert s['applicato'] == t, info['sposta']           # applicato dice se è il risultato unito
    finally:
        compila.compila_spostando = vera
    r = random.Random(7)
    tenute = 0
    for i in range(4):
        f = albero(r, r.choice([300, 500]), w=32, somme=True)
        F, k = [(2, 8), (4, 16)][i % 2]
        info = TCF.confronta(f, F, k, 14, seme=i)
        for p, s, t in info['sposta']:
            if t:
                tenute += 1
                assert info['vcpl_fpga'][p] == s['vcpl_dopo'] < s['vcpl_prima'], (p, s, info['vcpl_fpga'])
    assert tenute >= 2, f'solo {tenute} FPGA spostate e tenute: la prova non esercita F > 1'
    # la divisione rifatta diversa da quella della scansione si ferma
    W = T.LEG.legalizza(albero(random.Random(3), 32))
    ris = [COMP.compila(W, k=4, L=14, tab=T.TAB, lut=False, sposta=False)]

    def rifatta_diversa(W_, **kw):
        doc, prog, info = COMP.compila(W_, **kw)
        info['sposta']['core_dividi'] = {i: (c + 1) % 4 for i, c in info['sposta']['core_dividi'].items()}
        return doc, prog, info
    try:
        TCF.CF.sposta_piu_lente([(W, None)], ris, 4, 14, T.TAB, False, compila_=rifatta_diversa)
    except TCF.CF.ErroreCompilaFpga:
        pass
    else:
        raise AssertionError('divisione rifatta diversa accettata')
    # passi tenuti solo sul minimo di Jackson (VCPL uguale): la FPGA non si tiene e `applicato` deve dire False
    def jackson_solo(W_, **kw):
        doc, prog, info = COMP.compila(W_, **kw)
        info['sposta'] = dict(info['sposta'], passi_tenuti=1, applicato=True)
        info['vcpl'] = ris[0][2]['vcpl']
        return doc, prog, info
    ris = [COMP.compila(W, k=4, L=14, tab=T.TAB, lut=False, sposta=False)]
    sp = TCF.CF.sposta_piu_lente([(W, None)], ris, 4, 14, T.TAB, False, compila_=jackson_solo)
    assert len(sp) == 1 and sp[0][2] is False and sp[0][1]['applicato'] is False, sp
    print(f'test_sposta: F > 1 su {n} circuiti, spostamenti al più quante le FPGA (la scansione non sposta); '
          f'{tenute} FPGA spostate e tenute su 4 alberi grandi, uguali all\'interprete')


def main():
    prova_determinismo_e_bordi()
    prova_alberi()
    prova_scansione_f1()
    prova_divisioni_a_caso()
    prova_fpga()
    prova_casuali()
    print('test_sposta: tutte le prove passate')


if __name__ == '__main__':
    main()
