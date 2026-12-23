"""Sonda provvisoria: un file con il convertitore di oggi o con la strada "radice", contro Verilator sul file originale.

Uso (dopo aver caricato l'ambiente degli strumenti, dalla radice del repo):
  python3 -I lab/rtl-fpga/traduttore-radice/sonda/prova.py oggi|radice FILE.v[,ALTRO.v] TOP RESET|- CLOCK=PERIODO[,...] [DEF|DEF]
"""
import os
import shutil
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "..", "n5-clock", "fnxir2"))
import prova2 as P  # noqa: E402
import banco2 as B2  # noqa: E402

C = sys.modules["converti"]


def copia(file_v, cart):
    """Copia la cartella dei file e mette i percorsi veri al posto di @SELF@ e @DIR@ (direttive `line dei casi)."""
    fuori = []
    for f in file_v:
        dest = os.path.join(cart, "sorgenti")
        if not os.path.isdir(dest):
            shutil.copytree(os.path.dirname(f), dest)
        q = os.path.join(dest, os.path.basename(f))
        with open(q, "rb") as h:
            testo = h.read()
        with open(q, "wb") as h:
            h.write(testo.replace(b"@SELF@", q.encode()).replace(b"@DIR@", dest.encode()))
        fuori.append(q)
    return fuori


def main(a):
    if a[0] == "radice":
        sys.path.insert(0, QUI)
        import innesto
        innesto.metti(P, C)
    file_v = [os.path.abspath(f) for f in a[1].split(",")]
    reset = [] if a[3] == "-" else a[3].split(",")
    defs = [d for d in (a[5] if len(a) > 5 else "").split("|") if d]
    with tempfile.TemporaryDirectory(prefix="sonda_") as cart:
        file_v = copia(file_v, cart)
        try:
            p = P.prepara(file_v, a[2], a[4].split(","), cart, defs)
        except C.ErroreConversione as e:
            print(a[0], a[1], "FERMATO:", str(e)[:300].replace("\n", " "))
            return
        esiti = []
        for seme in (3, 5):
            for modo in ("v2", "v0"):
                try:
                    P.corsa(p, modo, seme, 200, reset)
                    esiti.append("0 differenze")
                except B2.Differenza as e:
                    esiti.append("DIFFERENZA " + str(e)[:150])
        print(a[0], a[1], "|", " / ".join(sorted(set(esiti))), f"({len(esiti)} corse)")


if __name__ == "__main__":
    main(sys.argv[1:])
