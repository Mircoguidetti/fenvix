"""Quante volte il confronto a ingressi a caso (confronto_casuale.py) prende il guasto di un chip di prova, cambiando
il seme (revisori dei giri 13 e 14: il confronto è una prova a caso, non una dimostrazione; questo dice quanto spesso
prende un guasto noto). Uso: python -I prova_semi.py FILE.v TOP N [CICLI] -> una riga per seme (da 100 a 100+N-1),
poi "presi K su N". Ogni seme costruisce di nuovo i due Verilator (circa 15-25 s l'uno)."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import confronto_casuale as CC  # noqa: E402
import programma as PR  # noqa: E402

file_v, top, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
cicli = int(sys.argv[4]) if len(sys.argv) > 4 else 8000
f, _r = PR.fnx_e_rapporto([file_v], top)
presi = 0
for s in range(100, 100 + n):
    try:
        CC.confronta([file_v], top, f, None, cicli, s)
        print(s, 'passa', flush=True)
    except CC.ErroreConfronto as e:
        presi += 1
        print(s, 'preso', str(e)[:160], flush=True)
print('presi', presi, 'su', n, 'con', cicli, 'cicli')
