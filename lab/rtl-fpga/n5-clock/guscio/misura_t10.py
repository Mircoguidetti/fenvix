"""T10: misura delle forme di banco (a)-(p1) per il guscio a più clock (D10).

Per ogni forma: un banco SystemVerilog (Verilator --binary --timing) istanzia il chip `due` (chip/due.v: 2 clock,
discesa, reset attivo alto e attivo basso) e il guscio di prova (guscio.py), che campiona ingressi e uscite nei suoi
`always` dei fronti; poi tick_da_fronti() controlla calendario e reset e rigioca() dà gli ingressi campionati a
Interprete2 e confronta le uscite del chip viste dal guscio. Dove la forma ha senso anche per un banco C++ (eval),
la stessa forma si misura con il banco C++ di D9 (banco2.ModelloVerilator2) contro Interprete2, sullo stato.
Uso: python3 -I misura_t10.py [cartella]
"""
import os
import random
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
F2 = os.path.join(QUI, "..", "fnxir2")
sys.path.insert(0, QUI)
sys.path.insert(0, F2)
import guscio as G  # noqa: E402
import prova2 as P  # noqa: E402
import banco2 as B2  # noqa: E402
import interprete2 as I2  # noqa: E402

CHIP = os.path.join(F2, "chip", "due.v")
T = 10                  # tempo SystemVerilog di un tick base
N_TICK = 3000           # tick base per corsa
SEMI = (1, 2, 3)

CLOCK_STD = ["clka=2", "clkb=6@1"]
# il tick base k sta al tempo (k + 1) * T: all'istante 0 un `always` del guscio potrebbe non essere ancora in attesa
# (corsa dell'istante 0 dello standard), quindi tutto parte un tick dopo e clock e reset valgono 0 prima
GEN_A = "initial begin clka = 0; #(1*T); forever begin clka = 1; #(1*T); clka = 0; #(1*T); end end"
GEN_B = "initial begin clkb = 0; #(2*T); forever begin clkb = 1; #(3*T); clkb = 0; #(3*T); end end"
GEN_B_DELTA = "initial begin clkb = 0; #(2*T); forever begin #0 clkb = 1; #(3*T); #0 clkb = 0; #(3*T); end end"
X_PRIMA = "always @(negedge clka) begin #(T-1); x = $urandom; end"
R_PRIMA = ("always @(negedge clka) begin #(T-1); if ($urandom % 30 == 0) rst = ~rst; "
           "if ($urandom % 30 == 0) rst_n = ~rst_n; end")

_RB = (os.path.join(QUI, "chip", "rb.v"), ["clka", "clkb", "rst_n", "x", "ya", "yd"], "rb")
CHIP_ALTRI = {   # nome: (file, dichiarazioni del banco, porte, modulo)
    "g1": (os.path.join(QUI, "chip", "g1.v"), "reg clka = 0, clkb = 0; reg [7:0] x = 0, og = 0; wire [7:0] y;",
           ["clka", "clkb", "x", "y"], "g1"),
    "rb1": (_RB[0], "reg clka = 0, clkb = 0, rst_n = 1; reg [7:0] x = 0, og = 0; wire [7:0] ya, yd;", _RB[1], _RB[2]),
    "rb0": (_RB[0], "reg clka = 0, clkb = 0, rst_n = 0; reg [7:0] x = 0, og = 0; wire [7:0] ya, yd;", _RB[1], _RB[2]),
}
# clock con tutte le fasi >= 1 (primo tick attivo al tick base 1): clka=4@1, clkb=8@3
CLOCK_FASI = ["clka=4@1", "clkb=8@3"]
GEN_A_F = "initial begin clka = 0; #(2*T); forever begin clka = 1; #(2*T); clka = 0; #(2*T); end end"
GEN_B_F = "initial begin clkb = 0; #(4*T); forever begin clkb = 1; #(4*T); clkb = 0; #(4*T); end end"
X_F = "always @(negedge clka) begin #(T-1); x = $urandom; end"
R_F = "always @(negedge clka) begin #(T-1); if ($urandom % 5 == 0) rst_n = ~rst_n; end"

