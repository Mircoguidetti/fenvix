"""Secondo modo, indipendente: ricontrolla un calendario finale partendo dal programma W.

Non usa gli archi del compilatore, `corsia.cpp`, `calendario_corsia.py` né `calendario_vincolato.py`: chi legge che cosa si rifà dalle istruzioni di W
(con le LUT già fuse, `lut.fondi`, come fa `compila`), e da lì si controlla ogni regola su (nodo, core, ciclo). Voci:
  programma   ogni istruzione una volta sola, una scrittura per parola di stato, un invio per parola mandata alle altre FPGA
  dati        ogni valore letto è già arrivato in quel core (latenza della pipeline e degli invii)
  riporto     chi usa un riporto sta nel core di chi lo fa (un SEND lo azzera, ISA §4)
  stato       lo stato vecchio si legge solo dove c'è e prima che la sua scrittura o la sua copia lo cambi
  memorie     solo nei core con memoria (1 su N), LLD e LST nel core della loro memoria, letture prima delle scritture, scritture in ordine
  posti       un'istruzione per ciclo nei core normali, `nf` nella corsia
  rete        collegamenti del toro, arrivi per ciclo
  banchi      posti e porte della corsia unici per ciclo, chi scrive nel suo banco, un indirizzo per banco e campo per ciclo, <= 256 registri
  vcpl        il VCPL scritto è la fine dell'ultimo nodo
Conta anche i registri dei core normali nelle due parti dell'ISA v2 (1.792 e 256): non è un errore del calendario, è un numero.
CALENDARIO: il .cal di `corsia.cpp` (accanto al suo .div.pkl) o il .pkl di `corsia_lr10.py --disegno`.
Con --guasti ogni voce si prova con un guasto messo apposta: deve accorgersene.
Uso: venv-o8/python -I ricontrolla.py PEZZI CALENDARIO ... [--guasti] [--o USCITA.tsv]
"""
import argparse
import array
import collections
import os
import pickle
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'o8-memorie'))
import lr10  # noqa: E402  (mette nel percorso i moduli della fase 2)
import lut  # noqa: E402

CAMPI = ('a', 'b', 'c', 'd')
VOCI = ('programma', 'dati', 'riporto', 'stato', 'memorie', 'posti', 'rete', 'banchi', 'vcpl')


def leggi_cal(f, W, esporta):
    """Il calendario scritto da `corsia.cpp`, nella stessa forma di quelli di `corsia_lr10.py`. Usa di `prepara.py` solo la divisione."""
    a = array.array('i')
    with open(f, 'rb') as h:
        a.frombytes(h.read())
    n, nv, vcpl, Lf, salto, nf = a[:6]
    with open(f.replace('-senza', '')[:-4] + '.div.pkl', 'rb') as h:
        d = pickle.load(h)
    ks = [k for k, x in enumerate(W.istr) if x['nome'] != 'SET']
    nodi, posto, porta = [], {}, {}
    for i in range(n):
        tipo, c, dest, k, x, t, s, j = a[6 + 8 * i:14 + 8 * i]
        tipo = ('op', 'invio', 'scrivi', 'copia', 'xinvio')[tipo]
        dest = esporta[x] if tipo == 'xinvio' else None if dest < 0 else dest
        nodi.append((tipo, c, dest, ks[k] if tipo == 'op' else None, None if tipo == 'op' else x, t))
        if s >= 0:
            posto[i] = s
        if j >= 0:
            porta[i] = j
    base = d['NX'] * d['NY']
    banco = {(base, v): b for v, b in enumerate(a[6 + 8 * n:6 + 8 * n + nv]) if b >= 0}
    return dict(d, nodi=nodi, posto=posto, porta=porta, banco=banco, vcpl=vcpl, L=14, Lf=Lf, salto=salto, nf=nf, prof=256)


