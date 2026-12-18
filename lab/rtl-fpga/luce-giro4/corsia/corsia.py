"""Luce giro 4, E2: "corsia veloce". Modello (STIMATO) sul grafo VERO del calendario (MISURATO).

Idea: accanto ai core normali (latenza L = 14 fra un'istruzione e quella che ne usa il risultato) ci sono pochi
core "veloci" con inoltro (latenza Lf). Le istruzioni della catena critica vanno sui core veloci; il resto resta dove è.

Cosa fa: compila il chip con il compilatore della fase 2 (da fuori, come `fase2/analisi/limite_calendario.py`) e
prende i nodi del calendario di ogni FPGA. Poi, a passi: calcola il cammino più lungo del grafo con le durate del
modello (L per i nodi normali, Lf per quelli veloci; gli archi d'ordine 0/1 e i salti di rete restano uguali), prende
i nodi di calcolo di quel cammino e li mette nella corsia veloce; ogni arco fra un nodo veloce e uno normale paga
`--salto` cicli in più (rete fino alla corsia) e un invio (un posto di emissione) al core che produce il valore,
una volta per valore. Quando il cammino non comanda più, sposta il cammino più lungo che passa per il nodo che tiene
alto il limite `core`; si ferma quando il limite non scende più (vedi `analizza`).

Limite stimato del VCPL dopo il passo = max(cammino del modello, carico dei core normali, limite `core` dei core
normali, (nodi veloci + invii veloci) / nf - 1 + Lf). Il limite `core` è quello di `fase2/analisi/limite_calendario.py`
(regola di Jackson, un nodo per ciclo per core, teste e code dal grafo), calcolato con le latenze del modello (L, Lf,
salto). A zero nodi veloci ridà il limite `core` di `limite_calendario.py` (controllato: `--controllo`).
È un LIMITE, cioè ottimista per la corsia: non conta la rete del toro e non mette "un nodo per ciclo" sui core
veloci. Nessun calendario con la corsia scende sotto il limite, quindi VCPL di oggi / limite dopo è il guadagno
MASSIMO del modello (STIMATO; `guadagno_massimo`); `guadagno_limite` è limite di oggi / limite dopo; il calendario vero con latenze corte sta più sopra il suo limite che con L 14 (prova E1:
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
    da = [None] * len(nodi)                 # predecessore sul cammino più lungo (solo archi del grafo)
    for z in ordine:
        for s, c in z.succ:
            stesso = s.core == z.core and z.n not in veloce and s.n not in veloce
            t = testa[z.n] + contributo(z, s, c)
            if t > testa[s.n]:
                da[s.n] = z
            testa[s.n] = max(testa[s.n], t, testa[z.n] + 1 if stesso else 0)
    coda = [0] * len(nodi)
    va = [None] * len(nodi)                 # successore sul cammino più lungo
    for z in reversed(ordine):
        coda[z.n] = durata(z, L) if z.tipo in ('invio', 'copia') else lat(z)
        for s, c in z.succ:
            v = contributo(z, s, c) + coda[s.n]
            if v > coda[z.n]:
                coda[z.n], va[z.n] = v, s
    per_core = collections.defaultdict(list)
    for z in nodi:
        if z.n not in veloce:
            per_core[z.core].append((testa[z.n], coda[z.n]))
    return jackson(per_core), testa, coda, da, va


def cammino_per_nodo(nodi, veloce, testa, coda, da, va):
    """il cammino più lungo che passa per il nodo di calcolo normale con testa + coda più grande (quello che tiene
    alto il limite `core` quando il cammino non comanda più)"""
    cand = [z for z in nodi if z.n not in veloce and z.tipo not in CALCOLO_NO]
    if not cand:
        return []
    z0 = max(cand, key=lambda z: testa[z.n] + coda[z.n])
    via, n = [], z0
    while n is not None:
        via.append(n)
        n = da[n.n]
    n = va[z0.n]
    while n is not None:
        via.append(n)
        n = va[n.n]
    return via


def analizza(nodi, L, Lf, nf, salto, passi=400, pazienza=15):
    """Passo goloso: finché comanda il cammino si sposta il cammino più lungo; dopo, il cammino più lungo che passa
    per il nodo normale con testa + coda più grande. Si ferma quando il limite non scende da `pazienza` passi, quando
    comanda la corsia (altri nodi veloci la caricano di più) o quando non resta niente da spostare."""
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
        core, testa, coda, da, va = limite_core(nodi, ordine, veloce, L, Lf, salto)
        limite = max(c, carico, core, corsia)
        righe.append(dict(veloci=len(veloce), cammino=c, carico=carico, core=core, corsia=corsia, limite=limite))
        migliore = min(r['limite'] for r in righe)
        if corsia == limite or all(r['limite'] > migliore for r in righe[-pazienza:]) and len(righe) > pazienza:
            break
        if c < limite:                        # comanda `core` o il carico: il cammino che tiene alto `core`
            via = cammino_per_nodo(nodi, veloce, testa, coda, da, va)
        nuovi = [z.n for z in via if z.tipo not in CALCOLO_NO and z.n not in veloce]
        if not nuovi:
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
                                guadagno_limite=round(r0['limite'] / rf['limite'], 3),
                                guadagno_massimo=round(v / rf['limite'], 3), passi=righe))
        print(f'FPGA {i}: VCPL {v}, nodi {len(nodi)}, limite oggi {r0["limite"]} (cammino {r0["cammino"]}, '
              f'carico {r0["carico"]}, core {r0["core"]}); con la corsia: {rf}; guadagno sul limite {r0["limite"] / rf["limite"]:.2f}, '
              f'massimo (VCPL oggi / limite) {v / rf["limite"]:.2f}')
    json.dump(out, open(x.uscita, 'w'), indent=1)


if __name__ == '__main__':
    main()
