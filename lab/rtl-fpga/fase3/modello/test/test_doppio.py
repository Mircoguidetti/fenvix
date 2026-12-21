"""Le prove del modello di riferimento (`motore/test/test_modello.py`) sul modello C++ (MODELLO-CPP.md §3 punto 1).

Ogni prova `prova_*` gira con `MOD = veloce` (stesso `Programma` e stesso `ErroreModello` di modello_rif, Macchina
del C++): stesso stato e stessi errori con lo stesso testo.
Uso: python3 test/test_doppio.py   (dalla cartella modello/).
"""
import os
import re
import sys
import types

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, '..')]
import veloce  # noqa: E402
import test_modello as T  # noqa: E402


def prova_send_verso_core_dopo():
    """R3: nel modo veloce un SEND si applica quando tutti i core hanno eseguito il ciclo. Il core 1 (dopo il core 0
    nell'ordine) legge al ciclo 0 il registro che il core 0 gli manda al ciclo 0: vede il valore vecchio."""
    q = 1792 if T.VERSIONE == 2 else 0             # fase 3: in v2 il SEND va nella parte della rete
    core = {(0, 0): {'prog': [('SEND', dict(core=1, rd=q + 2, a=1)), ('ADD', dict(rd=1, a=1, b=4))],
                     'init': [(1, 10), (4, 1)]},
            (0, 1): {'prog': [('OR', dict(rd=3, a=q + 2, b=q + 2))]}}
    p = T.programma(core, L=2, NX=2, uscite={'o': {'w': 16, 'parole': [[0, 1, 3]]}})
    m = T.MOD.Macchina(p)
    assert [m.vcycle()['uscite']['o'] for _ in range(4)] == [0, 10, 11, 12]


def prova_finestra_lst_dopo_il_primo():
    """Nel modo veloce (dal secondo Vcycle) la regola "LLD di un indirizzo con un LST in volo" resta, con la stessa
    finestra [t + 1, t + L). L'indirizzo dell'LST dipende da r1, che passa da 1 a 0 alla fine del primo Vcycle: nel
    primo l'LST scrive 6 e l'LLD legge 5 (va bene), nel secondo scrivono e leggono entrambi 5. L = 3, LST al ciclo 0:
    l'LLD al ciclo 2 (t + L - 1) è un errore, al ciclo 3 (t + L) legge il valore nuovo. Stesso testo di modello_rif."""
    import modello_rif
    for nop, atteso in ((1, None), (2, 7)):
        prog = [('LST', dict(a=1, base=5, b=3, c=4)), ('NOP', dict(n=nop)), ('LLD', dict(rd=2, a=0, base=5)),
                ('SUB', dict(rd=1, a=1, b=4))]
        p = T.un_core(prog, init=[(1, 1), (3, 7), (4, 1)], L=3, uscite={'y': (16, [2])})
        testi = []
        for mod in (modello_rif, T.MOD):
            m = mod.Macchina(p)
            assert m.vcycle()['uscite']['y'] == 0
            try:
                testi.append(m.vcycle()['uscite']['y'])
            except mod.ErroreModello as e:
                testi.append(str(e))
        if atteso is None:
            assert 'LST in volo' in testi[1] and testi[0] == testi[1], testi
        else:
            assert testi == [atteso, atteso], testi


def prova_uscita_su_un_arrivo_dello_scambio():
    """ISA §6: lo stato per nome si legge a fine Vcycle, prima dello scambio. L'uscita `o` sta sul registro (1, 0, r2)
    che riceve la casella (0, 0): al primo Vcycle vale ancora 0, dal secondo 5 (revisione T4 giro 1, rilievo alto)."""
    core = {(0, 0): {'prog': [('SET', dict(rd=1, v=5)), ('NOP', dict(n=3)), ('XSEND', dict(slot=0, a=1))]},
            (1, 0): {'prog': [('SET', dict(rd=1, v=7)), ('NOP', dict(n=3)), ('XSEND', dict(slot=0, a=1))]}}
    p = T.programma(core, L=2, F=2, scambi=[{'fpga': 0, 'casella': 0, 'destinazioni': [[1, 0, 2]]},
                                           {'fpga': 1, 'casella': 0, 'destinazioni': [[0, 0, 3]]}],
                    uscite={'o': {'w': 16, 'parole': [[1, 0, 2]]}, 'q': {'w': 16, 'parole': [[0, 0, 3]]}})
    m = T.MOD.Macchina(p)
    assert [tuple(m.vcycle()['uscite'].values()) for _ in range(3)] == [(0, 0), (5, 7), (5, 7)]