# forma: (descrizione, clock dichiarati, righe del banco)
FORME = {
    "a": ("ingressi e reset cambiati con `=` prima del fronte (istante senza fronti)", CLOCK_STD,
          [GEN_A, GEN_B, X_PRIMA, R_PRIMA]),
    "b": ("ingressi cambiati con `<=` sul fronte di clka", CLOCK_STD,
          [GEN_A, GEN_B, "always @(posedge clka) x <= $urandom;", R_PRIMA]),
    "c": ("reset cambiati con `<=` sul fronte di clka (attivati e tolti insieme a un fronte usato)", CLOCK_STD,
          [GEN_A, GEN_B, X_PRIMA, "always @(posedge clka) begin if ($urandom % 30 == 0) rst <= ~rst; "
                                  "if ($urandom % 30 == 0) rst_n <= ~rst_n; end"]),
    "c2": ("reset cambiati con `<=` sul fronte di clkb (dominio di b e c)", CLOCK_STD,
           [GEN_A, GEN_B, X_PRIMA, "always @(posedge clkb) begin if ($urandom % 5 == 0) rst <= ~rst; "
                                   "if ($urandom % 5 == 0) rst_n <= ~rst_n; end"]),
    "d": ("reset con un impulso fra due tick attivi", CLOCK_STD,
          [GEN_A, GEN_B, X_PRIMA, "always @(negedge clka) begin #3; if ($urandom % 10 == 0) begin rst_n = 0; #2; "
                                  "rst_n = 1; end end", "initial begin #(T/2); rst_n = 1; end"]),
    "e": ("fronti di clka e clkb dello stesso istante in due passi diversi (#0)", CLOCK_STD,
          [GEN_A, GEN_B_DELTA, X_PRIMA, R_PRIMA]),
    "g": ("clkb fatto nel banco da clka con `<=` (diviso per 2)", ["clka=2", "clkb=4@0"],
          [GEN_A, "initial clkb = 0;", "always @(posedge clka) clkb <= ~clkb;", X_PRIMA, R_PRIMA]),
    "g2": ("clkb fatto nel banco da clka con `=` (diviso per 2)", ["clka=2", "clkb=4@0"],
           [GEN_A, "initial clkb = 0;", "always @(posedge clka) clkb = ~clkb;", X_PRIMA, R_PRIMA]),
    "h": ("ingressi cambiati con `=` sul fronte di clka", CLOCK_STD,
          [GEN_A, GEN_B, "always @(posedge clka) x = $urandom;", R_PRIMA]),
    "k": ("forma (a) con --clock sbagliato (clkb=6@2, il banco ha fase 1): il guscio deve fermarsi",
          ["clka=2", "clkb=6@2"], [GEN_A, GEN_B, X_PRIMA, R_PRIMA]),
    "l": ("reset attivo alto a 1 dal valore iniziale della dichiarazione, tolto al tick 40", CLOCK_STD,
          [GEN_A, GEN_B, X_PRIMA, "initial begin #(41*T - 1); rst = 0; end"], {"rst": 1}),
    "l2": ("reset attivo basso a 1 (tolto) dal valore iniziale della dichiarazione, poi come (a)", CLOCK_STD,
           [GEN_A, GEN_B, X_PRIMA, R_PRIMA], {"rst_n": 1}),
    "l3": ("reset attivo basso tolto prima del tick 0 (0 -> 1 a T/2), poi come (a)", CLOCK_STD,
           [GEN_A, GEN_B, X_PRIMA, R_PRIMA, "initial begin #(T/2); rst_n = 1; end"]),
    "m": ("clkb a 1 dal valore iniziale della dichiarazione (prima discesa senza salita prima)", CLOCK_STD,
          [GEN_A, "initial begin #(2*T); forever begin clkb = 1; #(3*T); clkb = 0; #(3*T); end end", X_PRIMA,
           R_PRIMA], {"clkb": 1}),
    "n1": ("reset attivo basso a 1 dal valore iniziale, poi a 0 prima del tick 0 (a T/2)", CLOCK_STD,
           [GEN_A, GEN_B, X_PRIMA, R_PRIMA, "initial begin #(T/2); rst_n = 0; end"], {"rst_n": 1}),
    "n4": ("reset attivo basso a 1 dal valore iniziale, poi a 0 al tempo 0", CLOCK_STD,
           [GEN_A, GEN_B, X_PRIMA, R_PRIMA, "initial rst_n = 0;"], {"rst_n": 1}),
    "g3": ("chip g1 (registro di clka non su un'uscita), clkb fatto nel banco con `<=`", ["clka=2", "clkb=4@0"],
           [GEN_A, "initial clkb = 0;", "always @(posedge clka) clkb <= ~clkb;", X_PRIMA], None, "g1"),
    "g4": ("chip g1, clkb fatto nel banco con `=`", ["clka=2", "clkb=4@0"],
           [GEN_A, "initial clkb = 0;", "always @(posedge clka) clkb = ~clkb;", X_PRIMA], None, "g1"),
    "b2": ("forma (b) con x = 8'h55 nella dichiarazione", CLOCK_STD,
           [GEN_A, GEN_B, "always @(posedge clka) x <= $urandom;", R_PRIMA], {"x": 0x55}),
    "h2": ("x = 8'h55 nella dichiarazione, poi x = 0 con `=` sul primo fronte di clka", CLOCK_STD,
           [GEN_A, GEN_B, "initial begin #(T); x = 0; end", X_PRIMA, R_PRIMA], {"x": 0x55}),
    "p1": ("reset attivo alto a 1 dal valore iniziale, tolto prima del tick 0 (a T/2), poi come (a)", CLOCK_STD,
           [GEN_A, GEN_B, X_PRIMA, R_PRIMA, "initial begin #(T/2); rst = 0; end"], {"rst": 1}),
    "o1": ("chip rb, fasi >= 1: reset attivo basso a 1 dal valore iniziale, a 0 dopo il tempo del tick 0 e prima "
           "del primo tick attivo", CLOCK_FASI, [GEN_A_F, GEN_B_F, X_F, "initial begin #15; rst_n = 0; end"], None,
           "rb1"),
    "o2": ("chip rb, fasi >= 1: reset attivo basso a 1 dal valore iniziale, poi cambiato con `=` fra i fronti",
           CLOCK_FASI, [GEN_A_F, GEN_B_F, X_F, R_F], None, "rb1"),
    "o3": ("chip rb, fasi >= 1: reset attivo basso da 0, impulso 1 -> 0 prima del primo tick attivo", CLOCK_FASI,
           [GEN_A_F, GEN_B_F, X_F, "initial begin #15; rst_n = 1; #2; rst_n = 0; end"], None, "rb0"),
    "i": ("monitor del banco che legge le uscite dopo #0 sul fronte di clka (forma (a) per gli ingressi)",
          CLOCK_STD, [GEN_A, GEN_B, X_PRIMA, R_PRIMA,
                      "always @(posedge clka) begin #0; $fwrite(mon, \"M %0t %h %h %h %h\\n\", $time, ya, yb, yc, og); "
                      "end",
                      "always @(posedge clka) $fwrite(mon, \"P %0t %h\\n\", $time, og);",
                      "always @(posedge clka) og <= ya + 8'd1;"]),
}




