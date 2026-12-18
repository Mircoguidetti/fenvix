"""Porte di clock con abilitazione con la cella di rocket-chip (T5b, D12): prova contro Verilator e fermate.

La cella EICG_wrapper.v si scarica da rocket-chip al commit fissato (non si copia nel repo) e si controlla lo sha256.
Chip: chip/cg2.fir (2 clock; porta con en e test_en da ingressi; porta con en letto da un registro dello stesso
clock; porta sul secondo clock; memoria scritta con il clock della porta).
Uso: python3 -I test_cella.py [cartella]
"""
import os
import sys
import tempfile
import urllib.request

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import prova2 as P  # noqa: E402
import banco2 as B2  # noqa: E402
import converti2 as C2  # noqa: E402
import converti as C  # noqa: E402

CHIP = os.path.join(QUI, "chip", "cg2.fir")
URL = (f"https://raw.githubusercontent.com/chipsalliance/rocket-chip/{C2.ROCKET_COMMIT}/"
       f"src/main/resources/vsrc/EICG_wrapper.v")
RIS = []


def scarica(cartella):
    p = os.path.join(cartella, "EICG_wrapper.v")
    if not os.path.exists(p):
        urllib.request.urlretrieve(URL, p)
    if C2.sha256_file(p) != C2.SHA256_EICG:
        raise SystemExit(f"{p}: sha256 diverso da quello fissato")
    return p


def segna(ok, testo):
    RIS.append(ok)
    print(f"{'OK ' if ok else 'NO '} {testo}")


def main(argv):
    cartella = argv[0] if argv else tempfile.mkdtemp(prefix="n5cella_")
    os.makedirs(cartella, exist_ok=True)
    cella = scarica(cartella)
    clock = ["clock=2", "clock2=6@1"]
    p = P.prepara_firrtl(CHIP, "Cg2", clock, os.path.join(cartella, "giusto"), cella)
    print(f"Cg2: clock {p['f2'].clocks}, porte di clock: "
          f"{sorted({d for d, x in p['f2'].dom_reg.values() if x is not None})}")
    for seme in (1, 2, 3):
        for modo in ("v2", "v0"):
            try:
                r = P.corsa(p, modo, seme, 1000, [])
                segna(True, f"seme {seme} modo {modo}: 0 differenze in {r['tick_attivi']} tick attivi, "
                            f"{r['registri_confrontati']} registri, {r['memorie_confrontate']} memorie")
            except B2.Differenza as e:
                segna(False, f"seme {seme} modo {modo}: DIFFERENZA {e}")
    # fermate: senza cella, cella diversa (porta AND), strada Verilog
    testo, _i = C.mlir_da_firrtl(CHIP)
    and_v = os.path.join(cartella, "EICG_and.v")
    with open(and_v, "w") as f:
        f.write("module EICG_wrapper(output out, input en, input test_en, input in);\n"
                "  assign out = in & (en | test_en);\nendmodule\n")
    for nome, cel, parola in (("senza --cella-clock-gate", None, "serve --cella-clock-gate"),
                              ("cella con porta AND", and_v, "sha256")):
        try:
            C2.converti2_testo(testo, "firrtl", C2.leggi_clock(clock), None, cel)
            segna(False, f"{nome}: accettato")
        except C.ErroreConversione as e:
            segna(parola in str(e), f"{nome}: fermato: {str(e)[:140]}")
    # perché solo la cella a latch: con la porta AND in Verilator e lo stesso FNX-IR il banco si ferma
    pa = P.prepara_firrtl(CHIP, "Cg2", clock, os.path.join(cartella, "and"), cella)
    pa["so0"] = B2.compila2([pa["file_v"][0], and_v], "Cg2", os.path.join(cartella, "and", "vl0b"),
                            pa["ingressi"], pa["uscite"], pa["clock_banco"])
    pa["so1"] = B2.compila2([pa["file_v"][0], and_v], "Cg2", os.path.join(cartella, "and", "vl1b"),
                            pa["ingressi"], pa["uscite"], pa["clock_banco"], x_assign="1", x_initial="unique")
    try:
        P.corsa(pa, "v2", 1, 1000, [])
        segna(False, "Verilator con porta AND: nessuna differenza (atteso: differenze)")
    except B2.Differenza as e:
        segna(True, f"Verilator con porta AND: DIFFERENZA come atteso: {str(e)[:120]}")
    print(f"risultati: {sum(RIS)} su {len(RIS)} come atteso")
    return 0 if all(RIS) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
