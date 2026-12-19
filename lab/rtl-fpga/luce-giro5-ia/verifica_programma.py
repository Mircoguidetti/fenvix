"""Luce giro 5: fa girare il programma di prova (programma/) sul chip con Verilator, come ../gemmini/verilator_solo.py
(usato da fuori: stesse funzioni del banco della fase 1), e controlla il valore con programma/atteso_n.py per N dato.
Con più tile controlla anche MMIO[3] (quanti hart hanno lo stesso valore dell'hart 0, start_multi.S e main_multi.c).
Uso: python3 -I verifica_programma.py FIR ANNO CARTELLA N [NH] [CICLI_MAX]"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
G = os.path.join(QUI, "..", "gemmini")
sys.path[:0] = [G, os.path.join(QUI, "programma"), os.path.join(G, "..", "fase1", "fnxir"),
                os.path.join(G, "..", "fase1", "banco")]
import verilator_solo as VS  # noqa: E402
from atteso_n import controllo_atteso  # noqa: E402


def main():
    fir, anno, cart, n = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
    nh = int(sys.argv[5]) if len(sys.argv) > 5 else 1
    massimo = int(sys.argv[6]) if len(sys.argv) > 6 else 300000
    os.makedirs(cart, exist_ok=True)
    sv = os.path.join(cart, "rocket.sv")
    VS.converti._esegui(VS.converti.comando_firtool(fir, anno, True, "-o", sv))
    so = VS.V.compila([sv], VS.TOP, os.path.join(cart, "vl"), [("reset", 1)], [("io_vivo", 1)], "clock",
                      definizioni=("SYNTHESIS",), x_assign="0")
    vl = VS.V.ModelloVerilator(so, VS.TOP, [("reset", 1)], [("io_vivo", 1)], "clock")
    fine = None
    for k in range(massimo):
        vl.imposta({"reset": 1 if k < VS.RESET else 0})
        vl.valuta()
        vl.fronte()
        if k % VS.OGNI == VS.OGNI - 1:
            _, mems = vl.stato_grezzo()
            m = [v for nome, v in mems.items() if ".mmio_mem.srams." in nome][0][2]
            if m.get(0, 0) & 0xFFFFFFFF == 0xC0FFEE01:
                fine = (k + 1, m[0] >> 32, m.get(1, 0) >> 32, m.get(2, 0) & 0xFFFFFFFF)
                break
    atteso = controllo_atteso(n)
    if fine is None:
        print(f"NON finito in {massimo} cicli")
        sys.exit(1)
    giusto = fine[1] == atteso and (nh == 1 or fine[2] == nh)
    print(f"finito entro il ciclo {fine[0]} (controllo ogni {VS.OGNI}); valore {fine[1]:#x}, atteso {atteso:#x}; "
          f"hart con lo stesso valore {fine[2] if nh > 1 else '-'} su {nh}; mcycle {fine[3]}; "
          f"{'GIUSTO' if giusto else 'SBAGLIATO'}")
    sys.exit(0 if giusto else 1)


if __name__ == "__main__":
    main()
