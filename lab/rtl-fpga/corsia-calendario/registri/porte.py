"""Passo 1 del piano (`docs/rtl-fpga/corsia-calendario/registri/PIANO.md`): porte di lettura e scrittura della corsia a
gruppo misurate sui calendari veri, e registri con i banchi per chi scrive (16 banchi da 256: 8 dei posti, 8 degli
arrivi). Usa `calendario_corsia.py` da fuori, senza modificarlo: rifà la corsa con le stesse opzioni di `rifai.sh`
(solo la variante gruppo:isa), prende il calendario finale (piano B 2 se c'è `--affina`, altrimenti piano B 1) e lo
misura. Si ferma se il VCPL rifatto non è quello del `.json` della corsa.

Regole per nodo (campi fisici dalla codifica di `compila.py`):
- letture: `op` nei suoi campi registro (a, b, c, d, nell'ordine di `isa.csv`); `scrivi` = `OR x, n, n` legge n in a
  e in b; `invio`, `copia` (`SEND`) e `xinvio` (`XSEND`) leggono in a;
- scritture: `op` con `rd` e `scrivi` nel banco del loro posto (dal ciclo di emissione, ISA §2.5); arrivi di `invio` e
  `copia` nel banco della loro porta d'arrivo (dal ciclo del `SEND`); costanti e ingressi (host) in un banco dei posti;
- valori fissi per tutto il Vcycle: stato (padrone: banco dello `scrivi`; copia: banco della porta della `copia`),
  costanti, ingressi, uscite (come `calendario._alloca`).

Assegnazione (golosa, il calendario non cambia): i banchi dei valori fissi si scelgono prima (il più vuoto); poi ciclo
per ciclo i nodi che scrivono vanno nel posto il cui banco ha meno registri vivi (lo `scrivi` nel posto già scelto);
gli arrivi nella porta libera più vuota (la `copia` nella sua). Un posto o una porta già presi nel ciclo da un nodo
fissato sono un "conflitto" contato (lo risolve il calendario vincolato del passo 4).

Uso: python porte.py NOME [--fpga i,j]   (NOME come in rifai.sh; scrive risultati/porte-NOME.json)
"""
import argparse
import collections
import heapq
import json
import os
import shlex
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
CC_DIR = os.path.join(QUI, '..')
sys.path.insert(0, CC_DIR)
import calendario_corsia as CC  # noqa: E402
import calendario  # noqa: E402
from legalizza import CAMPI_REG  # noqa: E402

INF = float('inf')
POSTI, PORTE, PROF = 8, 8, 256          # banchi 0-7: arrivi (indirizzi 0-2.047), 8-15: posti (2.048-4.095)


def corse():
    """legge rifai.sh: nome -> (chip, F, k, Lf, salto, nf, opzioni)"""
    testo = open(os.path.join(CC_DIR, 'rifai.sh')).read()
    var = {}
    for riga in testo.splitlines():
        if '="--' in riga and riga.split('=')[0].isupper():
            nome, val = riga.split('=', 1)
            var[nome] = shlex.split(val.split('#')[0].strip())[0]
    out = {}
    dentro = False
    for riga in testo.splitlines():
        if riga.startswith('cat <<L'):
            dentro = True
            continue
        if riga == 'L':
            dentro = False
        if dentro and riga.strip():
            p = riga.split()
            opz = []
            for x in p[7:]:
                opz += var[x[1:]].split() if x.startswith('$') else [x]
            out[p[0]] = (p[1], p[2], p[3], p[4], p[5], p[6], opz)
    return out


def scansione(vite, fissi):
    """registri come `calendario._alloca`: fissi per primi, poi scansione lineare sui tempi (un registro si riusa quando
    l'ultima lettura del valore vecchio è <= all'emissione di chi scrive il nuovo). Rende {valore: registro}, numero."""
    reg = {}
    for x in fissi:
        reg[x] = len(reg)
    prossimo = len(reg)
    liberi, occupati = [], []
    for inizio, fine, x in sorted(vite, key=lambda v: (v[0], v[2])):
        while occupati and occupati[0][0] <= inizio:
            heapq.heappush(liberi, heapq.heappop(occupati)[1])
        if liberi:
            r = heapq.heappop(liberi)
        else:
            r, prossimo = prossimo, prossimo + 1
        reg[x] = r
        heapq.heappush(occupati, (fine, r))
    return reg, (max(reg.values()) + 1 if reg else 0)


