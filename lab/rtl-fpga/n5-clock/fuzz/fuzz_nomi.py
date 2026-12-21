"""Prova a caso mirata sulla ricerca del nome dichiarato (giro 13, dopo il rilievo dei revisori del giro 12).

Il convertitore scrive 0 nei registri semplici senza valore iniziale; per trovare la dichiarazione usa la colonna
di Verilator, che è sbagliata dopo un commento `/* */` (conta una colonna sola) e non punta a un nome semplice se la
dichiarazione usa un identificatore con escape (`\\r1 ` è lo stesso nome di `r1`) o una macro. Al giro 12, in questi
casi, il convertitore cercava l'unica occorrenza del nome sulla riga e poteva scrivere lo 0 su un'altra cosa
(attributo, variabile di un blocco generate spento): risultato sbagliato. Questa prova genera moduli piccoli, quasi
sempre accettabili, con 1-3 registri senza valore iniziale scritti con una costante diversa da 0 (circt-verilog li
sostituisce con la costante, Verilator parte da 0: se lo 0 non arriva nel posto giusto il confronto lo vede) e con
le forme di dichiarazione dei rilievi: nome semplice, escape con lo stesso nome in un attributo o in un generate
spento sulla riga, macro, commento prima del nome con dentro il nome; blocchi `always` o `always_ff`.

Usa la macchina di fuzz_n5.py (stessi esiti, stesso confronto con Verilator, FNX_CONVERTI per un converti.py
vecchio): fuzz_n5.genera è sostituita da genera_nomi prima di partire.
Uso (dopo source $FNX_STRUMENTI/ambiente.sh): python3 -I fuzz_nomi.py N SEME PROCESSI CARTELLA
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fuzz_n5  # noqa: E402

FORME = ("semplice", "escape_attributo", "escape_generate", "escape", "macro", "commento_dich", "commento_nome")


def genera_nomi(r):
    """Testo del modulo q e clock usati; i nomi delle forme usate sono in un commento in testa."""
    n = r.randint(1, 3)
    regs = [f"r{i}" for i in range(n)]
    macro, dich, corpo, usate = [], [], [], []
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
        else:
            d = f"/* {nome} */ {base}"
        dich.append(d)
        parola = r.choice(("always", "always_ff"))
        c = r.randint(1, 15)
        if r.random() < 0.7:
            corpo.append(f"  {parola} @(posedge clka) if (x[{i}]) {nome} <= 4'd{c};")
        else:
            corpo.append(f"  {parola} @(posedge clka) {nome} <= {nome} + x;")
    r.shuffle(dich)
    if r.random() < 0.5:
        righe = ["  " + "  ".join(dich)]
    else:
        righe = ["  " + d for d in dich]
    tutti = regs + ["4'd0"] * (3 - n)
    testo = (f"// forme: {' '.join(usate)}\n" + "".join(macro)
             + "module q(input clka, input clkb, input rst, input rst_n, input a, input [3:0] x, output [7:0] o0, "
             "output [7:0] o1);\n" + "\n".join(righe + corpo)
             + f"\n  assign o0 = {{{tutti[1]}, {tutti[0]}}};\n  assign o1 = {{4'b0, {tutti[2]}}};\nendmodule\n")
    return testo, ["clka"]


if __name__ == "__main__":
    fuzz_n5.genera = genera_nomi
    sys.exit(fuzz_n5.main(sys.argv[1:]))
