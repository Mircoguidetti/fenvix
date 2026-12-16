"""Prove della mappa operazione -> istanza (L3, docs/rtl-fpga/idee-fable/LAVORO-COMUNE.md, controllo d).

Caso scritto a mano (casi_istanze/due_mid.fir): Top con due istanze a, b di Mid, ognuna con un'istanza l di Leaf.
Attese, ragionate sul FIRRTL: and(i, 15) di Mid (extract + concat + const) nell'istanza di Mid; add e xor di Leaf e il
mux del reset sincrono nell'istanza di Leaf; registri r in a/l e b/l, q in a e b; porte: Leaf.o = xor (a/l, b/l),
Mid.o = registro q, Top.o = b.o = registro b/q; Leaf.c (clock) non marcata. Il .fnx è uguale con e senza mappa.
Più prove di rendi_unici sul testo: errori espliciti per nomi riservati e cime doppie.
Uso: python3 test/test_istanze.py   (serve FNX_STRUMENTI o /home/claude/strumenti, come gli altri test)
"""
import json
import os
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
FNXIR = os.path.join(QUI, "..", "fnxir")
sys.path.insert(0, FNXIR)
import istanze  # noqa: E402


def converti(fir, d, mappa):
    uscita = os.path.join(d, "con.fnx" if mappa else "senza.fnx")
    cmd = [sys.executable, "-I", os.path.join(FNXIR, "converti.py"), "firrtl", fir, "-o", uscita]
    if mappa:
        cmd += ["--mappa-istanze", os.path.join(d, "m.ist.json")]
    subprocess.run(cmd, check=True, capture_output=True, text=True)
    return open(uscita).read()


def prova_caso_a_mano():
    with tempfile.TemporaryDirectory() as d:
        fir = os.path.join(QUI, "casi_istanze", "due_mid.fir")
        senza, con = converti(fir, d, False), converti(fir, d, True)
        assert senza == con, "il .fnx cambia con la mappa (controllo a)"
        m = json.load(open(os.path.join(d, "m.ist.json")))
    righe = {r.split()[0]: r for r in con.split("\n") if r.startswith("%")}
    regs = {r.split()[2]: r.split()[1] for r in con.split("\n") if r.startswith("reg ")}

    def ist(i):
        return m["nodi"][i.lstrip("%")]
    for i, r in righe.items():
        op = r.split()[2]
        attesa = None
        if op in ("extract", "concat") or (op == "const" and r.split()[3] == "4"):
            attesa = {"a", "b"}
        elif op in ("add", "xor", "mux") or (op == "const" and r.split()[3] == "8"):
            attesa = {"a/l", "b/l"}
        assert attesa and ist(i) in attesa, (r, ist(i))
    # le due copie: le operazioni che leggono a/l/r stanno in a/l, quelle che leggono b/l/r in b/l
    for i, r in righe.items():
        if regs["a/l/r"] in r.split()[4:]:
            assert ist(i) == "a/l", r
        if regs["b/l/r"] in r.split()[4:]:
            assert ist(i) == "b/l", r
    assert m["registri"] == {"a/l/r": "a/l", "a/q": "a", "b/l/r": "b/l", "b/q": "b"}, m["registri"]
    assert m["porte"]["a|o"] == int(regs["a/q"][1:]) and m["porte"]["b|o"] == int(regs["b/q"][1:])
    assert m["porte"]["|o"] == int(regs["b/q"][1:])
    for p in ("a/l|o", "b/l|o"):
        assert righe["%" + str(m["porte"][p])].split()[2] == "xor", p
    assert m["info"]["porte_non_marcate"] == {"clock": 2} and m["info"]["porte_senza_valore"] == 0, m["info"]
    print("caso a mano: mappa come attesa, .fnx uguale con e senza mappa")


def prova_errori():
    for testo, parola in [("hw.module @A() {\n  hw.output\n}\n%x__fnx1", "riservati"),
                          ("hw.module @A() {\n  hw.output\n}\nhw.module @B() {\n  hw.output\n}", "una sola cima")]:
        try:
            istanze.rendi_unici(testo)
        except istanze.ErroreIstanze as e:
            assert parola in str(e), e
        else:
            raise AssertionError(parola)
    m = {"nodi": {1: "a"}, "registri": {"b/r": "a"}, "memorie": {}, "porte": {}, "porte_senza_valore": []}
    try:
        istanze.controlla_mappa(m)
    except istanze.ErroreIstanze as e:
        assert "controllo b" in str(e)
    else:
        raise AssertionError("prefisso sbagliato non preso")
    m = {"nodi": {1: None}, "registri": {}, "memorie": {}, "porte": {}, "porte_senza_valore": []}
    try:
        istanze.controlla_mappa(m)
    except istanze.ErroreIstanze as e:
        assert "controllo c" in str(e)
    else:
        raise AssertionError("nodo senza istanza non preso")
    print("errori: presi tutti")


if __name__ == "__main__":
    prova_errori()
    prova_caso_a_mano()
    print("test_istanze: tutto passato")
