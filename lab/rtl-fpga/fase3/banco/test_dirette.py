"""Le prove dirette del modello v2 sul core RTL (fase 3, P4; PROGETTO-fase3.md §3).

Ogni prova `prova_*` di `modello/test/test_modello.py` (in modo v2), di `test_v2.py` e di `test_doppio.py` gira con
`MOD` = il banco RTL (`rtl.Macchina`: modello C++ v2 e core RTL insieme, confronto ciclo per ciclo e stato intero a
ogni Vcycle). Una prova il cui programma non si può eseguire sul core (R diverso da 2.048, isa 1, L < 3) si conta a
parte, con il motivo: non è una differenza. Gli errori del modello restano quelli (il modello gira per primo).
Uso: python test_dirette.py
"""
import collections
import os
import sys
import types

os.environ['FNX_ISA'] = '2'
QUI = os.path.dirname(os.path.abspath(__file__))
TEST = os.path.join(os.path.dirname(QUI), 'modello', 'test')
sys.path[:0] = [QUI, TEST, os.path.join(TEST, '..')]
import rtl  # noqa: E402
import veloce  # noqa: E402
import test_modello as T  # noqa: E402
import test_v2  # noqa: E402
import test_doppio  # noqa: E402


def main():
    mod = types.ModuleType('banco_rtl')
    mod.__dict__.update(veloce.__dict__)
    mod.Macchina = rtl.Macchina
    T.MOD = mod
    prove = []
    for nome_mod, m in (('test_modello', T), ('test_v2', test_v2), ('test_doppio', test_doppio)):
        for n, f in vars(m).items():
            if n.startswith('prova_') and callable(f) and not (m is T and n in T.V1_SOLO) and \
                    (m is T or getattr(f, '__module__', '') == m.__name__):
                prove.append((f'{nome_mod}.{n}', f))
    passate, saltate = [], collections.Counter()
    for nome, f in prove:
        try:
            f()
            passate.append(nome)
        except rtl.NonAdatto as e:
            saltate[str(e).split(':')[0] + ': ' + str(e).split(':')[1].strip()] += 1
            print(f'saltata {nome}: {e}')
        except rtl.DifferenzaRTL as e:
            print(f'DIFFERENZA in {nome}: {e}')
            return 1
    print(f'test_dirette: {len(passate)} prove passate sul core RTL, {sum(saltate.values())} saltate perché il '
          f'programma non è per questo core ({dict(saltate)})')
    return 0


if __name__ == '__main__':
    sys.exit(main())
