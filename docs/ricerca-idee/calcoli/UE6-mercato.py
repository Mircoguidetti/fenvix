# Cosa vendiamo e a chi: strato software che porta al FSE 2.0 (CDA2 validato, firmato, pubblicato) i referti
# prodotti dal software gia' in uso in laboratori, centri di diagnostica e poliambulatori PRIVATI.
# Si conta solo: ambulatori e laboratori privati accreditati (OASI 2025, dati 2023) e soldi SSN legati al FSE (Sicilia).
# Ospedali pubblici, medici di famiglia, studi singoli: fuori.
oasi = {  # regione: (totale ambulatori e laboratori 2023, quota privata accreditata 2023) [UE6075 tab. 4.6]
 'Lazio': (783, .71), 'Campania': (1485, .828), 'Puglia': (799, .55), 'Sicilia': (1483, .771), 'Calabria': (440, .58)}
ita_tot, ita_q = 9121, .597
print('Italia ambulatori+lab privati accreditati 2023 ~', round(ita_tot * ita_q))
s = 0
for r, (t, q) in oasi.items():
    n = round(t * q); print(' ', r, n)
    if r in ('Lazio', 'Campania', 'Puglia', 'Sicilia'): s += n
print('Lazio+Campania+Puglia+Sicilia ~', s)
cal = round(440 * .58); print('Calabria privati accreditati ~', cal, '; integrati al FSE al 55% (aprile 2026) ~', round(cal * .55), '; non integrati ~', cal - round(cal * .55))
# Sicilia: parte del budget assegnata con punteggio qualita' (contiene il parametro % referti a FSE) [UE6032, UE3072]
amb, pma, garanzia, locali = 323_906_600, 6_000_000, 1_400_000, 1_200_000
quota = 0.5 * (amb - pma - garanzia - locali)
print('Sicilia: quota annua assegnata col punteggio qualita\' ~ euro', round(quota))
# Lista accreditati: righe ripetute = riconvalide (nuovi tipi o versioni) [UE6011]
import collections, re, sys
rows = [l for l in open(sys.argv[1], encoding='utf-8') if l.startswith('|') and not l.startswith('|---') and not l.startswith('|Fornitore')]
key = collections.Counter()
for l in rows:
    c = [x.strip() for x in l.replace('\\|', '/').strip().strip('|').split('|')]
    key[(c[0].upper().replace(' ', '').replace('_', ''), c[2].upper())] += 1
rip = sum(1 for k in key if key[k] > 1)
print('applicativi (nome fornitore grezzo) con 2 o piu\' righe (riconvalidati)', rip, 'su', len(key))
