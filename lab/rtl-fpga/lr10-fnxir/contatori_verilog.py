"""lr10-fnxir, punto 1: i registri `count` e `count_<n>` dichiarati in ogni modulo di un Verilog, con la loro larghezza (è il
nome che impacchetta.py cerca, `tl2axi4/count*`, visto dal modulo TLToAXI4), e quante righe contengono "axi".
Controllo della ricerca: sul 64 core (n4-memoria/generati/rocket64.sv.xz) deve trovare 2.240 contatori da 1 bit e 2 da 4
bit, i numeri di fase3a/risultati/a2-albero-64core.txt. Uso: python3 -I contatori_verilog.py file...
"""
import collections
import re
import sys

out, axi = collections.Counter(), 0
for f in sys.argv[1:]:
    t = open(f, errors='replace').read()
    axi += sum('axi' in r.lower() for r in t.split('\n'))
    t = re.sub(r'/\*.*?\*/', '', re.sub(r'//[^\n]*', '', t), flags=re.S)
    for m in re.finditer(r'\bmodule\s+(\w+)(.*?)\bendmodule', t, re.S):
        for d in re.finditer(r'(?:\breg\b|\bvar\s+logic\b)\s*(\[[^\]]+\])?\s*([^;]+);', m.group(2)):
            for n in d.group(2).split(','):
                if re.fullmatch(r'count(_\d+)?', n.strip().split('=')[0].strip()):
                    out[(m.group(1), d.group(1) or '1 bit')] += 1
print(f'file {len(sys.argv) - 1}, righe con "axi" {axi}')
for (m, w), n in sorted(out.items(), key=lambda x: -x[1]):
    print(f'  {m}: {n} registri count* larghi {w}')
