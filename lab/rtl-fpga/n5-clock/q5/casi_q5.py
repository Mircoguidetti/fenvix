"""Generatore di casi a caso per il controllo Q5 rovesciato (T9, D7 del progetto N5).

Ogni caso è un modulo `q(clk, a, y_o, r_o)` con registri di 1 bit scritti in blocchi `always @(posedge clk)` con `=`
o `<=`, letti da altri blocchi, fili, `always @*`, funzioni e uscite in modo casuale; in 4 casi su 10 c'è anche un
sotto-modulo `ch` con una porta di uscita registrata (scritta con `=` o `<=`) letta dal padre; in 3 su 10 una
`function void` con un argomento `output` usata per scrivere i registri; in 2 su 10 un blocco con il fronte nel
corpo (`always begin @(posedge clk); ... end`) e in 2 su 10 un `mm[kq++] <= ...` o, se c'è la funzione, a volte
`setv(mm[kq++], ...)`; in 15 su 100 un `kc++` o `kc--` su un registro di 1 bit e in 15 su 100 un
`mr[kr] <= ... ^ (kr += 1'b1)`; in 15 su 100 un `wc = tc + (tc += 2'd1)` in un `always @*` e in 15 su 100 una
funzione che scrive `kg` del modulo chiamata in `mg[kg] <= gk(...)`; in 15 su 100 `kd <= ...; kd = kd + 1`
(Verilator con --timing). Per ogni caso: convertitore v0
(converti.py); se accetta, interprete FNX-IR contro Verilator (banco e confronto di controesempi/, 10.000 cicli).
Conta: accettati uguali, accettati DIVERSI (deve essere 0), fermati da Q5, fermati da altro.
Uso (dopo source $FNX_STRUMENTI/ambiente.sh): python3 -I casi_q5.py [N] [SEME] [PARALLELI] [CONVERTITORE]
(CONVERTITORE: un altro converti.py, per esempio una copia di prima della correzione, per vedere che i casi trovano
il buco)
"""
import os
import random
import shutil
import subprocess
import sys
import tempfile
from multiprocessing import Pool

QUI = os.path.dirname(os.path.abspath(__file__))
CONTRO = os.path.join(QUI, "..", "prova-divisore", "controesempi")
CONV = os.path.join(QUI, "..", "..", "fase1", "fnxir", "converti.py")


def genera(r):
    n = r.randint(2, 4)
    regs = [f"r{i}" for i in range(1, n + 1)]
    righe = [f"  reg {', '.join(x + ' = 1' + chr(39) + 'b0' for x in regs)};"]
    fonti = ["a"] + regs
    lettori = []                     # nomi leggibili da altri blocchi (registri o fili, always @*, funzioni)
    k = 0
    if r.random() < 0.5:
        w = r.choice(regs)
        righe.append(f"  wire w0 = {w};")
        lettori.append("w0")
    if r.random() < 0.4:
        righe.append("  reg t0;")
        righe.append(f"  always @* t0 = {r.choice(regs)};")
        lettori.append("t0")
    if r.random() < 0.3:
        righe.append(f"  function automatic logic f0(); f0 = {r.choice(regs)}; endfunction")
        lettori.append("f0()")
    sotto = ""
    if r.random() < 0.4:
        # sotto-modulo con una porta di uscita scritta con `=` o `<=` in un blocco con fronte, letta dal padre
        # (revisori del codice N5, giro 1: il collegamento della porta non era contato come riferimento)
        sotto = (f"module ch(input clk, input d, output reg y);\n  always @(posedge clk) y {r.choice(['=', '<='])} d;"
                 f"\nendmodule\n")
        righe.append("  wire yw;")
        righe.append(f"  ch u(.clk(clk), .d({r.choice(fonti)}), .y(yw));")
        lettori.append("yw")
    fout = r.random() < 0.3
    if fout:
        # registro scritto attraverso l'argomento `output` di una function void (revisore esterno del codice, giro 2)
        righe.append("  function automatic void setv(output logic o, input logic i); o = i; endfunction")
    # blocchi: ogni registro in un solo blocco
    resto = regs[:]
    r.shuffle(resto)
    while resto:
        quanti = r.randint(1, min(2, len(resto)))
        mie, resto = resto[:quanti], resto[quanti:]
        corpo = []
        for x in mie:
            op = r.choice(["=", "<="] + (["setv"] if fout else []))
            e1 = r.choice(fonti + lettori)
            e2 = r.choice(fonti + lettori)
            if op == "setv":
                corpo.append(f"setv({x}, {e1} {r.choice(['^', '&', '|'])} {e2});")
            else:
                corpo.append(f"{x} {op} {e1} {r.choice(['^', '&', '|'])} {e2};")
        if r.random() < 0.2:
            # fronte nel corpo del blocco (revisore esterno del codice, giro 3)
            righe.append(f"  always begin @(posedge clk); {' '.join(corpo)} end")
        else:
            righe.append(f"  always @(posedge clk) begin {' '.join(corpo)} end")
        k += 1
    if r.random() < 0.2:
        # `++` dentro l'indice di un `<=` (revisori del codice, giro 3)
        righe.append("  reg [1:0] mm = 2'b0; reg kq = 1'b0;")
        if fout and r.random() < 0.5:
            # `++` dentro l'argomento output di una funzione (revisione gstack del codice, giro 4)
            righe.append(f"  always @(posedge clk) setv(mm[kq++], {r.choice(fonti)});")
        else:
            righe.append(f"  always @(posedge clk) mm[kq++] <= {r.choice(fonti)};")
        regs = regs + ["mm[0]", "kq"]
    if r.random() < 0.15:
        # `++` su un registro di 1 bit usato solo nel suo blocco (revisione gstack del codice, giro 5)
        righe.append("  reg kc = 1'b0; reg uc = 1'b0;")
        righe.append(f"  always @(posedge clk) begin kc{r.choice(['++', '--'])}; uc <= {r.choice(fonti)} ^ kc; end")
        regs = regs + ["uc"]
    if r.random() < 0.15:
        # assegnamento usato come espressione, con la stessa variabile nell'indice a sinistra (giro 5)
        righe.append("  reg [1:0] mr = 2'b0; reg kr = 1'b0; reg ur = 1'b0;")
        righe.append(f"  always @(posedge clk) begin mr[kr] <= {r.choice(fonti)} ^ (kr += 1'b1); ur <= mr[0] ^ mr[1]; end")
        regs = regs + ["ur"]
    if r.random() < 0.15:
        # assegnamento usato come espressione in un `always @*` (giro 6)
        righe.append("  reg [1:0] tc, wc;")
        righe.append(f"  always @* begin tc = {{{r.choice(fonti)}, {r.choice(fonti)}}}; wc = tc + (tc += 2'd1); end")
        righe.append("  reg uw = 1'b0; always @(posedge clk) uw <= wc[0];")
        regs = regs + ["uw"]
    if r.random() < 0.15:
        # funzione che scrive una variabile del modulo, chiamata nell'istruzione che la legge (giro 6)
        righe.append("  reg [1:0] kg = 2'd0; reg [3:0] mg = 4'd0; reg ug = 1'b0;")
        righe.append("  function automatic bit gk(input bit b); kg = kg + 2'd1; gk = b; endfunction")
        righe.append(f"  always @(posedge clk) begin mg[kg] <= gk({r.choice(fonti)}); ug <= mg[0] ^ mg[1] ^ mg[2]; end")
        regs = regs + ["ug"]
    if r.random() < 0.15:
        # `<=` e poi `=` sulla stessa variabile nello stesso blocco (revisore esterno del codice, giro 7)
        righe.append("  reg [1:0] kd = 2'd0; reg ud = 1'b0;")
        righe.append(f"  always @(posedge clk) begin kd <= {{kd[0], {r.choice(fonti)}}}; kd = kd + 2'd1; ud <= kd[1]; end")
        regs = regs + ["ud"]
    righe.append(f"  assign y_o = {r.choice(regs + [x for x in lettori if not x.endswith('()')])};")
    righe.append(f"  assign r_o = {r.choice(regs)};")
    return sotto + "module q(input clk, input a, output y_o, output r_o);\n" + "\n".join(righe) + "\nendmodule\n"


