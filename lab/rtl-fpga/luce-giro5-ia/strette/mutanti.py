"""Controllo della prova: errori messi apposta in `genera_strette.py` (solo in memoria, il file non cambia) devono
essere scoperti da `prova_strette.py`. Per ogni mutante: quanti semi su N danno differenze con l'interprete.
Uso: python3 -I mutanti.py [SEMI]    (predefinito 10 semi, 3 tile, pezzi da 7 nodi)"""
import inspect
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import genera_strette as GS  # noqa: E402
import prova_strette as P  # noqa: E402

ORIG = inspect.getsource(GS.genera)
CLASSE, SALVA = GS.classe, GS.Gen.salva


def cambia(vecchio, nuovo):
    assert ORIG.count(vecchio) == 1, (ORIG.count(vecchio), vecchio)   # un solo punto cambiato per mutante
    exec(ORIG.replace(vecchio, nuovo), GS.__dict__)


MUTANTI = [
    ('valori da 9 bit troncati a 1 byte', lambda: setattr(GS, 'classe', lambda w: 1 if w <= 9 else CLASSE(w))),
    ('un nodo del tile su 5 non salvato',
     lambda: setattr(GS.Gen, 'salva', lambda self, i, k=0: '' if self.modo == 'tile' and i % 5 == 0 else SALVA(self, i, k))),
    ('nessuna copia R (registro che copia un registro)',
     lambda: cambia("con_r = {i for i, r in f.regs.items() if r['next'] in f.regs}", 'con_r = set()')),
    ('porte non ricopiate prima del fronte',
     lambda: cambia("        corpo.append(f'        for (int tt = 0; tt < {nt_tile}; ++tt) tile_{j}({PASSA_T}, tt, base);')\n"
                    "    corpo.append(f'        porte({PASSA_F});')\n",
                    "        corpo.append(f'        for (int tt = 0; tt < {nt_tile}; ++tt) tile_{j}({PASSA_T}, tt, base);')\n")),
    ('scritture delle memorie dopo i registri',
     lambda: cambia("                + scrivi_fronte('fr_rbf', False, fc) + scrivi_fronte('fr_rbt', True, tc))\n    fr = []",
                    "                + scrivi_fronte('fr_rbf', False, fc) + scrivi_fronte('fr_rbt', True, tc))\n"
                    "    sequenza = sequenza[2:] + sequenza[:2]\n    fr = []")),
]


def rimetti():
    GS.classe, GS.Gen.salva = CLASSE, SALVA
    exec(ORIG, GS.__dict__)


def main():
    semi = int(sys.argv[1]) if len(sys.argv) > 1 else 10
    for nome, applica in MUTANTI:
        applica()
        try:
            scoperti = 0
            for s in range(300, 300 + semi):
                try:
                    d, _n, _info = P.prova(s, 3, 7, cartella=f'/tmp/mutanti/{s}')
                    scoperti += bool(d)
                except Exception as e:          # noqa: BLE001  (anche un errore di compilazione scopre il mutante)
                    scoperti += 1
                    print(f'  seme {s}: errore {type(e).__name__}', flush=True)
            print(f'{nome}: scoperto in {scoperti} semi su {semi}', flush=True)
        finally:
            rimetti()


if __name__ == '__main__':
    main()
