"""`corsia.cpp` contro i programmi Python usati da fuori: stesso grafo, stesso ciclo per ogni nodo, stesso posto, porta e banco.
Per ogni calendario finale di `corsia_lr10.py --disegno` si dà a `corsia.cpp` lo stesso insieme di istruzioni nella corsia e gli stessi giri.
Uso: venv-o8/python -I prove.py CORSIA PEZZI CARTELLA_BIN DISEGNO.pkl:GIRI ...    (risultati Python in risultati/python/)"""
import array
import json
import os
import pickle
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import ricontrolla as R  # noqa: E402


def corri(corsia, f, uscita, *opz):
    return json.loads(subprocess.run([corsia, f, uscita, *map(str, opz)], check=True, capture_output=True, text=True).stdout)


def main():
    corsia, pezzi, bins = sys.argv[1:4]
    male = False
    for x in sys.argv[4:]:
        f, giri = x.rsplit(':', 1)
        nome = os.path.basename(f)[:-4]
        with open(os.path.join(QUI, 'risultati', 'python', nome + '.json')) as h:
            py = json.load(h)
        b = os.path.join(bins, nome)
        s = corri(corsia, b + '.bin', b + '-senza.cal', '--giri', 10)
        ok = (s['giri'][0], s['vcpl']) == (py['vcpl_oggi'], py['vcpl_oggi_migliorato'])
        print(f"{nome} senza corsia: {s['giri'][0]} e {s['vcpl']}, Python {py['vcpl_oggi']} e {py['vcpl_oggi_migliorato']}: {'uguali' if ok else 'DIVERSI'}")
        W, esporta = R.lr10.programma(pezzi, nome[1])
        W = R.lut.fondi(W)[0]
        with open(f, 'rb') as h:
            d = pickle.load(h)
        base = d['NX'] * d['NY']
        ks = {k: i for i, k in enumerate(k for k, z in enumerate(W.istr) if z['nome'] != 'SET')}
        with open(b + '.parti', 'wb') as h:
            array.array('i', sorted(ks[z[3]] for z in d['nodi'] if z[0] == 'op' and z[1] == base)).tofile(h)
        s = corri(corsia, b + '.bin', b + '.cal', '--giri', giri, '--parti', b + '.parti')
        c = R.leggi_cal(b + '.cal', W, esporta)
        uguali = {v: d[v] == c[v] for v in ('nodi', 'posto', 'porta', 'banco', 'mem_core', 'vcpl')}
        print(f"{nome} con la corsia: {s['vcpl']}, Python {d['vcpl']}, limite {s['limite']} e {py['limite']}; {len(d['nodi'])} nodi: "
              f"{'uguali' if all(uguali.values()) else uguali}")
        male |= not ok or not all(uguali.values()) or s['limite'] != py['limite']
    if male:
        raise SystemExit('diversi')


if __name__ == '__main__':
    main()
