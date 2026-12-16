"""Programmi grezzi a caso nei due modelli (MODELLO-CPP.md §3 punto 3, R6).

Programmi di poche istruzioni su 1-8 core (F = 1 o 2), con registri pochi apposta (così ci sono letture in volo,
doppi effetti, collisioni sulla rete, indirizzi fuori, LLD con un LST in volo, caselle sbagliate), eseguiti per 4
Vcycle con ingressi a caso in modello_rif e nel modello C++: dopo ogni Vcycle stesso stato per nome, stessi registri
V e C di ogni core; oppure lo stesso errore con lo stesso testo. Copre il modo veloce (dal secondo Vcycle) e gli
errori, che i programmi compilati non hanno mai.

Uso: python3 test/test_fuzz.py [N] [seme]   (dalla cartella modello/).
"""
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..'), os.path.join(QUI, '..', '..', 'motore')]
import isa as ISA  # noqa: E402
import modello_rif as RIF  # noqa: E402
import veloce  # noqa: E402

TAB = ISA.leggi_tabella()
DUE = ('ADD', 'SUB', 'MUL', 'MULH', 'AND', 'OR', 'XOR', 'SEQ', 'SLTU', 'SLTS')


def istruzione(rnd, nreg, ncore, nslot, W):
    r = lambda: rnd.randrange(nreg)                       # noqa: E731
    x = rnd.random()
    if x < 0.30:
        return rnd.choice(DUE), dict(rd=r(), a=r(), b=r())
    if x < 0.36:
        return rnd.choice(('ADDC', 'SUBB')), dict(rd=r(), a=r(), b=r(), c=r())
    if x < 0.39:
        return 'GETC', dict(rd=r(), a=r())
    if x < 0.47:
        return 'SET', dict(rd=r(), v=rnd.choice((0, 1, 2, 3, 0x7FFF, 0x8000, 0xFFFF, rnd.randrange(1 << 16))))
    if x < 0.51:
        return rnd.choice(('SHL', 'SHR', 'SRA')), dict(rd=r(), a=r(), k=rnd.randrange(16))
    if x < 0.53:
        return 'FSHR', dict(rd=r(), a=r(), b=r(), k=rnd.randrange(16))
    if x < 0.55:
        lo = rnd.randrange(16)
        return 'SLICE', dict(rd=r(), a=r(), lo=lo, w=rnd.randint(1, 16 - lo))
    if x < 0.59:
        return 'MUX', dict(rd=r(), c=r(), a=r(), b=r())
    if x < 0.63:
        return 'LUT', dict(rd=r(), a=r(), b=r(), c=r(), d=r(), f=rnd.randrange(32))
    if x < 0.70:
        return 'LLD', dict(rd=r(), a=r(), base=rnd.randrange(W))
    if x < 0.77:
        return 'LST', dict(a=r(), base=rnd.randrange(W), b=r(), c=r())
    if x < 0.87 and ncore > 1:
        return 'SEND', dict(core=rnd.randrange(ncore), rd=r(), a=r())
    if x < 0.91 and nslot:
        return 'XSEND', dict(slot=rnd.randrange(nslot + 1), a=r())
    return 'NOP', dict(n=rnd.randint(1, 4))


