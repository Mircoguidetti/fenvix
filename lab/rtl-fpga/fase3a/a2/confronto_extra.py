"""A2, controllo in più (revisore esterno 15b, MEDIO 1): per ognuna delle 3 divisioni di oggi (a0, s2, s3), oggi
contro A2 compilato sulla stessa divisione, ordine di oggi. Le compilazioni di A2 su s2 e s3 sono in
risultati/a2-misura-extra/ (fatte con a2/divisione_da_b.py e a2/misura.py ... A2 <k> a a0 --divisione-oggi);
i t_x da conto/otto.py --matrice (file .otto accanto). Uso, dalla cartella fase3a:
    python3 -I a2/confronto_extra.py > risultati/a2-misura-extra/confronto.txt
"""
per = 1e6 / 27810


def leggi(f, otto):
    v = int([r.split()[1] for r in open(f) if r.startswith('vcpl ')][0])
    lo, hi = [float(x) for x in [r for r in open(otto) if r.startswith('TX_NS')][0].split()[1:]]
    return v, 250 * (per - hi / 1000) / v, 250 * (per - lo / 1000) / v


print('# divisione k  VCPL oggi -> A2   pesante oggi -> A2   leggero oggi -> A2   (MISURATO il VCPL, STIMATO t_x)')
for d, oggi, a2, a2o in [
        ('a0', 'risultati/a2-misura/oggi-k{k}-a-a0.txt', 'risultati/a2-misura/A2-k{k}-a-a0.txt',
         'risultati/a2-otto/A2-k{k}-a-a0.txt'),
        ('s2', 'risultati/a2-misura/oggi-k{k}-b-s2.txt', 'risultati/a2-misura-extra/A2-k{k}-su-oggi-s2.txt',
         'risultati/a2-misura-extra/A2-k{k}-su-oggi-s2.otto'),
        ('s3', 'risultati/a2-misura/oggi-k{k}-b-s3.txt', 'risultati/a2-misura-extra/A2-k{k}-su-oggi-s3.txt',
         'risultati/a2-misura-extra/A2-k{k}-su-oggi-s3.otto')]:
    for k in (80, 96):
        o = oggi.format(k=k)
        vo, po, lo = leggi(o, o.replace('a2-misura/', 'a2-otto/'))
        va, pa, la = leggi(a2.format(k=k), a2o.format(k=k))
        print(f'{d} {k} {vo} -> {va}   {po:.4f} -> {pa:.4f} (+{pa - po:.4f})   {lo:.4f} -> {la:.4f} (+{la - lo:.4f})')
