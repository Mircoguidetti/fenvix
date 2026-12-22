#!/usr/bin/env python3
"""Il banco UVM pubblico dell'adder (cheajguevara/Verilator_UVM, 41aed9ff) gira in Verilator 5.054 così com'è; accanto
al chip, con `bind` in un file nostro, c'è il guscio di prova di N5 (`n5-clock/guscio/guscio.py`, usato da fuori), che
registra ingressi e uscite del chip a ogni fronte. Poi `tick_da_fronti()` controlla calendario e reset e `rigioca()` dà
gli stessi ingressi al modello FNX-IR v2 (Interprete2) e confronta le uscite, tick per tick. È la prova "stesse uscite
del chip con il traffico del banco UVM del cliente", senza guscio vero (quello è G1-G4).
Uso: python3 -I rigioca_adder.py CLONE_ADDER UVM_SRC CARTELLA_NUOVA [rotto]   (rotto: chip con sum + 1 nel banco)
"""
import os
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
R = os.path.join(QUI, "..", "..", "..")
sys.path[:0] = [os.path.join(R, "n5-clock", "guscio"), os.path.join(R, "n5-clock", "fnxir2")]
import guscio as G  # noqa: E402
import prova2 as P  # noqa: E402

T = 5000     # ps fra due tick base (il guscio stampa i tempi con %0t, nella precisione della simulazione, 1 ps): il banco fa `always #5 clk = ~clk` in ns
T_ZERO = 5000  # tempo del tick base 0 (prima salita di clk, 5 ns)


def main(argv):
    clone, uvm, d = (os.path.abspath(x) for x in argv[1:4])   # assoluti: il banco gira con cwd=d (revisione giro 1)
    rotto = len(argv) > 4 and argv[4] == "rotto"
    os.makedirs(d, exist_ok=False)
    chip = os.path.join(clone, "rtl", "adder.sv")
    p = P.prepara([chip], "adder", ["clk=2"], os.path.join(d, "prep"))
    f = p["f2"]
    G.scrivi(os.path.join(d, "guscio.sv"), "`timescale 1ns/1ps\n" + G.genera_sv(f))
    porte = [c for c in f.clocks] + [n for _i, n, _w in f.ingressi] + [n for n, _v in f.uscite]
    G.scrivi(os.path.join(d, "lega.sv"), "`timescale 1ns/1ps\nmodule fnx_lega;\n  bind adder fnx_guscio #(.FILE(\"" +
             os.path.join(d, "guscio.log") + "\")) fnx_g (" + ", ".join(f".{n}({n})" for n in porte) +
             ");\nendmodule\n")
    chip_banco = chip
    if rotto:
        chip_banco = os.path.join(d, "adder_rotto.sv")
        testo = open(chip).read()
        vecchio = "sum <= {1'b0, a} + {1'b0, b};"
        assert testo.count(vecchio) == 1
        G.scrivi(chip_banco, testo.replace(vecchio, "sum <= {1'b0, a} + {1'b0, b} + 1;"))
    tb = os.path.join(clone, "tb")
    cmd = ["verilator", "--binary", "-j", "4", "--timing", "-Wno-fatal", f"+incdir+{uvm}", "+define+UVM_NO_DPI",
           "--top-module", "tb_top", "-Mdir", os.path.join(d, "obj"), os.path.join(uvm, "uvm_pkg.sv"), chip_banco,
           os.path.join(tb, "adder_if.sv"), os.path.join(tb, "adder_pkg.sv"), os.path.join(tb, "tb_top.sv"),
           os.path.join(d, "guscio.sv"), os.path.join(d, "lega.sv")]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode:
        print("ERRORE di Verilator:", r.stderr[-1500:])
        return 1
    r = subprocess.run([os.path.join(d, "obj", "Vtb_top"), "+UVM_TESTNAME=adder_test"], cwd=d, capture_output=True,
                       text=True)
    uvm_err = [x for x in r.stdout.split("\n") if x.startswith("UVM_ERROR :") or x.startswith("UVM_FATAL :")]
    print(f"banco UVM: uscita {r.returncode}, {' '.join(' '.join(x.split()) for x in uvm_err)}, "
          f"PASS {r.stdout.count('] PASS:')}, FAIL {r.stdout.count('] FAIL:')}")
    righe = G.leggi_registro(open(os.path.join(d, "guscio.log")).read(), f)
    try:
        ticks = G.tick_da_fronti(righe, f, T, T_ZERO)
    except G.ErroreGuscio as e:
        print("guscio di prova FERMATO:", e)
        return 2
    n, diff = G.rigioca(f, ticks, T, T_ZERO)
    print(f"modello FNX-IR v2 contro chip nel banco UVM: {n} tick attivi, " +
          ("0 differenze" if diff is None else f"DIFFERENZA: {diff}"))
    return 0 if diff is None else 3


if __name__ == "__main__":
    sys.exit(main(sys.argv))
