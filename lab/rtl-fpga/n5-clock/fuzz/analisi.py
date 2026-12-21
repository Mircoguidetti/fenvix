"""Quali costrutti ci sono nei casi della prova a caso, per esito (accettati e confrontati con Verilator, fermati).

Rigenera il testo di ogni caso con lo stesso seme di fuzz_n5.py e cerca i costrutti nel testo.
Uso: python3 -I analisi.py SEME esiti.jsonl
"""
import json
import random
import re
import sys
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fuzz_n5 as F  # noqa: E402

COSTRUTTI = {
    "++/-- su una variabile di 2 o 4 bit": None,
    "++/-- su una variabile di 1 bit": None,
    "+=, -=, ^=": r"[-+^]= ",
    "x = x + 1 (con =)": r"(\w+) = \1 \+",
    "variabile temporanea t = ... letta dopo": r"t\d+ = ",
    "assegnamento usato come espressione": r"\(\w+ \+= ",
    "<= e poi = sulla stessa variabile": r"(\w+) <= [^;]*; \1 = ",
    "funzione che scrive kg (chiamata)": r"(<= |, )fk\(",
    "always @*": r"always @\*",
    "discesa (negedge clk)": r"negedge clk",
    "reset attivo alto (posedge rst)": r"posedge rst\b",
    "reset attivo basso (negedge rst_n)": r"negedge rst_n",
    "due clock usati": None,
    "if dentro il blocco": r"if \(\w+.* != 0\)",
    "registro senza valore iniziale": r"reg \[\d+:0\] r\d+;",
    "registro che tiene se stesso (r <= r)": r"\b(r\d+) <= \1;",
    "sotto-modulo con parametro": r"^module s ",
    "sotto-modulo usato due volte": r"\bu1\(",
    "registro del sotto-modulo senza valore iniziale": r"reg \[3:0\] (r0|r0_1|q);",
    "tipo packed (struct o array)": r"\bpk;",
    "variabile di stato scritta solo con =": r"reg \[3:0\] sv;",
    "memoria scritta solo con costanti": r"mm\[1\] <= 4'd\d+; end(?! else)",
    "memoria scritta con dati": r"mm\[x\[1:0\]\] <= ",
    "memoria con un elemento costante e uno con dati": r"mm\[1\] <= x;",
    "memoria che tiene se stessa a mano": r"mm\[0\] <= mm\[0\];",
    "memoria scritta tutta insieme": r"mm <= '\{",
    "memoria di un elemento": r"reg \[3:0\] mm \[0:0\];",
    "memoria nel sotto-modulo (costante per K = 0)": r"reg \[3:0\] sm \[0:1\];",
    "variabile scritta da una funzione con argomento output": r"setv\(fv, ",
    "registro dentro una interface": r"bus_if bi\(\);",
    "always_ff": r"always_ff @",
    "commento con ; in una dichiarazione": r"/\* r\d+; registro \*/|// nota; fine|// r\d+; poi",
    "più dichiarazioni sulla stessa riga": r";  reg \[",
    "commento /* */ prima della dichiarazione con dentro il nome": r"/\*reg |/\* versione vecchia:",
    "identificatore con escape uguale al nome di un attributo": r"\(\* r\d+ \*\) reg \[\d+:0\] \\r\d+ ",
    "dichiarazione data da una macro": r"`DICH_r\d+",
    "registro senza valore iniziale dichiarato dopo un altro sulla stessa riga": r";  reg \[\d+:0\] r\d+( /\*[^*]*\*/)?;",
}


def larghezze(testo):
    return {m.group(2): int(m.group(1)) + 1 for m in re.finditer(r"reg \[(\d+):0\] (\w+)", testo)}


def trova(testo, nome, clock):
    if nome == "due clock usati":
        return len(clock) == 2
    if nome.startswith("++/--"):
        w = larghezze(testo)
        nomi = re.findall(r"(?:(\w+)(?:\+\+|--);)|(?:(?:\+\+|--)(\w+);)", testo)
        ws = [w.get(a or b, 0) for a, b in nomi]
        return any(x == 1 for x in ws) if "1 bit" in nome else any(x > 1 for x in ws)
    return re.search(COSTRUTTI[nome], testo) is not None


def main(argv):
    seme, file = int(argv[0]), argv[1]
    per = {}
    for riga in open(file):
        d = json.loads(riga)
        r = random.Random(seme * 1000003 + d["caso"])
        testo, _usati = F.genera(r)
        for nome in COSTRUTTI:
            if trova(testo, nome, d["clock"]):
                c = per.setdefault(nome, {})
                c[d["esito"]] = c.get(d["esito"], 0) + 1
    esiti = sorted({e for c in per.values() for e in c})
    print("costrutto | " + " | ".join(esiti))
    for nome in COSTRUTTI:
        c = per.get(nome, {})
        print(f"{nome} | " + " | ".join(str(c.get(e, 0)) for e in esiti))


if __name__ == "__main__":
    main(sys.argv[1:])
