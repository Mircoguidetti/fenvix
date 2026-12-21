"""A2, la regola del verdetto (docs/rtl-fpga/fase3a/a2/PIANO-A2.md sez. 3) scritta come programma: un solo modo di
leggerla. Il piano rimanda qui; se il testo e il programma non sono d'accordo, vale il programma.

Ingresso: un file con una riga per compilazione (le righe che cominciano con # si saltano):
    CIRCUITO K DIVISIONE ID VCPL TX_LEGGERO_NS TX_PESANTE_NS
  CIRCUITO: oggi | A2.  K: 80 | 96.  DIVISIONE: a (divisione di oggi fissata) | b (rifatta da KaHyPar).
  ID: a0, a1, a2 per (a) (a0 = ordine dei registri di oggi); s2, s3 (e s1, s2, s3 per A2) per i semi di (b).
  VCPL: della macchina con lo spostamento della fase 2. TX_*: t_x a 8 FPGA in modo PCIM diretto dalla matrice vera
  di quella compilazione (conto/otto.py): leggero = lettore medio, pesante = lettore più carico, scrittore più carico
  in tutti e due, tutto a blocchi da 64 B per coppia.

La regola:
  1. margine = 250 x (ciclo - t_x) / VCPL, ciclo = 1 / obiettivo (fase2/numeri/dati.txt), a precisione piena (niente
     arrotondamenti). Il clock non cambia nessun confronto, perché moltiplica tutti i margini.
  2. Ogni insieme ha esattamente 3 compilazioni. Per oggi (b) sono a0 (la compilazione di (a) con l'ordine di oggi,
     che è la stessa di (b) con il seme 1) più s2 e s3: a0 si conta una volta in (a) e una volta in (b).
  3. campo = (minimo, massimo) dei 3 margini. Confronto di due campi: "meglio" se il minimo di A2 supera il massimo di
     oggi, "peggio" se il massimo di A2 sta sotto il minimo di oggi, "uguale" altrimenti (anche se si toccano).
  4. Divisione di oggi, per ogni k: quella con il minimo più alto nel caso pesante; a parità il massimo più alto; a
     parità (a).
  5. A2 passa a un k se almeno una delle sue due divisioni dà, contro la divisione di oggi del punto 4, "meglio" nel
     caso pesante e non "peggio" nel caso leggero. Tutte e due le divisioni di A2 si possono usare nel compilatore
     ((a) = dividere prima di impacchettare), quindi basta una. Se passano tutte e due, si nomina quella scelta con
     la stessa regola del punto 4.
  6. Verdetto: "A2 tiene" se A2 passa a k 80 e a k 96; altrimenti "piano B".
  7. Si stampa anche quanto spesso il punto 5 darebbe "passa" per caso, se A2 non cambiasse niente (simulazione con
     seme fisso: stessa legge per tutti i margini, rumore preso dalle compilazioni di oggi).
Uso: python3 -I verdetto.py FILE [dati.txt]   (esce con 2 se l'ingresso non è completo)
"""
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
DATI = os.path.join(QUI, '..', '..', 'fase2', 'numeri', 'dati.txt')
ATTESI = {('oggi', 'a'): ['a0', 'a1', 'a2'], ('oggi', 'b'): ['s2', 's3'],
          ('A2', 'a'): ['a0', 'a1', 'a2'], ('A2', 'b'): ['s1', 's2', 's3']}


def ferma(msg):
    print(f'INGRESSO SBAGLIATO: {msg}')
    sys.exit(2)


def ciclo_ns(dati):
    for r in open(dati):
        p = r.split()
        if p and p[0] == 'obiettivo_hz':
            return 1e9 / float(p[1])
    ferma(f'manca obiettivo_hz in {dati}')


def leggi(nome):
    righe = {}
    for n, r in enumerate(open(nome), 1):
        r = r.split('#')[0].split()
        if not r:
            continue
        if len(r) != 7:
            ferma(f'riga {n}: servono 7 campi, ce ne sono {len(r)}')
        c, k, d, i = r[0], r[1], r[2], r[3]
        if c not in ('oggi', 'A2') or k not in ('80', '96') or d not in ('a', 'b'):
            ferma(f'riga {n}: circuito, k o divisione sconosciuti')
        if (c, k, d, i) in righe:
            ferma(f'riga {n}: {c} {k} {d} {i} ripetuta')
        try:
            v = [float(x) for x in r[4:]]
        except ValueError:
            ferma(f'riga {n}: numeri non validi')
        if v[0] <= 0 or v[1] > v[2]:
            ferma(f'riga {n}: VCPL non positivo o t_x leggero più alto del pesante')
        righe[(c, k, d, i)] = v
    for k in ('80', '96'):
        for (c, d), ids in ATTESI.items():
            got = sorted(i for (c2, k2, d2, i) in righe if (c2, k2, d2) == (c, k, d))
            if got != sorted(ids):
                ferma(f'{c} k {k} ({d}): attese le compilazioni {ids}, trovate {got}')
    return righe


