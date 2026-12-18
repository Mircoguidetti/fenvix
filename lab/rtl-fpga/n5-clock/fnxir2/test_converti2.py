"""Test di converti2 (T2, T5): forme accettate e forme che si fermano con un messaggio (D2, D4, D5, D6).

Ogni caso è un piccolo Verilog scritto qui; per i casi accettati si controlla anche la forma della v2 (domini, areset).
I casi accettati passano poi contro Verilator in test_forme.py (con e senza --public-flat-rw).
Uso: python3 -I test_converti2.py
"""
import os
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import converti2 as C2  # noqa: E402
import converti as C  # noqa: E402
import fnx2  # noqa: E402

RIS = []

INTESTA = "module t(input clk, input clk2, input rst, input rst_n, input a, input [7:0] x, output [7:0] y);\n"
CASI = {
    # nome: (corpo, clock, atteso: None = accettato, altrimenti parola del messaggio)
    "posedge semplice": ("reg [7:0] r; always @(posedge clk) r <= x; assign y = r;", ["clk=2"], None),
    "negedge porta": ("reg [7:0] r; always @(negedge clk) r <= x; assign y = r;", ["clk=2"], None),
    "negedge clock + negedge reset": ("reg [7:0] r; always @(negedge clk or negedge rst_n) if (!rst_n) r <= 1; "
                                      "else r <= x; assign y = r;", ["clk=2"], None),
    "negedge clock + posedge reset": ("reg [7:0] r; always @(negedge clk or posedge rst) if (rst) r <= 1; "
                                      "else r <= x; assign y = r;", ["clk=2"], None),
    "posedge clock + negedge reset": ("reg [7:0] r; always @(posedge clk or negedge rst_n) if (!rst_n) r <= 5; "
                                      "else r <= r + x; assign y = r;", ["clk=2"], None),
    "due clock": ("reg [7:0] r, s; always @(posedge clk) r <= x; always @(posedge clk2) s <= r; "
                  "assign y = s;", ["clk=2", "clk2=4@1"], None),
    "discesa da filo negato": ("wire nclk = ~clk; reg [7:0] r; always @(posedge nclk) r <= x; assign y = r;",
                               ["clk=2"], "logica"),
    "reset basso da filo negato": ("wire r0 = ~rst_n; reg [7:0] r; always @(posedge clk or posedge r0) "
                                   "if (r0) r <= 1; else r <= x; assign y = r;", ["clk=2"], "negedge porta"),
    "reset da logica": ("wire r0 = rst & a; reg [7:0] r; always @(posedge clk or posedge r0) if (r0) r <= 1; "
                        "else r <= x; assign y = r;", ["clk=2"], "porta di 1 bit"),
    "reset basso da logica": ("wire r0 = rst_n | a; reg [7:0] r; always @(posedge clk or negedge r0) "
                              "if (!r0) r <= 1; else r <= x; assign y = r;", ["clk=2"], "porta di 1 bit"),
    "clock generato (divisore)": ("reg dv = 0; reg [7:0] r; always @(posedge clk) dv <= ~dv; "
                                  "always @(posedge dv) r <= x; assign y = r;", ["clk=2"], "generato"),
    "porta di clock a mano (and)": ("wire g = clk & a; reg [7:0] r; always @(posedge g) r <= x; assign y = r;",
                                    ["clk=2"], "logica"),
    "clock non dichiarato": ("reg [7:0] r, s; always @(posedge clk) r <= x; always @(posedge clk2) s <= r; "
                             "assign y = s;", ["clk=2"], "non dichiarato"),
    "--clock su porta non clock": ("reg [7:0] r; always @(posedge clk) r <= x ^ {7'b0, a}; assign y = r;",
                                   ["clk=2", "a=2"], "ingresso di dati"),
    "clock usato come dato": ("reg [7:0] r; always @(posedge clk) r <= x; assign y = r ^ {7'b0, clk};",
                              ["clk=2"], "dato"),
    "discesa da filo negato, secondo clock": ("wire nclk = ~clk2; reg [7:0] r, s; always @(posedge clk) s <= x; "
                                              "always @(posedge nclk) r <= s; assign y = r;", ["clk=2", "clk2=4"],
                                              "dati"),
    "clock dichiarato e non usato": ("reg [7:0] r; always @(posedge clk) r <= x; assign y = r;",
                                     ["clk=2", "clk2=4"], "non è usata"),
    "periodo dispari": ("reg [7:0] r; always @(posedge clk) r <= x; assign y = r;", ["clk=3"], "non pari"),
    "fase troppo grande": ("reg [7:0] r; always @(posedge clk) r <= x; assign y = r;", ["clk=4@2"], "fuori"),
}


def prova_caso(nome, corpo, clock, atteso, cartella):
    file_v = os.path.join(cartella, nome.replace(" ", "_").replace("/", "_").replace("(", "").replace(")", "")
                          .replace("+", "p").replace("-", "") + ".v")
    with open(file_v, "w") as f:
        f.write(INTESTA + "  " + corpo + "\nendmodule\n")
    try:
        cl = C2.leggi_clock(clock)
        testo, _i = C.mlir_da_verilog([file_v], "t")
        forme = C2._forme_negedge([file_v], "t", ())
        f2, _r = C2.converti2_testo(testo, "verilog", cl, forme)
        f2.testo()
        fnx2.leggi_testo(f2.testo())
        esito, msg = None, f"accettato: domini {sorted(set(d for d, _p in f2.dom_reg.values()))}, " \
                           f"areset {len(f2.areset)}"
    except (C.ErroreConversione, fnx2.ErroreFnx2) as e:
        esito, msg = "fermato", str(e)
    ok = (atteso is None and esito is None) or (atteso is not None and esito == "fermato" and atteso in msg)
    RIS.append(ok)
    print(f"{'OK ' if ok else 'NO '} {nome}: {msg[:200]}")


def main():
    cartella = tempfile.mkdtemp(prefix="n5conv_")
    for nome, (corpo, clock, atteso) in CASI.items():
        prova_caso(nome, corpo, clock, atteso, cartella)
    print(f"risultati: {sum(RIS)} su {len(RIS)} come atteso")
    return 0 if all(RIS) else 1


if __name__ == "__main__":
    sys.exit(main())
