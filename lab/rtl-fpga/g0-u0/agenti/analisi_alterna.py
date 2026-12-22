#!/usr/bin/env python3
# Modo 1 contro modo 3 nelle stesse ripetizioni (corse alternate, giri 3 e 4): per ogni ripetizione B = variante UVM
# meno variante base, con il chip in Verilator (rtl) e con il guscio senza motore (rip); mediane, rapporto delle
# mediane, mediana dei rapporti, rapporti nelle ripetizioni dispari e pari (con alterna_agenti.sh hanno l'ordine
# inverso), velocità su lr10 con la formula di analisi_agenti.py. Con il CSV della prima CPU come secondo argomento
# stampa anche la velocità con T_VER cresciuto come rtl-base fra le due CPU (stesso N). Per il rumore (giro 6): quante
# ripetizioni hanno B3/B1 sotto 1, il guadagno di velocità del modo 3 sul modo 1 con RT 0 dalla mediana dei rapporti, e
# l'intervallo al 95% di quel guadagno con le mediane, ricampionando le ripetizioni (bootstrap, 20.000 volte, seme 1).
# Rifatto in analisi_alterna.awk (il bootstrap lì usa il generatore di awk: l'intervallo cambia di poco).
# Uso: python3 -I analisi_alterna.py misure_alterna.csv [misure_agenti.csv]
import csv, random, statistics, sys
CICLI = 621533; T_VER = 1e6 / 9270; T_NOI = 1e6 / 27800
ATTESA = {'1': '25f95a66e5a3a271', '2': 'a666c9a5ed8bef9d', '4': 'd6cefb2d1a029775', '8': '00ef9d4098959b85'}
VAR = ('rtl-base', 'rtl-uvm17', 'rtl-uvm20', 'rip-base', 'rip-uvm17', 'rip-uvm20')
def valide(nome):
    righe = list(csv.DictReader(open(nome)))
    b = [r for r in righe if r['esito'] == 'OK' and int(r['cicli']) == CICLI and r['impronta'] == ATTESA.get(r['agenti'])]
    return righe, b
righe, buone = valide(sys.argv[1])
print(f'{len(buone)} corse valide su {len(righe)}')
t = {(r['agenti'], r['variante'], r['ripetizione']): float(r['secondi']) / CICLI * 1e6 for r in buone}
base1 = {}
if len(sys.argv) > 2:
    _, b1 = valide(sys.argv[2])
    for n in {r['agenti'] for r in b1}:
        v = [float(r['secondi']) / CICLI * 1e6 for r in b1 if r['agenti'] == n and r['variante'] == 'rtl-base']
        if v: base1[n] = statistics.median(v)
vel = lambda tv, b1, b3: ' / '.join(f'{(tv + b1) / (T_NOI + b3 + rt):.2f}' for rt in (0, 2, 10))
for n in sorted({r['agenti'] for r in righe}, key=int):
    tutte = sorted({r['ripetizione'] for r in righe if r['agenti'] == n}, key=int)
    rip = [k for k in tutte if all((n, v, k) in t for v in VAR)]
    if len(rip) < len(tutte):
        print(f'N={n}: ATTENZIONE, ripetizioni senza tutte le 6 corse valide tolte: '
              f'{sorted(set(tutte) - set(rip), key=int)}')
    if not rip:
        print(f'N={n}: ATTENZIONE, nessuna ripetizione con tutte le 6 corse valide: N saltato')
        continue
    for u in ('uvm17', 'uvm20'):
        b1 = [t[n, f'rtl-{u}', k] - t[n, 'rtl-base', k] for k in rip]
        b3 = [t[n, f'rip-{u}', k] - t[n, 'rip-base', k] for k in rip]
        q = [y / x for x, y in zip(b1, b3)]
        qd = [q[i] for i, k in enumerate(rip) if int(k) % 2 == 1]
        qp = [q[i] for i, k in enumerate(rip) if int(k) % 2 == 0]
        m1, m3 = statistics.median(b1), statistics.median(b3)
        riga = (f'N={n} {u}: {len(rip)} ripetizioni; B modo 1 mediana {m1:.2f} us (da {min(b1):.2f} a {max(b1):.2f}), '
                f'B modo 3 mediana {m3:.2f} us (da {min(b3):.2f} a {max(b3):.2f}); rapporto delle mediane '
                f'{m3 / m1:.3f}; B3/B1 per ripetizione da {min(q):.3f} a {max(q):.3f}, mediana {statistics.median(q):.3f}')
        if qd and qp:
            riga += f' (dispari {statistics.median(qd):.3f}, pari {statistics.median(qp):.3f})'
        sotto = sum(1 for x in q if x < 1)
        gq = (T_NOI + m1) / (T_NOI + statistics.median(q) * m1) - 1
        rnd = random.Random(1); gb = []
        for _ in range(20000):
            ii = [rnd.randrange(len(rip)) for _ in rip]
            gb.append((T_NOI + statistics.median([b1[i] for i in ii])) / (T_NOI + statistics.median([b3[i] for i in ii])) - 1)
        gb.sort()
        riga += (f'; B3/B1 sotto 1 in {sotto} ripetizioni su {len(q)}; guadagno di velocità del modo 3, RT 0: '
                 f'{100 * gq:+.1f}% con la mediana dei rapporti, {100 * ((T_NOI + m1) / (T_NOI + m3) - 1):+.1f}% con le mediane, '
                 f'intervallo al 95% da {100 * gb[499]:+.1f}% a {100 * gb[19499]:+.1f}%')
        riga += f'; velocità lr10 RT 0/2/10 us: modo 3 {vel(T_VER, m1, m3)}, modo 1 {vel(T_VER, m1, m1)}'
        if n in base1:
            mb = statistics.median([t[n, 'rtl-base', k] for k in rip]); f = mb / base1[n]
            riga += (f'; con T_VER x {f:.3f} (rtl-base {mb:.3f} contro {base1[n]:.3f} us/ciclo): modo 3 '
                     f'{vel(T_VER * f, m1, m3)}, modo 1 {vel(T_VER * f, m1, m1)}')
        print(riga)