def prova_nomi_con_caratteri_strani():
    """un nome con NUL, con un surrogato isolato (il JSON accetta \\ud800) o con lettere accentate arriva intero nel
    testo dell'errore e nello stato (revisione T4 giro 1)"""
    for nome in ('a\x00b', 'x\ud800', 'é ä'):
        p = T.un_core([('SET', dict(rd=1, v=3)), ('SET', dict(rd=2, v=1))], uscite={nome: (1, [1])})
        T.errore(lambda: T.esegui(p), 'bit accesi')
        p = T.un_core([('SET', dict(rd=2, v=1))], uscite={nome: (1, [2])})
        assert T.esegui(p)[1]['uscite'] == {nome: 1}


def prova_molte_caselle_mancanti():
    """sei caselle non scritte: il testo ne elenca le prime 5, come modello_rif (il primo giro confronta il testo
    intero; revisione T4 giro 2)"""
    core = {(0, 0): {'prog': [('NOP', dict(n=1))]}, (1, 0): {'prog': [('NOP', dict(n=1))]}}
    scambi = [{'fpga': f, 'casella': c, 'destinazioni': [[1 - f, 0, 10 + c]]} for f in (0, 1) for c in range(3)]
    p = T.programma(core, L=2, F=2, scambi=scambi)
    T.errore(lambda: T.esegui(p), '(0, 0), (0, 1), (0, 2), (1, 0), (1, 1)]')


def prova_istruzione_che_il_modello_non_conosce():
    """isa.csv con un'istruzione in più (FOO): un programma che non la usa gira come in modello_rif; uno che la usa
    si ferma quando la esegue, con "senza semantica" e lo stesso testo (revisione T4 giro 2)"""
    import tempfile
    import isa as ISA
    righe = open(ISA.TABELLA).read().rstrip('\n') + '\nFOO,63:59=25,rd:58:48 a:47:37,rd a,L,solo per la prova\n'
    with tempfile.TemporaryDirectory() as d:
        csv = os.path.join(d, 'isa.csv')
        with open(csv, 'w') as f:
            f.write(righe)
        tab = ISA.leggi_tabella(csv)
    doc = {'isa': 1, 'F': 1, 'NX': 1, 'NY': 1, 'R': 8, 'W': 8, 'P': 8, 'L': 2, 'vcpl': 6,
           'core': [{'fpga': 0, 'core': 0, 'init': [], 'tabella': [0] * 32}],
           'uscite': {'y': {'w': 16, 'parole': [[0, 0, 2]]}}}
    senza = [ISA.codifica(tab, 'SET', rd=2, v=3)]
    assert T.MOD.Macchina(T.MOD.Programma(doc, {(0, 0): senza}, tab)).vcycle()['uscite'] == {'y': 3}
    con = senza + [ISA.codifica(tab, 'FOO', rd=1, a=2)]
    T.errore(lambda: T.MOD.Macchina(T.MOD.Programma(doc, {(0, 0): con}, tab)).vcycle(), 'FOO r1, r2: istruzione FOO senza semantica')


def prova_subb_con_prestito_e_operandi_uguali():
    """SUBB con a = b e prestito in ingresso 1: 5 - 5 - 1 = 0xFFFF con prestito 1 (revisione T4 giro 2)"""
    prog = [('SUBB', dict(rd=4, a=1, b=2, c=3)), ('NOP', dict(n=3)), ('GETC', dict(rd=5, a=4))]
    p = T.un_core(prog, init=[(1, 5), (2, 5)], uscite={'y': (16, [4]), 'b': (1, [5])})
    m = T.MOD.Macchina(p)
    m.C[(0, 0)][3] = 1
    assert m.vcycle()['uscite'] == {'y': 0xFFFF, 'b': 1}


