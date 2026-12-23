"""Prova mirata a 0 € dopo la chiusura di N5 (chiesta da Mirco il 22/12/2026, senza riaprire N5).

Due famiglie di moduli piccoli, generati a caso e confrontati con Verilator ciclo per ciclo (stessa macchina di
fuzz_n5.py: convertitore v2, confronto stretto con la copia 0 di Verilator nei modi "v2" e "v0"):

  mem     (punto 1 di Mirco) memorie da 8 a 64 elementi che circt-verilog tiene intere come registro-array (con 3
          letture circt-verilog non fa una seq.firmem: per quella c'è la famiglia "firmem", sotto), con le
          forme che possono far sostituire un elemento con una costante: elemento scritto solo con una costante,
          elemento con indice costante scritto con dati, elemento che tiene se stesso, scritture a pezzi di bit
          (anche con costanti), scritture in due blocchi o su due clock, letture con indice costante, `case` con
          indici costanti, tipi a 2 stati (`bit`), indici al contrario ([D-1:0]), memoria in un sotto-modulo con
          parametri e 1-3 copie (anche una copia in cui il parametro rende la scrittura costante).
  vicine  (punto 2 di Mirco) varianti vicine delle 3 forme corrette dopo la revisione unica del piano C:
          V1 memoria piccola divisa in registri in un sotto-modulo con copie di grandezza uguale o diversa (numero di
             elementi e larghezza), con elementi scritti con dati, costanti o costanti solo per un valore del
             parametro;
          V2 elemento di una memoria piccola scritto a pezzi di bit (pezzi con dati, con costanti, pezzi che non
             coprono tutto l'elemento), insieme a elementi interi con dati o costanti;
          V3 reset attivo basso (`negedge rst_n`) e discesa del clock con direttive `line in posti diversi (dentro
             `ifdef VERILATOR`/`ifndef VERILATOR`, fuori, nessuna), stesso nome del registro in due moduli o nomi
             diversi, e designi con `line senza discesa né reset attivo basso.
  bersaglio  le stesse 3 forme pesate verso le forme esatte dei rilievi e i loro vicini giusti.
  firmem     (punto 1, dopo la revisione gstack/57) memorie con una scrittura e una lettura: seq.firmem.
  bersaglio2 (punto 2, dopo la revisione gstack/58) "bersaglio" con letture una per una e `line dopo un commento o
             in una macro.

Esiti come fuzz_n5.py: fermato (messaggio), accettato_uguale, accettato_DIVERSO (valore sbagliato in silenzio: deve
essere 0), errore. Ogni riga di esiti.jsonl porta anche "famiglia" e "forma" (le scelte del generatore), per contare
per forma e per confrontare con un convertitore vecchio (stesso caso, stesso testo: il testo dipende solo da seme e
numero del caso).
Uso (dalla cartella fuzz, dopo source $FNX_STRUMENTI/ambiente.sh):
  python3 -I prova_mirata.py FAMIGLIA N SEME PROCESSI CARTELLA      (FAMIGLIA = mem | vicine | bersaglio | firmem | bersaglio2)
Per un convertitore vecchio: questo file copiato nella stessa posizione di un albero fatto con git archive (le
correzioni stanno anche in converti2.py e forme_negedge.py, FNX_CONVERTI non basta).
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fuzz_n5  # noqa: E402

PORTE = ("module q(input clka, input clkb, input rst, input rst_n, input we, input [3:0] x, input [3:0] y, "
         "input [3:0] r, input [7:0] a, input [7:0] b, output [7:0] o0, output [7:0] o1, output [7:0] o2);")


def _k(r, w):
    return f"{w}'d{r.getrandbits(w)}"


def _pezzi(r, w):
    """Divide [w-1:0] in 2-3 pezzi contigui: lista di (alto, basso)."""
    tagli = sorted(r.sample(range(1, w), min(w - 1, r.randint(1, 2))))
    bordi = [0] + tagli + [w]
    return [(bordi[i + 1] - 1, bordi[i]) for i in range(len(bordi) - 1)]


# ---------------------------------------------------------------- famiglia mem (punto 1)

def _scritture_mem(r, nome, d, w, ab, forma):
    """1-4 istruzioni di scrittura sulla memoria `nome` (d elementi, w bit, indirizzo largo ab)."""
    def ind(v):
        return v if ab == 4 else f"{{{ab - 4}'b0, {v}}}" if ab > 4 else f"{v}[{ab - 1}:0]"

    def dato(v):
        return f"{v}[{w - 1}:0]"
    scelte = ["dati", "cost_cost", "cost_dati", "dati_cost", "pezzo", "bit", "rmw", "tiene_cost", "xor", "case",
              "pezzi_cost"]
    out = []
    for _ in range(r.randint(1, 4)):
        s = r.choice(scelte)
        c = r.randrange(d)
        forma.append(s)
        if s == "dati":
            out.append(f"{nome}[{ind('x')}] <= {dato('a')};")
        elif s == "cost_cost":
            out.append(f"{nome}[{c}] <= {_k(r, w)};")
        elif s == "cost_dati":
            out.append(f"{nome}[{c}] <= {dato('b')};")
        elif s == "dati_cost":
            out.append(f"{nome}[{ind('x')}] <= {_k(r, w)};")
        elif s == "pezzo" and w >= 2:
            p = r.choice(_pezzi(r, w))
            out.append(f"{nome}[{ind('x')}][{p[0]}:{p[1]}] <= a[{p[0]}:{p[1]}];")
        elif s == "bit":
            out.append(f"{nome}[{ind('y')}][{r.randrange(w)}] <= b[0];")
        elif s == "rmw":
            out.append(f"{nome}[{ind('x')}] <= {nome}[{ind('y')}] + {w}'d1;")
        elif s == "tiene_cost":
            out.append(f"{nome}[{c}] <= {nome}[{c}];")
        elif s == "xor":
            out.append(f"{nome}[{ind('y')}] <= {dato('b')} ^ {nome}[{ind('x')}];")
        elif s == "case":
            c2 = r.randrange(d)
            out.append(f"case (x[1:0]) 2'd0: {nome}[{c}] <= {dato('a')}; 2'd1: {nome}[{c2}] <= {_k(r, w)}; "
                       f"default: ; endcase")
        elif s == "pezzi_cost" and w >= 2:
            for hi, lo in _pezzi(r, w):
                v = f"a[{hi}:{lo}]" if r.random() < 0.5 else _k(r, hi - lo + 1)
                out.append(f"{nome}[{c}][{hi}:{lo}] <= {v};")
        else:
            out.append(f"{nome}[{ind('x')}] <= {dato('a')};")
    return out


def _blocchi_mem(r, nome, d, w, ab, forma, clk_a="clka", clk_b="clkb"):
    righe = []
    n_blocchi = r.choice([1, 1, 2])
    for i in range(n_blocchi):
        corpo = _scritture_mem(r, nome, d, w, ab, forma)
        guardia = r.choice(["", "if (we) ", "if (a[7]) "])
        clk = clk_a if i == 0 or r.random() < 0.5 else clk_b
        fronte = r.choice(["posedge", "posedge", "negedge"])
        # always_ff solo con un blocco solo: due always_ff sulla stessa variabile sono illegali (circt-verilog)
        tipo = "always" if n_blocchi > 1 else r.choice(["always", "always_ff"])
        forma.append(f"{tipo}_{fronte}")
        righe.append(f"  {tipo} @({fronte} {clk}) {guardia}begin {' '.join(corpo)} end")
    return righe


def _letture_mem(r, nome, d, w, ab, forma):
    def ind(v):
        return v if ab == 4 else f"{{{ab - 4}'b0, {v}}}" if ab > 4 else f"{v}[{ab - 1}:0]"

    def a8(e):
        return e if w == 8 else f"{{{8 - w}'b0, {e}}}"
    c = r.randrange(d)
    l1 = r.choice(["cost", "reg"])
    forma.append(f"lettura_{l1}")
    righe = [f"  assign o0 = {a8(f'{nome}[{ind(chr(114))}]')};"]
    if l1 == "cost":
        righe.append(f"  assign o1 = {a8(f'{nome}[{c}]')};")
    else:
        righe += [f"  reg [{w - 1}:0] rd = {w}'d0;", f"  always @(posedge clka) rd <= {nome}[{ind('r')}];",
                  f"  assign o1 = {a8('rd')};"]
    righe.append(f"  assign o2 = {a8(f'{nome}[{ind(chr(121))}] ^ {nome}[{ind(chr(120))}]')};")
    return righe


def genera_mem(r):
    forma = []
    if r.random() < 0.7:
        d = r.choice([16, 16, 32, 8, 64])
        w = r.choice([8, 8, 4, 1])
        ab = max(1, (d - 1).bit_length())
        tipo = r.choice(["reg", "logic", "bit"])
        verso = r.choice(["su", "giu"])
        forma += [f"d{d}", f"w{w}", tipo, verso]
        rng = f"[0:{d - 1}]" if verso == "su" else f"[{d - 1}:0]"
        righe = [PORTE, f"  {tipo} [{w - 1}:0] m {rng};"]
        righe += _blocchi_mem(r, "m", d, w, ab, forma)
        righe += _letture_mem(r, "m", d, w, ab, forma)
        righe.append("endmodule")
        return "\n".join(righe) + "\n", {"clka", "clkb"}, forma
    # memoria in un sotto-modulo con parametri, 1-3 copie
    forma.append("sotto")
    d0, w = r.choice([16, 32]), 8
    ab = (d0 - 1).bit_length()
    sotto = ["module mm #(parameter D = 16, parameter P = 0) (input clka, input clkb, input we, input [3:0] x, "
             "input [3:0] y, input [3:0] r, input [7:0] a, input [7:0] b, output [7:0] o0, output [7:0] o1, "
             "output [7:0] o2);",
             f"  reg [{w - 1}:0] m [0:D-1];"]
    sf = []
    corpo = _scritture_mem(r, "m", 16, w, ab, sf)
    forma += sf
    c = r.randrange(16)
    corpo.append(f"if (P == 1) m[{c}] <= {_k(r, w)}; else m[{c}] <= b;")
    forma.append("costante_per_P")
    sotto.append(f"  always @(posedge clka) {r.choice(['', 'if (we) '])}begin {' '.join(corpo)} end")
    lf = []
    sotto += _letture_mem(r, "m", 16, w, ab, lf)
    forma += lf
    sotto.append("endmodule")
    copie = r.randint(1, 3)
    top = [PORTE]
    uscite = []
    for i in range(copie):
        dd = r.choice([d0, d0, 2 * d0])
        p = r.choice([0, 1])
        forma.append(f"copia_D{dd}_P{p}")
        top.append(f"  wire [7:0] u{i}0, u{i}1, u{i}2;")
        top.append(f"  mm #(.D({dd}), .P({p})) c{i} (.clka(clka), .clkb(clkb), .we(we), .x(x), .y(y), .r(r), "
                   f".a(a), .b(b), .o0(u{i}0), .o1(u{i}1), .o2(u{i}2));")
        uscite.append(i)
    for j in range(3):
        top.append(f"  assign o{j} = {' ^ '.join(f'u{i}{j}' for i in uscite)};")
    top.append("endmodule")
    return "\n".join(top + sotto) + "\n", {"clka"}, forma


# ---------------------------------------------------------------- famiglia vicine (punto 2)

def genera_v1(r):
    """Memoria piccola divisa in registri, in un sotto-modulo con copie di grandezza uguale o diversa."""
    forma = ["V1"]
    copie = [(r.choice([2, 3, 4]), r.choice([2, 4, 8])) for _ in range(r.randint(1, 3))]
    if r.random() < 0.4:
        copie = [copie[0]] * len(copie)
        forma.append("copie_uguali")
    else:
        forma.append("copie_diverse" if len(set(copie)) > 1 else "copia_sola" if len(copie) == 1 else "copie_uguali")
    sotto = ["module s #(parameter N = 2, parameter W = 4) (input clka, input we, input [7:0] a, input [7:0] b, "
             "input [3:0] x, output [7:0] o);",
             "  reg [W-1:0] sm [0:N-1];"]
    corpo = []
    for e in range(4):
        s = r.choice(["dati", "dati_piu", "cost", "cost_se_N", "tiene", "niente"])
        forma.append(f"e{e}_{s}")
        g = f"if (N > {e}) " if e >= 2 else ""
        if s == "dati":
            corpo.append(f"{g}sm[{e}] <= a[W-1:0];")
        elif s == "dati_piu":
            corpo.append(f"{g}sm[{e}] <= b[W-1:0] + 1'b1;")
        elif s == "cost":
            corpo.append(f"{g}sm[{e}] <= {r.randint(1, 3)};")
        elif s == "cost_se_N":
            corpo.append(f"{g}sm[{e}] <= (N > {r.choice([2, 3])}) ? {r.randint(1, 3)} : a[W-1:0];")
        elif s == "tiene":
            corpo.append(f"{g}sm[{e}] <= sm[{e}];")
    if r.random() < 0.5:
        corpo.append("sm[x[1:0] % N] <= b[W-1:0];")
        forma.append("indice_variabile")
    sotto.append(f"  always @(posedge clka) if (we) begin {' '.join(corpo)} end")
    lettura = " ^ ".join(f"((N > {e}) ? {{{{(8-W){{1'b0}}}}, sm[{e}]}} : 8'd0)" if e >= 2 else
                         f"{{{{(8-W){{1'b0}}}}, sm[{e}]}}" for e in range(4))
    sotto.append(f"  wire [7:0] tutti = {lettura};")
    sotto.append("  assign o = tutti ^ {{(8-W){1'b0}}, sm[x[1:0] % N]};")
    sotto.append("endmodule")
    top = [PORTE]
    for i, (n, w) in enumerate(copie):
        top.append(f"  wire [7:0] u{i};")
        top.append(f"  s #(.N({n}), .W({w})) c{i} (.clka(clka), .we(we), .a(a), .b(b), .x(x), .o(u{i}));")
        forma.append(f"N{n}W{w}")
    uu = [f"u{i}" for i in range(len(copie))]
    top.append(f"  assign o0 = {uu[0]};")
    top.append(f"  assign o1 = {uu[-1]};")
    top.append(f"  assign o2 = {' ^ '.join(uu)};")
    top.append("endmodule")
    # W=8 con (8-W) = 0: la replica di 0 bit non è Verilog legale, si scrive senza
    testo = "\n".join(top + sotto) + "\n"
    if all(w == 8 for _n, w in copie):
        testo = testo.replace("{{(8-W){1'b0}}, sm[", "{sm[").replace("{{{(8-W){1'b0}}, sm[", "{sm[")
    return testo, {"clka"}, forma


def genera_v2(r):
    """Elemento di una memoria piccola scritto a pezzi di bit."""
    forma = ["V2"]
    n, w = r.choice([2, 3, 4]), r.choice([4, 8])
    corpo = []
    for e in range(n):
        s = r.choice(["dati", "cost", "pezzi_dati", "pezzi_misti", "pezzi_cost", "pezzo_solo", "niente"])
        forma.append(f"e{e}_{s}")
        if s == "dati":
            corpo.append(f"sm[{e}] <= a[{w - 1}:0];")
        elif s == "cost":
            corpo.append(f"sm[{e}] <= {_k(r, w)};")
        elif s == "pezzo_solo":
            hi, lo = r.choice(_pezzi(r, w))
            corpo.append(f"sm[{e}][{hi}:{lo}] <= b[{hi}:{lo}];")
        elif s.startswith("pezzi"):
            for hi, lo in _pezzi(r, w):
                dati = s == "pezzi_dati" or (s == "pezzi_misti" and r.random() < 0.5)
                corpo.append(f"sm[{e}][{hi}:{lo}] <= {f'a[{hi}:{lo}] ^ b[{hi}:{lo}]' if dati else _k(r, hi - lo + 1)};")
    if r.random() < 0.3:
        corpo.append(f"sm[x[1:0] % {n}] <= b[{w - 1}:0];")
        forma.append("indice_variabile")
    righe = [PORTE, f"  reg [{w - 1}:0] sm [0:{n - 1}];",
             f"  always @(posedge clka) {r.choice(['', 'if (we) '])}begin {' '.join(corpo)} end"]
    tutti = ", ".join(f"sm[{e}]" for e in range(n))
    righe.append(f"  wire [{n * w - 1}:0] tutti = {{{tutti}}};")
    righe.append("  assign o0 = tutti[7:0];")
    righe.append(f"  assign o1 = tutti[{n * w - 1}:{n * w - 8}];")
    righe.append(f"  assign o2 = {{{8 - w}'b0, sm[x[1:0] % {n}]}};" if w < 8 else f"  assign o2 = sm[x[1:0] % {n}];")
    righe.append("endmodule")
    return "\n".join(righe) + "\n", {"clka"}, forma


def genera_v3(r):
    """Reset attivo basso e discesa con direttive `line in posti diversi."""
    forma = ["V3"]
    posto = r.choice(["ifdef", "ifndef", "ifdef_else", "fuori", "nessuna", "nessuna", "solo_altro_modulo"])
    forma.append(f"line_{posto}")
    stesso_nome = r.random() < 0.6
    forma.append("stesso_nome" if stesso_nome else "nomi_diversi")
    regola = r.choice(["negedge_rst_n", "negedge_rst_n", "posedge_rst_inv", "negedge_clk", "negedge_clk", "nessuna"])
    forma.append(f"sotto_{regola}")
    regola_top = r.choice(["posedge_rst", "negedge_rst_n", "nessuna"])
    forma.append(f"top_{regola_top}")
    nome_s = "k" if stesso_nome else "ks"

    def line(n):
        return f"`line {n} \"@SELF@\" 0"

    def sempre(nome, reg_):
        if reg_ == "negedge_rst_n":
            return f"  always @(posedge clka or negedge rst_n) if (!rst_n) {nome} <= 4'd3; else {nome} <= x;"
        if reg_ == "posedge_rst_inv":
            return f"  always @(posedge clka or posedge rsti) if (rsti) {nome} <= 4'd3; else {nome} <= x + 4'd1;"
        if reg_ == "posedge_rst":
            return f"  always @(posedge clka or posedge rst) if (rst) {nome} <= 4'd5; else {nome} <= {nome} + x;"
        if reg_ == "negedge_clk":
            return f"  always @(negedge clka) {nome} <= {nome} ^ x;"
        return f"  always @(posedge clka) {nome} <= {nome} + x;"

    def dich(nome):
        d = f"  reg [3:0] {nome} = 4'd0;"
        n1, n2 = r.randint(1, 40), r.randint(1, 40)
        if posto == "ifdef":
            return ["`ifdef VERILATOR", line(n1), "`endif", d]
        if posto == "ifndef":
            return ["`ifndef VERILATOR", line(n1), "`endif", d]
        if posto == "ifdef_else":
            return ["`ifdef VERILATOR", d, "`else", d, "`endif"] if r.random() < 0.5 else \
                ["`ifdef VERILATOR", line(n1), "`else", line(n2), "`endif", d]
        if posto == "fuori":
            return [line(n1), d]
        return [d]
    sotto = ["module s(input clka, input rst_n, input [3:0] x, output [3:0] o);", "  wire rsti = ~rst_n;"]
    sotto += dich(nome_s) if posto != "solo_altro_modulo" else [f"  reg [3:0] {nome_s} = 4'd0;"]
    sotto += [sempre(nome_s, regola), f"  assign o = {nome_s};", "endmodule"]
    top = [PORTE]
    top += dich("k") if posto not in ("solo_altro_modulo",) else [line(r.randint(1, 40)), "  reg [3:0] k = 4'd0;"]
    top += [sempre("k", regola_top), "  wire [3:0] us;",
            "  s u(.clka(clka), .rst_n(rst_n), .x(x), .o(us));",
            "  assign o0 = {4'd0, k};", "  assign o1 = {4'd0, us};", "  assign o2 = {us, k};", "endmodule"]
    return "\n".join(sotto + top) + "\n", {"clka"}, forma


