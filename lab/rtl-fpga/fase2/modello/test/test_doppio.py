"""Le prove del modello di riferimento (`motore/test/test_modello.py`) sul modello C++ (MODELLO-CPP.md §3 punto 1).

Ogni prova `prova_*` gira con `MOD = veloce` (stesso `Programma` e stesso `ErroreModello` di modello_rif, Macchina
del C++): stesso stato e stessi errori con lo stesso testo.
Uso: python3 test/test_doppio.py   (dalla cartella modello/).
"""
import os
import sys
import types

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..'), os.path.join(QUI, '..', '..', 'motore', 'test')]
import veloce  # noqa: E402
import test_modello as T  # noqa: E402


def prova_send_verso_core_dopo():
    """R3: nel modo veloce un SEND si applica quando tutti i core hanno eseguito il ciclo. Il core 1 (dopo il core 0
    nell'ordine) legge al ciclo 0 il registro che il core 0 gli manda al ciclo 0: vede il valore vecchio."""
    core = {(0, 0): {'prog': [('SEND', dict(core=1, rd=2, a=1)), ('ADD', dict(rd=1, a=1, b=4))],
                     'init': [(1, 10), (4, 1)]},
            (0, 1): {'prog': [('OR', dict(rd=3, a=2, b=2))]}}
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


PROPRIE = [('prova_send_verso_core_dopo', prova_send_verso_core_dopo),
           ('prova_finestra_lst_dopo_il_primo', prova_finestra_lst_dopo_il_primo)]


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
    prove = [(n, f) for n, f in list(vars(T).items()) + PROPRIE if n.startswith('prova_')]
    errore = T.errore
    try:
        T.MOD = mod
        for _n, f in prove:
            f()

        def errore_veloce(fn, testo):
            if any(x in testo for x in STATICHE):
                try:
                    fn()
                except T.MOD.ErroreModello as e:
                    assert testo in str(e), f'errore diverso: {e}'
                return
            errore(fn, testo)
        T.MOD, T.errore = solo_veloce(mod), errore_veloce
        for _n, f in prove:
            f()
    finally:
        T.errore = errore
    print(f'test_doppio: {len(prove)} prove passate sul modello C++ ({len(prove) - len(PROPRIE)} di test_modello e '
          f'{len(PROPRIE)} sue), due giri: primo Vcycle controllato e tutto nel modo veloce')

if __name__ == '__main__':
    main()