def prova_base_oltre_la_memoria():
    """LLD e LST con base > W (il campo dell'ISA arriva a 0x7FFF): il programma si carica e il Vcycle si ferma con
    "fuori dalla memoria locale", come modello_rif (revisione T4 giro 3)"""
    for istr in (('LLD', dict(rd=2, a=0, base=100)), ('LST', dict(a=0, base=0x7FFF, b=1, c=1))):
        p = T.un_core([istr], W=64)
        T.errore(lambda: T.esegui(p), 'fuori dalla memoria locale (64 parole)')


def prova_lst_di_un_vcycle_non_resta_in_volo():
    """modo veloce: gli LST in volo di un Vcycle non restano nel Vcycle dopo. L = 4, LST all'indirizzo r1 al ciclo 0,
    LLD dall'indirizzo r2 al ciclo 1; dopo due Vcycle l'host porta r1 da 0 a 2 e r2 da 1 a 0: l'LLD legge 7 senza
    errore (revisione T4 giro 4)"""
    prog = [('LST', dict(a=1, base=0, b=3, c=4)), ('LLD', dict(rd=5, a=2, base=0))]
    p = T.un_core(prog, init=[(1, 0), (2, 1), (3, 7), (4, 1)], L=4, uscite={'y': (16, [5])})
    m = T.MOD.Macchina(p)
    y = [m.vcycle()['uscite']['y'] for _ in range(2)]
    m.V[(0, 0)][1], m.V[(0, 0)][2] = 2, 0
    y += [m.vcycle()['uscite']['y'] for _ in range(2)]
    assert y == [0, 0, 7, 7], y


def prova_registri_come_la_lista():
    """m.V[fc] e m.C[fc] si leggono come la lista di modello_rif: len, indice negativo, list(), fette, bool, index,
    count, in, ==, IndexError fuori (revisione T4 giri 5 e 6)"""
    p = T.un_core([('NOP', dict(n=1))], init=[(1, 5)], R=8)
    m = T.MOD.Macchina(p)
    v, c = m.V[(0, 0)], m.C[(0, 0)]
    v[7], c[7] = 9, 1
    assert (len(v), len(c), v[-1], c[-1], list(v)[:2], list(c)[7]) == (8, 8, 9, 1, [0, 5], 1)
    assert (v[0:2], v[::-3], v[True], v.index(5), v.count(0), 9 in v, v == [0, 5, 0, 0, 0, 0, 0, 9], v != [0] * 8) \
        == ([0, 5], [9, 0, 5], 5, 1, 6, True, True, True)
    for r in (8, -9):
        try:
            v[r]
        except IndexError:
            continue
        raise AssertionError(f'v[{r}] senza IndexError')


def prova_fshr_legge_prima_b():
    """FSHR legge b prima di a, come modello_rif: con tutti e due in volo l'errore nomina b (revisione T4 giro 4)"""
    prog = [('SET', dict(rd=1, v=1)), ('SET', dict(rd=2, v=2)), ('FSHR', dict(rd=3, a=1, b=2, k=0))]
    p = T.un_core(prog, L=4)
    T.errore(lambda: T.esegui(p), 'legge r2 del core (0, 0) al ciclo 2 con una scrittura in volo')


V1_SOLO = ()          # fase 3: prove proprie da saltare in v2 (nessuna: prova_send_verso_core_dopo sceglie la parte)
PROPRIE = [('prova_send_verso_core_dopo', prova_send_verso_core_dopo),
           ('prova_finestra_lst_dopo_il_primo', prova_finestra_lst_dopo_il_primo),
           ('prova_uscita_su_un_arrivo_dello_scambio', prova_uscita_su_un_arrivo_dello_scambio),
           ('prova_nomi_con_caratteri_strani', prova_nomi_con_caratteri_strani),
           ('prova_molte_caselle_mancanti', prova_molte_caselle_mancanti),
           ('prova_istruzione_che_il_modello_non_conosce', prova_istruzione_che_il_modello_non_conosce),
           ('prova_subb_con_prestito_e_operandi_uguali', prova_subb_con_prestito_e_operandi_uguali),
           ('prova_registri_come_la_lista', prova_registri_come_la_lista),
           ('prova_base_oltre_la_memoria', prova_base_oltre_la_memoria),
           ('prova_lst_di_un_vcycle_non_resta_in_volo', prova_lst_di_un_vcycle_non_resta_in_volo),
           ('prova_fshr_legge_prima_b', prova_fshr_legge_prima_b)]