def genera_vicine(r):
    return r.choice([genera_v1, genera_v2, genera_v3])(r)


def genera_bersaglio(r):
    """Famiglia "bersaglio": le stesse 3 forme di "vicine" con le scelte pesate verso le forme esatte dei rilievi della
    revisione unica (p_r55_*, p_c56_*) e verso i loro vicini giusti, che in "vicine" escono di rado (aggiunta dopo la
    prima corsa: in "vicine" il convertitore di prima delle correzioni non sbagliava nessun caso nei primi 280)."""
    scelta = r.choice(["B1", "B2", "B3"])
    forma = [scelta]
    if scelta == "B1":
        w = r.choice([2, 4, 8])
        copie = r.choice([[2, 3], [3, 2], [2, 3, 4], [3, 3], [2, 2], [3]])
        forma += [f"N{'-'.join(map(str, copie))}", f"W{w}"]
        terzo = r.choice(["cost", "cost_se_N", "dati", "dati"])
        forma.append(f"e2_{terzo}")
        e2 = {"cost": "4'd5", "cost_se_N": "(N > 2) ? 4'd5 : a[W-1:0]", "dati": "b[W-1:0] ^ a[W-1:0]"}[terzo]
        corpo = ["sm[0] <= a[W-1:0];", "sm[1] <= b[W-1:0] + 1'b1;", f"sm[N-1] <= {e2};"]
        sotto = ["module s #(parameter N = 2, parameter W = 4) (input clka, input we, input [7:0] a, input [7:0] b, "
                 "input [3:0] x, output [7:0] o);",
                 "  reg [W-1:0] sm [0:N-1];",
                 f"  always @(posedge clka) {r.choice(['', 'if (we) '])}begin {' '.join(corpo)} end"]
        z = "" if w == 8 else f"{8 - w}'b0, "
        sotto.append(f"  assign o = {{{z}sm[N-1] ^ sm[0] ^ sm[1]}};")
        sotto.append("endmodule")
        top = [PORTE]
        for i, n in enumerate(copie):
            top.append(f"  wire [7:0] u{i};")
            top.append(f"  s #(.N({n}), .W({w})) c{i} (.clka(clka), .we(we), .a(a), .b(b), .x(x), .o(u{i}));")
        uu = [f"u{i}" for i in range(len(copie))]
        top += [f"  assign o0 = {uu[0]};", f"  assign o1 = {uu[-1]};", f"  assign o2 = {' ^ '.join(uu)};",
                "endmodule"]
        return "\n".join(top + sotto) + "\n", {"clka"}, forma
    if scelta == "B2":
        n, w = r.choice([2, 3]), r.choice([4, 8])
        tipi = [r.choice(["dati", "pezzi_dati"]) for _ in range(n)]
        if r.random() < 0.5:
            tipi[r.randrange(n)] = r.choice(["cost", "pezzi_cost", "pezzi_misti", "pezzo_solo"])
        corpo = []
        for e, s in enumerate(tipi):
            forma.append(f"e{e}_{s}")
            if s == "dati":
                corpo.append(f"sm[{e}] <= a[{w - 1}:0];")
            elif s == "cost":
                corpo.append(f"sm[{e}] <= {_k(r, w)};")
            elif s == "pezzo_solo":
                hi, lo = r.choice(_pezzi(r, w))
                corpo.append(f"sm[{e}][{hi}:{lo}] <= b[{hi}:{lo}];")
            else:
                for hi, lo in _pezzi(r, w):
                    dati = s == "pezzi_dati" or (s == "pezzi_misti" and r.random() < 0.5)
                    corpo.append(f"sm[{e}][{hi}:{lo}] <= "
                                 f"{f'a[{hi}:{lo}] ^ b[{hi}:{lo}]' if dati else _k(r, hi - lo + 1)};")
        r.shuffle(corpo)
        righe = [PORTE, f"  reg [{w - 1}:0] sm [0:{n - 1}];",
                 f"  always @(posedge clka) {r.choice(['', 'if (we) '])}begin {' '.join(corpo)} end"]
        tutti = ", ".join(f"sm[{e}]" for e in range(n))
        righe += [f"  wire [{n * w - 1}:0] tutti = {{{tutti}}};", "  assign o0 = tutti[7:0];",
                  f"  assign o1 = tutti[{n * w - 1}:{n * w - 8}];", "  assign o2 = 8'd0;", "endmodule"]
        return "\n".join(righe) + "\n", {"clka"}, forma
    # B3: forma di p_c56_2 / p_r55_d6_ifdef_line e i suoi vicini senza `line
    posto = r.choice(["ifdef", "ifndef", "tutti_e_due", "nessuna", "nessuna"])
    forma.append(f"line_{posto}")
    n1, n2 = r.randint(1, 40), r.randint(1, 40)
    sopra = {"ifdef": ["`ifdef VERILATOR", f"`line {n1} \"@SELF@\" 0", "`endif"],
             "ifndef": ["`ifndef VERILATOR", f"`line {n1} \"@SELF@\" 0", "`endif"],
             "tutti_e_due": ["`ifndef VERILATOR", f"`line {n1} \"@SELF@\" 0", "`endif", "`ifdef VERILATOR",
                             f"`line {n2} \"@SELF@\" 0", "`endif"],
             "nessuna": []}[posto]
    reset_top = r.choice(["rsti", "rst"])
    forma.append(f"top_{reset_top}")
    top = [PORTE, "  wire rsti = ~rst_n;"] + sopra + [
        "  reg [3:0] k = 4'd0;",
        f"  always @(posedge clka or posedge {reset_top}) if ({reset_top}) k <= 4'd5; else k <= k + x;",
        "  wire [3:0] us;", "  s u(.clka(clka), .rst_n(rst_n), .x(x), .o(us));",
        "  assign o0 = {4'd0, k};", "  assign o1 = {4'd0, us};", "  assign o2 = {us, k};", "endmodule"]
    sotto = ["module s(input clka, input rst_n, input [3:0] x, output [3:0] o);", "  reg [3:0] k = 4'd0;",
             "  always @(posedge clka or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;", "  assign o = k;",
             "endmodule"]
    return "\n".join(top + sotto) + "\n", {"clka"}, forma


