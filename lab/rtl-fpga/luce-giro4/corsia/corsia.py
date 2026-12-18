"""Luce giro 4, E2: "corsia veloce". Modello (STIMATO) sul grafo VERO del calendario (MISURATO).

Idea: accanto ai core normali (latenza L = 14 fra un'istruzione e quella che ne usa il risultato) ci sono pochi
core "veloci" con inoltro (latenza Lf). Le istruzioni della catena critica vanno sui core veloci; il resto resta dove è.

Cosa fa: compila il chip con il compilatore della fase 2 (da fuori, come `fase2/analisi/limite_calendario.py`) e
prende i nodi del calendario di ogni FPGA. Poi, a passi (vedi `analizza`), sceglie i nodi di calcolo da mettere nella
corsia: il cammino più lungo quando comanda il cammino, altrimenti il cammino più lungo che passa per il core che
frena. Latenze del modello: vedi `Modello` (Lf per i nodi veloci, `salto` fra corsia e core normali, inoltro diretto
degli invii dei valori veloci). Ogni valore che passa fra corsia e core normali costa un invio a chi lo produce.

Limite del VCPL per un insieme di nodi veloci = max(cammino, carico dei core normali, limite `core` dei core normali,
(nodi veloci + invii della corsia) / nf - 1 + Lf). Il limite `core` è quello di `fase2/analisi/limite_calendario.py`
(regola di Jackson, un nodo per ciclo per core, teste e code dal grafo) con le latenze del modello. A zero nodi
veloci ridà cammino, carico e core di `limite_calendario.py` (controllato: `--controllo`).
Il limite è ottimista per la corsia: non conta la rete del toro, non mette "un nodo per ciclo" sui core veloci e
conta Lf anche fra due nodi veloci su core veloci diversi, non conta le copie delle parole di stato lette dalla
corsia. (A sfavore della corsia: alcuni invii contati due volte.) Nessun calendario con QUEL insieme di nodi veloci scende
sotto il suo limite, a parte gli invii contati due volte (pochi cicli). Il passo goloso non trova per forza l'insieme migliore: VCPL di oggi / limite del migliore
insieme trovato (`guadagno_trovato`) è un guadagno che il modello raggiunge, non il suo tetto (un insieme migliore
può dare di più). Il calendario vero con latenze corte sta più sopra il suo limite che con L 14 (prova E1:
`risultati/tabelle.txt`), quindi il guadagno vero può essere più basso del trovato.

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


class Modello:
    """Le latenze del modello per un insieme di nodi veloci.

    - nodo normale: L (invio e copia: L + h + 1, come il calendario);
    - nodo veloce: Lf; un arco di dato fra un nodo veloce e uno normale paga `salto` in più;
    - un invio o una copia il cui valore viene da un nodo veloce lo fa la corsia (inoltro diretto): l'arco dal
      produttore costa Lf, gli archi in uscita 0 verso un nodo veloce e `salto` verso un nodo normale. Conta nel
      carico della corsia come un invio, non nel core normale.
    Gli archi d'ordine (contributo 0 o 1, sotto la durata del nodo) restano come sono."""

    def __init__(self, nodi, L, Lf, salto):
        self.nodi, self.L, self.Lf, self.salto = nodi, L, Lf, salto
        self.produttore = {}
        for z in nodi:
            for s, c in z.succ:
                if s.tipo in ('invio', 'copia') and c >= durata(z, L):
                    self.produttore[s.n] = z.n

    def imposta(self, veloce):
        self.veloce = veloce
        self.inoltro = {i for i, p in self.produttore.items() if p in veloce}
        self.corsia = veloce | self.inoltro          # nodi che non stanno sui core normali

    def contributo(self, z, s, c):
        if c < durata(z, self.L):                     # arco d'ordine
            return c
        if z.n in self.inoltro:
            return 0 if s.n in self.corsia else self.salto
        if z.n in self.veloce:
            c = c - self.L + self.Lf
        return c + (self.salto if (z.n in self.corsia) != (s.n in self.corsia) else 0)

    def propria(self, z):
        if z.n in self.inoltro:
            return self.salto
        if z.n in self.veloce:
            return self.Lf
        return durata(z, self.L)


def cammino(M, ordine):
    """cammino più lungo (cicli) con le latenze del modello, e i suoi nodi"""
    nodi = M.nodi
    testa = [0] * len(nodi)
    da = [None] * len(nodi)
    for z in ordine:
        for s, c in z.succ:
            t = testa[z.n] + M.contributo(z, s, c)
            if t > testa[s.n]:
                testa[s.n], da[s.n] = t, z
    fine, ultimo = max((testa[z.n] + M.propria(z), z.n) for z in nodi)
    via, n = [], ultimo
    while n is not None:
        via.append(nodi[n])
        n = da[n].n if da[n] is not None else None
    return fine, via


def jackson_uno(v):
    """come limite_calendario.limiti, per un core: minimo esatto di max(t + coda), un nodo per ciclo"""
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
    return fine


