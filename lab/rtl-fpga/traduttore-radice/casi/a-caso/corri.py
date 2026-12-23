"""Genera casi a caso e li passa dal traduttore contro Verilator. Uso: corri.py oggi|radice QUANTI SEME [PARTE/PARTI] [LAVORI]
Un quarto con genera1 (indici semplici, 2 o 5 per modulo), un quarto con genera2 (indici difficili, 3 per modulo), meta' con genera3 (espressioni, 6 per modulo); dal seme 300000 un quarto con genera3 e un quarto con gen_constants (costanti); dal seme 400000 un quarto con gen_structure (struttura); dal seme 600000 un quarto con gen_parameters (parametri). Stampa solo i casi che non passano."""
import collections
import os
import random
import re
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, "..", "..", "raccolte"))
import genera1  # noqa: E402
import genera2  # noqa: E402
import genera3  # noqa: E402
import gen_constants  # noqa: E402
import gen_parameters  # noqa: E402
import gen_structure  # noqa: E402
import lancia  # noqa: E402

PROVA = os.path.join(QUI, "..", "..", "sonda", "prova.py")


def fai(seme):
    """testo e nome del caso di quel seme: sempre lo stesso"""
    r = random.Random(f"caso{seme}")
    nome = f"caso_{seme}"
    if seme >= 600000 and seme % 4 == 1:   # from 600000 on: a quarter parameters
        return nome, gen_parameters.module(nome, r, 4)
    if seme >= 400000 and seme % 4 != 2 and seme % 8 not in (3, 7):   # from 400000 on: a quarter structure, an eighth each of the two index generators
        k = seme % 8
        return nome, (gen_structure.module(nome, r, 4) if k in (0, 4) else genera1.modulo(nome, r, r.choice(["rv", "wv", "rm", "wm"]), 5 if r.random() < .5 else 2) if k == 1
                      else genera2.modulo(nome, r, "mix3", 3))
    if seme % 4 == 3 and seme >= 300000:   # from the third run on: a quarter constant expressions, a quarter genera3
        return nome, gen_constants.module(nome, r, 6)
    if seme % 4 > 1 and seme >= 200000:   # fino a 199999 i semi della prima corsa, senza genera3
        return nome, genera3.modulo(nome, r, 6, stops=seme < 300000)
    if seme % 2:
        return nome, genera2.modulo(nome, r, "mix3", 3)
    return nome, genera1.modulo(nome, r, r.choice(["rv", "wv", "rm", "wm"]), 5 if r.random() < .5 else 2)


def main(a):
    modo, quanti, seme = a[0], int(a[1]), int(a[2])
    parte, parti = map(int, (a[3] if len(a) > 3 else "0/1").split("/"))
    semi = [seme + k for k in range(quanti) if k % parti == parte]
    env = dict(os.environ, OBJCACHE=os.path.join(QUI, "..", "..", "raccolte", "cc.sh"))
    t0 = time.time()

    def uno(s):
        nome, testo = fai(s)
        with tempfile.TemporaryDirectory(prefix="caso_") as d:
            os.mkdir(os.path.join(d, "s"))   # da solo: la prova copia tutta la cartella del file
            f = os.path.join(d, "s", nome + ".sv")
            with open(f, "w") as h:
                h.write(testo)
            try:
                r = lancia.run(["python3", "-I", PROVA, modo, f, nome, "-", "clk=2"], timeout=150, env=dict(env, TMPDIR=d))
            except subprocess.TimeoutExpired:
                return s, "lento"
            o = (r.stdout.strip().split("\n") or [""])[-1]
            if "DIFFERENZA" in o:   # first of all: a register with an undefined reference must not hide a wrong one
                return s, "DIVERSO: " + o.split("|", 1)[1][:200]
            if "RIFERIMENTO INDEFINITO" in o:   # Verilator's own C++ has no defined value there
                return s, "riferimento indefinito: " + o.split("INDEFINITO:", 1)[1][:200]
            if "RIFERIMENTO INSTABILE" in o:   # memory read past the end
                return s, "riferimento instabile: " + o.split("INSTABILE:", 1)[1][:200]
            if "| 0 differenze" in o:
                return s, "passa"
            if "SENZA RIFERIMENTO" in o:
                return s, "senza riferimento: " + o.split("RIFERIMENTO:", 1)[1][:200]
            if "FERMATO" in o:
                return s, "fermato: " + o.split("FERMATO:", 1)[1][:200]
            return s, "guasto: " + (r.stderr.strip().split("\n") or [""])[-1][:200]
    conto, motivi = collections.Counter(), collections.Counter()
    with ThreadPoolExecutor(int(a[4]) if len(a) > 4 else os.cpu_count()) as ex:
        for s, e in ex.map(uno, semi):
            c = e.split(":")[0]
            conto[c] += 1
            if c == "fermato":
                motivi[re.sub(r"\(.*?\)|\{.*?\}|\"[^\"]*\"|\d+|#loc\d*", "#", e[9:])[:90]] += 1
            if c in ("DIVERSO", "guasto", "lento", "senza riferimento", "riferimento indefinito", "riferimento instabile"):
                print("CASO", s, e, flush=True)
            if c == "fermato" and motivi[re.sub(r"\(.*?\)|\{.*?\}|\"[^\"]*\"|\d+|#loc\d*", "#", e[9:])[:90]] <= 2:
                print("CASO", s, e, flush=True)
    for m, n in motivi.most_common(20):
        print("MOTIVO", n, m)
    print("CONTO a-caso", modo, dict(conto), f"| {time.time() - t0:.0f} s, {len(semi)} casi, semi {seme}..{seme + quanti - 1}")
    return 1 if conto["DIVERSO"] or conto["guasto"] else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
