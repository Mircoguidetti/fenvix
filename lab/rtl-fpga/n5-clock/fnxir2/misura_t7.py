"""T7: costo delle abilitazioni di abbassa.py in istruzioni del motore (compilatore della fase 2 usato da fuori:
fase2/compilatore/legalizza.py, non cambiato).

Per ogni chip e rapporto fra i clock: istruzioni FNX-W del .fnx abbassato, contro lo stesso .fnx abbassato senza
abilitazioni (ogni dominio sempre acceso, niente contatore: è il chip come se avesse un clock solo, non giusto ma
stessa logica). Differenza = costo del contatore e delle abilitazioni. Due forme delle abilitazioni: "eq" (OR di
eq(fnx_tick, s), D3) e "maschera" (bit fnx_tick di una costante di L bit).
Uso: python3 -I misura_t7.py [cartella]   (il FIFO si clona come in test_t6.py)
"""
import os
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, "..", "..", "fase2", "compilatore"))
sys.path.insert(0, os.path.join(QUI, "..", "..", "fase1", "fnxir"))
import converti as C  # noqa: E402
import converti2 as C2  # noqa: E402
import abbassa as AB  # noqa: E402
import calendario as cal  # noqa: E402
import test_t6 as T6  # noqa: E402
from legalizza import legalizza  # noqa: E402


def senza_abilitazioni(f2):
    """abbassa con un calendario finto in cui ogni dominio ha un fronte in ogni tick attivo (L = 1)."""
    vero = cal.tick_attivi
    cal.tick_attivi = lambda clock, usati: (1, [(0, frozenset(usati))])
    try:
        return AB.abbassa(f2)[0]
    finally:
        cal.tick_attivi = vero


def main(argv):
    cartella = argv[0] if argv else tempfile.mkdtemp(prefix="n5t7_")
    os.makedirs(cartella, exist_ok=True)
    casi = [("tre", [os.path.join(QUI, "chip", "tre.v")], "tre",
             [("1:1:1", ["clka=2", "clkb=2", "clkc=2"]), ("1:2:3", ["clka=2", "clkb=4@1", "clkc=6@2"]),
              ("2:3:5", ["clka=4@1", "clkb=6@2", "clkc=10@4"])]),
            ("async_fifo", T6.clona_fifo(cartella), "async_fifo",
             [("1:1", ["wclk=2", "rclk=2"]), ("1:2", ["wclk=2", "rclk=4@1"]), ("2:3", ["wclk=4", "rclk=6@1"]),
              ("1:5", ["wclk=2", "rclk=10@3"])]),
            ("due_pico", [os.path.join(QUI, "chip", "due_pico.v"), os.path.join(
                os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti"), "src-picorv32", "picorv32.v")], "due_pico",
             [("1:1", ["clka=2", "clkb=2"]), ("1:3", ["clka=2", "clkb=6@1"]), ("2:3", ["clka=4", "clkb=6@1"]),
              ("2:5 (clka=4@1, clkb=10@4)", ["clka=4@1", "clkb=10@4"])])]
    print("chip rapporto: tick attivi L, bit contatore | operazioni FNX-IR con/senza abilitazioni | istruzioni FNX-W "
          "con/senza | in più")
    for nome, file_v, top, rapporti in casi:
        testo, _i = C.mlir_da_verilog(file_v, top)
        forme = C2._forme_negedge(file_v, top, ())
        for etichetta, clock in rapporti:
            f2, _r = C2.converti2_testo(testo, "verilog", C2.leggi_clock(clock), forme)
            g0 = senza_abilitazioni(f2)
            w0 = len(legalizza(g0).istr)
            for modo in ("eq", "maschera"):
                g, info = AB.abbassa(f2, modo)
                w = len(legalizza(g).istr)
                print(f"{nome} {etichetta} [{modo}]: L {info['tick_attivi']}, contatore {info['contatore_bit']} bit | "
                      f"{len(g.nodi)}/{len(g0.nodi)} | {w}/{w0} | +{w - w0} ({100 * (w - w0) / w0:.0f}%)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