def margini(righe, ciclo, c, k, d):
    ids = ATTESI[(c, d)] + (['a0'] if (c, d) == ('oggi', 'b') else [])
    dd = lambda i: 'a' if (c, d, i) == ('oggi', 'b', 'a0') else d
    out = []
    for i in ids:
        v, tl, tp = righe[(c, k, dd(i), i)]
        out.append((250 * (ciclo - tp) / v, 250 * (ciclo - tl) / v))   # (pesante, leggero), clock 250 MHz
    return out


def campo(ms, q):
    x = [m[q] for m in ms]
    return min(x), max(x)


def giudizio(a2, oggi):
    return 'meglio' if a2[0] > oggi[1] else 'peggio' if a2[1] < oggi[0] else 'uguale'


def scegli(ma, mb):
    """punto 4: 'a' o 'b' fra due insiemi di margini."""
    pa, pb = campo(ma, 0), campo(mb, 0)
    if pa[0] != pb[0]:
        return 'a' if pa[0] > pb[0] else 'b'
    if pa[1] != pb[1]:
        return 'a' if pa[1] > pb[1] else 'b'
    return 'a'


def passa(oggi, a2a, a2b):
    """punti 5: (passa, divisione di A2 nominata, giudizi per divisione)."""
    g = {}
    for d, m in (('a', a2a), ('b', a2b)):
        g[d] = (giudizio(campo(m, 0), campo(oggi, 0)), giudizio(campo(m, 1), campo(oggi, 1)))
    ok = [d for d in 'ab' if g[d][0] == 'meglio' and g[d][1] != 'peggio']
    if not ok:
        return False, None, g
    if len(ok) == 2:
        return True, scegli(a2a, a2b), g
    return True, ok[0], g


def per_caso(oggi_tutti, prove=100000, seme=1):
    """punto 7: A2 uguale a oggi. Si pescano 11 compilazioni (5 di oggi, 6 di A2) dalla stessa legge: il t_x e il
    VCPL di una compilazione di oggi presa a caso, con il VCPL moltiplicato per un rumore preso dai rapporti fra i VCPL
    di oggi. Quante volte il punto 5 dà 'passa'."""
    r = random.Random(seme)
    base = [(v, tl, tp) for v, tl, tp in oggi_tutti]
    vs = [b[0] for b in base]
    rel = [v / (sum(vs) / len(vs)) for v in vs]
    ciclo = per_caso.ciclo
    def una():
        v, tl, tp = r.choice(base)
        v = v * r.choice(rel) * r.uniform(0.99, 1.01)
        return 250 * (ciclo - tp) / v, 250 * (ciclo - tl) / v
    n = 0
    for _ in range(prove):
        oa = [una() for _ in range(3)]
        ob = [oa[0], una(), una()]
        oggi = oa if scegli(oa, ob) == 'a' else ob
        if passa(oggi, [una() for _ in range(3)], [una() for _ in range(3)])[0]:
            n += 1
    return n / prove


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(2)
    ciclo = ciclo_ns(sys.argv[2] if len(sys.argv) > 2 else DATI) / 1000      # µs
    righe = leggi(sys.argv[1])
    righe = {key: (v[0], v[1] / 1000, v[2] / 1000) for key, v in righe.items()}   # t_x in µs
    per_caso.ciclo = ciclo
    tutti = True
    for k in ('80', '96'):
        m = {(c, d): margini(righe, ciclo, c, k, d) for c in ('oggi', 'A2') for d in 'ab'}
        so = scegli(m[('oggi', 'a')], m[('oggi', 'b')])
        oggi = m[('oggi', so)]
        ok, d2, g = passa(oggi, m[('A2', 'a')], m[('A2', 'b')])
        tutti = tutti and ok
        print(f'k {k}: divisione di oggi ({so}), campo pesante {campo(oggi, 0)}, leggero {campo(oggi, 1)}')
        for d in 'ab':
            print(f'  A2 ({d}): pesante {campo(m[("A2", d)], 0)} -> {g[d][0]}; leggero {campo(m[("A2", d)], 1)} -> '
                  f'{g[d][1]}')
        print(f'  A2 a k {k}: ' + (f'passa, con la divisione ({d2})' if ok else 'non passa'))
        oggi_tutti = [righe[('oggi', k, 'a', i)] for i in ('a0', 'a1', 'a2')] + \
                     [righe[('oggi', k, 'b', i)] for i in ('s2', 's3')]
        print(f'  "passa" per caso se A2 non cambiasse niente: {100 * per_caso(oggi_tutti):.1f} % (simulazione, seme 1)')
    print('VERDETTO: ' + ('A2 tiene' if tutti else 'piano B'))


if __name__ == '__main__':
    main()
