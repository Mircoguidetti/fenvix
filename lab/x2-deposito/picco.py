#!/usr/bin/env python3
"""X2 prova: quanto si abbassa il picco di un deposito di veicoli elettrici se la ricarica
viene programmata (stessa energia, stesse ore di sosta) invece di partire subito alla potenza piena.

Dati: Leeds City Council, "EV Fleet Chargepoint use" (data.gov.uk / Data Mill North, OGL v3).
Cosa si conta: per ogni sito (deposito), il picco di potenza (kW, media su 15 minuti)
  A) ricarica non gestita: ogni sessione carica a P kW dal momento in cui si attacca finché ha preso i kWh misurati;
  B) ricarica gestita: il picco minimo che consegna gli stessi kWh dentro la finestra attacco-stacco.
     B_su = limite superiore (simulazione EDF con tetto C, ricerca binaria su C)  -> un programma che esiste davvero
     B_giu = limite inferiore (per ogni finestra [a,b]: energia delle sessioni tutte dentro la finestra / durata)
  C) connessione flessibile (stile PG&E Flex Connect / SCE LCMS): tetto pieno = A fuori fascia,
     tetto minimo possibile nella fascia 16:00-21:00 (ricerca binaria, EDF).
Ipotesi (non verificate): potenza del caricatore P = 7.4 kW (AC monofase tipico) e, in alternativa, 22 kW;
  se una sessione ha preso più energia di P*sosta, per quella sessione P = energia/sosta.
Uso: python3 -I picco.py dati/depot_2023.csv
"""
import csv, sys, datetime as dt, collections

SLOT = 0.25  # ore (15 minuti)

def leggi(path):
    rows = list(csv.reader(open(path, encoding='utf-8-sig')))
    out = []
    for r in rows[1:]:
        try:
            a = dt.datetime.strptime(r[1] + ' ' + r[2], '%d/%m/%Y %H:%M:%S')
            b = dt.datetime.strptime(r[3] + ' ' + r[4], '%d/%m/%Y %H:%M:%S')
            e = float(r[9])
        except (ValueError, IndexError):
            continue
        if e <= 0 or b <= a:
            continue
        sito = r[10].split(',')[0].strip()
        out.append((sito, r[0], a, b, e))
    return out

def a_slot(sess, t0):
    """converte in slot interi [s, f) e energia."""
    res = []
    for (_, _, a, b, e) in sess:
        s = int((a - t0).total_seconds() // (SLOT * 3600))
        f = int((b - t0).total_seconds() // (SLOT * 3600))
        if f <= s:
            f = s + 1
        res.append((s, f, e))
    return res

def picco_non_gestito(js, P):
    carico = collections.defaultdict(float)
    for (s, f, e) in js:
        p = max(P, e / ((f - s) * SLOT))
        rest, t = e, s
        while rest > 1e-9 and t < f:
            q = min(rest, p * SLOT)
            carico[t] += q / SLOT
            rest -= q
            t += 1
    return max(carico.values()) if carico else 0.0

def edf_ok(js, P, cap_fn):
    """simula slot per slot: tetto cap_fn(t) kW, ogni sessione max p kW, priorità alla scadenza più vicina."""
    import heapq
    ev = sorted(range(len(js)), key=lambda i: js[i][0])
    rest = [js[i][2] for i in range(len(js))]
    pmax = [max(P, js[i][2] / ((js[i][1] - js[i][0]) * SLOT)) for i in range(len(js))]
    if not js:
        return True
    t = js[ev[0]][0]
    tend = max(j[1] for j in js)
    k = 0
    heap = []
    while t < tend:
        while k < len(ev) and js[ev[k]][0] <= t:
            i = ev[k]; heapq.heappush(heap, (js[i][1], i)); k += 1
        if not heap and k < len(ev):
            t = js[ev[k]][0]; continue
        budget = cap_fn(t) * SLOT
        tenuti = []
        while heap and budget > 1e-9:
            f, i = heapq.heappop(heap)
            if f <= t:
                if rest[i] > 1e-6:
                    return False
                continue
            q = min(rest[i], pmax[i] * SLOT, budget)
            rest[i] -= q; budget -= q
            if rest[i] > 1e-6:
                tenuti.append((f, i))
        for x in tenuti:
            heapq.heappush(heap, x)
        # controlla scadenze mancate
        nuovo = []
        for (f, i) in heap:
            if f <= t + 1 and rest[i] > 1e-6:
                return False
            if rest[i] > 1e-6:
                nuovo.append((f, i))
        heap = nuovo; heapq.heapify(heap)
        t += 1
    return all(r <= 1e-6 for r in rest)

def cerca(lo, hi, ok):
    for _ in range(40):
        mid = (lo + hi) / 2
        if ok(mid):
            hi = mid
        else:
            lo = mid
    return hi

def limite_inferiore(js):
    best = 0.0
    starts = sorted(set(j[0] for j in js))
    byf = sorted(js, key=lambda j: j[1])
    for a in starts:
        dentro = [j for j in byf if j[0] >= a]
        acc = 0.0
        for (s, f, e) in dentro:
            acc += e
            best = max(best, acc / ((f - a) * SLOT))
    return best

def main():
    sess = leggi(sys.argv[1])
    t0 = min(x[2] for x in sess).replace(hour=0, minute=0, second=0)
    siti = collections.defaultdict(list)
    for x in sess:
        siti[x[0]].append(x)
    print('sito;sessioni;caricatori;kWh;P_kW;A_non_gestito_kW;B_gestito_su_kW;B_gestito_giu_kW;riduzione_%;C_tetto_16_21_kW')
    for sito, ss in sorted(siti.items(), key=lambda kv: -len(kv[1])):
        if len(ss) < 30:
            continue
        js = a_slot(ss, t0)
        ncar = len(set(x[1] for x in ss))
        ekwh = sum(x[4] for x in ss)
        for P in (7.4, 22.0):
            A = picco_non_gestito(js, P)
            B = cerca(0.0, A, lambda c: edf_ok(js, P, lambda t: c))
            L = limite_inferiore(js)
            def fascia(t, c):
                h = (t % 96) / 4.0
                return c if 16 <= h < 21 else A
            C = cerca(0.0, A, lambda c: edf_ok(js, P, lambda t: fascia(t, c)))
            print(f'{sito};{len(ss)};{ncar};{ekwh:.0f};{P};{A:.1f};{B:.1f};{L:.1f};{100*(1-B/A):.0f};{C:.1f}')

if __name__ == '__main__':
    main()
