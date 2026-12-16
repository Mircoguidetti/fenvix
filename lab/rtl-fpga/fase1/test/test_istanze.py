"""Prove della mappa operazione -> istanza (L3, docs/rtl-fpga/idee-fable/LAVORO-COMUNE.md, controllo d).

Caso scritto a mano (casi_istanze/due_mid.fir): Top con due istanze a, b di Mid, ognuna con un'istanza l di Leaf.
Attese, ragionate sul FIRRTL: and(i, 15) di Mid (extract + concat + const) nell'istanza di Mid; add e xor di Leaf e il
mux del reset sincrono nell'istanza di Leaf; registri r in a/l e b/l, q in a e b; porte: Leaf.o = xor (a/l, b/l),
Mid.o = registro q, Top.o = b.o = registro b/q; Leaf.c (clock) non marcata. Il .fnx è uguale con e senza mappa.
Secondo caso (casi_istanze/con_memoria.fir): lo stesso con una memoria in Leaf letta da Mid.u, usata solo da a.u:
memorie a/l/m e b/l/m nelle copie giuste, porte b|u e b/l|z senza valore (controllo e), .fnx uguale dopo la
rinumerazione dei registri interni (idee-fable/uguale_mappa.py).
Più prove di rendi_unici sul testo: errori espliciti per nomi riservati, cime doppie, alias e moduli sconosciuti.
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
            if op == "extract":         # copia giusta: a legge l'ingresso i, b legge il registro a/q
                attesa = {"a"} if regs["a/q"] not in r.split()[4:] else {"b"}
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


def prova_con_memoria():
    sys.path.insert(0, os.path.join(QUI, "..", "..", "idee-fable"))
    import uguale_mappa
    with tempfile.TemporaryDirectory() as d:
        fir = os.path.join(QUI, "casi_istanze", "con_memoria.fir")
        senza, con = converti(fir, d, False), converti(fir, d, True)
        assert uguale_mappa.normalizza(senza) == uguale_mappa.normalizza(con), "il .fnx cambia con la mappa"
        m = json.load(open(os.path.join(d, "m.ist.json")))
    assert m["memorie"] == {"a/l/m": "a/l", "b/l/m": "b/l"}, m["memorie"]
    assert sorted(m["porte_senza_valore"]) == ["b/l|z", "b|u"], m["porte_senza_valore"]
    assert m["info"]["porte_senza_valore"] == 2, m["info"]
    mem = {r.split()[2]: r.split()[1] for r in con.split("\n") if r.startswith("mem ")}
    for r in con.split("\n"):
        if r.startswith("memw "):
            dove = "a/l" if r.split()[1] == mem["a/l/m"] else "b/l"
            for x in r.split()[2:4]:    # abilitazione e indirizzo (bits di i) calcolati nella copia della memoria
                if x.lstrip("%") in m["nodi"]:
                    assert m["nodi"][x.lstrip("%")] == dove, (r, x, m["nodi"][x.lstrip("%")])
    print("caso con memoria: memorie e porte senza valore come attese, .fnx uguale")


def prova_errori():
    for testo, parola in [("hw.module @A() {\n  hw.output loc(#loc9)\n}", "senza definizione"),
                          ("hw.module @A() {\n  hw.instance \"x\" @Nessuno() -> ()\n  hw.output\n}", "sconosciuto"),
                          ("hw.module @A() {\n  hw.output\n}\n%x__fnx1", "riservati"),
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
    m = {"nodi": {1: ""}, "registri": {"a/r": ""}, "memorie": {}, "porte": {}, "porte_senza_valore": []}
    try:
        istanze.controlla_mappa(m)
    except istanze.ErroreIstanze as e:
        assert "controllo b" in str(e)
    else:
        raise AssertionError("registro di una sotto-istanza attribuito alla cima non preso")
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
    prova_con_memoria()
    print("test_istanze: tutto passato")
