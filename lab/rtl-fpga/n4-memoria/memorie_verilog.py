"""O7 (N4 di CONTROLLO.md): memorie di un chip dal suo Verilog generato (qui lr10 di Parendi), istanza per istanza.

Cosa conta: ogni array di memoria (`reg`/`logic` con una dimensione "unpacked") in ogni istanza, a partire dal modulo
di cima, con i parametri delle istanze (per SimRAMLoadHex, la memoria del banco di prova). Per ogni memoria scrive
bit, e parole da 16 bit come le conta il nostro compilatore: profondità × ceil(larghezza / 16)
(`fase2/compilatore/legalizza.py` r. 452, `compila.py` r. 81-83: 1 URAM = 16.384 parole, al più 32.768 = 64 KiB).
Le memorie che il generatore di macro ha spezzato (moduli `split_*` dentro un `*_ext`) sono rimesse insieme come una
memoria logica, perché nel FIRRTL (la nostra entrata) sono una memoria sola.
Uso: python3 -I memorie_verilog.py CARTELLA_VERILOG [--cima TestHarness]
Strumenti esterni: nessuno; legge solo i file. Secondo modo indipendente: `memorie_verilog.sh`.
"""
import argparse
import math
import os
import re
import sys

PAROLA, URAM, W_MAX = 16, 16384, 32768

RE_MOD = re.compile(r'^\s*module\s+(\w+)\s*(#\s*\((.*?)\))?\s*[(;]', re.S | re.M)
RE_PAR = re.compile(r'parameter\s+(?:\w+\s+)?(\w+)\s*=\s*([^,)\n]+)')
RE_MEM = re.compile(r'^\s*(?:reg|logic)\s*(?:\[([^\]]+):([^\]]+)\])?\s*(\w+)\s*\[([^\]]+):([^\]]+)\]\s*;', re.M)
RE_IST = re.compile(r'^\s*(\w+)\s*(#\s*\((?:[^()]|\([^()]*\))*\))?\s*(\w+)\s*\(', re.M)
RE_OVR = re.compile(r'\.(\w+)\s*\(\s*([^()]+?)\s*\)')


def valuta(expr, par):
    e = expr.strip().replace('$clog2', 'clog2')
    for k in sorted(par, key=len, reverse=True):
        e = re.sub(r'\b%s\b' % k, '(%s)' % par[k], e)
    if not re.fullmatch(r"[0-9a-z_()+\-*/ ]+", e):
        raise ValueError(expr)
    return int(eval(e, {'__builtins__': {}}, {'clog2': lambda x: max(1, math.ceil(math.log2(x)))}))


def leggi(cartella):
    moduli = {}
    for nome in sorted(os.listdir(cartella)):
        if not nome.endswith(('.sv', '.v')):
            continue
        testo = open(os.path.join(cartella, nome), errors='replace').read()
        pezzi = re.split(r'^\s*endmodule\b', testo, flags=re.M)
        for p in pezzi:
            m = RE_MOD.search(p)
            if not m:
                continue
            par = dict(RE_PAR.findall(m.group(3) or ''))
            moduli[m.group(1)] = {'testo': p[m.end():], 'par': par, 'file': nome}
    return moduli


def cammina(moduli, cima):
    """Restituisce (memorie fisiche [(percorso, modulo, w, profondità)], istanze per modulo)."""
    contatori, memorie = {}, []

    def visita(mod, percorso, ovr):
        contatori[mod] = contatori.get(mod, 0) + 1
        d = moduli[mod]
        par = {}
        for k, v in d['par'].items():
            try:  # parametri che non sono numeri (stringhe di formato) non servono alle memorie: restano scritti
                par[k] = str(valuta(ovr[k], {})) if k in ovr else str(valuta(v, par))
            except (ValueError, SyntaxError, NameError):
                par[k] = '?'
        for m in RE_MEM.finditer(d['testo']):
            if m.group(3).startswith('_RAND'):
                continue
            w = abs(valuta(m.group(1), par) - valuta(m.group(2), par)) + 1 if m.group(1) else 1  # `reg x[0:N]`: 1 bit
            p = abs(valuta(m.group(5), par) - valuta(m.group(4), par)) + 1
            memorie.append((percorso + '/' + m.group(3), mod, w, p))
        for m in RE_IST.finditer(d['testo']):
            figlio = m.group(1)
            if figlio not in moduli or m.group(3) in ('module',):
                continue
            ovr = dict(RE_OVR.findall(m.group(2) or ''))
            visita(figlio, percorso + '/' + m.group(3), ovr)

    visita(cima, cima, {})
    return memorie, contatori


