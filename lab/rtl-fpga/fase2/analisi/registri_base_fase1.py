"""Riparto dei registri, bit per bit sui chip della fase 1 (REGISTRI.md §3 punto 2): i 35 casi di
`test_casi_fase1.casi_fase1` (28 di test_memorie, 7 di test_operazioni), legalizzati e anche bilanciati (C5a),
compilati con k = 1, 2, 4, 8, L = 1 e 14, con e senza LUT, con e senza spostamento, dal compilatore di oggi e
dall'intera cartella compilatore/ del commit BASE (prima del riparto) in un processo a parte. Stampa quante
compilazioni sono uguali bit per bit (documento e programmi), quante falliscono uguali (stesso messaggio) e la lista di
quelle diverse (attese: solo i casi che BASE ferma sui registri, REGISTRI.md §2 punto 7).
Ha bisogno di CIRCT e Verilator nel PATH come `test_casi_fase1.py`, e del Python del venv (KaHyPar).
Uso (da fase2/): venv/python analisi/registri_base_fase1.py
"""
import os
import pickle
import shutil
import subprocess
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
TEST = os.path.join(QUI, '..', 'compilatore', 'test')
sys.path.insert(0, TEST)
import test_casi_fase1 as TCF  # noqa: E402
import test_compila as TC  # noqa: E402
import test_registri as TR  # noqa: E402

COMPILA = """
import pickle, sys
sys.path.insert(0, sys.argv[1])
import test_legalizza as T
import compila
fuori = []
for W, k, L, lut, sp in pickle.load(open(sys.argv[2], 'rb')):
    try:
        a = compila.compila(W, k=k, L=L, tab=T.TAB, lut=lut, sposta=sp)
        fuori.append(('ok', a[0], a[1]))
    except Exception as e:
        fuori.append(('errore', type(e).__name__, str(e)[:300]))
pickle.dump(fuori, open(sys.argv[3], 'wb'))
"""


def compila_in(cartella_test, lavori, radice):
    script, entrata, uscita = (os.path.join(radice, x) for x in ('c.py', 'in.pkl', 'out.pkl'))
    with open(script, 'w') as fh:
        fh.write(COMPILA)
    with open(entrata, 'wb') as fh:
        pickle.dump(lavori, fh)
    subprocess.run([sys.executable, script, cartella_test, entrata, uscita], check=True,
                   cwd=os.path.dirname(cartella_test))
    with open(uscita, 'rb') as fh:
        return pickle.load(fh)


def main():
    t = time.time()
    lavori, nomi = [], []
    with tempfile.TemporaryDirectory() as d:
        for nome, f in TCF.casi_fase1(d):
            W0 = TC.T.LEG.legalizza(f)
            for bil, W in ((False, W0), (True, TC.BIL.bilancia(W0)[0])):
                for k, L in TC.COMBINAZIONI:
                    for lut in (False, True):
                        for sp in (False, True):
                            lavori.append((W, k, L, lut, sp))
                            nomi.append((nome, bil, k, L, lut, sp))
    radice = tempfile.mkdtemp(prefix='registri_fase1_')
    try:
        oggi = compila_in(os.path.abspath(TEST), lavori, radice)
        repo = subprocess.run(['git', 'rev-parse', '--show-toplevel'], cwd=QUI, capture_output=True, text=True,
                              check=True).stdout.strip()
        tar = subprocess.run(['git', 'archive', TR.BASE, 'lab/rtl-fpga/fase2/compilatore'], cwd=repo,
                             capture_output=True, check=True).stdout
        subprocess.run(['tar', '-x', '-C', radice], input=tar, check=True)
        os.symlink(os.path.join(repo, 'lab/rtl-fpga/fase2/motore'), os.path.join(radice, 'lab/rtl-fpga/fase2/motore'))
        os.symlink(os.path.join(repo, 'lab/rtl-fpga/fase1'), os.path.join(radice, 'lab/rtl-fpga/fase1'))
        base = compila_in(os.path.join(radice, 'lab/rtl-fpga/fase2/compilatore/test'), lavori, radice)
    finally:
        shutil.rmtree(radice)
    uguali, errori_uguali, diversi = 0, 0, []
    for n, a, b in zip(nomi, oggi, base):
        if a == b:
            if a[0] == 'ok':
                uguali += 1
            else:
                errori_uguali += 1
        else:
            diversi.append((n, a[1:] if a[0] == 'errore' else 'ok', b[1:] if b[0] == 'errore' else 'ok'))
    print(f'# {len(lavori)} compilazioni (35 casi x legalizzati/bilanciati x k 1,2,4,8 x L 1,14 x LUT x spostamento), '
          f'compilatore di oggi contro il commit {TR.BASE}')
    print(f'uguali bit per bit {uguali}; falliscono uguali (stesso errore) {errori_uguali}; diverse {len(diversi)}')
    nomi_diversi = sorted({n[0] for n, _a, _b in diversi})
    tutte_ferme = all(a != 'ok' and b != 'ok' and 'registri' in a[1] and 'registri' in b[1] for _n, a, b in diversi)
    print(f'casi con compilazioni diverse {nomi_diversi}; tutte fermate sui registri sia oggi sia in {TR.BASE}: '
          f'{"sì" if tutte_ferme else "NO"}')
    for n, a, b in diversi:
        print(f'  diversa {n}: oggi {a if a != "ok" else "compila"}; {TR.BASE} {b if b != "ok" else "compila"}')
    print(f'in tutto {time.time() - t:.0f} s')


if __name__ == '__main__':
    main()