def banco_sv(righe, iniziali=None, chip=None):
    v = {"clka": 0, "clkb": 0, "rst": 0, "rst_n": 0, **(iniziali or {})}
    if chip is None:
        top = "due"
        dich = ["  reg " + ", ".join(f"{n} = {v[n]}" for n in ("clka", "clkb", "rst", "rst_n")) +
                f"; reg [7:0] x = 8'h{v.get('x', 0):02x}; reg [7:0] og = 0;", "  wire [7:0] ya, yb, yc;"]
        porte = ["clka", "clkb", "rst", "rst_n", "x", "ya", "yb", "yc"]
    else:
        _f, d, porte, top = CHIP_ALTRI[chip]
        dich = ["  " + d]
    colleg = ", ".join(f".{n}({n})" for n in porte)
    return "\n".join([
        "`timescale 1ns/1ns",
        "module tb;",
        f"  localparam T = {T};",
        *dich,
        "  integer seme, mon;",
        f"  {top} dut({colleg});",
        f"  fnx_guscio #(.FILE(\"guscio.log\")) g({colleg});",
        "  initial begin if (!$value$plusargs(\"seme=%d\", seme)) seme = 1; void'($urandom(seme)); "
        "mon = $fopen(\"monitor.log\", \"w\"); end",
        f"  initial begin #({N_TICK + 1}*T - 1); $fclose(mon); $finish; end",
        *["  " + r for r in righe],
        "endmodule", ""])