def genera_firmem(r):
    """Famiglia "firmem" (aggiunta dopo la revisione, rilievo alto di gstack/57: con 3 letture circt-verilog fa un
    registro-array, e la famiglia "mem" non produceva mai una seq.firmem): una sola scrittura con indice variabile e
    una sola porta di lettura, le forme in cui circt-verilog 1.165 fa una seq.firmem (MISURATO con conta_firmem.py),
    con dato costante, dato, pezzo di bit (maschera), un bit, dato che dipende dal parametro, in un sotto-modulo con
    1-3 copie o nel top."""
    forma = ["firmem"]
    d = r.choice([16, 32, 64])
    w = r.choice([8, 4, 1])
    ab = (d - 1).bit_length()
    tipo = r.choice(["reg", "logic", "bit"])
    verso = r.choice(["su", "giu"])
    forma += [f"d{d}", f"w{w}", tipo, verso]
    ind = "x" if ab == 4 else f"{{{ab - 4}'b0, x}}"
    ril = "r" if ab == 4 else f"{{{ab - 4}'b0, r}}"
    s = r.choice(["dati", "cost", "pezzo", "bit", "cost_per_P"] if w >= 2 else ["dati", "cost", "cost_per_P"])
    forma.append(s)
    if s == "dati":
        scr = f"m[{ind}] <= a[{w - 1}:0];"
    elif s == "cost":
        scr = f"m[{ind}] <= {_k(r, w)};"
    elif s == "pezzo":
        hi, lo = r.choice(_pezzi(r, w))
        scr = f"m[{ind}][{hi}:{lo}] <= a[{hi}:{lo}];"
    elif s == "bit":
        scr = f"m[{ind}][{r.randrange(w)}] <= b[0];"
    else:
        scr = f"m[{ind}] <= (P == 1) ? {_k(r, w)} : a[{w - 1}:0];"
    guardia = r.choice(["if (we) ", "if (we) ", ""])
    fronte = r.choice(["posedge", "posedge", "negedge"])
    lettura = r.choice(["comb", "reg"])
    forma += [fronte, f"lettura_{lettura}"]
    z = "" if w == 8 else f"{8 - w}'b0, "
    rng = f"[0:{d - 1}]" if verso == "su" else f"[{d - 1}:0]"
    corpo = [f"  {tipo} [{w - 1}:0] m {rng};", f"  always @({fronte} clka) {guardia}begin {scr} end"]
    if lettura == "comb":
        corpo.append(f"  assign o = {{{z}m[{ril}]}};")
    else:
        corpo += [f"  reg [{w - 1}:0] rd = {w}'d0;", f"  always @(posedge clka) rd <= m[{ril}];",
                  f"  assign o = {{{z}rd}};"]
    if r.random() < 0.5:
        forma.append("top")
        corpo = [c.replace("(P == 1)", "1'b0") for c in corpo]
        righe = [PORTE, "  wire [7:0] o;"] + corpo + ["  assign o0 = o;", "  assign o1 = 8'd0;",
                                                     "  assign o2 = 8'd0;", "endmodule"]
        return "\n".join(righe) + "\n", {"clka"}, forma
    forma.append("sotto")
    sotto = ["module mm #(parameter P = 0) (input clka, input we, input [3:0] x, input [3:0] r, input [7:0] a, "
             "input [7:0] b, output [7:0] o);"] + corpo + ["endmodule"]
    copie = [r.choice([0, 1]) for _ in range(r.randint(1, 3))]
    forma += [f"copie_P{''.join(map(str, copie))}"]
    top = [PORTE]
    for i, p in enumerate(copie):
        top += [f"  wire [7:0] u{i};",
                f"  mm #(.P({p})) c{i} (.clka(clka), .we(we), .x(x), .r(r), .a(a), .b(b), .o(u{i}));"]
    uu = [f"u{i}" for i in range(len(copie))]
    top += [f"  assign o0 = {uu[0]};", f"  assign o1 = {uu[-1]};", f"  assign o2 = {' ^ '.join(uu)};", "endmodule"]
    return "\n".join(top + sotto) + "\n", {"clka"}, forma


