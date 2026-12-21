"""Prove della v2 dell'ISA (banco diviso, ISA.md §1, §2 punto 5, §4, §8) e della traccia degli effetti (fase 3, P1).

Girano su tutti e due i modelli della fase 3: `modello_rif` (Python) e `veloce` (C++, primo Vcycle controllato e poi
veloce). Contengono:
- le 7 prove di `test_modello.py` che mandano un `SEND` sotto R − Rn (V1_SOLO), riscritte con i registri della rete;
- la regola nuova: ogni istruzione che scrive `rd` sotto R − Rn, `SEND` sopra; i bordi R − Rn − 1 e R − Rn; l'host
  scrive in tutte e due le parti; il parametro Rn; un file `.fnxm` fatto a mano che viola la regola;
- la traccia: per ogni effetto il ciclo da cui è visibile (t + L, t + L + h + 1), confrontata con i conti scritti qui.

Uso: python3 test/test_v2.py   (dalla cartella modello/). Esce con 1 al primo errore.
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, '..')]
os.environ['FNX_ISA'] = '2'
import test_modello as T  # noqa: E402
import modello_rif  # noqa: E402
import veloce  # noqa: E402

assert T.VERSIONE == 2
N = 2048 - 256          # primo registro della rete con R = 2.048, Rn = 256 (quello che usa T.programma)


def programma(*a, **k):
    return T.programma(*a, **k)


def un_core(*a, **k):
    return T.un_core(*a, **k)


def esegui(p, ingressi=None):
    return T.esegui(p, ingressi)


errore = T.errore


def modelli():
    """il modello sotto prova (T.MOD: test_guasti ci mette un modello guasto) e il C++."""
    return [T.MOD] + ([veloce] if T.MOD is not veloce else [])


# ---------------------------------------------------------------------------------------------------------------
# le prove V1_SOLO di test_modello.py, con i SEND nella rete

def prova_un_effetto_in_volo():
    p = un_core([('SET', dict(rd=1, v=1)), ('SET', dict(rd=1, v=2))], L=3)
    errore(lambda: esegui(p), 'altro effetto in volo')
    p = un_core([('SET', dict(rd=1, v=1)), ('NOP', dict(n=2)), ('SET', dict(rd=1, v=2))], L=3, uscite={'r': (16, [1])})
    assert esegui(p)[1]['uscite']['r'] == 2
    # con il banco diviso un SEND e la pipeline non scrivono più lo stesso registro: due SEND sì
    p = un_core([('SEND', dict(core=0, rd=N + 5, a=1)), ('SEND', dict(core=0, rd=N + 5, a=1))], L=14, vcpl=40)
    errore(lambda: esegui(p), 'altro effetto in volo')


def prova_vcpl():
    errore(lambda: un_core([('NOP', dict(n=5))], vcpl=4), 'più di VCPL')
    p = un_core([('SET', dict(rd=1, v=1))], L=3, vcpl=2)
    errore(lambda: esegui(p), 'effetto visibile al ciclo 3, dopo VCPL = 2')
    p = un_core([('LST', dict(a=0, base=0, b=0, c=0))], L=3, vcpl=2)
    errore(lambda: esegui(p), 'effetto visibile al ciclo 3, dopo VCPL = 2')
    p = T.due_fpga([('XSEND', dict(slot=0, a=1))], vcpl=1)
    errore(lambda: esegui(p), 'effetto visibile al ciclo 2, dopo VCPL = 1')
    p = un_core([('SET', dict(rd=1, v=1))], L=3, vcpl=3, uscite={'r': (16, [1])})
    assert esegui(p)[1]['uscite']['r'] == 1
    errore(lambda: un_core([('NOP', dict(n=1))] * 5, P=4), 'più di P')
    p = programma({(0, 0): {'prog': [('SEND', dict(core=1, rd=N + 1, a=1))]}, (0, 1): {}}, L=2, NX=2, vcpl=3)
    errore(lambda: esegui(p), 'effetto visibile al ciclo 4, dopo VCPL = 3')
    p = programma({(0, 0): {'prog': [('SEND', dict(core=1, rd=N + 1, a=1))]}, (0, 1): {}}, L=2, NX=2, vcpl=4)
    esegui(p)


def prova_rete_tempi():
    NX, NY, L = 4, 3, 2
    for src in range(NX * NY):
        for dst in range(NX * NY):
            h = (dst % NX - src % NX) % NX + (dst // NX - src // NX) % NY
            arrivo = L + h
            core = {(0, c): {} for c in range(NX * NY)}
            core[(0, src)] = {'prog': [('SEND', dict(core=dst, rd=N + 9, a=1))], 'init': [(1, 0x1234)]}
            lettura = [('NOP', dict(n=arrivo + 1)), ('OR', dict(rd=10, a=N + 9, b=N + 9))]
            if dst == src:
                core[(0, dst)]['prog'] = [('SEND', dict(core=dst, rd=N + 9, a=1)), ('NOP', dict(n=arrivo)),
                                          ('OR', dict(rd=10, a=N + 9, b=N + 9))]
            else:
                core[(0, dst)] = dict(core[(0, dst)], prog=lettura)
            p = programma(core, L=L, NX=NX, NY=NY, uscite={'r': {'w': 16, 'parole': [[0, dst, 10]]}})
            assert esegui(p)[1]['uscite']['r'] == 0x1234, (src, dst)
            if dst != src:
                core[(0, dst)] = dict(core[(0, dst)], prog=[('NOP', dict(n=arrivo)), ('OR', dict(rd=10, a=N + 9, b=N + 9))])
                p = programma(core, L=L, NX=NX, NY=NY)
                errore(lambda: esegui(p), 'scrittura in volo')


def prova_rete_collisioni():
    base = {(0, c): {} for c in range(4)}
    ok = dict(base)
    ok[(0, 0)] = {'prog': [('SEND', dict(core=2, rd=N + 1, a=1))]}
    ok[(0, 1)] = {'prog': [('SEND', dict(core=3, rd=N + 1, a=1))]}
    esegui(programma(ok, L=2, NX=4))
    ko = dict(ok)
    ko[(0, 1)] = {'prog': [('NOP', dict(n=1)), ('SEND', dict(core=3, rd=N + 1, a=1))]}
    errore(lambda: esegui(programma(ko, L=2, NX=4)), 'collisione')
    due = {(0, c): {} for c in range(4)}
    due[(0, 0)] = {'prog': [('SEND', dict(core=3, rd=N + 1, a=1))]}
    due[(0, 2)] = {'prog': [('NOP', dict(n=1)), ('SEND', dict(core=3, rd=N + 2, a=1))]}
    errore(lambda: esegui(programma(due, L=2, NX=2, NY=2)), 'due arrivi')
    errore(lambda: programma({(0, 0): {'prog': [('SEND', dict(core=4, rd=N + 1, a=1))]}}, NX=2, NY=2), 'non è nel programma')


def prova_send_al_ciclo_di_emissione():
    p = programma({(0, 0): {'prog': [('SEND', dict(core=1, rd=N + 1, a=2))], 'init': [(2, 7)]},
                   (0, 1): {'prog': [('OR', dict(rd=3, a=N + 1, b=N + 1))], 'init': [(N + 1, 5)]}},
                  L=2, NX=2, uscite={'r': {'w': 16, 'parole': [[0, 1, 3]]}})
    assert esegui(p)[1]['uscite']['r'] == 5
    p = programma({(0, 0): {'prog': [('SEND', dict(core=1, rd=N + 1, a=2))], 'init': [(2, 7)]},
                   (0, 1): {'prog': [('NOP', dict(n=1)), ('OR', dict(rd=3, a=N + 1, b=N + 1))], 'init': [(N + 1, 5)]}},
                  L=2, NX=2)
    errore(lambda: esegui(p), 'scrittura in volo')


def prova_riporto_zero_per_le_altre():
    valori = {'k': 1, 'lo': 0, 'w': 1, 'n': 1, 'v': 1, 'base': 0, 'core': 0, 'f': 0}
    provate = []
    for nome, i in T.TAB.items():
        if 'rd' not in i.campi or nome in ('ADD', 'ADDC', 'SUB', 'SUBB'):
            continue
        rd = N + 5 if nome == 'SEND' else 5
        campi = {c: (rd if c == 'rd' else valori.get(c, 1)) for c in i.campi}
        if nome == 'LLD':
            campi['a'] = 0
        # il riporto di rd vale 1 prima (ADD 0xFFFF + 1 lo accende), poi l'istruzione lo deve mettere a 0
        prog = [('ADD', dict(rd=rd, a=1, b=2)), ('NOP', dict(n=5))] if rd < N else []
        prog += [(nome, campi), ('NOP', dict(n=20)), ('ADDC', dict(rd=6, a=0, b=0, c=rd))]
        init = [(1, 0xFFFF), (2, 1)] + ([(N + 5, 0)] if rd >= N else [])
        p = un_core(prog, init=init, L=3, uscite={'c': (16, [6])})
        assert esegui(p)[1]['uscite']['c'] == 0, nome
        provate.append(nome)
    assert len(provate) == 19, provate


def prova_invii_su_due_fpga_nello_stesso_ciclo():
    core = {(f, c): {} for f in (0, 1) for c in (0, 1)}
    for f in (0, 1):
        core[(f, 0)] = {'prog': [('SEND', dict(core=1, rd=N + 9, a=1))], 'init': [(1, 0x100 + f)]}
    reg = {'a': {'w': 16, 'padrone': [[0, 1, N + 9]]}, 'b': {'w': 16, 'padrone': [[1, 1, N + 9]]}}
    p = programma(core, L=2, F=2, NX=2, registri=reg, scambi=[])
    assert esegui(p)[1]['registri'] == {'a': 0x100, 'b': 0x101}


# ---------------------------------------------------------------------------------------------------------------
# la regola nuova

def campi_di(nome, rd):
    i = T.TAB[nome]
    v = {'k': 1, 'lo': 0, 'w': 1, 'n': 1, 'v': 1, 'base': 0, 'core': 0, 'f': 0, 'slot': 0}
    return {c: (rd if c == 'rd' else v.get(c, 1)) for c in i.campi}


def prova_regola_v2_ogni_istruzione():
    scrivono = [n for n, i in T.TAB.items() if 'rd' in i.campi and n != 'SEND']
    assert len(scrivono) == 22, scrivono          # tutte tranne SEND, XSEND, LST, NOP
    for nome in scrivono:
        errore(lambda: un_core([(nome, campi_di(nome, N))]), 'solo nella parte della pipeline (registri 0-1791')
        errore(lambda: un_core([(nome, campi_di(nome, 2047))]), 'solo nella parte della pipeline')
        un_core([(nome, campi_di(nome, N - 1))])                         # bordo basso: permesso
    errore(lambda: un_core([('SEND', campi_di('SEND', N - 1))]), 'solo nella parte della rete (registri 1792-2047')
    errore(lambda: un_core([('SEND', campi_di('SEND', 0))]), 'solo nella parte della rete')
    un_core([('SEND', campi_di('SEND', N))])
    un_core([('SEND', campi_di('SEND', 2047))])
    for nome in ('LST', 'NOP'):                    # nessun rd: nessuna regola sugli altri campi
        un_core([(nome, {c: (N + 3 if c in ('a', 'b', 'c') else 1) for c in T.TAB[nome].campi})])
    # il messaggio dice core, ciclo e istruzione
    errore(lambda: un_core([('NOP', dict(n=2)), ('ADD', dict(rd=N, a=0, b=0))]), 'core (0, 0) ciclo 2 ADD r1792')


def prova_letture_e_host_in_tutte_e_due_le_parti():
    # la pipeline legge la rete; l'host (valori iniziali, ingressi) scrive in tutte e due le parti
    p = un_core([('ADD', dict(rd=3, a=N + 7, b=4)), ('NOP', dict(n=3)), ('ADD', dict(rd=5, a=3, b=N + 8))],
                init=[(N + 7, 10), (4, 1)], L=3, uscite={'r': (16, [5])},
                ingressi={'x': {'w': 16, 'parole': [[[0, 0, N + 8]]]}})
    assert esegui(p, {'x': 100})[1]['uscite']['r'] == 111
    p = un_core([('OR', dict(rd=3, a=2047, b=2047))], init=[(2047, 0xBEEF)], L=3, uscite={'r': (16, [3])},
                ingressi={'x': {'w': 16, 'parole': [[[0, 0, 0]]]}})
    assert esegui(p, {'x': 1})[1]['uscite']['r'] == 0xBEEF


def prova_parametro_rn():
    for rn, testo in ((None, 'Rn mancante'), (0, 'fuori 1-1024'), (2048, 'fuori 1-1024'), (3, 'non è una potenza di 2'),
                      (True, 'non è un intero'), (1.0, 'non è un intero'), (96, 'non è una potenza di 2')):
        def f():
            doc = {'isa': 2, 'F': 1, 'NX': 1, 'NY': 1, 'R': 2048, 'W': 64, 'P': 16, 'L': 2, 'vcpl': 4,
                   'core': [{'fpga': 0, 'core': 0, 'init': [], 'tabella': [0] * 32}]}
            if rn is not None:
                doc['Rn'] = rn
            T.MOD.Programma(doc, {}, T.TAB)
        errore(f, testo)
    for rn in (1, 2, 256, 1024):                  # 1 <= Rn <= R / 2, potenza di 2
        doc = {'isa': 2, 'F': 1, 'NX': 1, 'NY': 1, 'R': 2048, 'W': 64, 'P': 16, 'L': 2, 'vcpl': 4, 'Rn': rn,
               'core': [{'fpga': 0, 'core': 0, 'init': [], 'tabella': [0] * 32}]}
        p = T.MOD.Programma(doc, {(0, 0): [T.asm('SEND', core=0, rd=2048 - rn, a=0)]}, T.TAB)
        assert p.Rn == rn
        errore(lambda: T.MOD.Programma(doc, {(0, 0): [T.asm('SEND', core=0, rd=2047 - rn, a=0)]}, T.TAB),
               'solo nella parte della rete')
    doc = {'isa': 1, 'F': 1, 'NX': 1, 'NY': 1, 'R': 2048, 'W': 64, 'P': 16, 'L': 2, 'vcpl': 4, 'Rn': 256,
           'core': [{'fpga': 0, 'core': 0, 'init': [], 'tabella': [0] * 32}]}
    errore(lambda: T.MOD.Programma(doc, {}, T.TAB), 'Rn in un programma con isa = 1')
    del doc['Rn']                                 # v1: un SEND sotto e la pipeline sopra sono permessi
    p = T.MOD.Programma(doc, {(0, 0): [T.asm('SEND', core=0, rd=0, a=0), T.asm('SET', rd=2047, v=1)]}, T.TAB)
    assert p.Rn == 0


def prova_fnxm_fatto_a_mano():
    """il C++ ricontrolla la regola al caricamento: un .fnxm cambiato a mano che la viola non si carica."""
    import esporta
    so = veloce.libreria()
    p = un_core([('SEND', dict(core=0, rd=N, a=1)), ('SET', dict(rd=N - 1, v=3))], L=3)
    testo = esporta.testo(p)
    assert so.fnxm_carica(testo.encode())
    righe = testo.split('\n')
    e = righe.index(next(r for r in righe if r.startswith('E ')))
    for j, nuovo in ((e + 1, str(N - 1)), (e + 2, str(N))):     # SEND nella pipeline; SET nella rete
        campi = righe[j].split(' ')
        assert campi[3] in (str(N), str(N - 1)), campi           # campo rd: dopo ciclo, core, codice
        campi[3] = nuovo
        rotto = '\n'.join(righe[:j] + [' '.join(campi)] + righe[j + 1:])
        assert not so.fnxm_carica(rotto.encode())
        assert 'ISA v2, parti' in so.fnxm_errore_caricamento().decode()
    rotto = testo.replace(f'{p.vcpl} 256\n', f'{p.vcpl} 3\n', 1)            # Rn non potenza di 2
    assert rotto != testo and not so.fnxm_carica(rotto.encode())
    assert 'parametro Rn' in so.fnxm_errore_caricamento().decode()
    rotto = testo.replace(f'{p.vcpl} 256\n', f'{p.vcpl} {p.R}\n', 1)        # Rn = R: oltre il tetto R/2 (revisione P1, R3)
    assert rotto != testo and not so.fnxm_carica(rotto.encode())
    assert 'parametro Rn' in so.fnxm_errore_caricamento().decode()
    # Rn sopra R/2 con R non potenza di 2 (R = 24, Rn = 16 < R): solo il tetto R/2 lo ferma (revisione P1 giro 2, B1)
    q = un_core([('SET', dict(rd=1, v=3))], L=3, R=32)
    t = esporta.testo(q)
    pr = t.split('\n')[1].split(' ')
    assert pr[0] == 'P' and pr[4] == '32' and pr[-1] == '4', pr
    pr[4], pr[-1] = '24', '16'
    rotto = '\n'.join(t.split('\n')[:1] + [' '.join(pr)] + t.split('\n')[2:])
    assert not so.fnxm_carica(rotto.encode())
    assert 'parametro Rn' in so.fnxm_errore_caricamento().decode()
    pr[4], pr[-1] = '31', '16'                                   # R dispari: 16 > 31/2 (revisione P1 giro 3, N1)
    rotto = '\n'.join(t.split('\n')[:1] + [' '.join(pr)] + t.split('\n')[2:])
    assert not so.fnxm_carica(rotto.encode())
    assert 'parametro Rn' in so.fnxm_errore_caricamento().decode()
    q = un_core([('SET', dict(rd=1, v=3))], L=3)                 # Rn = R/2 esatto è legale e si carica (giro 3, H1)
    t = esporta.testo(q).replace(f'{q.vcpl} {q.Rn}\n', f'{q.vcpl} {q.R // 2}\n', 1)
    assert f' {q.R // 2}\n' in t and so.fnxm_carica(t.encode()), so.fnxm_errore_caricamento().decode()
    # messaggio con il nome vero del core e il ciclo (revisione P1 R4; giro 2 G2/B2/B3): il core rotto è (0, 3), al
    # secondo posto nella lista del file, al ciclo 4, con campo a = 5 (diverso da core, ciclo e posizione)
    core = {(0, 0): {'prog': [('SET', dict(rd=1, v=1))]},
            (0, 3): {'prog': [('NOP', dict(n=3)), ('SET', dict(rd=2, v=7)), ('ADD', dict(rd=4, a=5, b=6))]}}
    q = programma(core, L=3, NX=4)
    t = esporta.testo(q)
    assert so.fnxm_carica(t.encode())
    rr = t.split('\n')
    assert rr[rr.index('CORE 2') + 1].split(' ')[:2] == ['0', '0'], 'il core (0, 3) deve essere il secondo del file'
    core[(0, 3)]['prog'][2] = ('ADD', dict(rd=N, a=5, b=6))      # il Python dice lo stesso core e ciclo
    errore(lambda: programma(core, L=3, NX=4), 'core (0, 3) ciclo 4 ADD r1792, r5, r6: la pipeline scrive solo')
    sel = [k for k, r in enumerate(rr) if r.split(' ')[:2] == ['4', '1']]   # ADD: ciclo 4, posizione 1
    assert len(sel) == 1, sel
    campi = rr[sel[0]].split(' ')
    assert campi[4] == '5', campi                                # campo a
    campi[3] = str(N)                                            # ADD scrive nella rete: vietato
    rotto = '\n'.join(rr[:sel[0]] + [' '.join(campi)] + rr[sel[0] + 1:])
    assert not so.fnxm_carica(rotto.encode())
    msg = so.fnxm_errore_caricamento().decode()
    assert 'core (0, 3) ciclo 4: ' in msg and 'ISA v2, parti' in msg, msg


# ---------------------------------------------------------------------------------------------------------------
# traccia degli effetti (per il confronto con il core RTL)

def prova_traccia_cicli():
    L = 3
    NX, NY = 3, 2
    core = {(0, c): {} for c in range(NX * NY)}
    core[(0, 0)] = {'prog': [('ADD', dict(rd=1, a=2, b=3)),                       # ciclo 0: visibile 3, C = 1
                             ('SEND', dict(core=5, rd=N + 4, a=2)),               # ciclo 1: h = 2 + 1 = 3 -> 1+3+3+1
                             ('LST', dict(a=0, base=7, b=2, c=3)),                # ciclo 2: memoria 7, visibile 5
                             ('LST', dict(a=0, base=8, b=2, c=0)),                # ciclo 3: predicato 0, nessun effetto
                             ('SEND', dict(core=0, rd=N + 6, a=3))],              # ciclo 4: h = 0 -> 4+3+0+1
                    'init': [(2, 0xFFFF), (3, 1)]}
    p = programma(core, L=L, NX=NX, NY=NY)
    for Mod in modelli():
        m = Mod.Macchina(p)
        m.traccia_attiva = True
        for k in range(2):                                   # primo Vcycle (controllato nel C++) e secondo (veloce)
            m.vcycle()
            t = sorted(m.traccia)
            atteso = sorted([(3, (0, 0), 'p', 1, 0, 1), (8, (0, 5), 'n', N + 4, 0xFFFF, 0),
                             (5, (0, 0), 'm', 7, 0xFFFF, 0), (8, (0, 0), 'n', N + 6, 1, 0)])
            assert t == atteso, (Mod.__name__, k, t)
        m.traccia_attiva = False
        m.vcycle()
        assert m.traccia == []


def prova_traccia_xsend():
    p = T.due_fpga([('SET', dict(rd=2, v=0x1234)), ('NOP', dict(n=2)), ('XSEND', dict(slot=0, a=2))], copie=False,
                   scambi=[{'fpga': 0, 'casella': 0, 'destinazioni': [[1, 0, 5]]}])
    for Mod in modelli():
        m = Mod.Macchina(p)
        m.traccia_attiva = True
        m.vcycle()
        x = [e for e in m.traccia if e[2] == 'x']
        v = 0x1234
        assert m.V[(1, 0)][5] == v and len(x) == 1 and x[0][0] == 3 + p.L and x[0][3] == 0 and x[0][4] == v, (Mod.__name__, m.traccia)


if __name__ == '__main__':
    n = 0
    for MOD in (modello_rif, veloce):
        T.MOD = MOD
        for nome, f in list(globals().items()):
            if nome.startswith('prova_'):
                f()
                n += 1
    print(f'test_v2: {n} prove passate (modello_rif e veloce)')
