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
  7. Si stampa anche quanto spesso il punto 5 darebbe "passa" per caso, se A2 non cambiasse niente (STIMATO, con una
     simulazione a seme fisso, vedi per_caso): due rumori presi da oggi, quello dell'ordine dei registri (sa, da oggi
     (a), stessa divisione) e quello del seme di KaHyPar (sb, da oggi (b), divisioni diverse). Non cambia il verdetto.
     Si avvisa se un insieme ha 3 VCPL uguali (vuol dire che il rimescolamento non ha cambiato niente: senza rumore
     d'ordine il "per caso" sale, circa al 18 % secondo il giro 6).
Uso: python3 -I verdetto.py FILE [dati.txt]   (esce con 2 se l'ingresso non è completo)
"""
import math
import os
import random
import statistics
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
DATI = os.path.join(QUI, '..', '..', 'fase2', 'numeri', 'dati.txt')
ATTESI = {('oggi', 'a'): ['a0', 'a1', 'a2'], ('oggi', 'b'): ['s2', 's3'],
          ('A2', 'a'): ['a0', 'a1', 'a2'], ('A2', 'b'): ['s1', 's2', 's3']}


def ferma(msg):
    print(f'INGRESSO SBAGLIATO: {msg}')
    sys.exit(2)


def ciclo_ns(dati):
    try:
        righe = open(dati).read().splitlines()
    except OSError as e:
        ferma(f'non si legge {dati}: {e}')
    for r in righe:
        p = r.split()
        if p and p[0] == 'obiettivo_hz':
            try:
                hz = float(p[1])
            except (ValueError, IndexError):
                ferma(f'obiettivo_hz non valido in {dati}')
            if not math.isfinite(hz) or hz <= 0:
                ferma(f'obiettivo_hz deve essere un numero positivo, in {dati} vale {p[1]}')
            return 1e9 / hz
    ferma(f'manca obiettivo_hz in {dati}')


def leggi(nome):
    righe = {}
    try:
        testo = open(nome).read().splitlines()
    except OSError as e:
        ferma(f'non si legge {nome}: {e}')
    for n, r in enumerate(testo, 1):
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
        if not all(math.isfinite(x) for x in v):
            ferma(f'riga {n}: numero non finito (nan o inf)')
        if v[0] <= 0 or v[1] < 0 or v[1] > v[2]:
            ferma(f'riga {n}: VCPL non positivo, t_x negativo o t_x leggero più alto del pesante')
        righe[(c, k, d, i)] = v
    for k in ('80', '96'):
        for (c, d), ids in ATTESI.items():
            got = sorted(i for (c2, k2, d2, i) in righe if (c2, k2, d2) == (c, k, d))
            if got != sorted(ids):
                ferma(f'{c} k {k} ({d}): attese le compilazioni {ids}, trovate {got}')
    return righe


def margini(righe, ciclo, c, k, d):
    ids = (['a0'] if (c, d) == ('oggi', 'b') else []) + ATTESI[(c, d)]     # oggi (b): a0 per prima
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


def rumori(oa, ob):
    """punto 7: sa = deviazione dei 3 margini pesanti di oggi (a) (una divisione, cambia solo l'ordine dei registri);
    sb = quanto in più varia oggi (b) (a0, s2, s3: tre divisioni), sb^2 = dev(b)^2 - sa^2, mai sotto 0. Tre valori
    per insieme: è una stima grossolana, ed è per questo che il numero è STIMATO."""
    da = statistics.stdev(m[0] for m in oa)
    db = statistics.stdev(m[0] for m in ob)
    return da, math.sqrt(max(0.0, db * db - da * da))


def per_caso(oa, ob, prove=100000, seme=1):
    """punto 7: quante volte il punto 5 darebbe 'passa' se A2 fosse uguale a oggi. Modello (lo stesso del giro 6,
    docs/rtl-fpga/fase3a/a2/gstack/06-plan-eng-review.md, nullo.py): margine pesante = M + q + e, con q il rumore
    della divisione (normale, deviazione sb) ed e quello dell'ordine (normale, deviazione sa); la legge normale è una
    scelta, non una misura.
      oggi (a) = q1 + e, tre volte (divisione di oggi fissata); oggi (b) = la prima di (a) e due divisioni nuove;
      A2 (a) = q1 + e, tre volte (A2 (a) usa la stessa divisione di oggi); A2 (b) = tre divisioni nuove.
    Il margine leggero si muove con il pesante (stessa divisione, stesso rumore): uno scarto fisso fra i due non
    cambia nessun giudizio, quindi si usa lo stesso numero per tutti e due. Per lo stesso motivo M non conta e si
    prende 0. Se sa = sb = 0 tutti i margini sono uguali e il risultato è 0."""
    sa, sb = rumori(oa, ob)
    r = random.Random(seme)
    mg = lambda x: (x, x)
    n = 0
    for _ in range(prove):
        q1, q2, q3 = r.gauss(0, sb), r.gauss(0, sb), r.gauss(0, sb)
        xa = [mg(q1 + r.gauss(0, sa)) for _ in range(3)]
        xb = [xa[0], mg(q2 + r.gauss(0, sa)), mg(q3 + r.gauss(0, sa))]
        oggi = xa if scegli(xa, xb) == 'a' else xb
        a2a = [mg(q1 + r.gauss(0, sa)) for _ in range(3)]
        a2b = [mg(r.gauss(0, sb) + r.gauss(0, sa)) for _ in range(3)]
        if passa(oggi, a2a, a2b)[0]:
            n += 1
    return n / prove, sa, sb


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(2)
    ciclo = ciclo_ns(sys.argv[2] if len(sys.argv) > 2 else DATI) / 1000      # µs
    righe = leggi(sys.argv[1])
    righe = {key: (v[0], v[1] / 1000, v[2] / 1000) for key, v in righe.items()}   # t_x in µs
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
        for (c, d), ids in ATTESI.items():
            vs = {righe[(c, k, d, i)][0] for i in ids}
            if len(ids) == 3 and len(vs) == 1:
                print(f'  AVVISO: {c} ({d}) a k {k} ha 3 VCPL uguali: il rimescolamento non ha cambiato niente?')
        p, sa, sb = per_caso(m[('oggi', 'a')], m[('oggi', 'b')])
        print(f'  "passa" per caso se A2 non cambiasse niente: {100 * p:.1f} % (STIMATO, simulazione con seme 1; '
              f'rumore d\'ordine sa = {sa:.4g}, rumore del seme sb = {sb:.4g})')
    print('VERDETTO: ' + ('A2 tiene' if tutti else 'piano B'))


if __name__ == '__main__':
    main()