def insieme_massimo(vite):
    """registri che servono a questi (inizio, fine): un registro si riusa quando la fine del vecchio è <= all'inizio del nuovo"""
    ev = sorted([(i, 1) for i, _f in vite] + [(max(f, i + 0.5), 0) for i, f in vite])     # a pari ciclo prima si libera
    n = m = 0
    for _t, e in ev:
        n += 1 if e else -1
        m = max(m, n)
    return m


def controlla(W, esporta, d, k_core, N):
    """-> (errori per voce, numeri)"""
    err, I = collections.Counter(), W.istr
    NX, NY, L, Lf, nf, salto = (d[x] for x in ('NX', 'NY', 'L', 'Lf', 'nf', 'salto'))
    base = NX * NY
    nodi = d['nodi']

    def pipe(c):
        return Lf if c >= base else L

    def strada(a, b):
        if a >= base or b >= base:
            return salto
        return (b % NX - a % NX) % NX + (b // NX - a // NX) % NY
    cost = {x['rd'] for x in I if x['nome'] == 'SET'}
    ingressi = {x for v in W.ingressi.values() for x in v['parole']}
    nuovo = {x: n for s in W.stato.values() for x, n in zip(s['parole'], s['next'])}
    uscite = {x for _n, _w, xs in W.uscite for x in xs}
    # chi c'è, dove e quando
    visti, scritto, copie, mandato = collections.Counter(), {}, {}, collections.Counter()
    pronto, fatto = {}, {}                       # (valore, core) -> primo ciclo in cui si legge; valore -> core di chi lo fa
    for tipo, c, dest, k, x, t in nodi:
        if t is None or t < 0:
            err['programma'] += 1
        if tipo == 'op':
            visti[k] += 1
            if I[k]['rd'] is not None:
                pronto[(I[k]['rd'], c)], fatto[I[k]['rd']] = t + pipe(c), c
        elif tipo == 'scrivi':
            err['programma'] += x in scritto
            scritto[x] = (c, t)
        elif tipo == 'xinvio':
            mandato[(x, dest)] += 1
        else:
            chiave = (x, dest)
            err['programma'] += chiave in (pronto if tipo == 'invio' else copie) or c == dest
            arriva = t + pipe(c) + strada(c, dest) + 1
            if tipo == 'invio':
                pronto[chiave] = arriva
            else:
                copie[chiave] = t
    err['programma'] += sum(1 for k, x in enumerate(I) if visti[k] != (x['nome'] != 'SET'))
    err['programma'] += set(scritto) != set(nuovo)
    err['programma'] += mandato != collections.Counter(dict.fromkeys((esporta or {}).items(), 1))
    # letture
    ultima = collections.defaultdict(lambda: -1)
    leggono = []                                 # (core, ciclo, campo, valore) nella corsia
    lld, lst = collections.defaultdict(list), collections.defaultdict(list)
    for tipo, c, _dest, k, x, t in nodi:
        if tipo == 'op':
            legge = [I[k][f] for f in CAMPI if f in I[k]]
            rip = I[k]['c'] if I[k]['nome'] in ('ADDC', 'SUBB') else I[k]['a'] if I[k]['nome'] == 'GETC' else None
            err['riporto'] += rip in fatto and fatto[rip] != c
            if 'mem' in I[k]:
                m = I[k]['mem']
                err['memorie'] += d['mem_core'][m] != c
                (lld if I[k]['nome'] == 'LLD' else lst)[m].append((k, t))
        elif tipo == 'invio':
            legge = [x]
        else:
            legge = [nuovo[x]] * (2 if tipo == 'scrivi' else 1)
        for i, v in enumerate(legge):
            if c >= base:
                leggono.append((c, t, i, v))
            ultima[(v, c)] = max(ultima[(v, c)], t)
            if v in cost or v in ingressi:
                continue
            if v in nuovo:                       # stato vecchio
                if scritto[v][0] == c:
                    err['stato'] += not t < scritto[v][1]
                elif (v, c) in copie:
                    err['stato'] += not t <= copie[(v, c)]
                else:
                    err['stato'] += 1
            else:
                err['dati'] += not pronto.get((v, c), 1 << 60) <= t
    err['memorie'] += not set(d['mem_core'].values()) <= set(lr10.o8.posti_memoria(k_core, NX, NY, N))
    for m, ws in lst.items():
        ws.sort()
        tempi = [t for _k, t in ws]
        err['memorie'] += any(b <= a for a, b in zip(tempi, tempi[1:]))
        err['memorie'] += sum(1 for k, t in lld[m] if k > ws[0][0] or t >= tempi[0])
    # posti e rete
    n = collections.Counter((c, t) for _a, c, _b, _k, _x, t in nodi)
    err['posti'] += sum(1 for (c, _t), v in n.items() if v > (nf if c >= base else 1))
    fili, arrivi = collections.Counter(), collections.Counter()
    for tipo, c, dest, _k, _x, t in nodi:
        if tipo not in ('invio', 'copia'):
            continue
        q = t + pipe(c)
        if c < base and dest < base:
            x, y = c % NX, c // NX
            while x != dest % NX:
                fili[(q, x, y, 0)] += 1
                x, q = (x + 1) % NX, q + 1
            while y != dest // NX:
                fili[(q, x, y, 1)] += 1
                y, q = (y + 1) % NY, q + 1
        else:
            q += salto
        arrivi[(dest, q)] += 1
    err['rete'] += sum(1 for v in fili.values() if v > 1)
    err['rete'] += sum(1 for (c, _q), v in arrivi.items() if v > (nf if c >= base else 1))
    # banchi della corsia: 0..nf-1 degli arrivi, nf.. dei posti
    posto, porta, banco = d['posto'], d['porta'], d['banco']
    usati, vite, fissi = collections.Counter(), collections.defaultdict(list), collections.Counter()
    for i, (tipo, c, dest, k, x, t) in enumerate(nodi):
        if c >= base:
            usati[('posto', c, t, posto[i])] += 1
            err['banchi'] += not 0 <= posto[i] < nf
            v = I[k]['rd'] if tipo == 'op' else x if tipo == 'scrivi' else None
            if v is not None:
                err['banchi'] += banco[(c, v)] != nf + posto[i]
                if tipo == 'op':
                    vite[(c, banco[(c, v)])].append((t, 1 << 60 if v in uscite else max(t, ultima[(v, c)])))
                else:
                    fissi[(c, banco[(c, v)])] += 1
        if tipo in ('invio', 'copia') and dest >= base:
            usati[('porta', dest, t + pipe(c) + salto, porta[i])] += 1
            err['banchi'] += banco[(dest, x)] != porta[i] or not 0 <= porta[i] < nf
            if tipo == 'invio':
                vite[(dest, porta[i])].append((t, max(t, ultima[(x, dest)])))
            else:
                fissi[(dest, porta[i])] += 1
    err['banchi'] += sum(1 for v in usati.values() if v > 1)
    for (c, v), b in banco.items():
        if v in cost or v in ingressi:
            fissi[(c, b)] += 1
    indirizzi = collections.defaultdict(set)
    for c, t, i, v in leggono:
        indirizzi[(c, t, banco[(c, v)], i)].add(v)
    err['banchi'] += sum(1 for v in indirizzi.values() if len(v) > 1)
    reg = {b: insieme_massimo(vite[b]) + fissi[b] for b in set(vite) | set(fissi)}
    err['banchi'] += sum(1 for v in reg.values() if v > d['prof'])
    fine = max(t + (pipe(c) + strada(c, dest) + 1 if tipo in ('invio', 'copia') else pipe(c)) for tipo, c, dest, _k, _x, t in nodi)
    err['vcpl'] += fine != d['vcpl']
    # registri dei core normali: pipeline (calcoli, stato, costanti, ingressi) e rete (arrivi e copie)
    pip, ret, fp, fr = (collections.defaultdict(list), collections.defaultdict(list), collections.Counter(), collections.Counter())
    for tipo, c, dest, k, x, t in nodi:
        if tipo == 'op' and I[k]['rd'] is not None and c < base:
            pip[c].append((t, 1 << 60 if I[k]['rd'] in uscite else max(t, ultima[(I[k]['rd'], c)])))
        elif tipo == 'invio' and dest < base:
            ret[dest].append((t, max(t, ultima[(x, dest)])))
        elif tipo == 'copia' and dest < base:
            fr[dest] += 1
        elif tipo == 'scrivi' and c < base:
            fp[c] += 1
    for v, c in ultima:
        if c < base and (v in cost or v in ingressi):
            fp[c] += 1
    carico = collections.Counter(c for _a, c, _b, _k, _x, _t in nodi)
    num = {'nodi': len(nodi), 'vcpl': fine, 'nodi_corsia': sum(v for c, v in carico.items() if c >= base),
           'carico_max_normale': max(v for c, v in carico.items() if c < base),
           'mandano': len({z[1] for z in nodi if z[0] in ('invio', 'copia') and z[1] < base <= z[2]}),
           'ricevono': len({z[2] for z in nodi if z[0] in ('invio', 'copia') and z[2] < base <= z[1]}),
           'send_corsia': sum(1 for z in nodi if z[0] in ('invio', 'copia') and z[1] >= base),
           'arrivi_corsia': sum(1 for z in nodi if z[0] in ('invio', 'copia') and z[2] >= base),
           'xsend_corsia': sum(1 for z in nodi if z[0] == 'xinvio' and z[1] >= base),
           'registri_max_banco': max(reg.values(), default=0),
           'core_oltre_v2': sum(1 for c in set(pip) | set(fp) | set(ret) | set(fr)
                                if insieme_massimo(pip[c]) + fp[c] > 1792 or insieme_massimo(ret[c]) + fr[c] > 256),
           'pipeline_max': max(insieme_massimo(pip[c]) + fp[c] for c in set(pip) | set(fp)),
           'rete_max': max(insieme_massimo(ret[c]) + fr[c] for c in set(ret) | set(fr))}
    return {v: err[v] for v in VOCI if err[v]}, num


def guasti(W, esporta, d, k_core, N):
    """un guasto per ogni voce, nel calendario buono: deve comparire quella voce"""
    base, nodi = d['NX'] * d['NY'], d['nodi']
    I = W.istr

    def primo(f):
        return next(i for i, z in enumerate(nodi) if f(z))

    def cambia(i, **kw):
        nomi = ('tipo', 'core', 'dest', 'k', 'x', 't')
        x = dict(d, nodi=list(nodi))
        x['nodi'][i] = tuple(kw.get(n, v) for n, v in zip(nomi, nodi[i]))
        return x
    lett = [(z[1], z[5], I[z[3]].get('a')) for z in nodi if z[0] == 'op' and z[1] >= base and 'a' in I[z[3]]]
    volte = collections.Counter((c, t) for c, t, _a in lett)
    c0, t0 = next(k for k, v in volte.items() if v > 1 and len({a for c, t, a in lett if (c, t) == k}) > 1)
    due = [a for c, t, a in lett if (c, t) == (c0, t0)]
    a1, a2 = due[0], next(a for a in due if a != due[0])
    una_lst = primo(lambda z: z[0] == 'op' and I[z[3]]['nome'] == 'LST')
    un_op = primo(lambda z: z[0] == 'op' and 'mem' not in I[z[3]] and z[5] > 500)
    stesso = primo(lambda z: z[1] == nodi[un_op][1] and z[5] != nodi[un_op][5])
    invio = primo(lambda z: z[0] == 'invio' and z[1] < base and z[2] < base and z[5] > 500)
    letti = {(I[z[3]][f], z[1]) for z in nodi if z[0] == 'op' and z[5] > 0 for f in CAMPI if f in I[z[3]]}
    lento = primo(lambda z: z[0] == 'scrivi' and z[5] > 100 and (z[4], z[1]) in letti)
    copia = primo(lambda z: z[0] == 'copia' and z[5] > 100 and (z[4], z[2]) in letti)
    chi = {I[z[3]]['rd']: z[1] for z in nodi if z[0] == 'op'}
    addc = primo(lambda z: z[0] == 'op' and I[z[3]]['nome'] in ('ADDC', 'SUBB') and chi.get(I[z[3]]['c']) == z[1])
    fuori = next(m for m in d['mem_core'])
    senza_mem = next(c for c in range(base) if c not in lr10.o8.posti_memoria(k_core, d['NX'], d['NY'], N))
    altro = primo(lambda z: z[0] == 'invio' and z[2] == nodi[invio][2] and z[4] != nodi[invio][4])
    arrivo = cambia(altro, core=nodi[invio][1], t=nodi[invio][5])
    prove = [('programma', dict(d, nodi=nodi[:un_op] + nodi[un_op + 1:], posto=None)),
             ('dati', cambia(invio, t=nodi[invio][5] + 5000)), ('stato', cambia(lento, t=0)), ('stato', cambia(copia, t=0)),
             ('riporto', cambia(addc, core=(nodi[addc][1] + 1) % base)), ('memorie', dict(d, mem_core=d['mem_core'] | {fuori: senza_mem})),
             ('memorie', cambia(una_lst, core=(nodi[una_lst][1] + 1) % base)), ('memorie', cambia(una_lst, t=0)),
             ('posti', cambia(un_op, t=nodi[stesso][5])), ('rete', arrivo),
             ('banchi', dict(d, posto={i: 0 for i in d['posto']})), ('banchi', dict(d, porta={i: 0 for i in d['porta']})),
             ('banchi', dict(d, banco=d['banco'] | {(c0, a1): d['banco'][(c0, a2)]})),
             ('banchi', dict(d, prof=20)), ('vcpl', dict(d, vcpl=d['vcpl'] - 1))]
    out = []
    for voce, x in prove:
        if x['posto'] is None:                   # tolto un nodo: gli indici dei posti e delle porte scalano
            x['posto'], x['porta'] = ({i - (i > un_op): v for i, v in d[n].items() if i != un_op} for n in ('posto', 'porta'))
        e, _n = controlla(W, esporta, x, k_core, N)
        out.append((voce, voce in e, e))
    return out


def main():
    a = argparse.ArgumentParser()
    a.add_argument('pezzi')
    a.add_argument('disegni', nargs='+')
    a.add_argument('--guasti', action='store_true')
    a.add_argument('--o')
    a.add_argument('--registri', type=int, default=256, help='registri per banco della corsia nei .cal')
    o = a.parse_args()
    male, righe = False, []
    for f in o.disegni:
        nome = os.path.basename(f)[:-4]
        W, esporta = lr10.programma(o.pezzi, nome[1])
        W = lut.fondi(W)[0]
        if f.endswith('.cal'):
            d = dict(leggi_cal(f, W, esporta), prof=o.registri)
        else:
            with open(f, 'rb') as h:
                d = pickle.load(h)
        k_core, N = int(nome.split('-')[1][1:]), int(nome.split('-')[2][1:])
        err, num = controlla(W, esporta, d, k_core, N)
        male |= bool(err)
        if not righe:
            righe.append('nome\terrori\t' + '\t'.join(num))
            print(righe[0])
        righe.append(f'{nome}\t{err or 0}\t' + '\t'.join(str(v) for v in num.values()))
        print(righe[-1], flush=True)
        if o.guasti:
            for voce, preso, e in guasti(W, esporta, d, k_core, N):
                print(f'guasto {voce}: {"preso" if preso else "NON PRESO"} {e}', flush=True)
                male |= not preso
    if o.o:
        with open(o.o, 'w') as h:
            h.write('\n'.join(righe) + '\n')
    if male:
        raise SystemExit('errori')


if __name__ == '__main__':
    main()