def analizza(P, R, W, vcpl):
    """tutte le misure del passo 1 su un calendario finale della corsia a gruppo (z.t già scritti)."""
    nodi, I, Lf = P.nodi, W.istr, R.Lf
    corsia = R.base
    assert all(not R.veloce(z.core) or z.core == corsia for z in nodi), 'non è la forma a gruppo'
    nl = [z for z in nodi if z.core == corsia]
    arr = [z for z in nodi if z.tipo in CC.INVII and z.dest == corsia]          # arrivi nella corsia
    uscite = {x for _n, _w, xs in W.uscite for x in xs}

    def campi(z):                                    # [(campo, valore letto)]
        if z.tipo == 'op':
            d = I[z.k]
            fs = [f for f in CAMPI_REG if f in d]
            assert [d[f] for f in fs] == list(z.legge), (fs, z.legge)
            return list(zip(fs, z.legge))
        if z.tipo == 'scrivi':
            return [('a', z.legge[0]), ('b', z.legge[0])]
        return [('a', z.legge[0])]                   # invio, copia, xinvio
    letture = {z.n: campi(z) for z in nl}
    fine = collections.defaultdict(lambda: -1)
    for z in nl:
        for _f, x in letture[z.n]:
            fine[x] = max(fine[x], z.t)
    # --- valori e chi li scrive
    stato_p = {x for x, o in P.padrone.items() if o == corsia}
    stato_c = {x for x, cs in P.copie.items() if corsia in cs}
    host = sorted(P.cost.get(corsia, {})) + sorted(P.ingr.get(corsia, ()))
    scrivi = {z.scrive: z for z in nl if z.tipo == 'scrivi'}
    assert set(scrivi) == stato_p, 'ogni parola di stato padrone nella corsia ha il suo scrivi'
    copie = {z.x: z for z in arr if z.tipo == 'copia'}
    assert set(copie) == stato_c
    banco, vite = {}, collections.defaultdict(list)       # valore -> banco; banco -> [(inizio, fine, valore)]
    fissi = collections.defaultdict(list)
    peso = collections.Counter()                           # registri fissi per banco (per scegliere il più vuoto)
    for x in sorted(stato_c):
        b = min(range(PORTE), key=lambda j: (peso[j], j))
        banco[x] = b
        fissi[b].append(x)
        peso[b] += 1
    for x in sorted(stato_p) + host:
        b = min(range(PORTE, PORTE + POSTI), key=lambda j: (peso[j], j))
        banco[x] = b
        fissi[b].append(x)
        peso[b] += 1
    # --- posti ciclo per ciclo (assegnazione golosa sul numero di valori vivi del banco)
    vivi = collections.defaultdict(list)                   # banco -> heap di fine
    conflitti = collections.Counter()

    def carico(b, t):
        h = vivi[b]
        while h and h[0] <= t:
            heapq.heappop(h)
        return len(h) + peso[b]
    posto = {}
    per_ciclo = collections.defaultdict(list)
    for z in nl:
        per_ciclo[z.t].append(z)
    arrivi_ciclo = collections.defaultdict(list)
    for z in arr:
        arrivi_ciclo[z.t + R.pipe(z.core) + z.h].append(z)
    porta = {}
    eventi = sorted(set(per_ciclo) | set(arrivi_ciclo))
    for t in eventi:
        # arrivi che arrivano al ciclo t: la porta conta al ciclo di arrivo, il registro è occupato dal SEND
        liberi = set(range(PORTE))
        for z in arrivi_ciclo.get(t, ()):
            if z.tipo == 'copia':
                b = banco[z.x]
                if b not in liberi:
                    conflitti['porta della copia già presa'] += 1
                liberi.discard(b)
                porta[z.n] = b
        for z in sorted(arrivi_ciclo.get(t, ()), key=lambda z: z.n):
            if z.tipo == 'copia':
                continue
            if not liberi:
                conflitti['arrivi oltre 8 porte'] += 1
                b = min(range(PORTE), key=lambda j: (carico(j, z.t), j))
            else:
                b = min(liberi, key=lambda j: (carico(j, z.t), j))
                liberi.discard(b)
            porta[z.n] = b
            banco[z.x] = b
            f = fine[z.x]
            vite[b].append((z.t, f, z.x))
            heapq.heappush(vivi[b], f)
        # nodi della corsia emessi al ciclo t
        zs = per_ciclo.get(t, ())
        assert len(zs) <= POSTI, (t, len(zs))
        liberi = set(range(PORTE, PORTE + POSTI))
        for z in zs:
            if z.tipo == 'scrivi':
                b = banco[z.scrive]
                if b not in liberi:
                    conflitti['posto dello scrivi già preso'] += 1
                liberi.discard(b)
                posto[z.n] = b
        for z in sorted(zs, key=lambda z: z.n):
            if z.tipo == 'scrivi':
                continue
            if z.tipo == 'op' and z.scrive is not None:
                if not liberi:
                    conflitti['posti oltre 8'] += 1
                    b = min(range(PORTE, PORTE + POSTI), key=lambda j: (carico(j, t), j))
                else:
                    b = min(liberi, key=lambda j: (carico(j, t), j))
                    liberi.discard(b)
                posto[z.n] = b
                banco[z.scrive] = b
                f = INF if z.scrive in uscite else max(fine[z.scrive], z.t)
                vite[b].append((z.t, f, z.scrive))
                heapq.heappush(vivi[b], f)
        for z in sorted(zs, key=lambda z: z.n):        # chi non scrive prende un posto rimasto
            if z.n not in posto:
                posto[z.n] = min(liberi) if liberi else None
                liberi.discard(posto[z.n])
    # --- registri per banco
    regs, per_banco = {}, {}
    for b in range(PORTE + POSTI):
        r, n = scansione(vite[b], fissi[b])
        per_banco[b] = n
        for x, i in r.items():
            regs[x] = (b, i)
    # controllo: tutto in un banco solo deve ridare i registri del compilatore per la corsia
    tutte_vite = [v for b in vite for v in vite[b]]
    tutti_fissi = sorted(stato_p | stato_c) + host
    _r1, uno = scansione(tutte_vite, tutti_fissi)
    calendario._conta_registri(P, W)
    compilatore = P.registri_usati.get(corsia)
    # --- letture: per ciclo, per campo, per banco
    letti_ciclo = collections.Counter()
    distinti_ciclo = collections.Counter()
    eccesso = collections.Counter()
    max_per_banco_campo = 0
    cicli_conflitto = set()
    stesso_banco_istr = 0
    for t, zs in per_ciclo.items():
        per_bc = collections.defaultdict(set)
        tutti = []
        for z in zs:
            ls = letture[z.n]
            tutti += [x for _f, x in ls]
            for f, x in ls:
                per_bc[(regs[x][0], f)].add(x)
            bs = collections.Counter(regs[x][0] for x in set(x for _f, x in ls))
            if any(v > 1 for v in bs.values()):
                stesso_banco_istr += 1
        letti_ciclo[t] = len(tutti)
        distinti_ciclo[t] = len(set(tutti))
        for (b, f), xs in per_bc.items():
            max_per_banco_campo = max(max_per_banco_campo, len(xs))
            if len(xs) > 1:
                eccesso[f] += len(xs) - 1
                cicli_conflitto.add(t)
    # --- distanze produttore -> lettore dentro la corsia, e arrivi -> lettore
    nodo_scrive = {}
    for z in nl:
        if z.tipo == 'op' and z.scrive is not None:
            nodo_scrive[z.scrive] = z
    dist, dist_arr = collections.Counter(), collections.Counter()
    arrivo_di = {z.x: z.t + R.pipe(z.core) + z.h for z in arr if z.tipo == 'invio'}
    for z in nl:
        for _f, x in set(letture[z.n]):
            if x in nodo_scrive:
                d = z.t - nodo_scrive[x].t
                dist[d if d <= Lf + 2 else 'oltre'] += 1
            elif x in arrivo_di:
                d = z.t - arrivo_di[x]
                dist_arr[d if d <= 3 else 'oltre'] += 1
    # --- scritture per ciclo (al ciclo in cui il valore entra nel banco)
    scr_posti = collections.Counter(z.t + Lf for z in nl if (z.tipo == 'op' and z.scrive is not None) or z.tipo == 'scrivi')
    scr_arr = collections.Counter(z.t + R.pipe(z.core) + z.h for z in arr)
    partenze = collections.Counter(z.t for z in nl if z.tipo in CC.INVII + ('xinvio',))
    # secondo conto (dai nodi, non dagli istogrammi)
    letture_tot = sum(len(v) for v in letture.values())
    assert letture_tot == sum(letti_ciclo.values())
    assert sum(scr_arr.values()) == len(arr) == len({(z.x, z.dest) for z in arr})

    def mx(c):
        return max(c.values()) if c else 0
    tipi = collections.Counter(z.tipo for z in nl)
    return {
        'vcpl': vcpl, 'nodi_corsia': dict(tipi), 'istruzioni_op': tipi['op'],
        'letture': {'totali': letture_tot, 'max_per_ciclo': mx(letti_ciclo), 'max_indirizzi_diversi_per_ciclo': mx(distinti_ciclo)},
        'scritture': {'posti_max_per_ciclo': mx(scr_posti), 'arrivi_max_per_ciclo': mx(scr_arr), 'arrivi_totali': len(arr)},
        'partenze': {'max_per_ciclo': mx(partenze), 'totali': sum(partenze.values()),
                     'core_destinazione': len({z.dest for z in nl if z.tipo in CC.INVII})},
        'core_che_mandano': len({z.core for z in arr}),
        'distanze_corsia': {str(k): v for k, v in sorted(dist.items(), key=str)},
        'distanze_arrivo': {str(k): v for k, v in sorted(dist_arr.items(), key=str)},
        'registri': {'compilatore_un_banco': compilatore, 'rifatti_un_banco': uno, 'somma_banchi': sum(per_banco.values()),
                     'per_banco': per_banco, 'max_banco': max(per_banco.values()), 'tetto_banco': PROF,
                     'valori_fissi': {'stato_padrone': len(stato_p), 'stato_copia': len(stato_c), 'host': len(host)}},
        'vincolo_letture': {'cicli_con_conflitto': len(cicli_conflitto), 'cicli_con_letture': len(per_ciclo),
                            'eccesso_per_campo': dict(eccesso), 'max_indirizzi_per_banco_e_campo': max_per_banco_campo,
                            'istruzioni_con_due_valori_nello_stesso_banco': stesso_banco_istr},
        'conflitti_assegnazione': dict(conflitti),
    }