def genera_bersaglio2(r):
    """Famiglia "bersaglio2" (aggiunta dopo la revisione, gstack/58): come "bersaglio", ma B2 legge gli elementi uno
    per uno (la lettura `wire tutti = {sm[0], ...}` faceva fermare il convertitore su hw.bitcast e nessun caso
    arrivava al confronto, rilievo medio) e B3 ha anche la direttiva `line dopo un commento sulla stessa riga e dentro
    una macro (rilievo critico: la regola cercava `line solo a inizio riga)."""
    testo, usati, forma = genera_bersaglio(r)
    if forma[0] == "B2":
        n = int(re.search(r"sm \[0:(\d)\]", testo).group(1)) + 1
        w = int(re.search(r"reg \[(\d)", testo).group(1)) + 1
        z = "" if w == 8 else f"{8 - w}'b0, "
        letture = [f"  assign o0 = {{{z}sm[0]}};", f"  assign o1 = {{{z}sm[1]}};",
                   f"  assign o2 = {{{z}sm[{n - 1}]}};" if n == 3 else f"  assign o2 = {{{z}sm[0] ^ sm[1]}};"]
        righe = [x for x in testo.split("\n") if x and not x.startswith("  wire [") and
                 not x.startswith("  assign o") and x != "endmodule"]
        testo = "\n".join(righe + letture + ["endmodule"]) + "\n"
    elif forma[0] == "B3" and r.random() < 0.5:
        modo = r.choice(["commento", "macro"])
        forma.append(f"line_{modo}")
        n1 = r.randint(1, 40)
        if modo == "commento":
            agg = [f"/**/ `line {n1} \"@SELF@\" 0"]
            testo = testo.replace("  reg [3:0] k = 4'd0;\n  always @(posedge clka or negedge",
                                  "\n".join(agg) + "\n  reg [3:0] k = 4'd0;\n  always @(posedge clka or negedge", 1)
        else:
            testo = f"`define LA `line {n1} \"@SELF@\" 0\n" + testo.replace(
                "  reg [3:0] k = 4'd0;\n  always @(posedge clka or negedge",
                "`LA\n  reg [3:0] k = 4'd0;\n  always @(posedge clka or negedge", 1)
    return testo, usati, forma


