"""Prova delle prove del riparto dei registri (REGISTRI.md §3 punto 5): ogni guasto messo apposta in `registri.py`,
`compila.py` o `calendario.py` deve far fallire `test_registri.py`.

Ogni guasto gira in una copia della cartella `compilatore/` (stesso schema di `test_guasti_sposta.py`), con il testo
cambiato; `test_registri.py` della copia deve uscire con errore. Un guasto preso solo da un KeyError, NameError o
TypeError non conta; un guasto che fa girare la prova oltre il tempo massimo (3 volte la prova senza guasti) conta
come preso (giri senza fine).

Uso: /home/claude/strumenti/venv/bin/python test/test_guasti_registri.py   (da compilatore/). Esce con 1 se un
guasto passa.
"""
import os
import shutil
import subprocess
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import test_guasti_sposta as TG  # noqa: E402  (copia della cartella con il guasto)

GUASTI = {
    'margine ignorato': ('registri', "    soglia = R - M\n", "    soglia = R\n"),
    'guadagno contato male (ingressi letti anche fuori)': (
        'registri', "gq = sum(q / len(chi[x]) for x, q in quanti.items() if chi[x])",
        "gq = sum(q for x, q in quanti.items() if chi[x])"),
    'parole di stato non contate nel guadagno': (
        'registri', "gq += sum(1 for x in scritte(zs) if not (chi.get(x, set()) - ids))", "gq += 0"),
    'padrone ignorato nel core d\'arrivo': ('registri', "return (vals | {('padrone', x) for x in scritte(zs)}\n",
                                            "return (vals\n"),
    'core d\'arrivo oltre il tetto': ('registri', "if stima[d] + nuovi <= soglia:", "if True:"),
    'giri senza fine': ('registri', "for giro in range(1, giri_max + 1):", "for giro in range(1, giri_max + 100):"),
    'valori portati non contati nel core d\'arrivo': (
        'registri', "nuovi = sum(1 for x in cosa if x not in pd and ('padrone', x) not in pd)", "nuovi = 0"),
    'gruppo spezzato': ('registri', "for k in g.gruppi[v]:\n                        nuovo_core[k] = d",
                        "for k in g.gruppi[v][:1]:\n                        nuovo_core[k] = d"),
    'memoria spostata': ('registri', "if vs & con_mem:\n                continue", "if False:\n                continue"),
    'solo_conto lasciato di serie': ('calendario', "def pianifica(W, div, L, esporta=None, solo_conto=False):",
                                     "def pianifica(W, div, L, esporta=None, solo_conto=True):"),
    'info dopo sbagliata': ('registri', "            info['dopo'] = max(usati.values(), default=0)\n            break",
                            "            info['dopo'] = 0\n            break"),
    'riparto chiamato anche senza errore': (
        'compila', "    try:\n        return div, _compila_divisione(W, div, L, tab, esporta, con_piano=con_piano)\n"
                   "    except ErroreRegistri:\n        if not RIPARO_REGISTRI:\n            raise\n",
        "    if not RIPARO_REGISTRI:\n        return div, _compila_divisione(W, div, L, tab, esporta, con_piano=con_piano)\n"),
    'riparto dopo lo spostamento': (
        'compila', "    div, primo = _riparando(W, div, L, tab, esporta, con_piano=sposta)\n    if sposta:\n"
                   "        return compila_spostando(W, div, L, tab, esporta, primo=primo)\n",
        "    if sposta:\n        return compila_spostando(W, div, L, tab, esporta)\n"
        "    div, primo = _riparando(W, div, L, tab, esporta, con_piano=sposta)\n"),
    'info div non riparata': ('compila', "    r[2]['riparto_registri'] = inf\n    return div2, r",
                              "    r[2]['riparto_registri'] = inf\n    r[2]['div'] = div\n    return div2, r"),
    'candidati solo dai pezzi (niente nodi singoli)': (
        'registri', "        if misura[n] <= S and (n not in padre or misura[padre[n]] > S):",
        "        if 2 <= misura[n] <= S and (n not in padre or misura[padre[n]] > S):"),
    'tetto dei registri largo': ('calendario', "if n > 2048:", "if n > 4096:"),
    # dal revisore esterno, giro 1
    'arrivo oltre V salti': ('registri', "if d != c and D.salti(d, c, NX, NY) <= V]", "if d != c]"),
    'margine del core d\'arrivo ignorato': ('registri', "if stima[d] + nuovi <= soglia:", "if stima[d] + nuovi <= R:"),
    'uscite lette da altri contate come liberate': (
        'registri', "z.scrive in lunghi and not (chi_t.get(z.scrive, set()) - ids))", "z.scrive in lunghi and True)"),
    'valori già portati contati di nuovo': ('registri', "presenti.setdefault(d, set()).update(cosa)", "pass"),
    'prima compilazione rifatta nello spostamento': (
        'compila', "return compila_spostando(W, div, L, tab, esporta, primo=primo)",
        "return compila_spostando(W, div, L, tab, esporta, primo=None)"),
    # dal revisore esterno, giro 2, e dallo specialista testing del giro 2
    'info del riparto persa dopo lo spostamento tenuto': (
        'compila', "    if primo is not None and 'riparto_registri' in primo[2]:\n", "    if False:\n"),
    'registri numerati al contrario nei core grandi': (
        'calendario', "        for x in fissi:\n            reg[x] = len(reg)",
        "        if len(fissi) > 500:\n            fissi = fissi[::-1]\n        for x in fissi:\n            reg[x] = len(reg)"),
    'numerazione dei registri cambiata': ('calendario', "+ sorted(P.ingr.get(c, ()))",
                                          "+ sorted(P.ingr.get(c, ()), reverse=True)"),
}


def main():
    persi = []
    repo = subprocess.run(['git', 'rev-parse', '--show-toplevel'], cwd=QUI, capture_output=True, text=True,
                          check=True).stdout.strip()
    t0 = time.time()
    r = subprocess.run([sys.executable, os.path.join('test', 'test_registri.py')], cwd=os.path.dirname(QUI),
                       capture_output=True, text=True, env=dict(os.environ, SPOSTA_REPO=repo))
    assert r.returncode == 0, 'test_registri.py senza guasti non passa: ' + r.stderr[-500:]
    massimo = 3 * (time.time() - t0)
    print(f'test_registri.py senza guasti: {time.time() - t0:.0f} s; tempo massimo per guasto {massimo:.0f} s', flush=True)
    for nome, (dove, vecchio, nuovo) in GUASTI.items():
        radice, comp = TG.copia(dove, vecchio, nuovo)
        try:
            r = subprocess.run([sys.executable, os.path.join('test', 'test_registri.py')], cwd=comp,
                               capture_output=True, text=True, env=dict(os.environ, SPOSTA_REPO=repo),
                               timeout=massimo)
            preso = r.returncode != 0
            ultima = (r.stderr.strip().splitlines() or [''])[-1][:150]
        except subprocess.TimeoutExpired:
            preso, ultima = True, f'oltre {massimo:.0f} s'
        finally:
            shutil.rmtree(radice)
        if preso and ('KeyError' in ultima or 'NameError' in ultima or 'TypeError' in ultima):
            preso = False                           # preso da un errore di Python, non da una prova: non conta
        print(f'{"preso    " if preso else "NON PRESO"} {nome}: {ultima}', flush=True)
        if not preso:
            persi.append(nome)
    if persi:
        print(f'test_guasti_registri: {len(persi)} guasti non presi: {persi}')
        sys.exit(1)
    print(f'test_guasti_registri: {len(GUASTI)} guasti, tutti presi')


if __name__ == '__main__':
    main()