def un_caso(arg):
    i, seme, conv = arg
    r = random.Random(seme * 100003 + i)
    testo = genera(r)
    d = tempfile.mkdtemp(prefix="q5caso_")
    try:
        v = os.path.join(d, "q.v")
        open(v, "w").write(testo)
        c = subprocess.run([sys.executable, "-I", conv, "verilog", v, "--top", "q", "-o", os.path.join(d, "q.fnx")],
                           capture_output=True, text=True)
        if c.returncode != 0:
            err = (c.stderr.strip().split("\n") or [""])[-1]
            return i, ("fermato_q5" if "(Q5)" in err else "fermato_altro"), err[:200], testo
        b = subprocess.run(["verilator", "--cc", "--exe", "--build", "--timing", "-Wno-fatal", "-O1", "--prefix", "Vq",
                            "--Mdir", os.path.join(d, "o"), v, os.path.join(CONTRO, "banco_q.cpp"), "-o", "banco"],
                           capture_output=True, text=True)
        if b.returncode != 0:
            return i, "errore_verilator", b.stderr[-200:], testo
        p = subprocess.run([sys.executable, "-I", os.path.join(CONTRO, "prova_q.py"), os.path.join(d, "o", "banco"),
                            os.path.join(d, "q.fnx"), "1"], capture_output=True, text=True)
        ultima = p.stdout.strip().split(" ")[-1]
        if p.returncode != 0 or not ultima.isdigit():
            return i, "errore_misura", (p.stderr or p.stdout)[-200:], testo
        return i, ("accettato_uguale" if ultima == "0" else "accettato_DIVERSO"), ultima, testo
    finally:
        shutil.rmtree(d, ignore_errors=True)


def main(argv):
    n = int(argv[0]) if argv else 100
    seme = int(argv[1]) if len(argv) > 1 else 1
    par = int(argv[2]) if len(argv) > 2 else 4
    conv = os.path.abspath(argv[3]) if len(argv) > 3 else CONV
    conti = {}
    with Pool(par) as p:
        for i, esito, info, testo in p.imap_unordered(un_caso, [(i, seme, conv) for i in range(n)]):
            conti[esito] = conti.get(esito, 0) + 1
            if esito not in ("accettato_uguale", "fermato_q5"):
                print(f"caso {i}: {esito}: {info}\n{testo}")
    print(f"convertitore {os.path.relpath(conv)}")
    print(f"{n} casi (seme {seme}): " + ", ".join(f"{k} {v}" for k, v in sorted(conti.items())))
    return 1 if conti.get("accettato_DIVERSO") or conti.get("errore_misura") or conti.get("errore_verilator") else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
