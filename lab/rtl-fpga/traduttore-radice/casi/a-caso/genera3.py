"""terzo generatore: espressioni senza indici variabili, per le estensioni di segno (operandi con e senza segno di larghezze diverse,
in assegnamenti, condizioni, case, argomenti di funzione, porte di istanza e assegnamenti composti)"""
import os
import random
import sys

LARG = (1, 2, 3, 4, 5, 6, 7, 9, 12, 16, 31, 32, 33)
NOMI = [(f"i{w}{s}", w) for w in LARG for s in "us"]
DUE = ["+", "-", "*", "&", "|", "^", "~^", "/", "%", "<", "<=", ">", ">=", "==", "!=", "===", "&&", "||"]


STOPS = [True]   # False: leave out ==?, inside and $clog2 of a variable, where the converter always stops
CON_STRUCT = [False]   # il convertitore si ferma su un campo di struct: solo un modulo su 12 li usa


def costante(r):
    w = r.choice([1, 2, 3, 4, 5, 8, 32])
    return r.choice([str(r.randint(0, 40)), f"{w}'d{r.getrandbits(w)}", f"{w}'sd{r.getrandbits(w)}", f"-{r.randint(1, 9)}", f"{w}'sh{r.getrandbits(w):x}", "'1", "PS", "PU", "PI"])


def foglia(r):
    n, w = r.choice(NOMI)
    k = r.random()
    if k < .72:
        return n
    if k < .82:
        return costante(r)
    a = r.randrange(w)
    b = r.randrange(a, w)
    return r.choice([f"{n}[{a}]", f"{n}[{b}:{a}]", *(["s.a", "s.b", "s"] if CON_STRUCT[0] else []), f"m[{r.randint(0, 3)}]"])


def e(r, p=0):
    if p > 3 or r.random() < .12 + .16 * p:
        return foglia(r)
    a, b = e(r, p + 1), e(r, p + 1)
    k = r.random()
    if k < .55:
        o = r.choice(DUE)
        return f"({a} {o} {b})" if r.random() < .8 else f"({a}) {o} ({b})" if p == 0 else f"(({a}) {o} ({b}))"
    if k < .63:
        return f"({a} {r.choice(['<<', '>>', '>>>', '<<<'])} {r.choice([str(r.randint(0, 9)), foglia(r)])})"
    if k < .73:
        return f"({a} ? {b} : {e(r, p + 1)})"
    if k < .82:
        return r.choice(["-", "~", "!", "&", "|", "^", "~&", "~|", "~^", "+"]) + f"({a})"
    if k < .88:
        return r.choice(["$signed", "$unsigned"]) + f"({a})"
    if k < .93:
        return r.choice([f"{r.choice([2, 3, 5, 8, 17, 40])}'", "signed'", "unsigned'", "int'", "byte'", "shortint'"]) + f"({a})"
    if k < .94:   # 2 ** x: con un'altra base il convertitore si ferma
        return f"({r.choice(['2', "4'd2", "7'd2", "3'sd2", "12'd2"])} ** {r.choice([foglia(r), b, str(r.randint(0, 9)), f"{r.randint(3, 9)}'d{r.randint(0, 7)}"])})"
    if k < .95:
        return r.choice([f"$countones({a})", f"$onehot0({a})", f"({a} !== {b})"] if not STOPS[0] else [f"({a} inside {{{b}, {costante(r)}, [{r.randint(0, 5)}:{r.randint(6, 20)}]}})", f"({a} ==? {b})", f"({a} !=? {b})", f"$countones({a})", f"$onehot0({a})", f"$clog2({a})"])
    if k < .975:
        return f"{{{foglia_larga(r)}, {foglia_larga(r)}}}" if r.random() < .6 else f"{{{r.randint(2, 3)}{{{foglia_larga(r)}}}}}"
    return f"{r.choice(['fs', 'fu', 'fm'])}({a}, {b})"


def foglia_larga(r):
    """dentro { } servono valori con una larghezza scritta"""
    return r.choice([r.choice(NOMI)[0], r.choice(NOMI)[0], f"{r.randint(2, 9)}'({e(r, 3)})", "s.b" if CON_STRUCT[0] else "i4s", "PS"])


def modulo(nome, r, n, stops=True):
    CON_STRUCT[0] = r.random() < 1 / 12
    STOPS[0] = stops or CON_STRUCT[0]
    porte = ["input clk"] + [f"input {'signed ' if s == 's' else ''}[{w - 1}:0] i{w}{s}" for w in LARG for s in "us"]
    dich = ["  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;",
            "  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;",
            "  st s; assign s = i9u; reg signed [5:0] m [0:3];",   # un registro struct il convertitore non lo regge
            "  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction",
            "  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction",
            "  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction"]
    corpo = ["    m[i2u] <= i6s;"]
    fuori = []
    for k in range(n):
        w = r.choice([1, 2, 4, 7, 8, 13, 24, 32, 33, 48, 65])
        sg = r.choice(["", "signed "])
        t = r.random()
        fuori.append(f"output reg {sg}[{w - 1}:0] q{k}")
        if t < .45:
            corpo.append(f"    q{k} <= {e(r)};")
        elif t < .55:
            corpo.append(f"    if ({e(r)}) q{k} <= {e(r)}; else q{k} <= {e(r)};")
        elif t < .65:
            corpo.append(f"    case ({e(r, 1)}) {e(r, 2)}: q{k} <= {e(r, 1)}; {e(r, 2)}, {costante(r)}: q{k} <= {e(r, 1)}; default: q{k} <= {e(r, 2)}; endcase")
        elif t < .75:
            v = r.choice([5, 9, 20, 40])
            dich.append(f"  reg {r.choice(['', 'signed '])}[{v - 1}:0] v{k};")
            corpo.append(f"    v{k} = {e(r, 1)}; v{k} {r.choice(['+=', '-=', '*=', '&=', '|=', '^=', '>>=', '>>>=', '<<='])} {e(r, 2)}; q{k} <= v{k};")
        elif t < .85:
            v = r.choice([3, 8, 11, 36])
            dich.append(f"  wire {r.choice(['', 'signed '])}[{v - 1}:0] w{k} = {e(r)};")
            corpo.append(f"    q{k} <= w{k};")
        elif t < .95:
            v = r.choice([4, 10, 34])
            dich.append(f"  logic {r.choice(['', 'signed '])}[{v - 1}:0] c{k}; always_comb begin c{k} = {e(r, 1)}; if ({e(r, 2)}) c{k} = {e(r, 1)}; end")
            corpo.append(f"    q{k} <= c{k};")
        else:
            corpo.append(f"    {{q{k}}} <= {e(r)};")
    return f"module {nome}(" + ", ".join(porte + fuori) + ");\n" + "\n".join(dich) + "\n  always @(posedge clk) begin\n" + "\n".join(corpo) + "\n  end\nendmodule\n"


if __name__ == "__main__":
    dove, quanti, n, seme = sys.argv[1], *map(int, sys.argv[2:5])
    os.makedirs(dove, exist_ok=True)
    for k in range(quanti):
        with open(f"{dove}/espr_{seme + k}.sv", "w") as f:
            f.write(modulo(f"espr_{seme + k}", random.Random(f"espr{seme + k}"), n))
