# Conta la lista ufficiale dei software convalidati al Gateway FSE 2.0 (fase 1)
# Dati: fonti/UE6011-accreditati-results.txt (README del repo ministero-salute/it-fse-accreditati, scaricato 14/12/2026)
# Cosa si conta: righe della tabella; fornitori (nome normalizzato); coppie fornitore+applicativo;
# per tipo documento: quanti applicativi distinti lo coprono; righe per anno di validazione.
import sys, re, collections
path = sys.argv[1]
rows = []
for l in open(path, encoding='utf-8'):
    if not l.startswith('|') or l.startswith('|---') or l.startswith('|Fornitore'):
        continue
    l = l.replace('\\|', '/')
    c = [x.strip() for x in l.strip().strip('|').split('|')]
    if len(c) < 9: continue
    rows.append(c)
def norm(v):
    v = v.upper()
    v = re.sub(r'[\s_\.\-]', '', v)
    v = re.sub(r'(SRLS|SRL|SPA|SAS|SNC)$', '', v)
    return v
alias = {}
for c in rows:  # unisci fornitori equivalenti dichiarati (colonna 2)
    for e in [c[0]] + [x for x in c[1].split(',') if x]:
        alias.setdefault(norm(e), norm(c[0]))
def vend(c): return alias[norm(c[0])]
vendors = set(vend(c) for c in rows)
apps = set((vend(c), c[2].upper()) for c in rows)
print('righe tabella', len(rows))
print('fornitori distinti (normalizzati)', len(vendors))
print('applicativi distinti (fornitore+app)', len(apps))
cov = collections.defaultdict(set)
for c in rows:
    for t in c[5].split(','):
        cov[t.strip()].add((vend(c), c[2].upper()))
for t in sorted(cov, key=lambda k: -len(cov[k])):
    print('tipo', t, 'applicativi', len(cov[t]), 'fornitori', len(set(a for a,_ in cov[t])))
yr = collections.Counter(c[7][:4] for c in rows)
for y in sorted(yr): print('righe anno', y, yr[y])
print('ultima data', max(c[7] for c in rows))
print('versioni gateway', collections.Counter(c[8] for c in rows))
lab = set(a for a,_ in cov['LAB']); rad = set(a for a,_ in cov['RAD'])
print('fornitori con LAB o RAD', len(lab|rad))
for name in ['DEDALUS','GPI','ZUCCHETTICENTROSISTEMA','POPPIX','IANIRIINFORMATICA','ALFADOCSITALIA','CONNECTINFORMATICS','TESI','DOCTOLIB','AFFIDEA','SYNLABSDN']:
    ts = sorted(set(t for c in rows if vend(c)==name for t in c[5].split(',')))
    na = len(set(c[2].upper() for c in rows if vend(c)==name))
    print('fornitore', name, 'applicativi', na, 'tipi', ','.join(ts))
ts = sorted(set(t for c in rows if vend(c)=='DOCPLANNER' for t in c[5].split(',')))
print('fornitore DOCPLANNER(+Ianiri) applicativi', len(set(c[2].upper() for c in rows if vend(c)=='DOCPLANNER')), 'tipi', ','.join(ts))
# applicativi "strato/connettore": il nome contiene una di queste parole (scelta mia, elenco sotto)
kw = ['FSE','CONNECTOR','GATEWAY','ADAPTER','SENDER','ENABLER','GTW']
strato = sorted(set((vend(c), c[2]) for c in rows if any(k in c[2].upper() for k in kw)))
print('applicativi con nome da strato/connettore', len(strato))
for v,a in strato: print('  strato', v, a)
