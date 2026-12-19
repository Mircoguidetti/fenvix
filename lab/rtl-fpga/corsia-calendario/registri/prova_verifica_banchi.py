"""Prova dei guasti di `calendario_vincolato.verifica_banchi`: sul calendario vincolato vero di PicoRV32 k 16 (piano B 1,
10 giri) la verifica dà zero errori; poi quattro rotture fatte apposta nell'assegnazione (posto cambiato a uno
scrittore, due arrivi nella stessa porta, un valore spostato nel banco di un altro letto nello stesso ciclo e campo,
tetto dei banchi abbassato) devono essere trovate tutte. Uso: python prova_verifica_banchi.py"""
import collections
import copy
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
sys.path.insert(0, QUI)
import calendario_corsia as CC  # noqa: E402
import calendario_vincolato as CV  # noqa: E402

ESITI = []


def prove(P, R):
    A0 = copy.deepcopy(CV.ULTIMO[id(P)])
    err, _r, _m = CV.verifica_banchi(P, R)
    ESITI.append(('calendario vero', err, not err))
    nodi = P.nodi
    corsia = R.base
    # 1. uno scrittore con il posto cambiato (il banco del suo valore resta quello vecchio)
    A = copy.deepcopy(A0)
    z = next(z for z in nodi if z.core == corsia and z.tipo == 'op' and z.scrive is not None)
    A['posto'][z.n] = (A['posto'][z.n] + 1) % CV.OPZ.posti
    CV.ULTIMO[id(P)] = A
    err, _r, _m = CV.verifica_banchi(P, R)
    ESITI.append(('posto cambiato', err, bool(err.get('scrittore fuori dal suo banco') or err.get('posto doppio'))))
    # 2. due arrivi dello stesso ciclo nella stessa porta
    A = copy.deepcopy(A0)
    per = collections.defaultdict(list)
    for y in nodi:
        if y.tipo == 'invio' and y.dest == corsia:
            per[y.t + R.pipe(y.core) + y.h].append(y)
    a, b = next(v for v in per.values() if len(v) >= 2)[:2]
    A['porta'][b.n] = A['porta'][a.n]
    A['banco'][(corsia, b.x)] = A['porta'][a.n]
    CV.ULTIMO[id(P)] = A
    err, _r, _m = CV.verifica_banchi(P, R)
    ESITI.append(('due arrivi nella stessa porta', err, bool(err.get('porta doppia'))))
    # 3. due valori letti nello stesso ciclo e campo da nodi diversi, messi nello stesso banco
    A = copy.deepcopy(A0)
    per = collections.defaultdict(list)
    for y in nodi:
        if y.core == corsia:
            for f, x in CV.letture(y):
                per[(y.t, f)].append((y.n, x))
    for (_t, _f), v in per.items():
        xs = sorted({x for _n, x in v}, key=str)
        nn = {n for n, _x in v}
        if len(xs) >= 2 and len(nn) >= 2:
            break
    x1, x2 = xs[:2]
    A['banco'][(corsia, x2)] = A['banco'][(corsia, x1)]
    CV.ULTIMO[id(P)] = A
    err, _r, _m = CV.verifica_banchi(P, R)
    ESITI.append(('due letture nello stesso banco e campo', err, bool(err.get('letture oltre il vincolo'))))
    # 4. tetto dei banchi abbassato
    CV.ULTIMO[id(P)] = A0
    prof = CV.OPZ.prof
    CV.OPZ.prof = 5
    err, _r, _m = CV.verifica_banchi(P, R)
    CV.OPZ.prof = prof
    ESITI.append(('tetto a 5 registri', err, bool(err.get('banco oltre il tetto'))))
    CV.ULTIMO[id(P)] = A0


def main():
    orig = CC.migliora

    def migliora(P, R, modo, giri):
        r = orig(P, R, modo, giri)
        if any(R.veloce(z.core) for z in P.nodi):
            prove(P, R)
        return r
    CC.migliora = migliora
    CC.calendario_lista = CV.calendario_vincolato
    CC.main(['/tmp/multi1/multi.fnx', '1', '16', '/tmp/prova-verifica-banchi.json', '--migliora', '10'])
    male = 0
    for nome, err, ok in ESITI:
        print(f'{nome}: {"ok" if ok else "NON TROVATO"} {err}')
        male += not ok
    assert len(ESITI) == 5
    sys.exit(1 if male else 0)


if __name__ == '__main__':
    main()
