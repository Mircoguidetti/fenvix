"""Prova del controllo `verifica` (calendario_corsia.py): su un calendario vero (PicoRV32, k 16, corsia `gruppo` e
`separati`) il controllo dà zero errori; poi si rompe il calendario in 4 modi e il controllo deve trovare ogni rottura.
Uso: venv/python prova_verifica.py CHIP.fnx   (es. /tmp/multi1/multi.fnx)"""
import sys
import calendario_corsia as CC

fnx = sys.argv[1]
for modo in ('gruppo', 'separati'):
    CC.main([fnx, '1', '16', '/tmp/prova_verifica.json', '--varianti', modo + ':isa'])
    P, R, v = CC.ULTIMO
    assert CC.verifica(P, R, modo, v) == {}, 'calendario vero con errori'
    nodi = P.nodi
    # 1. un nodo prima del suo predecessore + contributo
    z, (s, c) = next((z, sc) for z in nodi for sc in R.succ[z.n] if sc[1] > 1 and sc[0].t == z.t + sc[1])
    s.t -= 1
    e = CC.verifica(P, R, modo, v)
    assert e.get('arco'), e
    s.t += 1
    # 2. troppi nodi nello stesso ciclo dello stesso core normale
    a = next(z for z in nodi if not R.veloce(z.core))
    b = next(z for z in nodi if z.core == a.core and z is not a and z.tipo not in CC.INVII)
    vecchio = b.t
    b.t = a.t
    e = CC.verifica(P, R, modo, v)
    assert e.get('posti'), e
    b.t = vecchio
    # 3. due invii di core diversi sullo stesso collegamento del toro nello stesso ciclo
    import calendario
    inv = [z for z in nodi if z.tipo in CC.INVII and R.toro(z) and z.h > 0]
    def link(z):
        return {(nodo, d): i for i, (nodo, d) in enumerate(calendario._percorso(z.core, z.dest, R.NX, R.NY))}
    trovata = None
    for x in inv[:200]:
        lx = link(x)
        for y in inv:
            if y.core == x.core:
                continue
            comune = set(lx) & set(link(y))
            if comune:
                q = next(iter(comune))
                trovata = (x, y, x.t + lx[q] - link(y)[q])
                break
        if trovata:
            break
    x, y, ty = trovata
    vecchio = y.t
    y.t = ty
    e = CC.verifica(P, R, modo, v)
    assert e.get('collegamenti'), e
    y.t = vecchio
    # 4. VCPL sbagliato
    assert CC.verifica(P, R, modo, v - 1).get('vcpl')
    assert CC.verifica(P, R, modo, v) == {}
    print(f'{modo}: controllo vero 0 errori; 4 rotture trovate tutte')
