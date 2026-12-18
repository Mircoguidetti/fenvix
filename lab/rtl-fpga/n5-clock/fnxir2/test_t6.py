"""T6: prove contro Verilator del chip nostro a 3 clock (chip/tre.v) e del FIFO pubblico dpretet/async_fifo
(2 clock, reset attivi bassi `negedge`), con rapporti diversi fra i clock, nei 3 modi di D8:
Verilator (giudice) contro Interprete2 sulla v2 e contro l'interprete v0 sul .fnx abbassato.
Il FIFO si clona da GitHub al commit fissato (licenza MIT, non si copia nel repo).
Uso: python3 -I test_t6.py [cartella]
"""
import os
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import prova2 as P  # noqa: E402
import banco2 as B2  # noqa: E402

FIFO_URL = "https://github.com/dpretet/async_fifo"
FIFO_COMMIT = "606b27e"
FIFO_FILE = ["async_fifo.v", "fifomem.v", "rptr_empty.v", "sync_r2w.v", "sync_w2r.v", "wptr_full.v"]
TICK = 1000


def clona_fifo(cartella):
    dove = os.path.join(cartella, "async_fifo")
    if not os.path.isdir(dove):
        subprocess.run(["git", "clone", "-q", FIFO_URL, dove], check=True)
    subprocess.run(["git", "-C", dove, "checkout", "-q", FIFO_COMMIT], check=True)
    return [os.path.join(dove, "rtl", f) for f in FIFO_FILE]


def serie(nome, file_v, top, rapporti, reset, cartella):
    corse = fermate = 0
    for etichetta, clock in rapporti:
        p = P.prepara(file_v, top, clock, os.path.join(cartella, etichetta.replace(":", "_").replace(" ", "_")))
        righe, stati = [], []
        for seme in (1, 2, 3):
            for p_reset, iniz in ((0.02, None), (0.2, {r: 1 for r in reset})):
                for modo in ("v2", "v0"):
                    corse += 1
                    try:
                        r = P.corsa(p, modo, seme, TICK, reset, p_reset, iniziali=iniz)
                        ultimo = r
                        stati.append(r["stati_diversi"])
                    except B2.Differenza as e:
                        fermate += 1
                        righe.append(f"    seme {seme} p_reset {p_reset} modo {modo}: DIFFERENZA {e}")
        print(f"{nome} {etichetta} (clock {p['f2'].clocks}, {p['info']['tick_attivi']} tick attivi in "
              f"{p['info']['periodo_comune']}, contatore {p['info']['contatore_bit']} bit): {len(righe)} fermate su "
              f"12 corse; stati diversi per corsa {min(stati)}-{max(stati)}; {ultimo['registri_confrontati']} registri e {ultimo['memorie_confrontate']} memorie "
              f"confrontati; copia 1 diversa (solo informazione): {ultimo['copia1_diversa']}")
        for x in righe:
            print(x)
    return corse, fermate


def main(argv):
    cartella = argv[0] if argv else tempfile.mkdtemp(prefix="n5t6_")
    os.makedirs(cartella, exist_ok=True)
    tot = [0, 0]
    rapporti3 = [("1:1:1", ["clka=2", "clkb=2", "clkc=2"]),
                 ("1:2:3", ["clka=2", "clkb=4@1", "clkc=6@2"]),
                 ("2:3:5 fasi", ["clka=4@1", "clkb=6@2", "clkc=10@4"])]
    c, f = serie("tre", [os.path.join(QUI, "chip", "tre.v")], "tre", rapporti3, ["rst", "rst_n"],
                 os.path.join(cartella, "tre"))
    tot[0] += c
    tot[1] += f
    rapporti2 = [("1:1", ["wclk=2", "rclk=2"]), ("1:1 sfasati", ["wclk=4", "rclk=4@1"]),
                 ("1:2", ["wclk=2", "rclk=4@1"]), ("2:1", ["wclk=4@1", "rclk=2"]),
                 ("2:3", ["wclk=4", "rclk=6@1"]), ("1:5", ["wclk=2", "rclk=10@3"])]
    c, f = serie("async_fifo", clona_fifo(cartella), "async_fifo", rapporti2, ["wrst_n", "rrst_n"],
                 os.path.join(cartella, "fifo"))
    tot[0] += c
    tot[1] += f
    print(f"totale: {tot[0]} corse da {TICK} tick attivi, {tot[1]} fermate")
    return 1 if tot[1] else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
