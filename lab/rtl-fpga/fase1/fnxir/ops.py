"""Tabella unica delle operazioni di FNX-IR v0 (F6 del progetto: convertitore, interprete e divisore usano solo questa).

Ogni operazione: nome -> (numero di argomenti valore, numero di argomenti interi, funzione).
La funzione riceve (larghezza del risultato, larghezze degli argomenti, valori, interi) e ritorna un intero >= 0
già mascherato sulla larghezza del risultato. I valori sono interi senza segno.
"""
import sys

# FNX-IR non ha limite di larghezza (contratto §1): i valori larghi si scrivono e si leggono come numeri decimali nel
# testo FNX-IR, nel MLIR e nel codice generato dall'interprete. Python 3.11+ rifiuta per sicurezza la conversione
# fra testo decimale e interi oltre 4.300 cifre (circa 14.280 bit); qui il limite si toglie per tutti i moduli che
# importano questa tabella (trovato con Rocket a 64 core, S8k: ValueError nell'interprete generato).
if hasattr(sys, "set_int_max_str_digits"):
    sys.set_int_max_str_digits(0)


def maschera(w):
    return (1 << w) - 1


def con_segno(v, w):
    return v - (1 << w) if w and (v >> (w - 1)) & 1 else v


def _shl(w, ws, a, _):
    x, n = a
    return (x << n) & maschera(w) if n < w else 0


def _shru(w, ws, a, _):
    x, n = a
    return x >> n if n < w else 0


def _shrs(w, ws, a, _):
    x, n = a
    s = con_segno(x, w)
    return (s >> min(n, w)) & maschera(w)


def _div(segno, resto):
    # Divisione per zero: 0, come Verilator 5.054 (verificato dal revisore, giro 6; K4 del progetto).
    def f(w, ws, a, _):
        x, y = a
        if y == 0:
            return 0
        if not segno:
            return (x % y if resto else x // y) & maschera(w)
        if w in (32, 64) and x == 1 << (w - 1) and y == maschera(w):
            # -MAX / -1 a 32 e 64 bit: Verilator 5.054 dà 0 (verilated_funcs.h, VL_DIVS_III/QQQ e VL_MODDIVS_*,
            # per evitare il SIGFPE di C); alle altre larghezze dà il risultato troncato (-MAX). Si segue Verilator.
            return 0
        sx, sy = con_segno(x, w), con_segno(y, w)
        q = abs(sx) // abs(sy)
        if (sx < 0) != (sy < 0):
            q = -q
        r = sx - q * sy  # resto con il segno del dividendo, come Verilog
        return (r if resto else q) & maschera(w)
    return f


def _cmp(f, segno):
    def g(w, ws, a, _):
        x, y = a
        if segno:
            x, y = con_segno(x, ws[0]), con_segno(y, ws[1])
        return 1 if f(x, y) else 0
    return g


def _concat(w, ws, a, _):
    v = 0
    for x, wx in zip(a, ws):  # il primo argomento sono i bit alti, come comb.concat
        v = (v << wx) | x
    return v


def _repl(w, ws, a, _):
    x, wx = a[0], ws[0]
    v = 0
    for _i in range(w // wx):
        v = (v << wx) | x
    return v


OPS = {
    # nome: (argomenti valore, argomenti interi, funzione)
    "const": (0, 1, lambda w, ws, a, i: i[0] & maschera(w)),
    "and": (2, 0, lambda w, ws, a, i: a[0] & a[1]),
    "or": (2, 0, lambda w, ws, a, i: a[0] | a[1]),
    "xor": (2, 0, lambda w, ws, a, i: a[0] ^ a[1]),
    "add": (2, 0, lambda w, ws, a, i: (a[0] + a[1]) & maschera(w)),
    "sub": (2, 0, lambda w, ws, a, i: (a[0] - a[1]) & maschera(w)),
    "mul": (2, 0, lambda w, ws, a, i: (a[0] * a[1]) & maschera(w)),
    "divu": (2, 0, _div(False, False)),
    "divs": (2, 0, _div(True, False)),
    "modu": (2, 0, _div(False, True)),
    "mods": (2, 0, _div(True, True)),
    "shl": (2, 0, _shl),
    "shru": (2, 0, _shru),
    "shrs": (2, 0, _shrs),
    "eq": (2, 0, _cmp(lambda x, y: x == y, False)),
    "ne": (2, 0, _cmp(lambda x, y: x != y, False)),
    "ult": (2, 0, _cmp(lambda x, y: x < y, False)),
    "ule": (2, 0, _cmp(lambda x, y: x <= y, False)),
    "ugt": (2, 0, _cmp(lambda x, y: x > y, False)),
    "uge": (2, 0, _cmp(lambda x, y: x >= y, False)),
    "slt": (2, 0, _cmp(lambda x, y: x < y, True)),
    "sle": (2, 0, _cmp(lambda x, y: x <= y, True)),
    "sgt": (2, 0, _cmp(lambda x, y: x > y, True)),
    "sge": (2, 0, _cmp(lambda x, y: x >= y, True)),
    "mux": (3, 0, lambda w, ws, a, i: a[1] if a[0] else a[2]),
    "extract": (1, 1, lambda w, ws, a, i: (a[0] >> i[0]) & maschera(w)),
    "concat": (-1, 0, _concat),  # -1: numero variabile di argomenti (almeno 1)
    "repl": (1, 0, _repl),
    # memr è speciale: il primo argomento è una memoria, non un valore (gestita da interprete e divisore)
    "memr": (2, 0, None),
}

# Predicati di comb.icmp in forma generica (verificati il 15/12/2026 con circt-opt --mlir-print-op-generic).
# ceq/cne (=== e !==) sono uguali a eq/ne perché in FNX-IR non esistono X e Z.
ICMP = {0: "eq", 1: "ne", 2: "slt", 3: "sle", 4: "sgt", 5: "sge", 6: "ult", 7: "ule", 8: "ugt", 9: "uge",
        10: "eq", 11: "ne"}

# Operazioni di CIRCT che diventano direttamente un'operazione FNX-IR a 2 argomenti (le variadiche diventano catene).
COMB_BINARIE = {"comb.and": "and", "comb.or": "or", "comb.xor": "xor", "comb.add": "add", "comb.mul": "mul",
                "comb.sub": "sub", "comb.divu": "divu", "comb.divs": "divs", "comb.modu": "modu",
                "comb.mods": "mods", "comb.shl": "shl", "comb.shru": "shru", "comb.shrs": "shrs"}
VARIADICHE = {"and", "or", "xor", "add", "mul"}
