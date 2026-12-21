"""Prova scritta a mano di ko_fine.py (PIANO-KO-FINE.md, casi dei revisori del piano).

Chip piccolo, S' = {'s'}, W = {'w'}, cima con l'uscita z:
- x (fuori): registro rx che conta; somma = rx + rx, letta solo da s (esempio dei giri 3-5: deve restare nel chip
  come ingresso per l'host, 8 bit); un registro morto (nessuno lo legge: F2 lo toglie dall'intero e dalle varianti).
- s (S'): registro rs, next = somma & 0, quindi sempre 0; porta rs a costante 0.
- w (W): memoria mw mai scritta, r = memr(mw, rx[1:0]) (mai a costante), q = r + 0 messa a costante 0: la memr r
  va all'host al posto della memoria (8 bit).
- z = rs | q.
Attesi: ingressi per l'host {somma, r} con F1 (la memoria è radice), {somma, rx} con F2 (la memoria non la legge
più nessuno e passa all'host intera, come le memorie di S'), 16 bit; confronto uguale da K = 21 a 40 con F1 e F2; intero F2 senza il
registro morto; errore se la regione non contiene w; nessun errore con il controllo del cono (B1).
Lascia-uno-fuori: un valore che cambia solo in C3 è rotto lasciando fuori C3 e in nessun altro caso.
Uso: /home/claude/strumenti/venv/bin/python -I test_ko_fine.py
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import ko_fine as KF  # noqa: E402
import knockout as KO  # noqa: E402


def chip():
    f = KO.fnx.Fnx()
    f.nome, f.clock = 'prova', 'clock'
    nodi, registri, memorie = {}, {}, {}
    rst = f.ingresso('reset', 1)
    rx = f.registro('x/rx', 8, 0)
    registri['x/rx'] = 'x'
    morto = f.registro('x/morto', 8, 0)
    registri['x/morto'] = 'x'
    rs = f.registro('s/rs', 8, 0)
    registri['s/rs'] = 's'
    mw = f.memoria('w/mw', 8, 4, 'mw')
    memorie['w/mw'] = 'w'

    def op(ist, *a, **k):
        i = f.op(*a, **k)
        nodi[str(i)] = ist
        return i
    uno = op('x', 'const', 8, [], [1])
    inc = op('x', 'add', 8, [rx, uno])
    somma = op('x', 'add', 8, [rx, rx])
    inc_m = op('x', 'add', 8, [morto, uno])
    zero_s = op('s', 'const', 8, [], [0])
    rs_n = op('s', 'and', 8, [somma, zero_s])
    ind = op('w', 'extract', 2, [rx], [0])
    r = op('w', 'memr', 8, [mw, ind])
    zero_w = op('w', 'const', 8, [], [0])
    q = op('w', 'add', 8, [r, zero_w])
    en0 = op('w', 'const', 1, [], [0])
    z = op('', 'or', 8, [rs, q])
    f.prossimo(rx, inc)
    f.prossimo(morto, inc_m)
    f.prossimo(rs, rs_n)
    f.scrivi(mw, en0, ind, zero_w)
    f.uscita('z', z)
    _ = rst
    m = {'nodi': nodi, 'registri': registri, 'memorie': memorie, 'porte': {}, 'porte_senza_valore': {}}
    return f, m, {'somma': somma, 'r': r, 'q': q, 'rs': rs, 'morto': morto, 'rx': rx}


def main():
    f, m, v = chip()
    b = {'S1': {'s'}}
    cost = {v['rs']: 0, v['q']: 0}
    ingr1, bit1 = KO.ingressi_di(f, m, {'s'})
    assert ingr1 == {v['somma']} and bit1 == 8, (ingr1, bit1)
    for pul in ('F1', 'F2'):
        g, spec, conti = KF.costruisci_variante(f, m, b, pul, dict(cost), ingr1, {'s', 'w'})
        assert conti['ingressi_host'] == 2 and conti['ingressi_host_bit_per_ciclo'] == 16, (pul, conti)
        atteso = {v['somma'], v['r']} if pul == 'F1' else {v['somma'], v['rx']}
        assert set(spec['radici']) == atteso, (pul, spec)
        ops = [d[0] for d in g.nodi.values()]
        # F1: la memoria è radice, la memr resta nel chip e va all'host; F2: nessuno legge più la memoria, che passa
        # all'host intera come le memorie di S' (l'host riceve rx, da cui nascono indirizzo e scritture)
        assert ('memr' in ops) == (pul == 'F1') and (len(g.mems) == 1) == (pul == 'F1'), (pul, ops)
        nomi = {d['nome'] for d in g.regs.values()}
        assert ('x/morto' in nomi) == (pul == 'F1'), (pul, nomi)
        primo, cosa = KO.confronta(f, g, 40, 21)
        assert primo is None, (pul, primo, cosa)
        g2 = KF.da_spec(f, m, spec)
        assert g2.testo() == g.testo(), pul                    # la variante si rifà dallo spec (passo 4)
    g, spec, conti = KF.costruisci_variante(f, m, b, 'F2', {}, (), set())
    assert conti['tolti'] == 0 and 'x/morto' not in {d['nome'] for d in g.regs.values()}, conti
    assert KO.confronta(f, g, 40, 0)[0] is None
    print('regola degli ingressi: somma e memr restano nel chip e vanno all\'host (16 bit); F2 toglie il registro morto')
    try:
        KF.costruisci_variante(f, m, b, 'F1', dict(cost), ingr1, {'s'})
    except KF.ErroreKoFine as e:
        print('guasto preso:', e)
    else:
        raise AssertionError('logica tolta fuori dalla regione accettata')
    KF.costruisci_variante(f, m, b, 'F1', dict(cost), ingr1, {'s'}, KF.cono(f, {v['q']: 0}))
    print('B1: logica tolta nel cono delle costanti accettata')
    # costante sbagliata: il confronto la vede
    g, _s, _c = KF.costruisci_variante(f, m, b, 'F1', {v['rs']: 0, v['q']: 1}, ingr1, {'s', 'w'})
    assert KO.confronta(f, g, 40, 21)[0] == 21
    print('guasto preso: costante sbagliata -> diverso al ciclo 21')
    # lascia-uno-fuori e costanti: n1 cambia solo in C3, n2 ha un altro valore solo in C8
    ff = KO.fnx.Fnx()
    ff.ingresso('reset', 1)
    a = ff.op('const', 8, [], [0])
    n1 = ff.op('add', 8, [a, a])
    n2 = ff.op('add', 8, [n1, a])
    mm = {'nodi': {str(a): 'w', str(n1): 'w', str(n2): 'w'}, 'registri': {}, 'memorie': {}}
    tracce = {c: {str(n1): [0, 5], str(n2): [0, 7]} for c in KF.CARICHI}
    tracce['C3'][str(n1)] = [1, 5]
    tracce['C8'][str(n2)] = [0, 9]
    assert KF.costanti_da(tracce, KF.ALLENAMENTO, [n1, n2]) == {n2: 7}
    loo = KF.lascia_uno_fuori(ff, mm, tracce, [n1, n2])
    rotti = {L for L, x in loo.items() if x['rotte']}
    assert rotti == {'C3', 'C8'}, rotti
    assert loo['C3']['per_istanza']['w']['quante'] == 1
    print('lascia-uno-fuori: rotture solo lasciando fuori C3 (valore 1) e C8 (valore 2)')
    print('test_ko_fine: tutto passato')


if __name__ == '__main__':
    main()
