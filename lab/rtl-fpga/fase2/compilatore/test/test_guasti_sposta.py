"""Prova delle prove dello spostamento (SPOSTA.md §4, prova 7): ogni guasto messo apposta in `sposta.py`,
`compila.py` o `compila_fpga.py` deve far fallire `test_sposta.py`.

Ogni guasto gira in una copia della cartella `compilatore/` (in una cartella temporanea, con `motore/` e la fase 1
raggiunte da collegamenti), con il testo cambiato, e `test_sposta.py` della copia deve uscire con errore.

Uso: /home/claude/strumenti/venv/bin/python test/test_guasti_sposta.py   (da compilatore/). Esce con 1 se un guasto
passa.
"""
import os
import shutil
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
COMPILATORE = os.path.dirname(QUI)
FASE2 = os.path.dirname(COMPILATORE)
LAB = os.path.dirname(FASE2)

GUASTI = {
    'gruppo spezzato': ('sposta', "            for k in g.gruppi[v]:\n                nuovo[k] = arrivo",
                        "            for k in g.gruppi[v][:1]:\n                nuovo[k] = arrivo"),
    'memoria spostata': ('sposta', "if vs & con_mem or vs & gia:", "if vs & gia:"),
    'passo peggiore tenuto': ('sposta', "tieni = r2[2]['vcpl'] < vcpl or (r2[2]['vcpl'] == vcpl and m2[c2] < minimo[collo])",
                              "tieni = True"),
    'passo con errore tenuto': ('sposta', "            tieni, info['errore'] = False, str(e)[:200]",
                                "            r2, m2, c2, tieni = risultato, minimo, collo, True"),
    'core fuori da quelli usati': ('sposta', "    cand = [c for c in sorted(minimo) if c != collo and D.salti(c, collo, NX, NY) <= V]",
                                   "    minimo = collections.defaultdict(int, minimo)\n"
                                   "    cand = [c for c in range(NX * NY) if c != collo and D.salti(c, collo, NX, NY) <= V]"),
    'F > 1: applicato non aggiornato': ('compila_fpga', "        r2[2]['sposta']['applicato'] = tenuto ", "        pass "),
    'F > 1: risultato spostato non sostituito': ('compila_fpga', "        risultati[p] = r2\n", "        pass\n"),
    'divisione di partenza modificata': ('sposta', "    nuovo = dict(core)\n", "    nuovo = core\n"),
    'non si ferma al primo passo buttato': ('sposta', "            info['fine'] = 'primo passo buttato'\n            break",
                                            "            info['fine'] = 'primo passo buttato'\n            continue"),
    'F = 1: risultato spostato non tenuto': ('compila', "        if r2[2]['vcpl'] < info['vcpl']:", "        if False:"),
    'F > 1: sposta la FPGA più veloce': ('compila_fpga', "p = max(vivi, key=lambda p: (risultati[p][2]['vcpl'], -p))",
                                         "p = min(vivi, key=lambda p: (risultati[p][2]['vcpl'], -p))"),
    'F > 1: tiene anche senza guadagno': ('compila_fpga', "tenuto = r2[2]['vcpl'] < prima['vcpl']", "tenuto = True"),
    'F > 1: la scansione sposta': ('compila_fpga', "esporta=e, sposta=False) if W is not None",
                                   "esporta=e, sposta=True) if W is not None"),
    'F > 1: divisione rifatta non controllata': ('compila_fpga', "        if r2[2]['sposta']['core_dividi'] != prima['div'].core",
                                                 "        if False and r2[2]['sposta']['core_dividi'] != prima['div'].core"),
    'sposta=False non è il compilatore di prima': ('compila', "    div, primo = _riparando(W, div, L, tab, esporta, con_piano=sposta)\n    if sposta:\n        return compila_spostando(W, div, L, tab, esporta, primo=primo)\n    return primo",
                                                   "    div, primo = _riparando(W, div, L, tab, esporta, con_piano=True)\n    return compila_spostando(W, div, L, tab, esporta, primo=primo)"),
}


def copia(dove, vecchio, nuovo):
    radice = tempfile.mkdtemp(prefix='guasto_sposta_')
    os.makedirs(os.path.join(radice, 'lab', 'rtl-fpga', 'fase2'))
    os.symlink(os.path.join(FASE2, 'motore'), os.path.join(radice, 'lab', 'rtl-fpga', 'fase2', 'motore'))
    os.symlink(os.path.join(LAB, 'fase1'), os.path.join(radice, 'lab', 'rtl-fpga', 'fase1'))
    comp = os.path.join(radice, 'lab', 'rtl-fpga', 'fase2', 'compilatore')
    shutil.copytree(COMPILATORE, comp, ignore=shutil.ignore_patterns('__pycache__'))
    nome = os.path.join(comp, dove + '.py')
    testo = open(nome).read()
    volte = testo.count(vecchio)
    assert volte == 1, f'il testo da cambiare compare {volte} volte in {dove}.py'
    with open(nome, 'w') as fh:
        fh.write(testo.replace(vecchio, nuovo))
    return radice, comp


def main():
    persi = []
    repo = subprocess.run(['git', 'rev-parse', '--show-toplevel'], cwd=QUI, capture_output=True, text=True,
                          check=True).stdout.strip()
    for nome, (dove, vecchio, nuovo) in GUASTI.items():
        radice, comp = copia(dove, vecchio, nuovo)
        try:
            r = subprocess.run([sys.executable, os.path.join('test', 'test_sposta.py')], cwd=comp,
                               capture_output=True, text=True, env=dict(os.environ, SPOSTA_REPO=repo), timeout=3600)
        finally:
            shutil.rmtree(radice)
        preso = r.returncode != 0
        ultima = (r.stderr.strip().splitlines() or [''])[-1][:150]
        if preso and ('KeyError' in ultima or 'NameError' in ultima or 'TypeError' in ultima):
            preso = False                           # preso da un errore di Python, non da una prova: non conta
        print(f'{"preso    " if preso else "NON PRESO"} {nome}: {ultima}', flush=True)
        if not preso:
            persi.append(nome)
    if persi:
        print(f'test_guasti_sposta: {len(persi)} guasti non presi: {persi}')
        sys.exit(1)
    print(f'test_guasti_sposta: {len(GUASTI)} guasti, tutti presi')


if __name__ == '__main__':
    main()
