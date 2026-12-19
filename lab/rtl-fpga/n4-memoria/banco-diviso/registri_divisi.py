"""Banco diviso (ISA v2, decisione di Mirco del 19/12): la pipeline scrive solo i registri 0..R-Rn-1, la rete (SEND)
solo R-Rn..R-1 (Rn = 256 nel contratto; qui i conti "sta" sono con la metà, Rn = R/2, e rete_parametro.sh li rifà per
ogni Rn dai valori vivi). Compila un chip con il compilatore della fase 2 usato da fuori (nessun suo file cambia) e conta, core per
core, i registri che il programma di oggi (ISA v1) fa scrivere:
  P = registri scritti dalla pipeline (campo rd di ogni istruzione che scrive un registro, tranne SEND)
  N = registri scritti dalla rete (campo rd dei SEND, nel core di arrivo)
  H = registri scritti dall'host (valori iniziali, ingressi, destinazioni degli scambi), fra due Vcycle
  E = P ∩ N (registri scritti da tutte e due: con il banco diviso non possono esistere)
  T = registri usati in tutto (scritti da qualcuno o letti)
Con il banco diviso un programma sta se in ogni core |P| <= R/2, |N| <= R/2, |E| = 0 e i registri restanti (H e i
letti, che possono stare in una metà qualsiasi) entrano nei posti liberi: |P ∪ N ∪ resto| <= R.
Ma un registro si può riusare nel Vcycle: il conto dei registri distinti dice come li sceglie il compilatore di oggi,
non quanti ne servono. Per questo si conta anche, ciclo per ciclo, quanti VALORI sono vivi insieme:
  Pv = massimo dei valori scritti dalla pipeline vivi nello stesso ciclo, Nv = lo stesso per la rete,
  Hv = valori scritti dall'host (vivi per tutto il Vcycle, conto prudente).
Un valore è vivo dal ciclo dopo l'emissione dell'istruzione che lo scrive (il registro è già occupato, ISA §2 punto 5)
fino all'ultima lettura che lo usa; se lo usa il Vcycle dopo (stato RTL, letture prima della scrittura) o l'host a
fine Vcycle (mappa dei nomi), è vivo fino a VCPL e dal ciclo 0 a quella lettura. Un allocatore che sceglie i registri
per metà sta se Pv <= R/2, Nv <= R/2 e Hv <= R - Pv - Nv (gli host si mettono nei posti liberi di tutte e due le metà).
È una stima (STIMATO): sugli archi che girano intorno al Vcycle il massimo dei vivi può non bastare di poco.
Uscite: PREFISSO.tsv (una riga per core) e PREFISSO.txt (riassunto).
Uso (venv della fase 2): python -I registri_divisi.py FILE.fnx --F 8 --k 256 -o PREFISSO
"""
import argparse
import collections
import hashlib
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
F2 = os.path.join(QUI, '..', '..', 'fase2')
sys.path.insert(0, os.path.join(F2, 'compilatore'))
sys.path.insert(0, os.path.join(F2, 'motore'))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import compila_fpga  # noqa: E402
import fnx  # noqa: E402
import isa as ISA  # noqa: E402

REG = {'rd', 'a', 'b', 'c', 'd'}


def posti(x):
    """(fpga, core, registro) da una destinazione del documento (dict o lista)."""
    if isinstance(x, dict):
        return (x.get('fpga', 0), x['core'], x['registro'] if 'registro' in x else x['reg'])
    if len(x) == 3:
        return tuple(x)
    raise ValueError(f'destinazione sconosciuta {x!r}')


