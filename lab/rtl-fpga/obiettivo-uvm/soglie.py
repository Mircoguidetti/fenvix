"""Soglie dell'obiettivo 2 (banco UVM vero contro Verilator). Dati in dati.txt. Tutto STIMATO.

1. S minima (nostra velocita' / Verilator) perche' il cliente spenda meno, formula di PREZZI.md sez. 3.3, un test solo,
   senza compilazione: un'ora nostra costa F2 + prezzo + W*ING; gli stessi cicli oggi costano S*(CPU + W*ING).
2. Quanto deve durare il test (ore di Verilator) perche' si ripaghi anche la compilazione in piu', al prezzo medio.
   Si compila sulla macchina CPU e l'ingegnere aspetta con lo stesso W.
   Con l'ora di lancio: l'attesa conta solo dalle 9 alle 17 dal lunedi' al venerdi' (W dell'ora lavorata); prima si
   compila sulla macchina CPU, poi si corre. Su lr10 la compilazione (anche di Verilator) cresce di FL1-FL2 volte; con
   N corse per compilazione ogni corsa ne porta 1/N. "Media dei lanci" = 40 lanci, ogni ora dalle 9 alle 16, lun-ven.
3. Quanto i pacchetti devono alleggerire il banco (R volte meno tempo di CPU) per arrivare a quella S.
   Tempi per ciclo, Verilator di oggi = 1: banco b, chip 1-b; motore k volte piu' veloce; viaggio v.
   a) Verilator con il banco di oggi:       S = 1 / (b/R + (1-b)/k + v)
   b) Verilator con gli stessi pacchetti:   S = (b/R + 1-b) / (b/R + (1-b)/k + v)
   c) motore minimo k sotto cui b) non arriva a S nemmeno con R infinito, a parita' di viaggio.
   d) S con i pacchetti a R = 4 (stima "circa un quarto dei passaggi", g0-u0/agenti/RISULTATI.md), e motore minimo k
      per arrivare a quella S con R = 4.
4. Test di giorni: S minima e prezzo massimo per ogni mezz'ora da 24 a 151 ore, perche' dipendono da dove cade la notte.
   Il costo dei pacchetti nel chip e' messo a 0 da tutte e due le parti.
Rifatto in soglie.awk per bisezione.
"""
import os
d = {}
for r in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'dati.txt')):
    c = r.split('#')[0].split()
    if c:
        d[c[0]] = float(c[1])

def s_min(prezzo, w):
    return (d['F2'] + prezzo + w * d['ING']) / (d['CPU'] + w * d['ING'])

def ore(s, cn):
    oggi = d['CPU'] + d['W'] * d['ING']
    noi = d['F2'] + d['PREZZO'] + d['W'] * d['ING']
    margine = oggi - noi / s
    return (cn - d['CV']) / 3600 * oggi / margine if margine > 0 else None

def r_a(s, b, k, v):
    x = 1 / s - (1 - b) / k - v                              # x = b/R
    return b / x if x > 0 else None

def r_b(s, b, k, v):
    x = ((1 - b) * (1 - s / k) - s * v) / (s - 1)
    return b / x if x > 0 else None

def k_r4(s, b, v):                                       # motore minimo con R = 4, caso b)
    x = (b / 4 + 1 - b) / s - b / 4 - v
    return (1 - b) / x if x > 0 else None

def scrivi(r):
    return 'impossibile' if r is None else ('gia oggi' if r <= 1 else f'{r:.2f}')

def lavorate(t):
    """ore di lavoro fra lunedi' 0:00 e l'ora t (formula chiusa)"""
    sett, r = divmod(t, 168)
    g, h = divmod(r, 24)
    return sett * 40 + min(g, 5) * 8 + (min(max(h - 9, 0), 8) if g < 5 else 0)

def costo(lancio, comp, corsa, tariffa):
    fine = lancio + comp / 3600 + corsa
    return comp / 3600 * d['CPU'] + corsa * tariffa + d['W'] * d['ING'] * (lavorate(fine) - lavorate(lancio))

def vantaggio(lanci, ore_v, s, prezzo, cn, f=1):          # f = scala della compilazione
    """dollari risparmiati dal cliente, media sui lanci"""
    return sum(costo(l, f * d['CV'], ore_v, d['CPU']) - costo(l, f * cn, ore_v / s, d['F2'] + prezzo) for l in lanci) / len(lanci)