def main():
    p = argparse.ArgumentParser()
    p.add_argument('nome')
    p.add_argument('--fpga', default='', help='solo queste FPGA (indici), per il Rocket a 64 core')
    a = p.parse_args()
    chip, F, k, Lf, s, nf, opz = corse()[a.nome]
    js = json.load(open(os.path.join(CC_DIR, 'risultati', a.nome + '.json')))
    opz = list(opz)
    i = opz.index('--varianti')
    opz[i + 1] = 'gruppo:isa'
    con_affina = '--affina' in opz
    attesi = []
    for f in js['fpga']:
        m = f['varianti']['gruppo:isa']
        attesi.append(m['affinato']['vcpl'] if con_affina else m['migliorato']['vcpl'])
    scelte = {int(x) for x in a.fpga.split(',') if x} or set(range(len(attesi)))
    out, stato = [], {'fpga': 0, 'W': None}
    orig_misura, orig_affina, orig_migliora = CC.misura_fpga, CC.affina, CC.migliora

    def misura(W, div, L, esporta, P0, aa):
        stato['W'] = W
        try:
            return orig_misura(W, div, L, esporta, P0, aa)
        finally:
            stato['fpga'] += 1

    def registra(P, R, v):
        i = stato['fpga']
        assert v == attesi[i], f'FPGA {i}: VCPL rifatto {v} contro {attesi[i]} del .json'
        if i in scelte:
            t0 = time.time()
            m = analizza(P, R, stato['W'], v)
            m['fpga'] = i
            m['secondi_analisi'] = round(time.time() - t0, 1)
            out.append(m)
            print(json.dumps(m), flush=True)

    def affina(*x, **kw):
        r = orig_affina(*x, **kw)
        registra(r[3], r[4], r[0])
        return r

    def migliora(P, R, modo, giri):
        r = orig_migliora(P, R, modo, giri)
        if not con_affina and any(R.veloce(z.core) for z in P.nodi):
            registra(P, R, r[0])
        return r
    CC.misura_fpga, CC.affina, CC.migliora = misura, affina, migliora
    argv = [chip, F, k, '/tmp/porte-%s.json' % a.nome, '--Lf', Lf, '--salto', s, '--nf', nf, '--registri'] + opz
    CC.main(argv)
    assert len(out) == len(scelte), (len(out), scelte)
    os.makedirs(os.path.join(QUI, 'risultati'), exist_ok=True)
    json.dump({'corsa': a.nome, 'argv': argv, 'banchi': {'arrivi': PORTE, 'posti': POSTI, 'profondita': PROF},
               'fpga': out}, open(os.path.join(QUI, 'risultati', f'porte-{a.nome}.json'), 'w'), indent=1)


if __name__ == '__main__':
    main()
