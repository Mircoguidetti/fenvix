# Quante volte cambiano le regole tecniche del FSE 2.0 (prova che la manutenzione pesa)
# Dati: fonti/UE6016 (registro modifiche specifiche REST Gateway) e fonti/UE6015 (changelog checklist accreditamento)
# Si conta: righe del registro con data, per anno; versioni della checklist; tipi di documento nuovi nella checklist.
import re, sys, collections, datetime
gtw, chk = sys.argv[1], sys.argv[2]
v = []
for l in open(gtw, encoding='utf-8'):
    m = re.match(r'\|\s*(\d+\.\d+)\s*\|\s*(\d{2})/(\d{2})/(\d{2,4})\s*\|', l)
    if m:
        y = int(m.group(4)); y = y + 2000 if y < 100 else y
        v.append((m.group(1), y))
print('versioni specifiche Gateway nel registro', len(v), 'da', v[0][0], 'a', v[-1][0])
c = collections.Counter(y for _, y in v)
for y in sorted(c): print('  anno', y, 'versioni', c[y])
# nota: la riga 2.4 riporta 21/02/2022 ma sta tra 12/12/2022 e 03/03/2023 (refuso probabile: 2023)
k = []
for l in open(chk, encoding='utf-8'):
    m = re.match(r'\|\s*(\d+\.\d+\.\d+)\s*\|\s*(\d{2})/(\d{2})/(\d{4})\s*\|\s*([^|]*)\|', l)
    if m: k.append((m.group(1), datetime.date(int(m.group(4)), int(m.group(3)), int(m.group(2))), m.group(5).strip()))
print('versioni checklist accreditamento', len(k), 'dal', k[0][1], 'al', k[-1][1])
mesi = (k[-1][1] - k[0][1]).days / 30.44
print('  mesi tra prima e ultima', round(mesi, 1), '-> una nuova checklist ogni', round(mesi / (len(k) - 1), 1), 'mesi')
nuovi = []
for _, d, t in k:
    for x in [s.strip() for s in t.split(',')]:
        if x in ('TPI', 'LETT_SCREEN', 'LETT_VACC', 'CCE', 'TELEV', 'REL_CTC'): nuovi.append((x, d))
print('tipi di documento nuovi aggiunti 2026', len(nuovi), nuovi)
# ultimi 24 mesi di registro gateway (dic 2024 - nov 2026)
recenti = [x for x in v if x[1] >= 2025]
print('versioni Gateway 2025-2026', len(recenti))