LUN9 = [9.0]
TUTTI = [g * 24 + h for g in range(5) for h in range(9, 17)]

def s_calendario(lanci, ore_v, cn, f=1):         # S minima al prezzo medio: scansione a passi di 0,01
    s = 1.0
    while vantaggio(lanci, ore_v, s, d['PREZZO'], cn, f) < 0:
        s += 0.01
        if s > 99:
            return float('inf')
    return s

soglie = [('macchine e attesa, prezzo 0', s_min(0, d['W'])),
          ('macchine, attesa e prezzo medio', s_min(d['PREZZO'], d['W'])),
          ('solo macchine, prezzo 0', s_min(0, 0)),
          ('solo macchine, prezzo medio', s_min(d['PREZZO'], 0))]
for n, s in soglie:
    print(f'S minima, {n}: {s:.3f}')
CASI = (('64 core, 1 corsa', 1, 1, 1), ('lr10, 1 corsa', d['FL1'], d['FL2'], 1), ('lr10, 3 corse', d['FL1'], d['FL2'], 3))
for m in (4, 8):
    for nome, f, g, n in CASI:
        x = [s_calendario(q, m, c, z / n) for q in (LUN9, TUTTI) for c, z in ((d['CN1'], f), (d['CN2'], g))]
        print(f'test di {m} ore, {nome} per compilazione, prezzo medio: S minima lancio alle 9 {x[0]:.1f}-{x[1]:.1f}, media dei lanci {x[2]:.1f}-{x[3]:.1f}')
print(f'compilazione di lr10: {d["CN1"] * d["FL1"] / 3600:.1f}-{d["CN2"] * d["FL2"] / 3600:.1f} ore')
for s in (2.54, 3.0):
    for cn in (d['CN1'], d['CN2']):
        v = [i / 10 for i in range(1, 1681) if vantaggio(LUN9, i / 10, s, d['PREZZO'], cn) > 0]
        buchi = sum(1 for x, y in zip(v, v[1:]) if y - x > 0.15)
        print(f'lancio lunedi alle 9, S {s:.2f}, compilazione {cn:.0f} s, prezzo medio: conviene da {v[0]:.1f} a {v[-1]:.1f} ore di Verilator, interruzioni {buchi}')
for h in (9, 11):
    for nome, f, g, n in CASI:
        riga = []
        for c, z in ((d['CN1'], f), (d['CN2'], g)):
            v = [i / 10 for i in range(1, 1681) if vantaggio([h], i / 10, 2.54, d['PREZZO'], c, z / n) > 0]
            riga.append(f'{v[0]:.1f}-{v[-1]:.1f}' if v else 'nessuna')
        print(f'S 2.54, lancio lunedi alle {h}, {nome} per compilazione: conviene per ore di Verilator {" / ".join(riga)}')
for ore_v in (4, 8, 16.5, 24, 53, 86.5, 151):
    print(f'test di {ore_v:.1f} ore, media dei lanci, prezzo medio: S minima {s_calendario(TUTTI, ore_v, d["CN1"]):.1f}-{s_calendario(TUTTI, ore_v, d["CN2"]):.1f}')
    riga = []
    for s in (2.06, 2.54, 3.0):
        riga.append(f'{vantaggio(TUTTI, ore_v, s, 0, d["CN1"]) / (ore_v / s):.1f}')
    print(f'test di {ore_v:.1f} ore, media dei lanci, compilazione {d["CN1"]:.0f} s: prezzo massimo a S 2.06 / 2.54 / 3.00: {" / ".join(riga)} $/h')
for s in (2.5, 3.0):
    print(f'durata minima del test a S {s:.1f}, compilazione compresa: {ore(s, d["CN1"]):.1f}-{ore(s, d["CN2"]):.1f} ore di Verilator')
