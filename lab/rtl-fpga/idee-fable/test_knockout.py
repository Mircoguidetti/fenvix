"""Prova scritta a mano del knock-out (PIANO-TEST3.md, T5-bis), caso casi/ko.fir.

Top con due istanze: f (Fermo) ha un contatore c che cresce di 0 o 1 a ciclo, una memoria che lo copia, e l'uscita
o = (c >= 200 o memoria >= 200), che in 40
cicli resta 0, più una porta p che passa l'ingresso reset (nato fuori); v (Vivo) ha un registro che cambia e
l'uscita o = registro. Attesi con N = 40:
- con K = 4 nessuna SPENTA: il reset scende al ciclo 20, dentro [K, N], quindi f|p cambia;
- con K = 20 SPENTA solo f, v no (il cambio da 19 a 20 è fuori dalla finestra); K > N è un errore.
- porte a costante: solo f|o (nata dentro f); f|p passa reset (nato fuori) e non si tocca.
- knock-out: il registro f/c, la memoria f/m e le loro operazioni spariscono (nessuno li legge), l'uscita z diventa la costante 0.
- ingressi di f per l'host: il registro s della cima, 8 bit per ciclo.
- confronto con l'originale da K a N: uguale. Guasto: costante sbagliata (1) -> diverso al ciclo K, sull'uscita.
Uso: python3 test_knockout.py   (serve firtool: source /home/claude/strumenti/ambiente.sh)
"""
import json
import os
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, '..', 'fase2', 'compilatore'))
import knockout as KO  # noqa: E402
import costo  # noqa: E402


def prepara(d):
    out, ist = os.path.join(d, 'ko.fnx'), os.path.join(d, 'ko.ist.json')
    subprocess.run([sys.executable, '-I', os.path.join(QUI, '..', 'fase1', 'fnxir', 'converti.py'), 'firrtl',
                    os.path.join(QUI, 'casi', 'ko.fir'), '-o', out, '--mappa-istanze', ist],
                   check=True, capture_output=True)
    return KO.fnx.leggi_testo(open(out).read()), json.load(open(ist))


def main():
    with tempfile.TemporaryDirectory() as d:
        f, m = prepara(d)
    N = 40
    tr = KO.traccia(f, m, N, 4)
    alte, _t, _s = KO.spente(m, tr)
    assert alte == set(), alte                       # con K = 4 il reset cade dentro [K, N]: f|p cambia
    K = 20
    tr = KO.traccia(f, m, N, K)
    alte, tutte, senza = KO.spente(m, tr)
    assert alte == {'f'} and tutte == {'f'} and senza == set(), (alte, tutte)
    costanti, fuori = KO.costanti_di(f, m, alte, tr)
    assert costanti == {m['porte']['f|o']: 0} and fuori == 1, (costanti, fuori)
    g0, n0 = KO.knockout(f, m, set(), {})
    g, n1 = KO.knockout(f, m, alte, costanti)
    nomi = {d['nome'] for d in g.regs.values()}
    assert nomi == {'v/r', 's'}, nomi
    assert n0['registri'] == 3 and n1['registri'] == 2, (n0, n1)
    assert n0['memorie'] == 1 and n1['memorie'] == 0 and not g.mems, (n0, n1)
    assert n0['operazioni'] == len(f.nodi), n0
    c = costo.costi(f)
    attr = KO.costo_attribuito(f, m, alte, c)
    c0, c1 = costo.costi(g0)['totale'], costo.costi(g)['totale']
    assert c0 == c['totale'] and c0 - c1 > 0 and attr > 0, (c0, c1, attr)
    primo, cosa = KO.confronta(f, g, N, K)
    assert primo is None, (primo, cosa)
    print(f'caso a mano: f SPENTA, f|o a costante, f|p non toccata; costo {c0} -> {c1} (attribuito a f: {attr}); '
          f'knock-out uguale all\'originale da {K} a {N}')
    ingr, bit = KO.ingressi_di(f, m, alte)
    s = [i for i, d in f.regs.items() if d['nome'] == 's'][0]
    assert ingr == {s} and bit == 8, (ingr, bit)          # f legge il registro s della cima (8 bit)
    gc, _n = KO.knockout(f, m, alte, costanti, ingr)
    assert [n for n, _v in gc.uscite][-1] == '__ingresso_host0' and KO.confronta(f, gc, N, K)[0] is None
    print('variante con gli ingressi per l\'host: s resta e va in uscita (8 bit per ciclo)')
    gg, _n = KO.knockout(f, m, alte, {m['porte']['f|o']: 1})
    primo, cosa = KO.confronta(f, gg, N, K)
    assert primo == K and cosa == 'uscite', (primo, cosa)
    print(f'guasto preso: costante sbagliata -> diverso al ciclo {primo} ({cosa})')
    try:
        KO.traccia(f, m, 40, 41)
    except KO.ErroreKnockout as e:
        print('guasto preso:', e)
    else:
        raise AssertionError('K > N accettato')
    try:
        KO.costanti_di(f, m, {'v'}, tr)
    except KO.ErroreKnockout as e:
        print('guasto preso:', e)
    else:
        raise AssertionError('istanza non spenta accettata')
    print('test_knockout: tutto passato')


if __name__ == '__main__':
    main()
