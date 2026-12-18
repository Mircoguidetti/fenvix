"""Luce giro 4, E2: "corsia veloce". Modello (STIMATO) sul grafo VERO del calendario (MISURATO).

Idea: accanto ai core normali (latenza L = 14 fra un'istruzione e quella che ne usa il risultato) ci sono pochi
core "veloci" con inoltro (latenza Lf). Le istruzioni della catena critica vanno sui core veloci; il resto resta dove è.

Cosa fa: compila il chip con il compilatore della fase 2 (da fuori, come `fase2/analisi/limite_calendario.py`) e
prende i nodi del calendario di ogni FPGA. Poi, a passi: calcola il cammino più lungo del grafo con le durate del
modello (L per i nodi normali, Lf per quelli veloci; gli archi d'ordine 0/1 e i salti di rete restano uguali), prende
i nodi di calcolo di quel cammino e li mette nella corsia veloce; ogni arco fra un nodo veloce e uno normale paga
`--salto` cicli in più (rete fino alla corsia) e un invio (un posto di emissione) al core che produce il valore,
una volta per valore. Si ferma quando il cammino non scende più sotto il limite di carico.

Limite stimato del VCPL dopo il passo = max(cammino del modello, carico dei core normali, limite `core` dei core
normali, (nodi veloci + invii veloci) / nf - 1 + Lf). Il limite `core` è quello di `fase2/analisi/limite_calendario.py`
(regola di Jackson, un nodo per ciclo per core, teste e code dal grafo), calcolato con le latenze del modello (L, Lf,
salto). A zero nodi veloci ridà il limite `core` di `limite_calendario.py` (controllato: `--controllo`).
È un LIMITE, cioè ottimista per la corsia: non conta la rete del toro, non mette "un nodo per ciclo" sui core veloci
e conta Lf anche fra due nodi veloci su core veloci diversi. Il rapporto limite di oggi / limite dopo è quindi un
guadagno MASSIMO (STIMATO); il calendario vero con latenze corte sta più sopra il suo limite che con L 14 (prova E1:
`risultati/tabelle.txt`), quindi il guadagno vero può essere più basso.

Uso: venv/python corsia.py CHIP.fnx F K USCITA.json [--Lf 2] [--nf 8] [--salto 2]
"""
import argparse
import collections
import hashlib
import heapq
import json
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
F2 = os.path.join(QUI, '..', '..', 'fase2')
sys.path[:0] = [os.path.join(F2, 'compilatore'), os.path.join(F2, 'motore'), os.path.join(F2, 'analisi'),
                os.path.join(F2, '..', 'fase1', 'fnxir')]
import calendario  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402

CALCOLO_NO = ('invio', 'copia', 'xinvio')


def ordine_topologico(nodi):
    pred = [z.pred for z in nodi]
    pronti = [z for z in nodi if z.pred == 0]
    out = []
    while pronti:
        z = pronti.pop()
        out.append(z)
        for s, _c in z.succ:
            pred[s.n] -= 1
            if pred[s.n] == 0:
                pronti.append(s)
    assert len(out) == len(nodi)
    return out


def durata(z, L):
    return L + z.h + 1 if z.tipo in ('invio', 'copia') else L


def cammino(nodi, ordine, veloce, L, Lf, salto):
    """cammino più lungo (cicli) e i suoi nodi. Arco z->s con contributo c >= durata(z): è un arco di dato."""
    def lat(z):
        return Lf if z.n in veloce else L

    def contributo(z, s, c):
        if c >= durata(z, L):                         # arco di dato: il successore aspetta il risultato di z
            c = c - L + lat(z)
            if (z.n in veloce) != (s.n in veloce):
                c += salto
        return c
    testa = [0] * len(nodi)
    da = [None] * len(nodi)
    for z in ordine:
        for s, c in z.succ:
            t = testa[z.n] + contributo(z, s, c)
            if t > testa[s.n]:
                testa[s.n], da[s.n] = t, z
    fine, ultimo = max((testa[z.n] + (lat(z) if z.tipo not in ('invio', 'copia') else durata(z, L)), z.n)
                       for z in nodi)
    via, n = [], ultimo
    while n is not None:
        via.append(nodi[n])
        n = da[n].n if da[n] is not None else None
    return fine, via


def jackson(per_core):
    """come limite_calendario.limiti: minimo esatto di max(t + coda) per ogni core da solo, un nodo per ciclo"""
    migliore = 0
    for v in per_core.values():
        v.sort()
        h, i, t, fine = [], 0, 0, 0
        while i < len(v) or h:
            if not h and v[i][0] > t:
                t = v[i][0]
            while i < len(v) and v[i][0] <= t:
                heapq.heappush(h, -v[i][1])
                i += 1
            q = -heapq.heappop(h)
            fine = max(fine, t + q)
            t += 1
        migliore = max(migliore, fine)
    return migliore


