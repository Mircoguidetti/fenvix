"""Prova delle prove del compilatore per F FPGA (FRA-FPGA.md §3 prova 4): ogni guasto messo apposta in
`anticipa.py`, `dividi_fpga.py`, `compila_fpga.py`, `calendario.py`, `compila.py` o `catene_mux.py` deve far fallire
`test_anticipa.py`, `test_catene_mux.py` o `test_compila_fpga.py`. Ogni guasto gira in un processo a parte, con una copia della cartella
del compilatore in cui un solo file è cambiato; un guasto che non si applica (testo non trovato) ferma la prova.

Uso (da compilatore/, venv con KaHyPar): /home/claude/strumenti/venv/bin/python test/test_guasti_fpga.py [nome]
Esce con 1 se un guasto passa.
"""
import os
import shutil
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
COMPILATORE = os.path.join(QUI, '..')

GUASTI = {
    # anticipa.py (X1)
    'D con valore iniziale 1': ('anticipa', "mp[i] = g.registro(nome, f.nodi[i][1], 0, True)",
                                "mp[i] = g.registro(nome, f.nodi[i][1], 1, True)"),
    'scritture del bypass in ordine inverso': ('anticipa', "for en, ind, dt in md['scritture']:   ",
                                               "for en, ind, dt in md['scritture'][::-1]:   "),
    'bypass senza il controllo fuori misura': ('anticipa',
                                               "c = g.op('and', 1, [g.op('and', 1, [mp[en], uguale]), dentro])",
                                               "c = g.op('and', 1, [mp[en], uguale])"),
    'costante della profondità troppo stretta': ('anticipa', "wp = max(g.larghezze[a_dopo], prof.bit_length())",
                                                 "wp = g.larghezze[a_dopo]"),
    'registro dell indirizzo al posto del suo next': ('anticipa', "copia[y] = dopo[y]", "copia[y] = mp[y]"),
    'catena di letture non sostituita': ('anticipa', "copia[y] = dopo_d[y]", "copia[y] = mp[y]"),
    'indirizzi tagliati alla larghezza più piccola': (
        'anticipa',
        "            wi = max(g.larghezze[mp[ind]], g.larghezze[a_dopo])\n"
        "            uguale = g.op('eq', 1, [estendi(mp[ind], wi), estendi(a_dopo, wi)])",
        "            wi = min(g.larghezze[mp[ind]], g.larghezze[a_dopo])\n"
        "            t = lambda x: g.op('extract', wi, [x], [0]) if g.larghezze[x] > wi else x\n"
        "            uguale = g.op('eq', 1, [t(mp[ind]), t(a_dopo)])"),
    'lettura con un ingresso nell indirizzo anticipata': ('anticipa', "                buono = False\n",
                                                          "                pass\n"),
    'catena delle letture tagliate non chiusa': ('anticipa', "                pila.append(x)\n", "                pass\n"),
    # compila_fpga.py, X1 voce B
    'letture tagliate scelte al contrario': ('compila_fpga', "for p in range(F) if p != d.fpga_reg[id_d[n]]",
                                             "for p in range(F) if p == d.fpga_reg[id_d[n]]"),
    # dividi_fpga.py (X2)
    'lettura non legata alla sua memoria': ('dividi_fpga', "                padre[max(a, b)] = min(a, b)",
                                            "                pass"),
    'guardia senza iperarchi tolta': ('dividi_fpga', "elif not liste or nv <= F:", "elif nv <= F:"),
    'registri letti non contati': ('dividi_fpga', "                letti.add(x)\n", "                pass\n"),
    # compila_fpga.py (X3, X4)
    'XSEND tolto': ('compila_fpga', "                    esporta[x] = caselle[p][(s['nome'], j)]",
                    "                    pass"),
    'casella sbagliata nella tabella': ('compila_fpga', "scambi[(o, caselle[o][(rn, j)])]",
                                        "scambi[(o, caselle[o][(rn, 0)])]"),
    'copia senza valore iniziale': ('compila_fpga', "                        if valori[j]:", "                        if False:"),
    'ingresso del chip non mandato a chi lo legge': ('compila_fpga', "        if p == 0 or i in d.letti[p]:",
                                                     "        if p == 0:"),
    'ingresso x: del chip accettato': ('compila_fpga', "    if nomi_x:\n", "    if False:\n"),
    'DivisioneFpga data ignorata': ('compila_fpga', "        d = divisione\n", "        d = DF.dividi_fpga(g, F, alfa=alfa)\n"),
    'VCPL della prima FPGA': ('compila_fpga', "'vcpl': max(x['vcpl'] for x in docs)", "'vcpl': docs[0]['vcpl']"),
    'FPGA del padrone sbagliata nello scambio': ('compila_fpga', "                o = padrone[rn]\n",
                                                 "                o = (padrone[rn] + 1) % F\n"),
    # calendario.py e compila.py (xinvio)
    'XSEND prima del valore nuovo': ('calendario', "        serve(next_di[x], o, z)\n", "        pass\n"),
    'XSEND verso la casella 0': ('compila', "slot=z.dest", "slot=0"),
    # catene_mux.py (T6, CATENE-MUX.md prova 3). Il controllo della larghezza in `trova` non ha un guasto: il
    # contratto FNX-IR (fnx.py, `mux`) vuole già il terzo argomento largo come il mux, quindi toglierlo non cambia niente.
    'foglie in ordine inverso': ('catene_mux', "foglie = [(mp[f.nodi[m][2][0]], mp[f.nodi[m][2][1]]) for m in cat]",
                                 "foglie = [(mp[f.nodi[m][2][0]], mp[f.nodi[m][2][1]]) for m in cat][::-1]"),
    'unione con q_B al posto di q_A': ('catene_mux', "g.op('mux', g.larghezze[va], [qa, va, vb])",
                                       "g.op('mux', g.larghezze[va], [qb, vb, va])"),
    'and al posto di or': ('catene_mux', "g.op('or', 1, [qa, qb])", "g.op('and', 1, [qa, qb])"),
    'radice senza r': ('catene_mux', "mp[i] = g.op('mux', w, [q, v, r])", "mp[i] = v"),
    'next dei registri non contati': ('catene_mux', "            usi[d['next']] += 1", "            pass"),
    'uscite non contate': ('catene_mux', "    for _n, x in f.uscite:\n        usi[x] += 1",
                           "    for _n, x in f.uscite:\n        pass"),
    'scritture non contate': ('catene_mux', "            usi[dato] += 1", "            pass"),
    'uso unico contato per nodo lettore': ('catene_mux', "        for a in args:\n            usi[a] += 1",
                                           "        for a in set(args):\n            usi[a] += 1"),
    'FNX-IR ricostruito anche senza catene': ('catene_mux', "    if not catene:\n        return f, info",
                                              "    if False:\n        return f, info"),
    'F > 1: catene contate ma non applicate': ('compila_fpga', "        f, info_catene = catene_mux.catene_mux(f)",
                                                "        _g, info_catene = catene_mux.catene_mux(f)"),
    'prepara senza catene': ('compila_fpga', "    if catene:\n        f, _i = catene_mux.catene_mux(f)\n    W = legalizza",
                             "    if False:\n        f, _i = catene_mux.catene_mux(f)\n    W = legalizza"),
    'controllo dell impronta tolto': ('compila_fpga', "if divisione is not None and d.impronta != DF.impronta(g):",
                                      "if False:"),
}

