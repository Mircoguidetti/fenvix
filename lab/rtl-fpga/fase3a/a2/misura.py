"""A2, passo 4: una compilazione a 8 FPGA del 64 core, oggi o con A2, e i numeri che servono al verdetto
(docs/rtl-fpga/fase3a/a2/PIANO-A2.md, sez. 3 e sez. 4 passo 4). Una compilazione per chiamata, per la memoria.
Il compilatore della fase 2 si usa da fuori, com'è: si avvolge solo dividi_fpga per tenere la divisione compilata.

Le compilazioni (sez. 3):
  - CIRCUITO: oggi (il FNX-IR com'è) o A2 (impacchetta.py sul FNX-IR);
  - DIVISIONE a, ID a0 | a1 | a2: la divisione di oggi (KaHyPar seme 1 sul FNX-IR di oggi, ordine di oggi) fissata.
    a0 = ordine dei registri di oggi; a1 e a2 = registri in ordine mescolato con il seme 1 o 2, e con un nome
    cambiato (suffisso `_r1`/`_r2`): in oggi i contatori, in A2 i registri nuovi. Il cambio non cambia il circuito.
    In A2 un registro nuovo va nella FPGA dei suoi contatori (si ferma se non sono tutti nella stessa); i registri
    `anticipa/<n>` (nomi fatti dagli id) si abbinano per l'ordine delle loro letture, come i revisori del giro 1;
  - DIVISIONE b, ID s1 | s2 | s3: divisione rifatta da KaHyPar con quel seme (oggi s1 = oggi a a0: non si rifà).
  - la divisione di oggi si calcola una volta e si salva (--divisione-oggi FILE): circa 6-7 min.
Uscita (--uscita FILE): righe `chiave valore` con VCPL della macchina con e senza spostamento, VCPL per FPGA, matrice
8 x 8 delle parole (info['coppie']), parole in tutto, dei contatori e dei registri da meno di 16 bit, tempi e memoria.

Uso (con il python che ha KaHyPar, /home/claude/strumenti/venv/bin/python):
  python -I misura.py FNX CIRCUITO K DIVISIONE ID --divisione-oggi FILE.pkl --uscita FILE.txt
"""
import argparse
import collections
import hashlib
import os
import pickle
import random
import resource
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
F2 = os.path.join(QUI, '..', '..', 'fase2')
sys.path[:0] = [QUI, os.path.join(F2, 'compilatore'), os.path.join(F2, 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import fnx  # noqa: E402
import impacchetta as IP  # noqa: E402

F = 8
CONTATORE = 'tl2axi4/count'
ATTESI = {'a': ('a0', 'a1', 'a2'), 'b': ('s1', 's2', 's3')}


class ErroreMisura(Exception):
    pass


def rimescola(g, seme, cambia):
    """Registri in ordine mescolato (seme) e nome cambiato a quelli per cui cambia(nome) è vero (suffisso _r<seme>).
    Gli id restano: il circuito è lo stesso. Ritorna (FNX-IR riletto, {nome nuovo: nome vecchio})."""
    r = random.Random(seme)
    ordine = list(g.regs)
    r.shuffle(ordine)
    g.regs = {i: g.regs[i] for i in ordine}
    rinomina = {}
    for d in g.regs.values():
        if cambia(d['nome']):
            nuovo = f"{d['nome']}_r{seme}"
            rinomina[nuovo] = d['nome']
            d['nome'] = nuovo
    return fnx.leggi_testo(g.testo()), rinomina


def padroni_pacchi(mappa, fpga_nome):
    """mappa: {contatore: (registro nuovo, bit)}; fpga_nome: {nome del registro: FPGA} della divisione di oggi.
    Ritorna {registro nuovo: FPGA}; si ferma se i contatori di un registro nuovo stanno in FPGA diverse."""
    dove = collections.defaultdict(set)
    for c, (p, _j) in mappa.items():
        if c not in fpga_nome:
            raise ErroreMisura(f'{c}: non è nella divisione di oggi')
        dove[p].add(fpga_nome[c])
    for p, fs in dove.items():
        if len(fs) != 1:
            raise ErroreMisura(f'{p}: i suoi contatori stanno in FPGA diverse {sorted(fs)}')
    return {p: fs.pop() for p, fs in dove.items()}


def fissa_per(g, oggi, rinomina, pacchi):
    """{chiave del pozzo: FPGA} per il FNX-IR g (dopo catene e letture anticipate), dalla divisione di oggi.
    oggi: dict con 'blocco_pozzo' e 'anticipa' (le FPGA dei registri anticipa/<n> nell'ordine dei loro n)."""
    bp = oggi['blocco_pozzo']
    ant = sorted((int(d['nome'].split('/')[1]), d['nome']) for d in g.regs.values()
                 if d['nome'].startswith('anticipa/'))
    if len(ant) != len(oggi['anticipa']):
        raise ErroreMisura(f"letture anticipate: {len(ant)} contro {len(oggi['anticipa'])} di oggi")
    m = {('r', nome): b for (_n, nome), b in zip(ant, oggi['anticipa'])}
    chiavi = [('r', d['nome']) for d in g.regs.values()] + [('m', d['nome']) for d in g.mems.values()] + \
             [('o', j) for j in range(len(g.uscite))]
    for t, n in chiavi:
        if (t, n) in m:
            continue
        base = rinomina.get(n, n) if t == 'r' else n
        if t == 'r' and base in pacchi:
            m[(t, n)] = pacchi[base]
        elif (t, base) in bp:
            m[(t, n)] = bp[(t, base)]
        else:
            raise ErroreMisura(f'pozzo {(t, n)} senza FPGA nella divisione di oggi')
    return m


def vcpl_senza(info):
    """VCPL della macchina senza spostamento: per le FPGA in cui lo spostamento è stato tenuto il VCPL di prima
    (sposta.py, vcpl_prima), per le altre il loro VCPL."""
    tenute = {q: s for q, s, ok in info['sposta'] if ok}
    return max(tenute[q]['vcpl_prima'] if q in tenute else v for q, v in enumerate(info['vcpl_fpga']))


def impronta_file(nome):
    return hashlib.sha256(open(nome, 'rb').read()).hexdigest()


def carica(nome_file, sha):
    """una divisione salvata, solo se è fatta sullo stesso file FNX-IR (impronta)."""
    x = pickle.load(open(nome_file, 'rb'))
    if x.get('fnx_sha') != sha:
        raise ErroreMisura(f'{nome_file}: fatta su un altro FNX-IR')
    return x


def salva(nome_file, x):
    pickle.dump(x, open(nome_file + '.nuovo', 'wb'))
    os.replace(nome_file + '.nuovo', nome_file)


def divisione_oggi(f0, nome_file, sha):
    """KaHyPar seme 1 sul FNX-IR di oggi (come compila_fpga senza divisione data), salvata in nome_file."""
    import catene_mux
    import anticipa as ANT
    import dividi_fpga as DF
    if os.path.exists(nome_file):
        return carica(nome_file, sha)
    t = time.time()
    g0, _l = ANT.anticipa(catene_mux.catene_mux(f0)[0])
    d0 = DF.dividi_fpga(g0, F)
    ant = [b for _n, b in sorted((int(n[1].split('/')[1]), b) for n, b in d0.blocco_pozzo.items()
                                 if n[0] == 'r' and n[1].startswith('anticipa/'))]
    oggi = {'blocco_pozzo': dict(d0.blocco_pozzo), 'anticipa': ant,
            'fpga_nome': {g0.regs[i]['nome']: d0.fpga_reg[i] for i in g0.regs},
            'metodo': d0.metodo, 'km1': d0.km1, 'secondi': time.time() - t, 'fnx_sha': sha}
    salva(nome_file, oggi)
    return oggi


def main():
    p = argparse.ArgumentParser()
    p.add_argument('fnx')
    p.add_argument('circuito', choices=['oggi', 'A2'])
    p.add_argument('k', type=int, choices=[80, 96])
    p.add_argument('divisione', choices=['a', 'b'])
    p.add_argument('id')
    p.add_argument('--divisione-oggi', required=True)
    p.add_argument('--uscita', required=True)
    x = p.parse_args()
    if x.id not in ATTESI[x.divisione]:
        sys.exit(f'id {x.id} non va con la divisione {x.divisione}')
    if (x.circuito, x.divisione, x.id) == ('oggi', 'b', 's1'):
        sys.exit('oggi b s1 è oggi a a0: non si rifà')
    import compila_fpga
    import dividi_fpga as DF
    t0 = time.time()
    f0 = fnx.leggi_testo(open(x.fnx).read())
    sha = impronta_file(x.fnx)
    try:
        oggi = divisione_oggi(f0, x.divisione_oggi, sha) if x.divisione == 'a' else None
    except ErroreMisura as e:
        print(f'MISURA SI FERMA: {e}')
        sys.exit(2)
    mappa = {}
    if x.circuito == 'A2':
        f, mappa = IP.impacchetta(f0)
        f = fnx.leggi_testo(f.testo())
    else:
        f = f0
    rinomina = {}
    if x.id in ('a1', 'a2'):
        seme = int(x.id[1])
        if x.circuito == 'oggi':
            f, rinomina = rimescola(f, seme, lambda n: CONTATORE in n)
        else:
            f, rinomina = rimescola(f, seme, lambda n: 'count_pacco_' in n)
    presa = {}
    _dividi = DF.dividi_fpga

    def tieni(g, FF, **kw):                       # tiene l'ultima divisione (quella compilata) e la prima
        d = _dividi(g, FF, **kw)
        presa['d'], presa['g'] = d, g
        presa.setdefault('prima', d)
        return d
    compila_fpga.DF.dividi_fpga = tieni
    if x.divisione == 'a':
        try:
            pacchi = padroni_pacchi(mappa, oggi['fpga_nome']) if mappa else {}
        except ErroreMisura as e:
            print(f'MISURA SI FERMA: {e}')
            sys.exit(2)
        divisione = (lambda g: tieni(g, F, fissa=fissa_per(g, oggi, rinomina, pacchi)))
    else:
        # la divisione di KaHyPar non dipende da k: la prima volta si fa e si salva, l'altro k la riusa (sez. 4)
        seme = int(x.id[1])
        salvata = os.path.join(os.path.dirname(os.path.abspath(x.divisione_oggi)), f'div-{x.circuito}-{x.id}.pkl')

        def divisione(g):
            if os.path.exists(salvata):
                presa['riusata'] = salvata
                s = carica(salvata, sha)
                if s.get('impronta') != DF.impronta(g):          # anche il FNX-IR diviso deve essere lo stesso
                    raise ErroreMisura(f'{salvata}: fatta su un altro FNX-IR diviso (impronta diversa)')
                return tieni(g, F, fissa=s['blocco_pozzo'])
            d = tieni(g, F, seme=seme)
            salva(salvata, {'blocco_pozzo': dict(d.blocco_pozzo), 'fnx_sha': sha, 'impronta': d.impronta})
            return d
    try:
        doc, prog, info = compila_fpga.compila_fpga(f, F, k=x.k, sposta=True, divisione=divisione)
    except ErroreMisura as e:
        print(f'MISURA SI FERMA: {e}')
        sys.exit(2)
    d, g = presa['d'], presa['g']
    # parole: una casella da 16 bit per (registro, parola) e per FPGA che lo legge fuori dal padrone
    par = collections.Counter()
    for i, r in g.regs.items():
        lettori = sum(1 for q in range(F) if q != d.fpga_reg[i] and i in d.letti[q])
        if not lettori:
            continue
        n = lettori * -(-r['larghezza'] // 16)
        par['tutte'] += n
        if CONTATORE in r['nome']:
            par['contatori'] += n
        if r['larghezza'] < 16:
            par['stretti'] += n
    righe = [('circuito', x.circuito), ('k', x.k), ('divisione', x.divisione), ('id', x.id),
             ('metodo', presa['prima'].metodo + (f" (divisione riusata da {os.path.basename(presa['riusata'])})"
                                                  if 'riusata' in presa else '')), ('km1', d.km1), ('vcpl', info['vcpl']), ('vcpl_senza_sposta', vcpl_senza(info)),
             ('vcpl_fpga', ' '.join(map(str, info['vcpl_fpga']))),
             ('spostate', ' '.join(f"{q}:{s['vcpl_prima']}->{'tenuto' if ok else 'no'}" for q, s, ok in info['sposta'])),
             ('parole_scambiate', info['parole_scambiate']), ('parole_conto_mio', par['tutte']),
             ('parole_contatori', par['contatori']), ('parole_stretti', par['stretti']),
             ('registri_nuovi', len({v[0] for v in mappa.values()})),
             ('istruzioni_fpga', ' '.join(str(sum(len_ for (q, _c), len_ in info['istruzioni'].items() if q == p))
                                          for p in range(F))),
             ('secondi', round(time.time() - t0)),
             ('picco_mib', resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024)]
    for o in range(F):
        righe.append((f'coppie_da_{o}', ' '.join(str(info['coppie'].get((o, q), 0)) for q in range(F))))
    if par['tutte'] != info['parole_scambiate']:
        righe.append(('ATTENZIONE', f"conto mio {par['tutte']} diverso da parole_scambiate"))
    open(x.uscita, 'w').write(''.join(f'{a} {b}\n' for a, b in righe))
    print(open(x.uscita).read(), end='')


if __name__ == '__main__':
    main()