def limite_core(nodi, ordine, veloce, L, Lf, salto):
    """limite `core` dei core normali con le latenze del modello (teste e code dal grafo, come limite_calendario)"""
    def lat(z):
        return Lf if z.n in veloce else L

    def contributo(z, s, c):
        if c >= durata(z, L):
            c = c - L + lat(z)
            if (z.n in veloce) != (s.n in veloce):
                c += salto
        return c
    testa = [0] * len(nodi)
    for z in ordine:
        for s, c in z.succ:
            stesso = s.core == z.core and z.n not in veloce and s.n not in veloce
            testa[s.n] = max(testa[s.n], testa[z.n] + contributo(z, s, c), testa[z.n] + 1 if stesso else 0)
    coda = [0] * len(nodi)
    for z in reversed(ordine):
        propria = durata(z, L) if z.tipo in ('invio', 'copia') else lat(z)
        coda[z.n] = max([propria] + [contributo(z, s, c) + coda[s.n] for s, c in z.succ])
    per_core = collections.defaultdict(list)
    for z in nodi:
        if z.n not in veloce:
            per_core[z.core].append((testa[z.n], coda[z.n]))
    return jackson(per_core)


def analizza(nodi, L, Lf, nf, salto, passi=400):
    ordine = ordine_topologico(nodi)
    per_core = collections.Counter(z.core for z in nodi)
    veloce = set()
    righe = []
    for _ in range(passi):
        c, via = cammino(nodi, ordine, veloce, L, Lf, salto)
        resto = collections.Counter(z.core for z in nodi if z.n not in veloce)
        # invii in più: ogni valore che passa fra un nodo normale e uno veloce costa un invio (un posto di emissione)
        # al core che lo produce, una volta per valore (anche se lo leggono più nodi dall'altra parte)
        invii_veloci = 0
        for z in nodi:
            if any(c >= durata(z, L) and ((z.n in veloce) != (s.n in veloce)) for s, c in z.succ):
                if z.n in veloce:
                    invii_veloci += 1
                else:
                    resto[z.core] += 1
        carico = max(resto.values()) - 1 + L
        corsia = (-(-(len(veloce) + invii_veloci) // nf) - 1 + Lf) if veloce else 0
        core = limite_core(nodi, ordine, veloce, L, Lf, salto)
        righe.append(dict(veloci=len(veloce), cammino=c, carico=carico, core=core, corsia=corsia,
                          limite=max(c, carico, core, corsia)))
        nuovi = [z.n for z in via if z.tipo not in CALCOLO_NO and z.n not in veloce]
        if not nuovi or c <= carico:          # spostare la catena abbassa anche le code, quindi il limite `core`
            break
        veloce.update(nuovi)
    return righe, max(per_core.values()) - 1 + L


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('F', type=int)
    a.add_argument('k', type=int)
    a.add_argument('uscita')
    a.add_argument('--L', type=int, default=14)
    a.add_argument('--Lf', type=int, default=2)
    a.add_argument('--nf', type=int, default=8)
    a.add_argument('--salto', type=int, default=2)
    a.add_argument('--controllo', action='store_true', help='confronta il limite a zero nodi veloci con limite_calendario')
    x = a.parse_args()
    testo = open(x.fnx).read()
    sha = hashlib.sha256(testo.encode()).hexdigest()[:16]
    f = fnx.leggi_testo(testo)
    catturati = []       # risultati per FPGA, calcolati subito: il grafo non resta in memoria (Rocket a 64 core)
    originale = calendario._registri

    def avvolta(P, W):
        r = originale(P, W)             # prima il calendario vero (calcola le prio usate dal controllo)
        a = analizza(P.nodi, x.L, x.Lf, x.nf, x.salto)
        if x.controllo:
            import limite_calendario as LC
            cam, car, cor, _q = LC.limiti(P.nodi, x.L)
            assert (a[0][0]['cammino'], a[0][0]['carico'], a[0][0]['core']) == (cam, car, cor), (a[0][0], cam, car, cor)
            print(f'controllo ok: cammino {cam}, carico {car}, core {cor} come limite_calendario')
        catturati.append((P.vcpl, len(P.nodi), a))
        return r
    calendario._registri = avvolta
    _d, _p, info = compila_fpga.compila_fpga(f, x.F, k=x.k, L=x.L, catene=True, sposta=False)
    calendario._registri = originale
    del _d, _p
    out = dict(chip=x.fnx, sha=sha, F=x.F, k=x.k, L=x.L, Lf=x.Lf, nf=x.nf, salto=x.salto, vcpl=info['vcpl'], fpga=[])
    for i, (v, n_nodi, (righe, carico0)) in enumerate(catturati):
        nodi = range(n_nodi)
        r0, rf = righe[0], min(righe, key=lambda r: r['limite'])
        out['fpga'].append(dict(vcpl=v, nodi=len(nodi), limite_oggi=r0['limite'], migliore=rf,
                                guadagno_limite=round(r0['limite'] / rf['limite'], 3), passi=righe))
        print(f'FPGA {i}: VCPL {v}, nodi {len(nodi)}, limite oggi {r0["limite"]} (cammino {r0["cammino"]}, '
              f'carico {r0["carico"]}, core {r0["core"]}); con la corsia: {rf}; guadagno sul limite {r0["limite"] / rf["limite"]:.2f}')
    json.dump(out, open(x.uscita, 'w'), indent=1)


if __name__ == '__main__':
    main()
