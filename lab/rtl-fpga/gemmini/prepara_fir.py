"""Formato nostro per il FIRRTL di Rocket + Gemmini, prima del convertitore e di Verilator (tutti e due leggono gli
stessi file). Nessuno strumento esterno è modificato.

1. plusarg_reader (modulo esterno) diventa un modulo FIRRTL che dà il valore DEFAULT (togli_plusarg.py).
2. Annotazioni tolte, perché firtool non le applica:
   - BlackBoxInlineAnno di plusarg_reader (il Verilog del modulo esterno, che non c'è più);
   - EnumComponentAnnotation (solo il nome dei valori di un enum, per le forme d'onda: nessun effetto sull'hardware);
     su alcune porte di memoria di Gemmini firtool si ferma ("field access in annotation not supported").

Uso: python3 prepara_fir.py IN.fir IN.anno.json OUT.fir OUT.anno.json
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from togli_plusarg import sostituisci  # noqa: E402

TOLTE = ("chisel3.experimental.EnumAnnotations$EnumComponentAnnotation",)


def filtra(anno, plusarg):
    tenute, tolte = [], {}
    for a in anno:
        c = a.get("class", "")
        via = c in TOLTE or (c == "firrtl.transforms.BlackBoxInlineAnno"
                             and a.get("target", "").split(".")[-1] in plusarg)
        if via:
            tolte[c] = tolte.get(c, 0) + 1
        else:
            tenute.append(a)
    return tenute, tolte


def main():
    fi, ai, fo, ao = sys.argv[1:5]
    testo = open(fi).read()
    plusarg = {r.split()[1] for r in testo.splitlines() if r.startswith("  extmodule ") and "plusarg_reader" in r}
    nuovo, n = sostituisci(testo)
    tenute, tolte = filtra(json.load(open(ai)), plusarg)
    # file temporanei e poi rinomina, il .fir per ultimo: un .fir esistente vuol dire che entrambi sono completi
    # (installa-gemmini.sh decide se rigenerare guardando il .fir)
    with open(ao + ".tmp", "w") as f:
        json.dump(tenute, f, indent=1)
    with open(fo + ".tmp", "w") as f:
        f.write(nuovo)
    os.replace(ao + ".tmp", ao)
    os.replace(fo + ".tmp", fo)
    print(f"plusarg_reader sostituiti: {n}; annotazioni tolte: {tolte}; tenute: {len(tenute)}")


if __name__ == "__main__":
    main()