# Regole che non dipendono dai dati (MODELLO-CPP.md §2): il modo veloce non le guarda, perché il primo Vcycle
# controllato le ha già provate per tutto il programma.
STATICHE = ('scrittura in volo', 'altro effetto in volo', 'dopo VCPL', 'collisione', 'due arrivi', 'due volte')


def solo_veloce(mod):
    """un modulo come `mod` la cui Macchina fa anche il primo Vcycle nel modo veloce (solo per le prove)."""
    class Macchina(mod.Macchina):
        def __init__(self, p):
            super().__init__(p)
            self.so.fnxm_solo_veloce(self.h)
    nuovo = types.ModuleType(mod.__name__ + '_solo_veloce')
    nuovo.__dict__.update(mod.__dict__)
    nuovo.Macchina = Macchina
    return nuovo


def main(mod=None):
    """primo giro: tutte le prove come sono (primo Vcycle controllato). Secondo giro (piano §3 punto 1): le stesse
    prove con il modo veloce anche nel primo Vcycle; un errore atteso di una regola statica può mancare (la prova
    va avanti), tutto il resto (valori, errori che dipendono dai dati, testi) deve essere uguale."""
    mod = mod or veloce
    prove = [(n, f) for n, f in list(vars(T).items()) + PROPRIE if n.startswith('prova_')
             and not (T.VERSIONE == 2 and n in T.V1_SOLO + V1_SOLO)]   # fase 3: in v2 le fa test_v2.py
    errore = T.errore
    import modello_rif
    testi = []

    def errore_registra(fn, testo):
        """come T.errore, e in più tiene il testo intero dell'errore"""
        try:
            fn()
        except T.MOD.ErroreModello as e:
            testi.append(re.sub(r'/tmp/tmp\w+', '/tmp/…', str(e)))     # cartelle temporanee diverse
            assert testo in str(e), f'errore diverso: {e}'
            return
        raise AssertionError(f'doveva fermarsi con "{testo}"')
    try:
        # primo giro: ogni prova gira con modello_rif e con il C++, e i testi interi degli errori che le prove
        # aspettano devono essere uguali, uno per uno (non solo il pezzo che la prova cerca; revisione T4 giro 1)
        T.errore = errore_registra
        testi_rif = {}
        for nome, f in prove:
            per_modello = []
            for m in (modello_rif, mod):
                T.MOD = m
                testi.clear()
                f()
                per_modello.append(list(testi))
            assert per_modello[0] == per_modello[1], f'{nome}: testi diversi\n rif {per_modello[0]}\n C++ {per_modello[1]}'
            testi_rif[nome] = per_modello[0]
        T.errore = errore

        attesi = []

        def errore_veloce(fn, testo):
            """secondo giro: l'errore k-esimo della prova, se c'è, ha il testo intero dell'errore k-esimo di modello_rif
            (revisione T4 giro 5); può mancare solo per una regola statica"""
            atteso = attesi.pop(0)
            try:
                fn()
            except T.MOD.ErroreModello as e:
                testo_c = re.sub(r'/tmp/tmp\w+', '/tmp/…', str(e))
                assert testo_c == atteso, f'testi diversi nel modo veloce\n rif {atteso}\n C++ {testo_c}'
                return
            assert any(x in testo for x in STATICHE), f'doveva fermarsi con "{testo}"'
        T.MOD, T.errore = solo_veloce(mod), errore_veloce
        for nome, f in prove:
            attesi[:] = testi_rif[nome]
            f()
            assert not attesi, f'{nome}: errori attesi non arrivati: {attesi}'
    finally:
        T.errore = errore
    print(f'test_doppio: {len(prove)} prove passate sul modello C++ ({len(prove) - len(PROPRIE)} di test_modello e '
          f'{len(PROPRIE)} sue), due giri: primo Vcycle controllato (testi degli errori interi uguali a modello_rif) '
          f'e tutto nel modo veloce')


if __name__ == '__main__':
    main()
