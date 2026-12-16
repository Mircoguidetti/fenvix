"""Prova a mano di due_rocket.due_copie sul caso casi/ko.fir: ogni copia dà, ciclo per ciclo, gli stessi registri e
le stesse uscite della copia sola; nomi con prefisso, ingressi separati, operazioni doppie.
Uso: python3 test_due_copie.py   (serve firtool: source /home/claude/strumenti/ambiente.sh)
"""
import os
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import due_rocket  # noqa: E402
import knockout as KO  # noqa: E402
import test_knockout  # noqa: E402


def main():
    with tempfile.TemporaryDirectory() as d:
        f, _m = test_knockout.prepara(d)
    g = due_rocket.due_copie(f)
    assert len(g.nodi) == 2 * len(f.nodi) and len(g.regs) == 2 * len(f.regs) and len(g.mems) == 2 * len(f.mems)
    assert [n for _i, n, _w in g.ingressi] == ['c0/reset', 'c1/reset']
    a = KO.interprete.Interprete(f, 'generato')
    a1 = KO.interprete.Interprete(f, 'generato')          # riferimento per c1, con il suo reset
    b = KO.interprete.Interprete(g, 'generato')
    ra = {d['nome']: i for i, d in f.regs.items()}
    for k in range(40):
        a.imposta({'reset': KO.reset(k)})
        a1.imposta({'reset': 1 if k < 5 else 0})
        b.imposta({'c0/reset': KO.reset(k), 'c1/reset': 1 if k < 5 else 0})    # c1 con un altro reset
        oa, oa1, ob = a.valuta(), a1.valuta(), b.valuta()
        for n in oa:
            assert ob[f'c0/{n}'] == oa[n], (k, n)
            assert ob[f'c1/{n}'] == oa1[n], (k, 'c1', n)
        for i, d in g.regs.items():
            rif = a if d['nome'].startswith('c0/') else a1
            assert b.R[i] == rif.R[ra[d['nome'][3:]]], (k, d['nome'])
        a.fronte()
        a1.fronte()
        b.fronte()
    c1 = {d['nome'][3:]: b.R[i] for i, d in g.regs.items() if d['nome'].startswith('c1/')}
    c0 = {d['nome'][3:]: b.R[i] for i, d in g.regs.items() if d['nome'].startswith('c0/')}
    assert c0 != c1, 'le due copie non sono separate'
    print('test_due_copie: due copie uguali alla copia sola e separate fra loro')


if __name__ == '__main__':
    main()