FAMIGLIE = {"mem": genera_mem, "vicine": genera_vicine, "bersaglio": genera_bersaglio, "firmem": genera_firmem,
            "bersaglio2": genera_bersaglio2}
_STATO = {}


def _genera(r):
    testo, _usati, forma = FAMIGLIE[_STATO["famiglia"]](r)
    _STATO["forma"] = forma
    # solo i clock usati davvero (un --clock senza registri ferma il convertitore)
    return testo, {c for c in ("clka", "clkb") if re.search(rf"edge {c}\b", testo)}


_UN_CASO = fuzz_n5.un_caso


def un_caso_mirato(arg):
    """fuzz_n5.un_caso con la famiglia e le scelte del generatore nella riga di esiti.jsonl (funzione del modulo:
    il Pool la passa ai processi per nome)."""
    out, testo = _UN_CASO(arg)
    out["famiglia"] = _STATO["famiglia"]
    out["forma"] = _STATO.get("forma")
    return out, testo


def main(argv):
    _STATO["famiglia"] = argv[0]
    if argv[0] not in FAMIGLIE:
        raise SystemExit(f"famiglia sconosciuta: {argv[0]} (mem | vicine | bersaglio | firmem | bersaglio2)")
    fuzz_n5.genera = _genera
    fuzz_n5.un_caso = un_caso_mirato
    return fuzz_n5.main(argv[1:])


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
