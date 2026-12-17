"""Test dei passi nostri davanti agli strumenti (prepara_fir.py, togli_plusarg.py, array_concat.py).
Uso: python3 -I test_gemmini.py   (array_concat si confronta con circt-opt --canonicalize, da ambiente.sh)"""
import os
import re
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import array_concat as AC  # noqa: E402
import classifica_mai_stretti as CM  # noqa: E402
import prepara_fir as PF  # noqa: E402
import togli_plusarg as TP  # noqa: E402

FIR = """FIRRTL version 3.3.0
circuit T :
  extmodule plusarg_reader : @[x 1:1]
    output out : UInt<32>
    defname = plusarg_reader
    parameter DEFAULT = 10000
    parameter FORMAT = "t=%d"
    parameter WIDTH = 32

  extmodule plusarg_reader_1 :
    output out : UInt<7>
    defname = plusarg_reader
    parameter DEFAULT = 5
    parameter FORMAT = "u=%d"
    parameter WIDTH = 7

  module T :
    input clock : Clock
"""


def prova_plusarg():
    nuovo, n = TP.sostituisci(FIR)
    assert n == 2, n
    assert "extmodule" not in nuovo
    assert "  module plusarg_reader :\n    output out : UInt<32>\n    connect out, UInt<32>(10000)\n" in nuovo
    assert "  module plusarg_reader_1 :\n    output out : UInt<7>\n    connect out, UInt<7>(5)\n" in nuovo
    assert "  module T :\n    input clock : Clock\n" in nuovo
    # senza DEFAULT: si ferma
    try:
        TP.sostituisci(FIR.replace("    parameter DEFAULT = 5\n", ""))
        raise AssertionError("doveva fermarsi senza DEFAULT")
    except SystemExit:
        pass
    # un altro modulo esterno: si ferma
    try:
        TP.sostituisci(FIR + "  extmodule altro :\n    output o : UInt<1>\n    defname = altro\n")
        raise AssertionError("doveva fermarsi con un modulo esterno diverso")
    except SystemExit:
        pass


def prova_annotazioni():
    anno = [{"class": "chisel3.experimental.EnumAnnotations$EnumComponentAnnotation", "target": "T.x"},
            {"class": "firrtl.transforms.BlackBoxInlineAnno", "target": "T.plusarg_reader"},
            {"class": "firrtl.transforms.BlackBoxInlineAnno", "target": "T.altro"},
            {"class": "chisel3.experimental.EnumAnnotations$EnumDefAnnotation", "typeName": "E"}]
    tenute, tolte = PF.filtra(anno, {"plusarg_reader"})
    assert [a["class"].split(".")[-1] for a in tenute] == ["BlackBoxInlineAnno", "EnumAnnotations$EnumDefAnnotation"]
    assert tenute[0]["target"] == "T.altro"
    assert sum(tolte.values()) == 2


MLIR = """hw.module @t(in %a: i1, in %b: i1, in %c: i1, in %i: i3, out o: i1) {
  %k = hw.aggregate_constant [true, false] : !hw.array<2xi1>
  %x = hw.array_create %a, %b : i1
  %y = hw.array_create %c : i1
  %z = hw.array_concat %k, %x, %y : !hw.array<2xi1>, !hw.array<2xi1>, !hw.array<1xi1>
  %e = hw.array_get %z[%i] : !hw.array<5xi1>, i3
  hw.output %e : i1
}
"""


def _generico(testo):
    # le stesse opzioni di converti.mlir_da_firrtl per la stampa: righe generiche con loc(...) in coda
    return subprocess.run(["circt-opt", "--hw-flatten-modules", "--mlir-print-op-generic", "--mlir-print-debuginfo"],
                          input=testo, capture_output=True, text=True, check=True).stdout


def _deve_fermarsi(testo, perche):
    try:
        AC.riscrivi(testo)
    except AC.ErroreConcat:
        return
    raise AssertionError(f"doveva fermarsi: {perche}")


