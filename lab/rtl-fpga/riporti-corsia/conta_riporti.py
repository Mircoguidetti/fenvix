"""Quante catene di riporto sono spezzate nei calendari pubblicati della corsia (`corsia-calendario/`)?

Un `ADDC`/`SUBB` (campo c) o un `GETC` (campo a) legge il riporto del registro scritto da un'altra istruzione. Se le due stanno in core diversi il
valore passa con un `SEND`, che azzera il riporto (ISA §4): il conto viene sbagliato. Il compilatore le tiene insieme (`dividi.Grafo`), ma
`divisione_con_corsia` sposta le istruzioni una a una.

Rifà la corsa pubblicata con lo STESSO programma, usato da fuori: nessun file di `corsia-calendario/` cambia e niente si scrive lì. Ogni
calendario che la corsa passa a `verifica` (cioè ogni colonna pubblicata: a lista, piano B 1, B 2, B 3) si conta dai suoi nodi finali. Tutti i
numeri rifatti (non solo il VCPL; tranne tempi e memoria) devono essere uguali a quelli pubblicati, altrimenti il programma si ferma.

Uso: venv-o8/python -I conta_riporti.py NOME [--vincolo gruppo|gruppi2] [--ncop 4|2] [--da-capo] --o CARTELLA [--tsv CARTELLA]
  senza opzioni: la corsa NOME di `rifai.sh`; --vincolo: la stessa con i banchi (`registri/vincolo.py`);
  --da-capo: la prova in Verilator (`registri/prova_da_capo.py`), sul calendario che lei stessa usa.
"""
import argparse
import collections
import hashlib
import inspect
import json
import os
import random
import re
import sys
import tempfile

sys.dont_write_bytecode = True               # niente __pycache__ nelle cartelle di altri

QUI = os.path.dirname(os.path.abspath(__file__))
CORSIA = os.path.join(QUI, '..', 'corsia-calendario')
REGISTRI = os.path.join(CORSIA, 'registri')
sys.path[:0] = [CORSIA, REGISTRI, os.path.join(QUI, '..', 'corsia-lr10')]
import calendario_corsia as CC  # noqa: E402
import calendario_vincolato as CV  # noqa: E402
import corsia_lr10  # noqa: E402  (solo `con_catene`)
from porte import corse  # noqa: E402

M = 0xFFFF


def legami(W):
    """[(istruzione che legge il riporto, istruzione che lo scrive)]; una SET non scrive riporti (e sta in ogni core)"""
    prod = {d['rd']: k for k, d in enumerate(W.istr) if d['rd'] is not None}
    out = []
    for k, d in enumerate(W.istr):
        r = d['c'] if d['nome'] in ('ADDC', 'SUBB') else d['a'] if d['nome'] == 'GETC' else None
        if r is not None and W.istr[prod[r]]['nome'] != 'SET':
            out.append((k, prod[r]))
    return out


def catene(leg):
    """istruzione -> radice della sua catena di riporto"""
    par = {}

    def trova(k):
        while par.setdefault(k, k) != k:
            k = par[k]
        return k
    for a, b in leg:
        par[trova(a)] = trova(b)
    return {k: trova(k) for k in list(par)}


def conta(W, core, base):
    """core: istruzione -> core. Rende i numeri dei legami e delle catene, e i legami spezzati"""
    leg = legami(W)
    radice = catene(leg)
    rotti = [(a, b) for a, b in leg if core[a] != core[b]]
    tipo = collections.Counter(('corsia' if core[b] >= base else 'normale') + ' -> ' + ('corsia' if core[a] >= base else 'normale') for a, b in rotti)
    return {'legami': len(leg), 'catene': len(set(radice.values())), 'legami_con_la_corsia': sum(1 for a, b in leg if max(core[a], core[b]) >= base),
            'legami_spezzati': len(rotti), 'catene_spezzate': len({radice[a] for a, _b in rotti}), 'da_a': dict(tipo)}, rotti


