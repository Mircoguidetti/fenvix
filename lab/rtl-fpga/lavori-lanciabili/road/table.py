"""Turns the rows of latency_sweep.sh into a small table. Usage: python3 table.py RAW.txt"""
import json
import sys

print('piece\tcores\tL\tlane\tVCPL\tlimit\theaviest_core\tnodes\tnodes_per_core\tin_lane\tmistakes')
rows = []
for r in open(sys.argv[1], encoding='utf-8'):
    p, k, lat, lane, j, c = r.rstrip('\n').split('\t')
    j, c = json.loads(j), c.split()
    h = c.index('rete_max')
    v = dict(zip(c[:h + 1], c[h + 1:]))
    rows.append((p, int(k), -int(lat), int(lane), j['vcpl'], j['limite'], int(v['carico_max_normale']), int(v['nodi']), round(int(v['nodi']) / int(k)), int(v['nodi_corsia']), int(v['errori'])))
for r in sorted(rows, key=lambda r: (r[1], r[3], r[2], r[0])):
    print(*[-x if i == 2 else x for i, x in enumerate(r)], sep='\t')
