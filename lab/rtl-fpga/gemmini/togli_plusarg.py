"""Formato nostro: nel FIRRTL di Gemmini sostituisce i moduli esterni plusarg_reader (lettura di +argomenti dalla riga
di comando del simulatore, che il convertitore non può avere) con un modulo FIRRTL che dà il valore DEFAULT. Gemmini
e rocket-chip non si toccano; lo stesso FIRRTL cambiato va sia al convertitore sia a Verilator.

Uso: python3 togli_plusarg.py IN.fir OUT.fir
"""
import re
import sys

BLOCCO = re.compile(r"^  extmodule (\S+) :[^\n]*\n((?:    [^\n]*\n)+)", re.M)


def sostituisci(testo):
    n = 0

    def uno(m):
        nonlocal n
        nome, corpo = m.group(1), m.group(2)
        if "defname = plusarg_reader" not in corpo:
            return m.group(0)
        porta = re.search(r"output out : UInt<(\d+)>", corpo)
        dflt = re.search(r"parameter DEFAULT = (\d+)", corpo)
        if not porta or not dflt:
            raise SystemExit(f"plusarg_reader {nome}: forma non attesa")
        w = porta.group(1)
        n += 1
        return f"  module {nome} :\n    output out : UInt<{w}>\n    connect out, UInt<{w}>({dflt.group(1)})\n\n"

    nuovo = BLOCCO.sub(uno, testo)
    if "extmodule" in nuovo:
        raise SystemExit("resta un extmodule non gestito")
    return nuovo, n


if __name__ == "__main__":
    t, n = sostituisci(open(sys.argv[1]).read())
    open(sys.argv[2], "w").write(t)
    print(f"plusarg_reader sostituiti: {n}")