def alu(z, g, c, tab):
    """(valore, riporto) di un'istruzione, ISA §3"""
    n = z['nome']
    if n in ('ADD', 'ADDC'):
        s = g('a') + g('b') + (c('c') if n == 'ADDC' else 0)
        return s & M, s >> 16
    if n in ('SUB', 'SUBB'):
        s = g('a') - g('b') - (c('c') if n == 'SUBB' else 0)
        return s & M, int(s < 0)
    if n == 'GETC':
        return c('a'), 0
    if n == 'MUX':
        return (g('a') if g('c') & 1 else g('b')), 0
    if n == 'LUT':
        t, v = tab[z['f']], [g(x) for x in 'abcd']
        return sum((t >> sum((x >> i & 1) << j for j, x in enumerate(v)) & 1) << i for i in range(16)), 0
    a, k = g('a'), z.get('k')
    b = g('b') if 'b' in z else None
    sa = a - ((a >> 15) << 16)
    return {'MUL': lambda: a * b & M, 'MULH': lambda: a * b >> 16, 'AND': lambda: a & b, 'OR': lambda: a | b, 'XOR': lambda: a ^ b,
            'SHL': lambda: a << k & M, 'SHR': lambda: a >> k, 'SRA': lambda: sa >> k & M, 'FSHR': lambda: (b << 16 | a) >> k & M,
            'SLICE': lambda: a >> z['lo'] & ((1 << z['w']) - 1), 'SEQ': lambda: int(a == b), 'SLTU': lambda: int(a < b),
            'SLTS': lambda: int(a ^ 32768 < b ^ 32768)}[n](), 0


def esegui(W, seme, rotti=()):
    """un ciclo del chip con stato, ingressi e memorie a caso; nei legami di `rotti` il riporto arriva a 0, come dopo un SEND.
    Rende (stato nuovo, uscite, scritture in memoria, quanti dei riporti azzerati valevano 1)"""
    rnd, via = random.Random(seme), dict(rotti)
    v = {}
    for gruppo in (W.stato, W.ingressi):
        for _i, s in sorted(gruppo.items(), key=lambda q: str(q[0])):
            for j, x in enumerate(s['parole']):
                v[x] = (rnd.getrandbits(min(16, s['w'] - 16 * j)), 0)
    mem, scritte, persi = {}, [], 0
    for k, z in enumerate(W.istr):
        if z['nome'] == 'SET':
            v[z['rd']] = (z['v'], 0)
        elif z['nome'] == 'LLD':
            a = (z['mem'], v[z['a']][0] + z['i'])
            m = W.memorie[z['mem']]              # la parola alta di una memoria stretta ha meno di 16 bit
            bit = min(16, m['w'] - 16 * (a[1] % m['n']))
            v[z['rd']] = (mem.get(a, random.Random(f'{seme} {a}').getrandbits(bit)), 0)
        elif z['nome'] == 'LST':
            if v[z['c']][0] & 1:
                scritte.append((z['mem'], v[z['a']][0] + z['i'], v[z['b']][0]))
                mem[scritte[-1][:2]] = scritte[-1][2]
        else:
            persi += k in via and v[W.istr[via[k]]['rd']][1]
            v[z['rd']] = alu(z, lambda f: v[z[f]][0], lambda f: 0 if k in via else v[z[f]][1], W.tabella)
    return ({x: v[n][0] for s in W.stato.values() for x, n in zip(s['parole'], s['next'])},
            {x: v[x][0] for _n, _w, xs in W.uscite for x in xs}, scritte), persi


GIUSTI, DANNI = {}, {}                       # un processo conta un chip solo: il ciclo giusto di ogni seme e il danno di ogni insieme si fanno una volta


def danno(W, rotti):
    """su cicli del chip con stato, ingressi e memorie a caso: in quanti si perde almeno un riporto che valeva 1, e in quanti cambia il risultato
    (stato nuovo, uscite o scritture in memoria). Zero cicli sbagliati NON vuol dire innocuo: uno stato a caso può non arrivare mai in quel punto"""
    chiave = frozenset(rotti)
    if chiave in DANNI:
        return DANNI[chiave]
    n = {'prove': (1000 if len(W.istr) < 3000 else 200) if rotti else 0, 'cicli_con_riporto_perso': 0, 'cicli_sbagliati': 0, 'parole_di_stato_sbagliate': 0}
    parole = set()
    for s in range(n['prove']):
        if s not in GIUSTI:
            GIUSTI[s] = esegui(W, s)[0]
        g, (b, persi) = GIUSTI[s], esegui(W, s, rotti)
        n['cicli_con_riporto_perso'] += persi > 0
        n['cicli_sbagliati'] += g != b
        parole |= {x for x in g[0] if g[0][x] != b[0][x]}
    n['parole_di_stato_sbagliate'] = len(parole)
    DANNI[chiave] = n
    return n


def scrivi_tsv(cartella, nome, W, core, base):
    """per il secondo conto, in awk (`conta.sh`): le istruzioni del programma e il core di ognuna nel calendario finale"""
    os.makedirs(cartella, exist_ok=True)
    with open(os.path.join(cartella, nome + '.tsv'), 'w') as h:
        for k, d in enumerate(W.istr):
            h.write('\t'.join(map(str, (k, d['nome'], d['rd'], d.get('a'), d.get('c'), core.get(k, -1), base))) + '\n')


