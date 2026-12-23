"""P8, seconda parte: un cambio per ogni confronto, numero, segno, condizione e chiamata di `modello_v5.py`, scritto da un programma e non a mano.
Una condizione fatta di un nome solo diventa il suo contrario.
Le prove devono vederli tutti, tranne quelli di `UGUALI`, che non cambiano nessuna risposta: accanto c'è il perché.

Uso: python3 -B cambi_automatici.py [--processi 4] [--parte k/n]      Esce 1 se un cambio sfugge e non è spiegato."""
import ast
import multiprocessing
import sys

import guasti_v5 as Q

TESTO = Q.TESTO.encode()                                        # le colonne di `ast` contano i byte
CONTRARIO = {ast.Lt: ('<', '<='), ast.LtE: ('<=', '<'), ast.Eq: ('==', '!='), ast.NotEq: ('!=', '=='), ast.In: ('in', 'not in'), ast.NotIn: ('not in', 'in'),
             ast.Is: ('is', 'is not'), ast.IsNot: ('is not', 'is'), ast.Gt: ('>', '>='), ast.GtE: ('>=', '>')}
# (testo, testo cambiato) -> perché la risposta è la stessa
UGUALI = {
    ('1', '2', "super()._nome_posti([(f, c, r)], n, 1,"): 'larghezza 1 o 2: una parola tutte e due',
    ('k[1] >= n', 'k[1] > n', ''): 'un arrivo nel ciclo di adesso è già stato controllato: i nuovi arrivano dopo',
    ('1', '2', '[-1:] + [(T, nome)]'): 'si tiene una scrittura in più, più vecchia: conta sempre l\'ultima',
    ('1', '2', "da, a = self.volo.get((c, r), (-1, -1))"): 'nessuna scrittura: l\'intervallo resta vuoto, prima del ciclo 0',
    ('1', '2', "regola(self.volo.get((d, v['rd']), (-1, -1))[1] <= T"): 'nessuna scrittura: finisce comunque prima del ciclo 0',
    ('fine - self.j * p.vcpl', '(fine + self.j * p.vcpl)', ''): 'solo il testo di un errore',
    ('"core " + str(c) if s is None else "corsia posto " + str(s)', None, ''): 'solo il testo di un errore',
    ('s is None', 's is not None', "dove = f'"): 'solo il testo di un errore',
    ('0', '1', 'return 0, 0'): 'un campo che l\'istruzione non ha: `alu` non lo guarda',
    ('prima[-1][1] if prima else None', None, ''): 'solo il testo di un errore',
}


def cambi():
    """[(riga, inizio, fine, testo di prima, testo nuovo)]"""
    righe, out = [0], []
    for x in TESTO.split(b'\n'):
        righe.append(righe[-1] + len(x) + 1)
    dove = lambda n: (righe[n.lineno - 1] + n.col_offset, righe[n.end_lineno - 1] + n.end_col_offset)
    testo = lambda n: TESTO[slice(*dove(n))].decode()

    def cambia(n, nuovo):
        out.append((n.lineno, *dove(n), testo(n), nuovo))
    for n in ast.walk(ast.parse(TESTO)):
        if isinstance(n, ast.Compare):
            for i in range(len(n.ops)):
                cambia(n, testo(n.left) + ''.join(f' {CONTRARIO[type(o)][i == j]} {testo(c)}' for j, (o, c) in enumerate(zip(n.ops, n.comparators))))
        elif isinstance(n, ast.BoolOp):
            for i in range(len(n.values)):
                cambia(n, '(' + (' and ' if isinstance(n.op, ast.And) else ' or ').join(f'({testo(v)})' for j, v in enumerate(n.values) if j != i) + ')')
        elif isinstance(n, ast.BinOp) and isinstance(n.op, (ast.Add, ast.Sub)):
            cambia(n, f'({testo(n.left)} {"-" if isinstance(n.op, ast.Add) else "+"} {testo(n.right)})')
        elif isinstance(n, ast.Constant) and type(n.value) is int:
            cambia(n, str(n.value + 1))
        elif isinstance(n, ast.Expr) and isinstance(n.value, ast.Call):
            cambia(n, 'pass')
        elif isinstance(n, ast.If) and not isinstance(n.test, (ast.Compare, ast.BoolOp)):
            cambia(n.test, f'(not ({testo(n.test)}))')
        elif isinstance(n, ast.IfExp):
            cambia(n, f'({testo(n.body)})')
            cambia(n, f'({testo(n.orelse)})')
    return sorted(out)


def perche(c):
    riga, _da, _a, prima, dopo = c
    intera = Q.TESTO.split('\n')[riga - 1]
    return next((why for (p, d, dentro), why in UGUALI.items() if p == prima and d in (dopo, None) and dentro in intera), None)


def _corri(c):
    _riga, da, a, _prima, dopo = c
    return c, Q.corri((TESTO[:da] + dopo.encode() + TESTO[a:]).decode())


def main():
    arg = sys.argv[1:]
    val = lambda n, d: arg[arg.index(n) + 1] if n in arg else d
    k, n = map(int, val('--parte', '0/1').split('/'))
    tutti, conta, Q.TEMPO = cambi()[k::n], {'visti': 0, 'uguali': 0, 'SFUGGITI': 0, 'fermati da tempo o memoria': 0}, 240
    if not tutti:
        sys.exit('nessun cambio in questa parte')
    with multiprocessing.get_context('fork').Pool(int(val('--processi', 4)), maxtasksperchild=1) as p:
        for c, chi in p.imap_unordered(_corri, tutti, chunksize=1):
            why = None if chi else perche(c)
            fermato = chi and (': Tardi' in chi or ': MemoryError' in chi)
            conta['fermati da tempo o memoria' if fermato else 'visti' if chi else 'uguali' if why else 'SFUGGITI'] += 1
            if fermato:
                print('fermato  ', f'riga {c[0]}: {c[3]!r} -> {c[4]!r}', chi, flush=True)
            if not chi:
                print('uguale   ' if why else 'SFUGGITO ', f'riga {c[0]}: {c[3]!r} -> {c[4]!r}', why or '', flush=True)
    print(f'{len(tutti)} cambi: {conta}')
    sys.exit(bool(conta['SFUGGITI']))


if __name__ == '__main__':
    main()
