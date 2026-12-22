"""lr10-fnxir, punto 2: conta operazioni, registri e memorie di un FNX-IR, leggendo il testo riga per riga (poca memoria).

Cosa si conta:
  - operazioni: tutte le righe `%ID = OP ...`, come fanno il convertitore e la fase 2 (costanti comprese); per tipo;
  - registri: numero, bit, parole da 16 bit (ceil(larghezza / 16)), stretti (< 16 bit), da 1 bit, `interno`;
  - contatori di A2: registri con `tl2axi4/count` nel nome (fase3a/a2/impacchetta.py);
  - memorie: numero, piccole (profondità < 64, come N4-MEMORIA.md §1), parole = profondità x ceil(larghezza / 16),
    la più grande;
  - tutto anche per blocco: i core insieme (`tile_prci_domain*`) e il primo pezzo del nome per il resto. Le operazioni non
    hanno un nome nel FNX-IR, quindi per blocco ci sono solo registri e memorie.
Secondo modo: conta.awk (stessi numeri, scritto da capo). Uso: python3 -I conta.py FILE.fnx
"""
import collections
import re
import sys

PICCOLA = 64


def blocco(nome):
    p = nome.split('/')
    p = p[1:] if p[0] in ('dut', 'ldut') and len(p) > 1 else p
    return 'core (tile_prci_domain*)' if p[0].startswith('tile_prci_domain') else re.sub(r'_\d+$', '', p[0])


def main():
    op, reg, mem = collections.Counter(), collections.Counter(), collections.Counter()
    br, bm = collections.defaultdict(collections.Counter), collections.defaultdict(collections.Counter)
    ingressi = uscite = 0
    core, largh, grandi = set(), collections.Counter(), []
    for riga in open(sys.argv[1]):
        x = riga.split()
        if not x:
            continue
        t = x[0]
        if t[0] == '%':
            op[x[2]] += 1
        elif t == 'reg':
            w, b = int(x[3]), blocco(x[2])
            par = -(-w // 16)
            largh[w] += 1
            for c in (reg, br[b]):
                c['numero'] += 1
                c['bit'] += w
                c['parole'] += par
                c['stretti'] += w < 16
                c['da 1 bit'] += w == 1
                c['interni'] += len(x) > 5
                c['contatori A2'] += 'tl2axi4/count' in x[2]
            m = re.search(r'tile_prci_domain(?:_\d+)?(?=/)', x[2])
            if m:
                core.add(m.group(0))
        elif t == 'mem':
            w, prof, b = int(x[3]), int(x[4]), blocco(x[2])
            par = prof * -(-w // 16)
            grandi.append((par, f'{prof}x{w}', x[2]))
            for c in (mem, bm[b]):
                c['numero'] += 1
                c['piccole'] += prof < PICCOLA
                c['parole'] += par
                c['parole piccole'] += par if prof < PICCOLA else 0
        elif t == 'in':
            ingressi += 1
        elif t == 'out':
            uscite += 1
    print(f'operazioni {sum(op.values())} (di cui costanti {op["const"]}); ingressi {ingressi}; uscite {uscite}; '
          f'core (istanze tile_prci_domain) {len(core)}')
    print('operazioni per tipo: ' + ', '.join(f'{k} {v}' for k, v in op.most_common()))
    print('registri: ' + ', '.join(f'{k} {v}' for k, v in reg.items()))
    print('registri per larghezza (i 12 più frequenti): ' + ', '.join(f'{k} bit {v}' for k, v in largh.most_common(12)))
    print('memorie: ' + ', '.join(f'{k} {v}' for k, v in mem.items()))
    print('memorie più grandi: ' + '; '.join(f'{n} {d} = {p} parole' for p, d, n in sorted(grandi, reverse=True)[:5]))
    for b, c in sorted(br.items(), key=lambda y: -y[1]['numero']):
        print(f"  registri in {b}: numero {c['numero']}, parole {c['parole']}, stretti {c['stretti']}, da 1 bit {c['da 1 bit']}")
    for b, c in sorted(bm.items(), key=lambda y: -y[1]['numero']):
        print(f"  memorie in {b}: numero {c['numero']}, piccole {c['piccole']}, parole {c['parole']}")


if __name__ == '__main__':
    main()