def misura_sv(nome, cartella):
    descr, clock, righe, *resto = FORME[nome]
    iniziali = resto[0] if resto else None
    altro = resto[1] if len(resto) > 1 else None
    file_chip, top = (CHIP_ALTRI[altro][0], CHIP_ALTRI[altro][3]) if altro else (CHIP, "due")
    d = os.path.join(cartella, "sv_" + nome)
    os.makedirs(d, exist_ok=True)
    p = P.prepara([file_chip], top, clock, os.path.join(d, "prep"))
    f = p["f2"]
    G.scrivi(os.path.join(d, "guscio.sv"), G.genera_sv(f))
    G.scrivi(os.path.join(d, "tb.sv"), banco_sv(righe, iniziali, altro))
    r = subprocess.run(["verilator", "--binary", "--timing", "-Wno-fatal", "-Wno-lint", "-Wno-style",
                        "--top-module", "tb", "-Mdir", os.path.join(d, "o"), os.path.join(d, "tb.sv"),
                        os.path.join(d, "guscio.sv"), file_chip], capture_output=True, text=True)
    if r.returncode != 0:
        return [f"ERRORE di Verilator: {r.stderr[-500:]}"]
    esiti = []
    for seme in SEMI:
        subprocess.run([os.path.join(d, "o", "Vtb"), f"+seme={seme}"], cwd=d, capture_output=True, check=True)
        righe_log = G.leggi_registro(open(os.path.join(d, "guscio.log")).read(), f)
        try:
            ticks = G.tick_da_fronti(righe_log, f, T, T)
            fermata = None
        except G.ErroreGuscio as e:
            ticks, fermata = None, str(e)
        if ticks is None:
            # quanto sbaglierebbe il modello senza la fermata: si rigiocano i campionamenti senza i controlli
            gruppi = []
            for x in righe_log:
                if x[0] == "F" and (not gruppi or gruppi[-1][1] != x[1]):
                    gruppi.append((len(gruppi), x[1], [x[2]], x[3], x[4]))
            try:
                n, diff = G.rigioca(f, gruppi, T, T)
            except G.ErroreGuscio as e:
                n, diff = 0, f"il calendario stesso non torna: {e}"
            esiti.append(f"seme {seme}: guscio FERMATO ({fermata[:150]}); senza la fermata: "
                         f"{'0 differenze' if diff is None else diff[:150]}")
            continue
        n, diff = G.rigioca(f, ticks, T, T)
        extra = ""
        if nome == "i":
            mon = [x.split() for x in open(os.path.join(d, "monitor.log")).read().split("\n") if x]
            pre = {int(t): o for _ty, t, *o in [x for x in mon if x[0] == "P"]}
            uscite_f = {t: u for _k, t, _d, _i, u in ticks}
            uguali_chip = sum(1 for x in mon if x[0] == "M" and int(x[1]) in uscite_f and
                              [int(v, 16) for v in x[2:5]] == [uscite_f[int(x[1])][n_] for n_ in ("ya", "yb", "yc")])
            tot = sum(1 for x in mon if x[0] == "M" and int(x[1]) in uscite_f)
            og_vecchio = sum(1 for x in mon if x[0] == "M" and int(x[1]) in pre and x[5] == pre[int(x[1])][0])
            extra = (f"; monitor dopo #0: uscite del chip uguali a quelle di prima del fronte in {uguali_chip} su "
                     f"{tot}; uscita scritta con `<=` letta col valore vecchio in {og_vecchio} su {tot}")
        esiti.append(f"seme {seme}: {n} tick attivi, " + ("0 differenze" if diff is None else f"DIFFERENZA {diff}")
                     + extra)
    return esiti


# ---------- banco C++ (eval) ----------
class FormaCpp(B2.ModelloVerilator2):
    """Varianti del banco D9: (e) clock dello stesso tick in eval diversi; (f) ingressi e fronti nello stesso eval;
    (c) reset cambiati nello stesso eval dei fronti; (d) impulso di reset a un tick base non attivo."""
    forma = "a"

    def livelli_separati(self, t):
        for nome, (p, fa) in self.clocks.items():
            self._metti(self.indice_clock[nome], B2.livello_banco(p, fa, t), 1)
            self.lib.vl_valuta()

    def metti_senza_eval(self, ingressi):
        for nome, v in ingressi.items():
            k = self.indice_ingresso[nome]
            self._metti(k, v, self.ingressi[k - 1][1])