PROVA = r'''
import os, sys
copia, test = sys.argv[1], sys.argv[2]
sys.path[:0] = [copia, os.path.join(test, '..', '..', 'motore'), os.path.join(test, '..', '..', '..', 'fase1', 'fnxir'), test]
import anticipa, dividi_fpga, calendario, compila, compila_fpga, catene_mux   # dalla copia guasta, prima delle prove
assert compila_fpga.__file__.startswith(copia) and calendario.__file__.startswith(copia)
assert catene_mux.__file__.startswith(copia)
import test_anticipa as TA, test_compila_fpga as TP, test_catene_mux as TCM
diversi = TA.casuali(300)[0]
if diversi:
    sys.exit(f'test_anticipa: {len(diversi)} circuiti diversi, primo {diversi[0]}')
err = TCM.prove_fisse()
if err:
    sys.exit(f'test_catene_mux: {err[0]}')
diversi, _t, _m, conte = TCM.casuali(200)
if diversi or conte:
    sys.exit(f'test_catene_mux: diversi {diversi[:1]}, conte {conte[:1]}')
TP.stesso_programma(TA.circuito(__import__('random').Random(3)))
TP.divisione_sbagliata()
TP.con_catene(30)
TP.prepara_con_catene()
TP.casuali(150)
TP.senza_iperarchi()
TP.rami_della_chiamata()
'''


def prova(nome):
    file, vecchio, nuovo = GUASTI[nome] if nome else ('compila', '', '')
    with tempfile.TemporaryDirectory() as d:
        copia = os.path.join(d, 'compilatore')
        shutil.copytree(COMPILATORE, copia, ignore=shutil.ignore_patterns('__pycache__', 'test'))
        p = os.path.join(copia, file + '.py')
        s = open(p).read()
        if nome and s.count(vecchio) != 1:
            raise SystemExit(f'{nome}: il guasto non si applica ({s.count(vecchio)} volte)')
        open(p, 'w').write(s.replace(vecchio, nuovo))
        r = subprocess.run([sys.executable, '-c', PROVA, copia, QUI], capture_output=True, text=True)
        return r.returncode != 0, (r.stderr.strip().splitlines() or ['?'])[-1][:120]


def main():
    nomi = sys.argv[1:] or list(GUASTI)
    fallita, motivo = prova(None)              # senza guasti le prove devono passare, se no ogni guasto sembra preso
    if fallita:
        raise SystemExit(f'le prove falliscono anche senza guasti: {motivo}')
    passati = []
    for n in nomi:
        preso, motivo = prova(n)
        print(f'{"preso    " if preso else "NON PRESO"} {n}: {motivo if preso else ""}', flush=True)
        if not preso:
            passati.append(n)
    print(f'test_guasti_fpga: {len(nomi)} guasti, {len(nomi) - len(passati)} presi; non presi: {passati}')
    return 1 if passati else 0


if __name__ == '__main__':
    sys.exit(main())