def vivi_per_core(doc, prog, tab):
    """(fpga, core) -> (Pv, Nv, Hv): massimo dei valori vivi insieme scritti dalla pipeline e dalla rete, e valori
    scritti dall'host."""
    L, NX, NY, V = doc['L'], doc['NX'], doc['NY'], doc['vcpl']
    ev = collections.defaultdict(lambda: collections.defaultdict(lambda: ([], [])))   # core -> reg -> (scritture, letture)
    for (fp, c), parole in prog.items():
        t = 0
        for w in parole:
            nome, v = ISA.decodifica(tab, w)
            for campo in ('a', 'b', 'c', 'd'):
                if campo in v and campo in REG and not (nome in ('SHL', 'SHR', 'SRA', 'FSHR') and campo == 'k'):
                    ev[(fp, c)][v[campo]][1].append(t)
            if nome == 'SEND':
                x0, y0, x1, y1 = c % NX, c // NX, v['core'] % NX, v['core'] // NX
                h = (x1 - x0) % NX + (y1 - y0) % NY
                ev[(fp, v['core'])][v['rd']][0].append((t + 1, t + L + h + 1, 'N'))
            elif 'rd' in v:
                ev[(fp, c)][v['rd']][0].append((t + 1, t + L, 'P'))
            t += v['n'] if nome == 'NOP' else 1
    host = collections.defaultdict(set)
    for c in doc['core']:
        for r, _v in c['init']:
            host[(c['fpga'], c['core'])].add(r)
    for e in doc['ingressi'].values():
        for lista in e['parole']:
            for x in lista:
                fp, c, r = posti(x)
                host[(fp, c)].add(r)
    for s in doc.get('scambi', []):
        for x in s['destinazioni']:
            fp, c, r = posti(x)
            host[(fp, c)].add(r)
    fine = collections.defaultdict(set)                  # letti dall'host a fine Vcycle (mappa dei nomi)
    for e in doc.get('registri', {}).values():           # padrone e copie: letti a fine Vcycle e dopo lo scambio
        for y in e['padrone'] + [x for copia in e['copie'] for x in copia]:
            fp, c, r = posti(y)
            fine[(fp, c)].add(r)
    for e in doc.get('uscite', {}).values():
        for y in e['parole']:
            fp, c, r = posti(y)
            fine[(fp, c)].add(r)
    out = {}
    for fc in set(ev) | set(host):
        dP, dN = [0] * (V + 3), [0] * (V + 3)
        hv = set(host[fc])
        for r, (scr, let) in ev[fc].items():
            if not scr:
                continue
            scr.sort(key=lambda x: x[1])
            vis = [x[1] for x in scr]
            ultimo = {}                                  # indice della scrittura -> ultima lettura servita
            giro = {}                                    # indice -> ultima lettura servita nel Vcycle dopo
            for tr in let:
                i = None
                for j in range(len(vis) - 1, -1, -1):
                    if vis[j] <= tr:
                        i = j
                        break
                if i is None:                            # valore del Vcycle prima: l'ultima scrittura
                    j = len(vis) - 1
                    giro[j] = max(giro.get(j, -1), tr)
                else:
                    ultimo[i] = max(ultimo.get(i, -1), tr)
            if r in fine[fc]:
                j = len(vis) - 1
                ultimo[j] = V
            for j, (inizio, _vis, chi) in enumerate(scr):
                d = dP if chi == 'P' else dN
                fino = ultimo.get(j, _vis)               # mai letto: occupa fino all'arrivo
                if j in giro:
                    fino = V
                    d[0] += 1
                    d[giro[j] + 1] -= 1
                d[min(inizio, V)] += 1
                d[min(fino, V) + 1] -= 1
        mp = mn = cp = cn = 0
        for i in range(V + 1):
            cp += dP[i]
            cn += dN[i]
            mp, mn = max(mp, cp), max(mn, cn)
        out[fc] = (mp, mn, len(hv))
    return out


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('--F', type=int, default=1)
    a.add_argument('--k', type=int, default=None)
    a.add_argument('-o', required=True)
    a.add_argument('--salva', help='scrive qui (pickle) documento e programma, per il secondo modo (vivi_b.py)')
    o = a.parse_args()
    testo = open(o.fnx).read()
    sha = hashlib.sha256(testo.encode()).hexdigest()[:16]
    f = fnx.leggi_testo(testo)
    del testo
    t0 = time.time()
    doc, prog, _info = compila_fpga.compila_fpga(f, o.F, k=o.k)
    dt = time.time() - t0
    if o.salva:
        import pickle
        with open(o.salva, 'wb') as out:
            pickle.dump({'doc': doc, 'prog': prog}, out)
    tab = ISA.leggi_tabella()
    R = doc['R']
    P, N, H, U = (collections.defaultdict(set) for _ in range(4))
    for (fp, c), parole in prog.items():
        for w in parole:
            nome, v = ISA.decodifica(tab, w)
            for campo in REG & set(v):
                if campo != 'rd':
                    U[(fp, c)].add(v[campo])
            if nome == 'SEND':
                N[(fp, v['core'])].add(v['rd'])
            elif 'rd' in v:
                P[(fp, c)].add(v['rd'])
    for c in doc['core']:
        for r, _v in c['init']:
            H[(c['fpga'], c['core'])].add(r)
    for e in doc['ingressi'].values():
        for lista in e['parole']:
            for x in lista:
                fp, c, r = posti(x)
                H[(fp, c)].add(r)
    for s in doc.get('scambi', []):
        for x in s['destinazioni']:
            fp, c, r = posti(x)
            H[(fp, c)].add(r)
    vivi = vivi_per_core(doc, prog, tab)
    tutti = sorted(set(P) | set(N) | set(H) | set(U))
    mezzo = R // 2
    righe, fuori = [], collections.Counter()
    for fc in tutti:
        p, n, h, u = P[fc], N[fc], H[fc], U[fc]
        e = p & n
        t = p | n | h | u
        resto = t - p - n
        sta = len(p) <= mezzo and len(n) <= mezzo and not e and len(t) <= R
        for nome, cond in (('P>R/2', len(p) > mezzo), ('N>R/2', len(n) > mezzo), ('E>0', bool(e)), ('T>R', len(t) > R)):
            if cond:
                fuori[nome] += 1
        pv, nv, hv = vivi.get(fc, (0, 0, 0))
        sta_v = pv <= mezzo and nv <= mezzo and hv <= R - pv - nv
        righe.append((fc[0], fc[1], len(p), len(n), len(h), len(e), len(resto), len(t), int(sta), pv, nv, hv, int(sta_v)))
    with open(o.o + '.tsv', 'w') as out:
        out.write('fpga\tcore\tP_pipeline\tN_rete\tH_host\tE_entrambi\tresto\tT_totale\tsta\tPv\tNv\tHv\tsta_vivi\n')
        for r in righe:
            out.write('\t'.join(map(str, r)) + '\n')
    mx = lambda i: max(r[i] for r in righe)  # noqa: E731
    with open(o.o + '.txt', 'w') as out:
        out.write(f'# registri_divisi.py {o.fnx} --F {o.F} --k {o.k}\n')
        out.write(f'sha256 FNX-IR {sha}; R {R}; core {len(righe)}; compilazione {dt:.0f} s\n')
        out.write(f'massimo per core: P {mx(2)}, N {mx(3)}, H {mx(4)}, E {mx(5)}, T {mx(7)}\n')
        out.write(f'core che non stanno nel banco diviso: {sum(1 for r in righe if not r[8])} su {len(righe)}; '
                  f'motivi {dict(fuori)}\n')
        out.write(f'VALORI VIVI insieme, massimo per core: Pv {mx(9)}, Nv {mx(10)}, Hv {mx(11)}; core che non stanno '
                  f'con un allocatore per metà: {sum(1 for r in righe if not r[12])} su {len(righe)} '
                  f'(Pv > {mezzo}: {sum(1 for r in righe if r[9] > mezzo)}, Nv > {mezzo}: '
                  f'{sum(1 for r in righe if r[10] > mezzo)}, Hv troppi: '
                  f'{sum(1 for r in righe if r[9] <= mezzo and r[10] <= mezzo and r[11] > R - r[9] - r[10])})\n')
        q = sorted(r[2] for r in righe)
        out.write(f'P: mediana {q[len(q) // 2]}, 99° percentile {q[int(len(q) * 0.99)]}; core con P > {mezzo}: '
                  f'{sum(1 for x in q if x > mezzo)}\n')
    print(open(o.o + '.txt').read(), end='')
    return 0


if __name__ == '__main__':
    sys.exit(main())