def parole(w, p):
    return p * -(-w // PAROLA)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('cartella')
    a.add_argument('--cima', default='TestHarness')
    a.add_argument('--quante', type=int, default=12)
    o = a.parse_args()
    moduli = leggi(o.cartella)
    memorie, cont = cammina(moduli, o.cima)
    # memorie logiche: le parti `split_*` dentro un `*_ext` tornano una memoria sola (stessa profondità, larghezze sommate)
    logiche = {}
    for percorso, mod, w, p in memorie:
        chiave = percorso.rsplit('/', 2)[0] if mod.startswith('split_') else percorso
        x = logiche.setdefault(chiave, {'w': 0, 'p': p, 'bit': 0, 'parti': 0, 'mod': mod})
        x['w'] += w
        x['bit'] += w * p
        x['parti'] += 1
        if x['p'] != p:  # parti con profondità diversa: si tiene la somma dei bit (non succede in lr10)
            x['p'] = max(x['p'], p)
    for x in logiche.values():
        x['parole'] = parole(x['w'], x['p'])  # memoria logica: larghezza intera, poi parole da 16 bit
    core = sum(v for k, v in cont.items() if re.fullmatch(r'RocketTile(_\d+)?', k))
    bit = sum(x['bit'] for x in logiche.values())
    print(f'# {os.path.abspath(o.cartella)}, cima {o.cima}')
    print(f'moduli letti {len(moduli)}, istanze di RocketTile {core}')
    print(f'memorie fisiche {len(memorie)}, memorie logiche {len(logiche)}, bit in tutto {bit} ({bit / 8 / 1024:.1f} KiB)')
    tot = sum(x['parole'] for x in logiche.values())
    banco = sum(x['parole'] for k, x in logiche.items() if k.endswith('/srams/mem/storage'))  # SimRAMLoadHex
    piccole = sum(1 for x in logiche.values() if x['parole'] < 64)
    print(f'parole da 16 bit in tutto {tot} ({tot / URAM:.2f} URAM se messe insieme); senza la memoria del banco di prova '
          f'(SimRAMLoadHex) {tot - banco} ({(tot - banco) / URAM:.2f} URAM); memorie sotto 64 parole {piccole}')
    ordine = sorted(logiche.items(), key=lambda kv: -kv[1]['parole'])
    print(f'le {o.quante} memorie logiche più grandi (parole da 16 bit; 1 URAM = {URAM}, massimo per core {W_MAX}):')
    for k, x in ordine[:o.quante]:
        print(f"  {x['parole']:7d} parole  {x['bit'] // 8 // 1024:4d} KiB  {x['w']:4d} bit x {x['p']:6d}  parti {x['parti']:2d}  {k}")
    oltre1 = sum(1 for _k, x in ordine if x['parole'] > URAM)
    oltre2 = sum(1 for _k, x in ordine if x['parole'] > W_MAX)
    print(f'memorie oltre 1 URAM ({URAM} parole): {oltre1}; oltre 2 URAM ({W_MAX} parole, il massimo per core): {oltre2}')
    piu = ordine[0][1]
    print(f"memoria più grande: {piu['parole']} parole = {piu['parole'] / URAM:.2f} URAM, {piu['bit'] // 8 // 1024} KiB: "
          f"{'STA' if piu['parole'] <= W_MAX else 'NON STA'} in 64 KiB per core")
    # per O8: la stessa lista in un file a parte, se chiesto
    if os.environ.get('N4_LISTA'):
        with open(os.environ['N4_LISTA'], 'w') as f:
            for k, x in ordine:
                f.write(f"{x['parole']}\t{x['bit']}\t{x['w']}\t{x['p']}\t{k}\n")
    return 0


if __name__ == '__main__':
    sys.exit(main())
