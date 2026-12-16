"""Confronto una tantum (review giro 4): `mem_volo` con solo l'ultimo LST (commit 4fb26d5) contro la lista di tutti
gli LST (commit 33778a0), su programmi casuali di un core con LST, LLD e NOP su due indirizzi.

Uso: python3 test/confronta_lst_in_volo.py [N]   (dalla cartella motore/, dentro il repository git).
"""
import os
import random
import subprocess
import sys
import types

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
sys.path.insert(0, QUI)
import modello_rif as NUOVO  # noqa: E402
import test_modello as T  # noqa: E402

vecchio_src = subprocess.run(['git', 'show', '33778a0:lab/rtl-fpga/fase2/motore/modello_rif.py'],
                             capture_output=True, text=True, check=True, cwd=QUI).stdout
assert 'mem_volo[(fc, ind)].append((ciclo + 1, vis))' in vecchio_src
VECCHIO = types.ModuleType('modello_vecchio')
exec(compile(vecchio_src, 'modello_vecchio', 'exec'), VECCHIO.__dict__)


def corsa(mod, prog, init, L):
    T.MOD = mod
    try:
        p = T.un_core(prog, init=init, L=L, uscite={'y': (16, [2]), 'z': (16, [4])})
        return ('ok', T.esegui(p)[1]['uscite'])
    except mod.ErroreModello as e:
        return ('errore', str(e))


def main(n):
    rnd = random.Random(1)
    in_volo = 0
    for _ in range(n):
        L = rnd.randint(1, 5)
        prog = []
        for _ in range(rnd.randint(1, 8)):
            k = rnd.random()
            if k < 0.4:
                prog.append(('LST', dict(a=0, base=rnd.randint(5, 6), b=1, c=3)))
            elif k < 0.75:
                prog.append(('LLD', dict(rd=rnd.choice([2, 4, 7, 8, 9]), a=0, base=rnd.randint(5, 6))))
            else:
                prog.append(('NOP', dict(n=rnd.randint(1, 4))))
        init = [(1, rnd.randint(0, 9)), (3, 1)]
        a, b = corsa(VECCHIO, prog, init, L), corsa(NUOVO, prog, init, L)
        assert a == b, (L, prog, a, b)
        in_volo += a[0] == 'errore' and 'LST in volo' in a[1]
    print(f'confronto: {n} programmi, 0 differenze, "LST in volo" in {in_volo} ({100 * in_volo / n:.0f}%)')


if __name__ == '__main__':
    main(int(sys.argv[1]) if len(sys.argv) > 1 else 100000)
