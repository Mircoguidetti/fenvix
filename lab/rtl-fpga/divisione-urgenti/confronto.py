"""Mette in tabella i periodi (periodi.sh) delle divisioni del chip, coi due trasporti. Dove c'è la prova sull'RTL (<seme>-X<X>-rtl.txt) vale il suo
numero, se no quello del calendario. Un calendario fuori dai limiti del core v4 (<seme>-X<X>-controllo.txt senza OK) ha un asterisco e non può essere
scelto: resta nella mediana e nella media, che misurano la divisione, ma non fra i migliori.
  mediana: dei tre semi di ridividi.py da soli; scelta: per ogni FPGA il seme col calcolo più corto; migliore: il più corto dei quattro periodi che stanno nei limiti.

Uso: python3 confronto.py CARTELLA_LAVORO DIVISIONE [DIVISIONE ...]     (cartelle <divisione>-a0, -a1, -a2; la prima è il confronto)
"""
import os
import re
import statistics
import sys


def leggi(cartella, q):
    """[(periodo, sta nei limiti)] lento e veloce: nell'uscita di insieme.py il primo X è il lento, il secondo il veloce."""
    nome, p = os.path.join(cartella, f'periodo-{q}.txt'), []
    if os.path.exists(nome):
        for x, v in re.findall(r'^X (\d+): P (\d+)', open(nome).read(), re.M)[:2]:
            base = os.path.join(cartella, f'{q}-X{x}-')
            r = None
            if os.path.exists(base + 'rtl.txt'):
                r = re.search(r'^RTL: ([\d.]+)', open(base + 'rtl.txt').read(), re.M)
                if not r:
                    raise SystemExit(f'{base}rtl.txt: la prova RTL non è finita')
            p.append((round(float(r[1])) if r else int(v), 'CONTROLLO: OK' in open(base + 'controllo.txt').read()))
    return p or [None, None]


def misure(cartella, t):
    v = [leggi(cartella, q)[t] for q in ('s1', 's2', 's3', 'meglio')]
    if None in v:
        return None
    semi = [p for p, _ok in v[:3]]
    return dict(semi=[f'{p}{"" if ok else "*"}' for p, ok in v[:3]], mediana=statistics.median(semi), media=sum(semi) / 3, scelta=v[3][0], migliore=min(p for p, ok in v if ok))


def main():
    base, divisioni = sys.argv[1], sys.argv[2:]
    for t, trasporto in enumerate(('lento', 'veloce')):
        print(f'TRASPORTO {trasporto}')
        oggi = [misure(os.path.join(base, f'{divisioni[0]}-a{k}'), t) for k in range(3)]
        for d in divisioni:
            cambi = {c: [] for c in ('media', 'mediana', 'scelta', 'migliore')}
            for k in range(3):
                m = misure(os.path.join(base, f'{d}-a{k}'), t)
                if m is None:
                    continue
                print(f'  {d:5} a{k}: semi {" / ".join(map(str, m["semi"]))}; media {m["media"]:.0f}, mediana {m["mediana"]}, scelta {m["scelta"]}, migliore {m["migliore"]}', end='')
                if d != divisioni[0]:
                    for c in cambi:
                        cambi[c].append(100 * (m[c] / oggi[k][c] - 1))
                    print(' | contro ' + divisioni[0] + ': ' + ', '.join(f'{c} {v[-1]:+.1f} %' for c, v in cambi.items()), end='')
                print()
            if len(cambi['mediana']) == 3:
                print(f'  {d:5} in media contro {divisioni[0]}: ' + ', '.join(f'{c} {sum(v) / 3:+.1f} %' for c, v in cambi.items()))


if __name__ == '__main__':
    main()