def prova_array_concat():
    gen = _generico(MLIR)
    nuovo, n = AC.riscrivi(gen)
    assert n == 1 and "hw.array_concat" not in nuovo
    # la posizione (loc) dell'array_concat passa alle due costanti nuove e all'array_create (serve a --mappa-istanze)
    lc = re.search(r'"hw\.array_concat".* (loc\([^)]*\))$', gen, re.M).group(1)
    assert sum(1 for r in nuovo.splitlines() if "fnx_concat1_" in r.split("=")[0] and r.endswith(lc)) == 2
    assert sum(1 for r in nuovo.splitlines() if '"hw.array_create"(' in r and "%fnx_concat1_" in r
               and r.endswith(lc)) == 1
    # riferimento di CIRCT: la stessa forma con due ingressi %p, %q al posto della costante [true, false] (con
    # costanti CIRCT rifà un aggregate_constant e non appiattisce): circt-opt --canonicalize appiattisce da solo
    # l'array_concat; il nostro testo riscritto, canonicalizzato, deve avere gli stessi elementi nello stesso ordine,
    # con true al posto di %p e false al posto di %q
    rif = MLIR.replace("in %a: i1,", "in %p: i1, in %q: i1, in %a: i1,").replace(
        "  %k = hw.aggregate_constant [true, false] : !hw.array<2xi1>\n", "  %k = hw.array_create %p, %q : i1\n")
    canon = lambda t: subprocess.run(["circt-opt", "--canonicalize", "--cse"], input=t, capture_output=True,
                                     text=True, check=True).stdout
    el = lambda t: [x.strip() for x in re.search(r"hw\.array_create ([^:]*) :", t).group(1).split(",")]
    ra, rb = canon(rif), canon(nuovo)
    assert "hw.array_concat" not in ra, ra
    atteso = [{"%p": "%true", "%q": "%false"}.get(x, x) for x in el(ra)]
    assert atteso == ["%true", "%false", "%a", "%b", "%c"] and el(rb) == atteso, (el(ra), el(rb))
    # forma non attesa: un operando che non è array_create né aggregate_constant
    righe = [r for r in gen.split("\n") if '"hw.array_create"' in r]
    nome = righe[0].split("=")[0].strip()
    rotto = gen.replace(righe[0], f'    {nome} = "hw.wire"({nome}) : (!hw.array<2xi1>) -> !hw.array<2xi1>')
    _deve_fermarsi(rotto, "operando di forma non attesa")
    # costante non di bit
    riga_k = [r for r in gen.split("\n") if '"hw.aggregate_constant"' in r][0]
    _deve_fermarsi(gen.replace(riga_k, riga_k.replace("!hw.array<2xi1>", "!hw.array<2xi2>", 1)), "costante non i1")
    # campo diverso da true/false
    _deve_fermarsi(gen.replace(riga_k, riga_k.replace("[true, false]", "[true, 1 : i1]")), "campo non true/false")
    # numero di elementi diverso dal tipo del risultato
    riga_c = [r for r in gen.split("\n") if '"hw.array_concat"' in r][0]
    _deve_fermarsi(gen.replace(riga_c, riga_c.replace("-> !hw.array<5xi1>", "-> !hw.array<6xi1>")), "conteggio")
    # array_concat con un rientro diverso (dentro una regione annidata): non riconosciuto, ci si ferma
    _deve_fermarsi(gen.replace(riga_c, "  " + riga_c), "forma non attesa")


def prova_classifica():
    G = CM.GEM
    assert CM.unita(G + "spad/x") == "spad" and CM.unita(G + "x") == "(cima di Gemmini)"
    assert CM.unita("ldut/a") == "(fuori da Gemmini)"
    # righe come le stampa verifica_mai_stretti.py (memoria con lo spazio in coda, elenchi solo per i tipi da guardare)
    conti, altri = CM.analizza(["5 reg senza reset ", "2 memoria ", "1 regreset ['a/b (M)']",
                                "1 ambiguo ['x'] ['x'] ['c/d (N)']", "1 ambiguo ['y'] ['y'] ['e/f (N)']"])
    assert conti == {"reg senza reset": 5, "memoria": 2, "regreset": 1, "ambiguo": 2}, conti
    assert altri == [("a/b", "regreset"), ("c/d", "ambiguo"), ("e/f", "ambiguo")], altri
    for righe in (["spazzatura"], ["9 regreset " + str([f"n{i} (M)" for i in range(8)])]):
        try:
            CM.analizza(righe)
            raise AssertionError(f"doveva fermarsi: {righe}")
        except SystemExit:
            pass
    # su file: un regreset non in ECCEZIONI ferma senza scrivere i permessi; un .fir che non c'è ferma
    d = tempfile.mkdtemp()
    fir, lis, out = (os.path.join(d, x) for x in ("t.fir", "l.txt", "o.txt"))
    with open(fir, "w") as f:
        f.write("circuit FnxRocketTop :\n  module FnxRocketTop :\n    regreset r : UInt<1>, clock, reset, UInt<1>(0)\n"
                "    reg q : UInt<1>, clock\n")
    script = os.path.join(QUI, "classifica_mai_stretti.py")
    # l'eccezione di ECCEZIONI non vale se in questo .fir il nome non c'è (percorso non trovato)
    for righe, f_ in ((["r", "q"], fir), ([next(iter(CM.ECCEZIONI))], fir), (["q"], os.path.join(d, "manca.fir")), ([], os.path.join(d, "manca.fir"))):
        with open(lis, "w") as f:
            f.write("".join(x + "\n" for x in righe))
        r = subprocess.run([sys.executable, "-I", script, f_, lis, out], capture_output=True, text=True)
        assert r.returncode != 0 and not os.path.exists(out), (righe, r.returncode, r.stderr)
    with open(lis, "w") as f:
        f.write("q\n")
    r = subprocess.run([sys.executable, "-I", script, fir, lis, out], capture_output=True, text=True)
    assert r.returncode == 0 and CM.leggi(out) == ["q"], (r.returncode, r.stderr)


if __name__ == "__main__":
    import shutil
    if not shutil.which("circt-opt"):
        sys.exit("test_gemmini: manca circt-opt nel PATH; prima: source /home/claude/strumenti/ambiente.sh")
    prova_plusarg()
    prova_annotazioni()
    prova_array_concat()
    prova_classifica()
    print("test_gemmini: tutto giusto")
