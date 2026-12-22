"""Prova a caso mirata sulla ricerca del nome dichiarato (giro 13, dopo il rilievo dei revisori del giro 12).

Il convertitore scrive 0 nei registri semplici senza valore iniziale; per trovare la dichiarazione usa la colonna
di Verilator, che è sbagliata dopo un commento `/* */` (conta una colonna sola) e non punta a un nome semplice se la
dichiarazione usa un identificatore con escape (`\\r1 ` è lo stesso nome di `r1`) o una macro. Al giro 12, in questi
casi, il convertitore cercava l'unica occorrenza del nome sulla riga e poteva scrivere lo 0 su un'altra cosa
(attributo, variabile di un blocco generate spento): risultato sbagliato. Questa prova genera moduli piccoli, quasi
sempre accettabili, con 1-3 registri senza valore iniziale scritti con una costante diversa da 0 (circt-verilog li
sostituisce con la costante, Verilator parte da 0: se lo 0 non arriva nel posto giusto il confronto lo vede) e con
le forme di dichiarazione dei rilievi: nome semplice, escape con lo stesso nome in un attributo o in un generate
spento sulla riga, macro, commento prima del nome con dentro il nome; blocchi `always` o `always_ff`; dal giro 14
le forme del giro 13: `ifdef VERILATOR` con la dichiarazione nei due rami, macro su due righe con lo stesso nome in un
generate spento alla colonna data da Verilator, `line che porta la dichiarazione sulla riga di un registro con lo
stesso nome in un altro modulo (`@SELF@` è il percorso del file, messo da fuzz_n5.un_caso).

Usa la macchina di fuzz_n5.py (stessi esiti, stesso confronto con Verilator, FNX_CONVERTI per un converti.py
vecchio): fuzz_n5.genera è sostituita da genera_nomi prima di partire.
Uso (dopo source $FNX_STRUMENTI/ambiente.sh): python3 -I fuzz_nomi.py N SEME PROCESSI CARTELLA
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fuzz_n5  # noqa: E402

FORME = ("semplice", "escape_attributo", "escape_generate", "escape", "macro", "commento_dich", "commento_nome",
         "ifdef_verilator", "macro_due_righe", "line")


def genera_nomi(r):
    """Testo del modulo q e clock usati; i nomi delle forme usate sono in un commento in testa."""
    n = r.randint(1, 3)
    regs = [f"r{i}" for i in range(n)]
    macro, dich, corpo, usate, sotto = [], [], [], [], []
    for i, nome in enumerate(regs):
        forma = r.choice(FORME)
        usate.append(forma)
        base = f"reg [3:0] {nome};"
        if forma == "semplice":
            d = base
        elif forma == "escape_attributo":
            d = f"(* {nome} *) reg [3:0] \\{nome} ;"
        elif forma == "escape_generate":
            d = f"reg [3:0] \\{nome} ; if (0) begin : gm{i} wire [3:0] {nome} = 4'd1; end"
        elif forma == "escape":
            d = f"reg [3:0] \\{nome} ;"
        elif forma == "macro":
            macro.append(f"`define D_{nome} reg [3:0] {nome};\n")
            d = f"`D_{nome}"
        elif forma == "commento_dich":
            d = f"/*{base}*/ {base}"
        elif forma == "commento_nome":
            d = f"/* {nome} */ {base}"
        elif forma == "ifdef_verilator":
            # giro 14 (revisori del giro 13): Verilator legge il ramo VERILATOR, circt-verilog l'altro
            d = f"`ifdef VERILATOR\n  {base[:-1]} /* verilator public */;\n`else\n  {base}\n`endif"
        elif forma == "macro_due_righe":
            # Verilator dà alla seconda riga del corpo della macro la riga dove si usa e la colonna del corpo: lì c'è
            # lo stesso nome in un generate spento
            prima = f"if (0) begin : g{i} reg [3:0] "
            d = f"{prima}{nome}; end `D2_{nome}"
            col = 2 + len(prima)
            macro.append(f"`define D2_{nome} reg [3:0] z{i}; \\\n" + " " * (col - len("reg [3:0] ")) + f"{base}\n")
        else:
            # `line che porta la dichiarazione di q.{nome} sulla riga della dichiarazione di s.{nome} (altro modulo)
            sotto.append(nome)
            d = f"`line @RIGA_{nome}@ \"@SELF@\" 0\n  {base}"
        dich.append(d)
        parola = r.choice(("always", "always_ff"))
        c = r.randint(1, 15)
        if r.random() < 0.7:
            corpo.append(f"  {parola} @(posedge clka) if (x[{i}]) {nome} <= 4'd{c};")
        else:
            corpo.append(f"  {parola} @(posedge clka) {nome} <= {nome} + x;")
    r.shuffle(dich)
    una = [d for d in dich if "\n" not in d and "`D2_" not in d]
    if r.random() < 0.5 and una:
        righe = ["  " + "  ".join(una)] + ["  " + d for d in dich if d not in una]
    else:
        righe = ["  " + d for d in dich]
    tutti = regs + ["4'd0"] * (3 - n)
    modulo_s = "".join(f"module s{j}(input clk, input [3:0] x, output [3:0] y);\n  reg [3:0] {n};\n"
                       f"  always @(posedge clk) {n} <= x;\n  assign y = {n};\nendmodule\n" for j, n in enumerate(sotto))
    istanze = "".join(f"\n  wire [3:0] w{j}; s{j} u{j}(.clk(clka), .x(x), .y(w{j}));" for j in range(len(sotto)))
    testo = (f"// forme: {' '.join(usate)}\n" + "".join(macro) + modulo_s
             + "module q(input clka, input clkb, input rst, input rst_n, input a, input [3:0] x, output [7:0] o0, "
             "output [7:0] o1);\n" + "\n".join(righe + corpo) + istanze
             + f"\n  assign o0 = {{{tutti[1]}, {tutti[0]}}};\n  assign o1 = {{4'b0, {tutti[2]}}};\nendmodule\n")
    righe_testo = testo.split("\n")
    for j, n in enumerate(sotto):
        k = righe_testo.index(f"module s{j}(input clk, input [3:0] x, output [3:0] y);") + 2
        testo = testo.replace(f"@RIGA_{n}@", str(k))
    return testo, ["clka"]


if __name__ == "__main__":
    fuzz_n5.genera = genera_nomi
    sys.exit(fuzz_n5.main(sys.argv[1:]))