def misura_cpp(forma, p, seme, n_attivi=1500):
    f = p["f2"]
    vl = FormaCpp(p["so0"], p["top"], p["ingressi"], p["uscite"], p["clock_banco"], 0)
    it = I2.Interprete2(f)
    rnd = random.Random(seme)
    mappa = B2.CF.Mappa(f, p["top"], *vl.stato_grezzo(), "verilog", None, None)
    prof = {d["nome"]: d["profondita"] for d in f.mems.values()}
    usati = B2.domini_usati(f)
    valori = {n: 0 for n, _w in p["ingressi"]}
    t_banco = -1
    try:
        for k in range(n_attivi):
            t = it.tick_reale()
            for u in range(t_banco + 1, t):
                if forma == "d" and rnd.random() < 0.1:
                    vl.metti_senza_eval({"rst_n": 1 - valori["rst_n"]})
                    vl.lib.vl_valuta()
                    vl.metti_senza_eval({"rst_n": valori["rst_n"]})
                    vl.lib.vl_valuta()
                vl.livelli(u)
            for n, w in p["ingressi"]:
                if n in ("rst", "rst_n"):
                    if k > 0 and rnd.random() < 0.03:
                        valori[n] ^= 1
                else:
                    valori[n] = rnd.getrandbits(w)
            if forma == "d" and k == 0:
                valori["rst_n"] = 1
            it.imposta(valori)
            it.valuta()
            if forma in ("f", "c"):
                if forma == "f":
                    vl.imposta({n: valori[n] for n in ("rst", "rst_n")})
                    vl.metti_senza_eval({n: v for n, v in valori.items() if n not in ("rst", "rst_n")})
                else:
                    vl.imposta({n: v for n, v in valori.items() if n not in ("rst", "rst_n")})
                    vl.metti_senza_eval({n: valori[n] for n in ("rst", "rst_n")})
                it.fronte()
                for nome, (pp, fa) in vl.clocks.items():
                    vl._metti(vl.indice_clock[nome], B2.livello_banco(pp, fa, t), 1)
                vl.lib.vl_valuta()
            else:
                vl.imposta(valori)
                it.fronte()
                if forma == "e":
                    vl.livelli_separati(t)
                else:
                    vl.livelli(t)
            t_banco = t
            si = it.stato()
            s0 = mappa.da_verilator(*vl.stato_grezzo(), prof)
            for n, v in si.items():
                if v != s0[n]:
                    return f"seme {seme}: DIFFERENZA al tick attivo {k} (tick base {t}): {n} modello {v}, chip {s0[n]}"
        return f"seme {seme}: 0 differenze in {n_attivi} tick attivi (stato)"
    finally:
        vl.chiudi()


def main(argv):
    cartella = argv[0] if argv else tempfile.mkdtemp(prefix="n5t10_")
    os.makedirs(cartella, exist_ok=True)
    print(f"chip: {os.path.relpath(CHIP, QUI)}; tick base = {T} unità di tempo; {N_TICK} tick base per corsa")
    print("== banco SystemVerilog (Verilator --binary --timing) + guscio di prova")
    for nome in FORME:
        print(f"({nome}) {FORME[nome][0]} [clock {' '.join(FORME[nome][1])}]")
        for e in misura_sv(nome, cartella):
            print("    " + e)
    print("== banco C++ (eval, come D9)")
    p = P.prepara([CHIP], "due", CLOCK_STD, os.path.join(cartella, "cpp"))
    for forma, descr in (("a", "ingressi in un eval prima dei fronti (forma di D9)"),
                         ("e", "fronti dello stesso tick in eval diversi"),
                         ("f", "ingressi (non reset) cambiati nello stesso eval dei fronti"),
                         ("c", "reset cambiati nello stesso eval dei fronti"),
                         ("d", "impulso di reset a un tick base non attivo")):
        print(f"({forma}) {descr}")
        for seme in SEMI:
            print("    " + misura_cpp(forma, p, seme))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
