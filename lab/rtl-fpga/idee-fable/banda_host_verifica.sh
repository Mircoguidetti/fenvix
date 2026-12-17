#!/bin/sh
# Secondo modo per banda_host.py. Non usa knockout.py: l'insieme dei valori per l'host è riscritto da capo qui
# (stessa definizione: valori nati fuori dalle istanze spente e letti dentro, costanti e ingressi della cima esclusi),
# leggendo solo il FNX-IR (fnx.py) e la mappa delle istanze; i conti li fa awk, per ogni k <= 16 che sta, e il
# risultato si confronta con banda-host.json (si ferma se differiscono di più dello 0,1%).
# Uso: sh banda_host_verifica.sh A.fnx A.ist.json test3-knockout.json test3-due-rocket.json banda-host.json
set -eu
PY=/home/claude/strumenti/venv/bin/python
QUI=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
$PY -I - "$1" "$2" "$3" "$4" "$QUI/../fase1/fnxir" > "$T/dati.txt" <<'P'
import json, sys
sys.path.insert(0, sys.argv[5])
import fnx
f = fnx.leggi_testo(open(sys.argv[1]).read()); m = json.load(open(sys.argv[2]))
S = json.load(open(sys.argv[3]))['AB']['spente_alte']
d = json.load(open(sys.argv[4]))
def spenta(ist):
    return ist is not None and any(ist == p or ist.startswith(p + '/') for p in S)
def dove(v):                                    # istanza in cui nasce v; None per un ingresso della cima
    if v in f.nodi: return m['nodi'][str(v)]
    if v in f.regs: return m['registri'][f.regs[v]['nome']]
    if v in f.mems: return m['memorie'][f.mems[v]['nome']]
    return None
letti = set()
for i, (_op, _w, args, _int) in f.nodi.items():
    if spenta(m['nodi'][str(i)]): letti.update(args)
for r, x in f.regs.items():
    if spenta(m['registri'][x['nome']]): letti.add(x['next'])
for y, x in f.mems.items():
    if spenta(m['memorie'][x['nome']]):
        for w3 in x['scritture']: letti.update(w3)
host = [v for v in letti if dove(v) is not None and not spenta(dove(v)) and not (v in f.nodi and f.nodi[v][0] == 'const')]
assert not any(v in f.mems for v in host)
for v in host: print('L', f.larghezza(v))
print('I', d['M1']['intero']['16']['istruzioni'], d['M1']['spento']['16']['istruzioni'])
for k, x in d['M1']['spento'].items():
    if x['sta'] and int(k) <= 16: print('K', k, x['vcpl'])
P
awk '
$1 == "L" { n++; b += $2; p32 += int(($2 + 31) / 32) * 32; p64 += int(($2 + 63) / 64) * 64 }
$1 == "I" { hz_s = 170e3 / (($2 - $3) / $2) }
$1 == "K" { nk++; kk[nk] = $2; vc[nk] = $3 }
END {
  if (n == 0 || nk == 0 || hz_s == 0) { print "dati mancanti" > "/dev/stderr"; exit 1 }
  pcie = 8 * 16e9 * 128 / 130 / 8 / 1e9
  printf "V valori %d bit %d parole32 %d parole64 %d\n", n, b, p32, p64
  for (i = 1; i <= nk; i++) for (j = 1; j <= 3; j++) {
    fm = (j == 1) ? 250 : (j == 2) ? 375 : 500
    copie = int(266 / kk[i]); c = copie * fm * 1e6 / vc[i]
    printf "C %d %d %d %.6f %.6f %.6f %.6f %.6f\n", kk[i], copie, fm, c / 1e6, b * c / 8e9, b * c / 8e9 / pcie, p64 * c / 8e9, c / hz_s
  }
}' "$T/dati.txt" > "$T/awk.txt"
cat "$T/awk.txt"
$PY -I - "$5" "$T/awk.txt" <<'P'
import json, sys
j = json.load(open(sys.argv[1])); casi = {(c['k'], c['f_MHz']): c for c in j['casi']}
righe = open(sys.argv[2]).read().split('\n')
v = righe[0].split()
assert [int(v[2]), int(v[4]), int(v[6]), int(v[8])] == [j['valori'], j['bit_per_ciclo']['stretti'], j['bit_per_ciclo']['parole32'], j['bit_per_ciclo']['parole64']], v
n = 0
for r in righe[1:]:
    if not r: continue
    _, k, copie, fm, cicli, gbs, quota, gbs64, thr = r.split()
    c = casi[(int(k), int(fm))]
    for a, b in ((float(cicli) * 1e6, c['cicli_al_secondo_FPGA']), (float(gbs), c['GBs_stretti']), (float(quota), c['quota_pcie_stretti']), (float(gbs64), c['GBs_parole64']), (float(thr), c['thread_host'])):
        assert abs(a - b) <= 1e-3 * abs(b), (k, fm, a, b)
    n += 1
assert n == len(casi), (n, len(casi))
print(f'uguali a banda-host.json: {n} casi')
P