print(f'quota del banco sopra cui S {soglie[2][1]:.3f} si puo raggiungere contro il banco di oggi, k 3: {1 - d["K"] / soglie[2][1]:.3f}')
for k in (d['K'],):
    for b in (0.2, 0.5, 0.9):
        print(f'k {k:.2f}, banco {b:.0%}: a segnali S {1 / (b + (1 - b) / k):.2f}, tetto con motore infinito {1 / b:.2f}')
        for v in (0.0, d['RT'] / d['NT'], d['RT']):
            u = v * (1 - b) / d['TVER']
            for n, s in soglie[1:3]:
                print(f'  viaggio {v:.1f} us per ciclo, S {s:.3f}: R contro il banco di oggi {scrivi(r_a(s, b, k, u))}; '
                      f'contro gli stessi pacchetti {scrivi(r_b(s, b, k, u))}')
for s in (soglie[1][1], 2.45):
  for v in (0.0, d['RT'] / d['NT'], d['RT']):
      print(f'viaggio {v:.1f} us per ciclo: motore minimo per S {s:.3f} contro gli stessi pacchetti {1 / (1 / s - v / d["TVER"]):.3f}')
s = 2.45
for k in (2.6, 3.0):
    for b in (0.2, 0.5, 0.6):
        u = [(1 - b) * v / d['TVER'] for v in (0.0, d['RT'] / d['NT'], d['RT'])]
        print(f'k {k:.1f}, banco {b:.0%}, viaggio 0 / {d["RT"] / d["NT"]:.1f} / {d["RT"]:.1f}: S a R 4 contro gli stessi pacchetti '
              + ' / '.join(f'{(b / 4 + 1 - b) / (b / 4 + (1 - b) / k + x):.2f}' for x in u)
              + '; R per S ' + f'{s:.3f} ' + ' / '.join(scrivi(r_b(s, b, k, x)) for x in u))
for b in (0.2, 0.5):
    print(f'banco {b:.0%}, viaggio 0 / {d["RT"] / d["NT"]:.1f} us: motore minimo per S 2.450 con R 4 contro gli stessi pacchetti '
          + ' / '.join(scrivi(k_r4(2.45, b, (1 - b) * v / d['TVER'])) for v in (0.0, d['RT'] / d['NT'])))
for s in (2.54, 2.06):                                   # la compilazione in piu' divisa per il tempo guadagnato a ogni ora
    print(f'lr10, 1 corsa, S {s:.2f}: compilazione compresa siamo in pari nel tempo a '
          + ' / '.join(f'{(c - d["CV"]) * z / 3600 / (1 - 1 / s):.1f}' for c, z in ((d['CN1'], d['FL1']), (d['CN2'], d['FL2']))) + ' ore di Verilator')
print(f'simulatore a pagamento a 1 core sul test da 8 ore di lr10, q1 {d["Q1C"]:.2f} / {d["Q1A"]:.2f} / {d["Q1B"]:.2f}: '
      + ' / '.join(f'{8 * d["V64"] / d["V1"] / q:.1f}' for q in (d['Q1C'], d['Q1A'], d['Q1B'])) + ' ore, solo chip')
for c, z in ((d['CN1'], d['FL1']), (d['CN2'], d['FL2'])):
    v = [i / 10 for i in range(1, 1681) if vantaggio(LUN9, i / 10, 2.68, d['PREZZO'], c, z) > 0]
    print(f'S 2.68, lancio lunedi alle 9, lr10, 1 corsa, compilazione {c * z:.0f} s: conviene per ore di Verilator ' + (f'{v[0]:.1f}-{v[-1]:.1f}' if v else 'nessuna'))
for m in (4, 8):
    print(f'test di {m} ore, media dei lanci, compilazione {d["CN2"]:.0f} s: prezzo massimo a S 2.54 / 3.00: '
          + ' / '.join(f'{vantaggio(TUTTI, m, s, 0, d["CN2"]) / (m / s):.1f}' for s in (2.54, 3.0)) + ' $/h')
giorni = [i / 2 for i in range(48, 303)]
x = [s_calendario(TUTTI, m, c) for m in giorni for c in (d['CN1'], d['CN2'])]
print(f'test da 24 a 151 ore, ogni mezz ora, media dei lanci, prezzo medio: S minima {min(x):.1f}-{max(x):.1f}')
for s in (2.54, 3.0):
    x = [vantaggio(TUTTI, m, s, 0, d['CN1']) / (m / s) for m in giorni]
    print(f'test da 24 a 151 ore, ogni mezz ora, media dei lanci, compilazione {d["CN1"]:.0f} s: prezzo massimo a S {s:.2f} da {min(x):.1f} a {max(x):.1f} $/h')
