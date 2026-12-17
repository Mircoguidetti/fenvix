"""Prove di T10 parte B (DEBUG-B.md §2-3). Ogni guasto deve fermare la prova, ogni corsa senza guasto deve passare.
PicoRV32: corse con K = 4.096, K = 1.024 e s = N - W (N = 12.288); prove 1, 2, 4, 5, 6; prova 3 su tutti i registri
diversi da 0 a s = 10.240. Rocket piccolo (--rocket): K = 4.096, K = 1.024, s = 8.242 e prova 3 sugli `interno`
diversi da 0 a s = 8.242. Uso: python3 test_debug_b.py [--rocket] (cartelle di lavoro in /tmp/test_debug_b)."""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
import debug_b as B  # noqa: E402

LAVORO = '/tmp/test_debug_b'
W = 1024


def controlla(nome, errori, deve_fermarsi, righe=None):
    ok = bool(errori) == deve_fermarsi
    print(f'{"OK " if ok else "NO "} {nome}: {"fermata" if errori else "passata"}'
          + (f' ({errori[0][:160]})' if errori else ''))
    if righe and not deve_fermarsi:
        for r in righe:
            if r.startswith(('B1', 'B2', 'pico', 'piccolo')):
                print('   ' + r)                # riga intera: la lista dei fili mai stretti serve tutta (§2)
    return ok


def corsa(chip, lav, n, k, s=None, guasto=None, ctx=None):
    try:
        righe, err, ctx, foto = B.prova(chip, lav, n, W, k, s, guasto, ctx)
    except B.ErroreDebug as e:              # i guasti di B1 fermano la corsa prima del confronto
        return [f'{e}'], [str(e)], ctx, None
    return righe, err, ctx, foto


def salta_tutti(chip, lav, ctx, n, s, solo_interni=False):
    """Prova 3: per ogni voce diversa da 0 della fotografia (registri; con solo_interni i soli `interno`), il
    rigioco B2 senza quella voce deve fermarsi. Rifà solo B2 (la fotografia e le tracce sono le stesse)."""
    pronto = ctx['pronto']
    s_, foto, ingressi, _u, _f, _a = B.corsa_b1(pronto, ctx['programma'], n, W, 10 ** 9, s)
    tr = ctx[('tracce', s, n)]
    tutti = B.nomi_vcd(tr[0])
    interni = B.nomi_interno(pronto, tutti)
    sig = B.A.segnali(pronto)
    fnx_di = {x[0]: x[2] for x in sig}
    fnx_di.update({nv: nf for nf, nv in interni.items()})
    a0 = B.A.leggi_vcd(tr[0], set(tutti), s, n - s)
    a1 = B.A.leggi_vcd(tr[1], set(B.nomi_vcd(tr[1])), s, n - s)
    voci = []
    for d in pronto['fnx'].regs.values():
        if solo_interni and not d['interno']:
            continue
        if foto['registri'][d['nome']]:
            voci.append(interni[d['nome']] if d['interno'] else pronto['mappa'].regs[d['nome']])
    zeri = sum(1 for d in pronto['fnx'].regs.values() if (d['interno'] or not solo_interni)
               and not foto['registri'][d['nome']])
    presi = []
    for v in voci:
        rig = B.rigioca_verilator(pronto, ctx['binario'], lav, foto, ingressi, s, n, tutti, ('salta', v), 'salta')
        r = B.A.leggi_vcd(rig, set(B.nomi_vcd(rig)), s, n - s)
        _num, err = B.confronta_tutti(r, a0, a1, fnx_di, pronto['permessi'])
        presi.append(bool(err))
        if not err:
            print(f'   NON preso: {v}')
    ok = all(presi) and len(presi) > 0
    print(f'{"OK " if ok else "NO "} prova 3 ({"interno" if solo_interni else "registri"}, s = {s}): '
          f'{sum(presi)} presi su {len(presi)} voci diverse da 0; {zeri} voci a 0 (non visibili: il modello nuovo '
          f'parte da 0)')
    return ok


def pico():
    lav = os.path.join(LAVORO, 'pico')
    os.makedirs(lav, exist_ok=True)
    esiti = []
    r, err, ctx, _f = corsa('pico', lav, 12000, 4096)
    esiti.append(controlla('PicoRV32 K 4.096 senza guasto', err, False, r))
    r, err, ctx, _f = corsa('pico', lav, 12000, 1024, ctx=ctx)
    esiti.append(controlla('PicoRV32 K 1.024 senza guasto', err, False, r))
    r, err, ctx, _f = corsa('pico', lav, 3000, 4096, s=0, ctx=ctx)
    esiti.append(controlla('PicoRV32 fotografia del ciclo 0 (--s 0)', err, False, r))
    for g in (('fotografia',), ('anello',), ('rovescia', 'cpuregs'), ('sposta',), ('scelta',)):
        nome_mem = [d['nome'] for d in ctx['pronto']['fnx'].mems.values()]
        if g[0] == 'rovescia':
            g = ('rovescia', next(x for x in nome_mem if x.endswith('cpuregs')))
        _r, err, ctx, _f = corsa('pico', lav, 12000, 1024, guasto=g, ctx=ctx)
        esiti.append(controlla(f'guasto {g}', err, True))
    esiti.append(salta_tutti('pico', lav, ctx, 12000, 10240))
    r, err, ctx, _f = corsa('pico', lav, 12288, 1024, ctx=ctx)
    esiti.append(controlla('PicoRV32 s = N - W (N 12.288, K 1.024)', err, False, r))
    return esiti


def rocket():
    lav = os.path.join(LAVORO, 'piccolo')
    os.makedirs(lav, exist_ok=True)
    esiti = []
    r, err, ctx, _f = corsa('piccolo', lav, 10000, 4096)
    esiti.append(controlla('Rocket piccolo K 4.096 senza guasto', err, False, r))
    r, err, ctx, _f = corsa('piccolo', lav, 10000, 1024, ctx=ctx)
    esiti.append(controlla('Rocket piccolo K 1.024 senza guasto', err, False, r))
    r, err, ctx, _f = corsa('piccolo', lav, 10000, 10 ** 9, s=8242, ctx=ctx)
    esiti.append(controlla('Rocket piccolo s = 8.242 senza guasto', err, False, r))
    esiti.append(salta_tutti('piccolo', lav, ctx, 10000, 8242, solo_interni=True))
    return esiti


if __name__ == '__main__':
    esiti = rocket() if '--rocket' in sys.argv else pico()
    print('TUTTE PASSATE' if all(esiti) else 'QUALCUNA FALLITA')
    sys.exit(0 if all(esiti) else 1)