def senza_tempi(x):
    """un risultato senza tempi e memoria usata, per confrontarlo con quello pubblicato"""
    if isinstance(x, dict):
        return {k: senza_tempi(v) for k, v in x.items() if k not in ('secondi', 'memoria_max_mb')}
    return [senza_tempi(v) for v in x] if isinstance(x, list) else x


def colonne(js):
    """(colonna pubblicata, VCPL) nell'ordine in cui la corsa chiama `verifica`"""
    out = []
    for var, m in js['fpga'][0]['varianti'].items():
        if var.startswith('separati_da_gruppo'):
            out.append((var + ' B3', m['vcpl_migliorato']))
            continue
        out.append((var + ' lista', m['vcpl_corsia']))
        if 'migliorato' in m:
            out.append((var + ' B1', m['migliorato']['vcpl']))
        if 'affinato' in m:
            out.append((var + ' B2', m['affinato']['vcpl']))
    return out


def main():
    a = argparse.ArgumentParser()
    a.add_argument('nome')
    a.add_argument('--vincolo', choices=('gruppo', 'gruppi2'))
    a.add_argument('--ncop', type=int, default=4)
    a.add_argument('--da-capo', dest='da_capo', action='store_true')
    a.add_argument('--o', required=True)
    a.add_argument('--tsv')
    o = a.parse_args()
    etichetta = o.nome + (f'-{o.vincolo}-n{o.ncop}' if o.vincolo else '-dacapo' if o.da_capo else '')
    ora, trovati, tsv = {}, [], []
    misura, verifica = CC.misura_fpga, CC.verifica

    def misura_fpga(W, div, L, esporta, P0, aa):
        ora.update(W=W, div=div, P0=P0, nf=aa.nf)
        return misura(W, div, L, esporta, P0, aa)

    def verifica_e_conta(P, R, modo, vcpl):
        err = verifica(P, R, modo, vcpl)
        if any(R.veloce(z.core) for z in P.nodi):
            W, div, P0 = ora['W'], ora['div'], ora['P0']
            core = {z.k: z.core for z in P.nodi if z.tipo == 'op'}
            assert set(core) == {k for k, d in enumerate(W.istr) if d['nome'] != 'SET'}
            n, rotti = conta(W, core, R.base)
            assert conta(W, div.core, R.base)[0]['legami_spezzati'] == 0, 'spezzate già nel compilatore'
            invii = {(z.x, z.dest) for z in P.nodi if z.tipo == 'invio'}
            assert all((W.istr[b]['rd'], core[k]) in invii for k, b in rotti), 'un riporto spezzato che non passa da un SEND'
            n.update(vcpl=vcpl, istruzioni_corsia=sum(1 for c in core.values() if c >= R.base), errori_di_verifica=err, danno=danno(W, rotti),
                     rotti=[[k, W.istr[k]['nome'], core[k], b, W.istr[b]['nome'], core[b]] for k, b in rotti])
            if o.vincolo or o.da_capo:                  # la corsa controlla i banchi solo sul B 2; qui su ogni calendario contato
                n['errori_di_verifica_banchi'] = CV.verifica_banchi(P, R)[0]
            if modo == 'separati' and not o.nome.endswith('_dagruppo'):    # anche `gruppi2`; con `con_catene` (la correzione per il gruppo) `assegna_separati` spezza ancora?
                veloci = {z.n for z in P0.nodi if z.tipo == 'op' and core[z.k] >= R.base}
                d2 = corsia_lr10.con_catene(CC.divisione_con_corsia)(W, div, P0.nodi, veloci, modo, ora['nf'])[0]
                n['con_catene'] = conta(W, d2.core, R.base)[0]
            tsv.append((f'{etichetta}-{len(trovati)}', W, core, R.base))
            trovati.append(n)
        return err
    CC.misura_fpga, CC.verifica = misura_fpga, verifica_e_conta
    chip, F, k, Lf, s, nf, opz = corse()[o.nome]
    with open(os.path.join(CORSIA, 'rifai.sh')) as h:    # `corse` lascia scritto $TUTTE; vincolo.py e prova_da_capo.py mettono loro la variante
        tutte = re.search(r'^TUTTE=(\S+)$', h.read(), re.M).group(1)
    opz = [tutte if x == '$TUTTE' else x for x in opz]
    with open(chip, 'rb') as h, open(os.path.join(CORSIA, 'risultati', o.nome + '.json')) as g:
        pubblicata = json.load(g)
        if hashlib.sha256(h.read()).hexdigest()[:16] != pubblicata['sha']:
            raise SystemExit(f'{chip}: non è il chip pubblicato')
    with tempfile.TemporaryDirectory() as tmp:
        if o.vincolo or o.da_capo:                       # i due programmi scrivono accanto a sé: si dà loro una cartella finta
            os.makedirs(os.path.join(tmp, 'registri', 'risultati'))
            os.symlink(os.path.realpath(os.path.join(CORSIA, 'risultati')), os.path.join(tmp, 'risultati'))
            for f in ('corsia.v', 'tb_dacapo.sv'):
                os.symlink(os.path.realpath(os.path.join(REGISTRI, f)), os.path.join(tmp, 'registri', f))
        if o.vincolo:
            import vincolo
            vincolo.QUI = os.path.join(tmp, 'registri')
            sys.argv = ['vincolo.py', o.nome, '--forma', o.vincolo, '--ncop', str(o.ncop)]
            vincolo.main()
            nome = f'vincolo-{o.nome}-{o.vincolo}-n{o.ncop}.json'
            with open(os.path.join(tmp, 'registri', 'risultati', nome)) as h:
                r = json.load(h)['fpga'][0]
            col = [('vincolo ' + c, r[v]) for c, v in (('lista', 'vcpl_lista'), ('B1', 'vcpl_b1'), ('B2', 'vcpl_b2')) if r[v] is not None]
            with open(os.path.join(REGISTRI, 'risultati', nome)) as h:
                pub = json.load(h)['fpga'][0]
            uguale = senza_tempi(pub) == senza_tempi(r)
        elif o.da_capo:
            import prova_da_capo
            prova_da_capo.QUI = os.path.join(tmp, 'registri')
            src, fissa = inspect.getsource(prova_da_capo.main), "f'/tmp/da_capo_{a.nome}'"     # cartella fissa: due prove insieme si rovinano
            assert src.count(fissa) == 1
            exec(src.replace(fissa, repr(os.path.join(tmp, 'verilator'))), prova_da_capo.__dict__)
            sys.argv = ['prova_da_capo.py', o.nome]
            try:
                prova_da_capo.main()
            except SystemExit as e:
                esce = e.code
            nome = f'da-capo-{o.nome}.txt'
            with open(os.path.join(tmp, 'registri', 'risultati', nome)) as h:
                testo = h.read()
            with open(os.path.join(REGISTRI, 'risultati', nome)) as h:
                uguale = h.read() == testo
            col = [('da capo ' + c, n['vcpl']) for c, n in zip(('lista', 'B1', 'B2'), trovati)]
            uguale &= len(trovati) == 3 and f"VCPL {trovati[-1]['vcpl']}," in testo      # pubblicato c'è solo il B 2
            for n in trovati[:-1]:
                n['pubblicato'] = False
            trovati[-1]['prova_da_capo'] = {'esce': esce, 'testo': testo.split('\n')[:3]}
        else:
            usc = os.path.join(tmp, 'corsa.json')
            CC.main([chip, F, k, usc, '--Lf', Lf, '--salto', s, '--nf', nf, '--registri'] + list(opz))
            with open(usc) as h:
                js = json.load(h)
            col, uguale = colonne(js), senza_tempi(js['fpga'][0]) == senza_tempi(pubblicata['fpga'][0])
    if not uguale:
        raise SystemExit(f'{etichetta}: la corsa rifatta non è uguale a quella pubblicata')
    if [v for _c, v in col] != [n['vcpl'] for n in trovati]:
        raise SystemExit(f'{etichetta}: colonne {col} e calendari {[n["vcpl"] for n in trovati]}')
    for (c, _v), n in zip(col, trovati):
        n['colonna'] = c
        print(etichetta, c, *(f'{x}={n[x]}' for x in ('vcpl', 'legami', 'legami_spezzati', 'catene', 'catene_spezzate', 'da_a', 'errori_di_verifica',
                                                    'errori_di_verifica_banchi', 'danno', 'con_catene') if x in n), flush=True)
    for x in tsv if o.tsv else ():
        scrivi_tsv(o.tsv, *x)
    os.makedirs(o.o, exist_ok=True)
    with open(os.path.join(o.o, etichetta + '.json'), 'w') as h:
        json.dump({'corsa': etichetta, 'uguale_al_pubblicato': uguale, 'calendari': trovati}, h, indent=1)


if __name__ == '__main__':
    main()
