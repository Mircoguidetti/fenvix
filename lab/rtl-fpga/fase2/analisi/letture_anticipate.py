"""Analisi per il progetto della fase 2 (T3, memorie): "lettura anticipata".
Una porta di lettura `memr M A` al ciclo n legge M[A_n]. Se A_n dipende solo da registri (e costanti), il core di M
può calcolare il dato alla fine del ciclo n-1 (dopo le scritture del ciclo n-1), usando i `next` dei registri
dell'indirizzo, e mandarlo come un registro: chi legge il dato non deve stare nel core di M.
Il core di M deve quindi contenere (copiate): i coni dei `next` dei registri che entrano negli indirizzi delle sue
letture, il cono dell'indirizzo stesso, e i coni di abilitazione/indirizzo/dato delle sue scritture. Due memorie devono stare nello stesso core
solo se l'indirizzo di una lettura di una dipende, nello stesso ciclo, dal dato letto dall'altra (catena).
Conta: per ogni chip, i gruppi di memorie legati da catene, e le operazioni che ogni core di memoria deve rifare.
Uso: python3 letture_anticipate.py FILE.fnx"""
import sys
from collections import defaultdict

def leggi(path):
    op, mem, reg, nxt, memw, ingressi = {}, {}, {}, {}, defaultdict(list), set()
    for riga in open(path):
        t = riga.split('//')[0].split()
        if not t: continue
        if t[0] == 'mem': mem[t[1]] = (t[2], int(t[3]), int(t[4]))
        elif t[0] == 'reg': reg[t[1]] = t[2]
        elif t[0] == 'in': ingressi.add(t[1])
        elif t[0] == 'next': nxt[t[1]] = t[2]
        elif t[0] == 'memw': memw[t[1]].append(t[2:5])
        elif len(t) > 2 and t[1] == '=':
            op[t[0]] = (t[2], [a for a in t[4:] if a.startswith('%')])
    return op, mem, reg, nxt, memw, ingressi

def cono(radici, op):
    """operazioni raggiungibili all'indietro, fermandosi a registri, ingressi e letture di memoria (incluse)."""
    vis, pila = set(), list(radici)
    while pila:
        x = pila.pop()
        if x in vis or x not in op: continue
        vis.add(x)
        if op[x][0] == 'memr': continue          # il dato letto è un valore del ciclo: non si scende nella memoria
        pila.extend(op[x][1])
    return vis

def main():
    op, mem, reg, nxt, memw, ingressi = leggi(sys.argv[1])
    letture = defaultdict(list)
    for x, (nome, arg) in op.items():
        if nome == 'memr': letture[arg[0]].append(x)
    # catene: lettura di M con indirizzo che dipende da una lettura di N nello stesso ciclo
    padre = {m: m for m in mem}
    def trova(a):
        while padre[a] != a: padre[a] = padre[padre[a]]; a = padre[a]
        return a
    ingresso_in_indirizzo = 0
    for m, ls in letture.items():
        for l in ls:
            c = cono([op[l][1][1]], op)
            for y in c:
                if op[y][0] == 'memr' and y != l:
                    padre[trova(m)] = trova(op[y][1][0])
            # anche l'indirizzo che è direttamente un ingresso del chip (allora il cono è vuoto)
            if op[l][1][1] in ingressi or any(a in ingressi for y in c for a in op[y][1]): ingresso_in_indirizzo += 1
    gruppi = defaultdict(list)
    for m in mem: gruppi[trova(m)].append(m)
    # lavoro del core di ogni gruppo: coni dei next dei registri negli indirizzi + coni delle scritture
    lavoro = []
    for g, ms in gruppi.items():
        regs = set()
        for m in ms:
            for l in letture[m]:
                for y in cono([op[l][1][1]], op):
                    regs.update(a for a in op[y][1] if a in reg)
                regs.update(a for a in op[l][1][1:] if a in reg)
        radici = [nxt[r] for r in regs if r in nxt]
        for m in ms:                             # il cono dell'indirizzo stesso, rifatto sui valori del ciclo dopo
            radici += [op[l][1][1] for l in letture[m]]
        for m in ms:
            for e, a, d in memw[m]: radici += [e, a, d]
        c = cono(radici, op)
        bit = sum(mem[m][1] * mem[m][2] for m in ms)
        lavoro.append((len(c), len(ms), bit, sorted(ms)[0]))
    lavoro.sort(reverse=True)
    print(f'{sys.argv[1]}: operazioni {len(op)}, memorie {len(mem)}, porte di lettura {sum(map(len, letture.values()))}')
    print(f'  letture con un ingresso del chip nel cono dell indirizzo: {ingresso_in_indirizzo}')
    print(f'  gruppi di memorie legate da catene nello stesso ciclo: {len(gruppi)}; il più grande ha '
          f'{max(len(v) for v in gruppi.values())} memorie')
    print('  i 5 core di memoria con più operazioni (operazioni da rifare, memorie, bit, prima memoria):')
    for r in lavoro[:5]: print('   ', r)
    print(f'  bit del gruppo più grande: {max(r[2] for r in lavoro)}')

main()
