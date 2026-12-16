"""L2: la lista `da_dove` non cambia le istruzioni. Fa girare le prove di test_legalizza.py con una legalizzazione che
chiama sia la versione di git REV (argomento, predefinito edd0026: l'ultima senza da_dove) sia quella di oggi e si ferma se W.testo() differisce.
Uso: python3 -I uguale_legalizza.py [REV]
"""
import importlib.util
import os
import subprocess
import sys
import tempfile
import types

QUI = os.path.dirname(os.path.abspath(__file__))
COMP = os.path.join(QUI, '..', 'fase2', 'compilatore')
sys.path.insert(0, COMP)
sys.path.insert(0, os.path.join(COMP, 'test'))
rev = sys.argv[1] if len(sys.argv) > 1 else 'edd0026'
vecchio_testo = subprocess.run(['git', 'show', f'{rev}:lab/rtl-fpga/fase2/compilatore/legalizza.py'], cwd=QUI,
                               capture_output=True, text=True, check=True).stdout
assert 'da_dove' not in vecchio_testo, 'la versione REV ha già da_dove: scegliere quella di prima'
d = tempfile.mkdtemp()
p = os.path.join(d, 'legalizza_vecchia.py')
open(p, 'w').write(vecchio_testo)
import test_legalizza as T  # noqa: E402
spec = importlib.util.spec_from_file_location('legalizza_vecchia', p)
V = importlib.util.module_from_spec(spec)
spec.loader.exec_module(V)
N = T.legalizza
conti = {'n': 0}


def doppia(f):
    try:
        wv = V.legalizza(f)
    except V.ErroreLegalizza as e:
        try:
            N.legalizza(f)
        except N.ErroreLegalizza as e2:
            assert str(e) == str(e2), (e, e2)
            raise
        raise AssertionError('la vecchia si ferma, la nuova no')
    wn = N.legalizza(f)
    assert wv.testo() == wn.testo(), 'testo FNX-W diverso'
    assert len(wn.da_dove) == len(wn.istr)
    conti['n'] += 1
    return wn


T.LEG = types.SimpleNamespace(legalizza=doppia, ErroreLegalizza=N.ErroreLegalizza)
for nome in dir(T):
    if nome.startswith('prova_'):
        getattr(T, nome)()
print(f'uguale_legalizza: {conti["n"]} legalizzazioni, testo FNX-W uguale alla versione {rev} in tutte')
