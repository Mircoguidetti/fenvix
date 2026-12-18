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
print('# E2: corsia veloce, limite del VCPL (STIMATO dal modello sul grafo MISURATO); nf (core veloci) su ogni riga')
for f in sorted(glob.glob(os.path.join(QUI, 'corsia', 'risultati', '*.json'))):
    d = json.load(open(f))
    for i, x in enumerate(d['fpga']):
        m = x['migliore']
        print(f'{os.path.basename(f)}: k {d["k"]}, Lf {d["Lf"]}, salto {d["salto"]}, nf {d["nf"]}, FPGA {i}: VCPL oggi {x["vcpl"]}, '
              f'limite oggi {x["limite_oggi"]} -> {m["limite"]} (veloci {m["veloci"]}, cammino {m["cammino"]}, '
              f'carico {m["carico"]}, core {m.get("core")}, corsia {m["corsia"]}); guadagno sul limite '
              f'{x["guadagno_limite"]}, quota di nodi nella corsia {(m["veloci"] + m.get("inoltro", 0)) / x["nodi"]:.2f}, trovato (VCPL oggi / limite) {x["guadagno_trovato"]}, fermata {x["fermata"]}')

# Stima prudente della corsia: con latenze corte il calendario vero sta sopra il suo limite più che con L 14 (E1, stesso
# chip e stesso k, L 2 e L 4: VCPL / max(cammino, carico, core)). VCPL di oggi / (limite con la corsia x quel rapporto).
LATENZA = {'sr1': 'L_srocket1', 'br1': 'L_brocket1', 'br6': 'L_brocket6', 'm16': 'L_multi16'}
print()
print('# E2 prudente: VCPL oggi / (limite con la corsia x distacco del calendario vero dal limite in E1, L 2 e 4)')
for f in sorted(glob.glob(os.path.join(QUI, 'corsia', 'risultati', '*.json'))):
    d = json.load(open(f))
    sigla = os.path.basename(f).split('_')[0]
    if sigla not in LATENZA:
        print(f'{os.path.basename(f)}: nessuna misura E1 per questo chip, stima prudente non fatta')
        continue
    e1 = json.load(open(os.path.join(QUI, 'latenza', 'risultati', LATENZA[sigla] + '.json')))
    distacchi = [r['vcpl'] / max(r['fpga_cammino'], r['fpga_carico'], r['fpga_core'])
                 for r in e1 if r['k'] == d['k'] and r['L'] in (2, 4)]
    if not distacchi:
        print(f'{os.path.basename(f)}: nessuna misura E1 a k {d["k"]}, stima prudente non fatta')
        continue
    x = d['fpga'][0]
    lim = x['migliore']['limite']
    lo, hi = x['vcpl'] / (lim * max(distacchi)), x['vcpl'] / (lim * min(distacchi))
    print(f'{os.path.basename(f)}: VCPL oggi {x["vcpl"]}, limite con la corsia {lim}, distacco E1 '
          f'{min(distacchi):.2f}-{max(distacchi):.2f} -> guadagno prudente {lo:.2f}-{hi:.2f} '
          f'(trovato: {x["guadagno_trovato"]})')