def programma(rnd):
    F = rnd.choice((1, 1, 2))
    NX, NY = rnd.randint(1, 3), rnd.randint(1, 2)
    L = rnd.randint(1, 4)
    nreg, R, W = rnd.randint(3, 8), 16, rnd.choice((8, 16))
    nslot = 2 if F == 2 else 0
    core = [(f, c) for f in range(F) for c in range(NX * NY) if rnd.random() < 0.8 or c == 0]
    per_f = {f: [c for g, c in core if g == f] for f in range(F)}
    doc = {'isa': 1, 'F': F, 'NX': NX, 'NY': NY, 'R': R, 'W': W, 'P': 64, 'L': L, 'core': []}
    istr, durata = {}, 0
    distanziato = rnd.random() < 0.6           # istruzioni distanziate e valori piccoli: pochi errori, più Vcycle
    passo = L + 2 * (NX + NY) + 1
    for fc in core:
        prog = []
        for _ in range(rnd.randint(0, 10)):
            nome, v = istruzione(rnd, nreg, NX * NY, nslot, W)
            if nome == 'SEND':
                v['core'] = rnd.choice(per_f[fc[0]])
            if distanziato and nome in ('LLD', 'LST'):
                v['base'] = 0
            prog.append((nome, v))
            if distanziato and nome != 'NOP':
                prog.append(('NOP', dict(n=passo + rnd.randrange(2))))
        doc['core'].append({'fpga': fc[0], 'core': fc[1],
                            'init': [[r, rnd.randrange(W if distanziato else 1 << 16)] for r in range(nreg)
                                     if rnd.random() < 0.7],
                            'tabella': [rnd.randrange(1 << 16) for _ in range(32)]})
        istr[fc] = [ISA.codifica(TAB, n, **v) for n, v in prog]
        doc['P'] = max(doc['P'], len(prog))
        durata = max(durata, sum(v['n'] if n == 'NOP' else 1 for n, v in prog))
    doc['vcpl'] = durata + L + 2 * (NX + NY) + rnd.choice((0, 2, 2, 2))      # a volte troppo corto: errori di VCPL
    posti = [(f, c, r) for f, c in core for r in range(nreg, R)]             # registri che i programmi non toccano
    rnd.shuffle(posti)
    if rnd.random() < 0.7:                                                    # un ingresso da 1-32 bit
        w = rnd.randint(1, 32)
        doc['ingressi'] = {'x': {'w': w, 'parole': [[list(posti.pop())] for _ in range((w + 15) // 16)]}}
    if F == 2:
        doc['scambi'] = [{'fpga': f, 'casella': s, 'destinazioni': [list(posti.pop())]}
                         for f in range(F) for s in range(nslot) if rnd.random() < 0.8]
    uscite = {}
    for i in range(rnd.randint(1, 4)):
        f, c = rnd.choice(core)
        w = rnd.choice((1, 3, 16, 16, 16, 20))
        uscite[f'u{i}'] = {'w': w, 'parole': [[f, c, rnd.randrange(nreg)] for _ in range((w + 15) // 16)]}
    doc['uscite'] = uscite
    reg = {}
    for i in range(rnd.randint(0, 2)):
        f, c = rnd.choice(core)
        reg[f'r{i}'] = {'w': 16, 'padrone': [[f, c, rnd.randrange(nreg)]]}
    doc['registri'] = reg
    mem = {}
    for f, c in core:                                                          # tutta la memoria locale per nome
        if rnd.random() < 0.8:
            mem[f'm{f}_{c}'] = {'fpga': f, 'core': c, 'w': rnd.choice((16, 16, 12)), 'profondita': W,
                                'parole_per_voce': 1, 'base': 0}
    doc['memorie'] = mem
    return doc, istr, nreg


def corri(Mod, p, ingressi, nreg):
    out = []
    try:
        m = Mod.Macchina(p)
    except RIF.ErroreModello as e:
        return [('errore', str(e))]
    for valori in ingressi:
        try:
            m.scrivi_ingressi(valori)
            s = m.vcycle()
        except RIF.ErroreModello as e:
            out.append(('errore', str(e)))
            return out
        regs = {fc: ([m.V[fc][r] for r in range(nreg + 4)], [m.C[fc][r] for r in range(nreg + 4)]) for fc in p.core}
        out.append((s, regs))
    return out


def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 3000
    seme = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    prova(n, seme)


def prova(n, seme, mod=None):
    mod = mod or veloce
    rnd = random.Random(seme)
    conti = {'programmi': 0, 'senza errore': 0, 'errore al primo Vcycle': 0, 'errore dopo': 0, 'rifiutati': 0}
    for i in range(n):
        doc, istr, nreg = programma(rnd)
        try:
            p = RIF.Programma(doc, istr, TAB)
        except RIF.ErroreModello:
            conti['rifiutati'] += 1
            continue
        ingressi = [{x: rnd.randrange(1 << d['w']) for x, d in p.ingressi.items()} for _ in range(4)]
        a = corri(RIF, p, ingressi, nreg)
        b = corri(mod, p, ingressi, nreg)
        if a != b:
            for j, (x, y) in enumerate(zip(a, b)):
                if x != y:
                    raise SystemExit(f'programma {i} (seme {seme}): differenza al Vcycle {j}:\n rif {x}\n C++ {y}')
            raise SystemExit(f'programma {i} (seme {seme}): lunghezze diverse {len(a)} {len(b)}')
        conti['programmi'] += 1
        if a[-1][0] != 'errore':
            conti['senza errore'] += 1
        elif len(a) == 1:
            conti['errore al primo Vcycle'] += 1
        else:
            conti['errore dopo'] += 1
    print(f'test_fuzz (seme {seme}): {conti}, nessuna differenza fra i due modelli')
    return conti


if __name__ == '__main__':
    main()
