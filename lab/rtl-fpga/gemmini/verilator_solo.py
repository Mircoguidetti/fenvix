"""L3: Rocket + Gemmini con il programma di prova, solo con Verilator (veloce): dice se il programma finisce, con che
valore di controllo, in quanti cicli, e se il TLB di Gemmini ha alzato l'errore. Il FIRRTL deve essere già passato da
prepara_fir.py. Uso: python3 -I verilator_solo.py FIR ANNO CARTELLA [CICLI_MAX]"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
FASE1 = os.path.join(QUI, "..", "fase1")
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(FASE1, "fnxir"))
sys.path.insert(0, os.path.join(FASE1, "banco"))
import converti  # noqa: E402
import verilator as V  # noqa: E402
from atteso import controllo_atteso  # noqa: E402

TOP = "FnxRocketTop"
RESET = 20
OGNI = 500


def main():
    fir, anno, cart = sys.argv[1:4]
    massimo = int(sys.argv[4]) if len(sys.argv) > 4 else 60000
    os.makedirs(cart, exist_ok=True)
    sv = os.path.join(cart, "rocket.sv")
    converti._esegui(converti.comando_firtool(fir, anno, True, "-o", sv))
    so = V.compila([sv], TOP, os.path.join(cart, "vl"), [("reset", 1)], [("io_vivo", 1)], "clock",
                   definizioni=("SYNTHESIS",), x_assign="0")
    vl = V.ModelloVerilator(so, TOP, [("reset", 1)], [("io_vivo", 1)], "clock")
    fine = None
    for k in range(massimo):
        vl.imposta({"reset": 1 if k < RESET else 0})
        vl.valuta()
        vl.fronte()
        if k % OGNI == OGNI - 1:
            regs, mems = vl.stato_grezzo()
            mmio = [v for n, v in mems.items() if ".mmio_mem.srams." in n]
            if mmio and mmio[0][2].get(0, 0) & 0xFFFFFFFF == 0xC0FFEE01:
                fine = (k + 1, mmio[0][2][0] >> 32, mmio[0][2].get(2, 0) & 0xFFFFFFFF)
                break
    regs, _ = vl.stato_grezzo()
    pc = {n.split(".")[-1]: hex(v) for n, v in regs.items() if n.endswith("core.ex_reg_pc") or n.endswith("csr.reg_mcause")}
    errori = {n: v for n, v in regs.items() if "gemmini" in n and ("interrupt" in n or n.endswith("ae")) and v}
    atteso = controllo_atteso()
    if fine is None:
        print(f"NON finito in {massimo} cicli; {pc}; registri d'errore di Gemmini non a zero: {errori}")
        sys.exit(1)
    print(f"finito entro il ciclo {fine[0]} (controllo ogni {OGNI}); valore {fine[1]:#x}, atteso {atteso:#x}, "
          f"{'GIUSTO' if fine[1] == atteso else 'SBAGLIATO'}; mcycle {fine[2]}; registri d'errore di Gemmini non a zero: "
          f"{errori}")
    sys.exit(0 if fine[1] == atteso else 1)


if __name__ == "__main__":
    main()
