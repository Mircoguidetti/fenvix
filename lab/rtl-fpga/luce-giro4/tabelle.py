"""Luce giro 4: tabelle dei risultati (E1 latenza, E2 corsia veloce) lette dai file di uscita, senza conti a mano.
Uso: python3 -I tabelle.py > risultati/tabelle.txt
"""
import glob
import json
import os

QUI = os.path.dirname(os.path.abspath(__file__))
NOMI = {'L_multi8': '8 PicoRV32', 'L_multi16': '16 PicoRV32', 'L_srocket1': 'Rocket piccolo a 1 core (Parendi)',
        'L_brocket1': 'Rocket grande a 1 core (Parendi)', 'L_brocket6': 'Rocket grande a 6 core (Parendi, rete 3x3)'}

print('# E1: VCPL migliore (fra i k provati) per ogni latenza L, MISURATO con il compilatore della fase 2')
for f in sorted(glob.glob(os.path.join(QUI, 'latenza', 'risultati', 'L_*.log'))):
    nome = os.path.basename(f)[:-4]
    rs = [json.loads(r) for r in open(f) if r.strip()]
    base = min((r for r in rs if r['L'] == 14), key=lambda r: r['vcpl'])
    print(f'## {NOMI.get(nome, nome)} (sha {rs[0]["sha"]}), k provati {sorted({r["k"] for r in rs})}')
    for L in sorted({r['L'] for r in rs}, reverse=True):
        b = min((r for r in rs if r['L'] == L), key=lambda r: r['vcpl'])
        print(f'L {L:2d}: VCPL {b["vcpl"]:5d} (k {b["k"]:3d}; cammino {b["fpga_cammino"]}, carico {b["fpga_carico"]}); '
              f'L 14 / L = {base["vcpl"] / b["vcpl"]:.2f}')
print()
print('# E2: corsia veloce, limite del VCPL (STIMATO dal modello sul grafo MISURATO); nf = 8 core veloci')
for f in sorted(glob.glob(os.path.join(QUI, 'corsia', 'risultati', '*.json'))):
    d = json.load(open(f))
    for i, x in enumerate(d['fpga']):
        m = x['migliore']
        print(f'{os.path.basename(f)}: k {d["k"]}, Lf {d["Lf"]}, salto {d["salto"]}, FPGA {i}: VCPL oggi {x["vcpl"]}, '
              f'limite oggi {x["limite_oggi"]} -> {m["limite"]} (veloci {m["veloci"]}, cammino {m["cammino"]}, '
              f'carico {m["carico"]}, corsia {m["corsia"]}); guadagno sul limite {x["guadagno_limite"]}')