def limite_core(M, ordine):
    """limite `core` dei core normali con le latenze del modello (teste e code dal grafo, come limite_calendario).
    Rende anche il core che lo dà, teste, code e i cammini più lunghi (da: predecessore, va: successore)."""
    nodi = M.nodi
    testa = [0] * len(nodi)
    da = [None] * len(nodi)
    for z in ordine:
        for s, c in z.succ:
            t = testa[z.n] + M.contributo(z, s, c)
            if t > testa[s.n]:
                testa[s.n], da[s.n] = t, z
    teste_cal = list(testa)          # con la regola del calendario "+1 dopo un nodo dello stesso core"
    for z in ordine:
        for s, _c in z.succ:
            if s.core == z.core and z.n not in M.corsia and s.n not in M.corsia:
                teste_cal[s.n] = max(teste_cal[s.n], teste_cal[z.n] + 1)
            teste_cal[s.n] = max(teste_cal[s.n], teste_cal[z.n] + M.contributo(z, s, _c))
    coda = [0] * len(nodi)
    va = [None] * len(nodi)
    for z in reversed(ordine):
        coda[z.n] = M.propria(z)
        for s, c in z.succ:
            v = M.contributo(z, s, c) + coda[s.n]
            if v > coda[z.n]:
                coda[z.n], va[z.n] = v, s
    per_core = collections.defaultdict(list)
    for z in nodi:
        if z.n not in M.corsia:
            per_core[z.core].append((teste_cal[z.n], coda[z.n]))
    valori = {c: jackson_uno(v) for c, v in per_core.items()}
    quale = max(valori, key=valori.get) if valori else None
    return (valori[quale] if valori else 0), quale, testa, coda, da, va


def cammino_per_nodo(M, quale, testa, coda, da, va):
    """il cammino più lungo che passa per il nodo di calcolo normale del core `quale` (quello che dà il limite
    `core`) con testa + coda più grande"""
    cand = [z for z in M.nodi if z.n not in M.corsia and z.tipo not in CALCOLO_NO and z.core == quale]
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


def analizza(nodi, L, Lf, nf, salto, passi=1500, pazienza=40):
    """Passo goloso. Se comanda il cammino si sposta il cammino più lungo; altrimenti il cammino più lungo che passa
    per il nodo con testa + coda più grande del core che dà il limite `core` (anche quando comanda il carico). Si ferma (e scrive
    perché in `fermata`) quando: il migliore degli ultimi `pazienza` passi non è sotto il migliore di prima
    ("piatto"); comanda la corsia ("corsia"); non resta niente da spostare ("niente"); `passi` passi ("tetto")."""
    ordine = ordine_topologico(nodi)
    M = Modello(nodi, L, Lf, salto)
    per_core = collections.Counter(z.core for z in nodi)
    veloce = set()
    righe = []
    fermata = 'tetto'
    for _ in range(passi):
        M.imposta(veloce)
        c, via = cammino(M, ordine)
        resto = collections.Counter(z.core for z in nodi if z.n not in M.corsia)
        # un valore che passa fra la corsia e un core normale costa un invio (un posto di emissione) a chi lo
        # produce, una volta per valore; gli invii fatti dalla corsia (inoltro) sono già un invio
        invii_corsia = len(M.inoltro)
        for z in nodi:
            if z.n in M.inoltro:
                continue
            if any(cc >= durata(z, L) and ((z.n in M.corsia) != (s.n in M.corsia)) for s, cc in z.succ):
                if z.n in M.corsia:
                    invii_corsia += 1
                else:
                    resto[z.core] += 1
        carico = max(resto.values()) - 1 + L
        corsia = (-(-(len(veloce) + invii_corsia) // nf) - 1 + Lf) if veloce else 0
        core, quale, testa, coda, da, va = limite_core(M, ordine)
        limite = max(c, carico, core, corsia)
        righe.append(dict(veloci=len(veloce), inoltro=len(M.inoltro), cammino=c, carico=carico, core=core,
                          corsia=corsia, limite=limite))
        if len(righe) > pazienza and (min(r['limite'] for r in righe[-pazienza:]) >=
                                      min(r['limite'] for r in righe[:-pazienza])):
            fermata = 'piatto'
            break
        if veloce and corsia == limite:
            fermata = 'corsia'
            break
        if c < limite:                        # comanda `core` o il carico: il cammino del core che frena
            via = cammino_per_nodo(M, quale, testa, coda, da, va)
        nuovi = [z.n for z in via if z.tipo not in CALCOLO_NO and z.n not in veloce]
        if not nuovi:
            fermata = 'niente'
            break
        veloce.update(nuovi)
    return righe, max(per_core.values()) - 1 + L, fermata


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
    for i, (v, n_nodi, (righe, carico0, fermata)) in enumerate(catturati):
        nodi = range(n_nodi)
        r0, rf = righe[0], min(righe, key=lambda r: r['limite'])
        out['fpga'].append(dict(vcpl=v, nodi=len(nodi), limite_oggi=r0['limite'], migliore=rf,
                                guadagno_limite=round(r0['limite'] / rf['limite'], 3),
                                guadagno_trovato=round(v / rf['limite'], 3), fermata=fermata,
                                passi=righe))
        print(f'FPGA {i}: VCPL {v}, nodi {len(nodi)}, limite oggi {r0["limite"]} (cammino {r0["cammino"]}, '
              f'carico {r0["carico"]}, core {r0["core"]}); con la corsia: {rf}; guadagno sul limite {r0["limite"] / rf["limite"]:.2f}, '
              f'trovato (VCPL oggi / limite) {v / rf["limite"]:.2f}; fermata: {fermata}, passi {len(righe)}')
    json.dump(out, open(x.uscita, 'w'), indent=1)


if __name__ == '__main__':
    main()
