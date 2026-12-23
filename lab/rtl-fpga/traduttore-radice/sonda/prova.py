"""Sonda provvisoria: un file con il convertitore di oggi o con la strada "radice", contro Verilator sul file originale.

Uso (dopo aver caricato l'ambiente degli strumenti, dalla radice del repo):
  python3 -I lab/rtl-fpga/traduttore-radice/sonda/prova.py oggi|radice FILE.v[,ALTRO.v] TOP RESET|- CLOCK=PERIODO[,...] [DEF|DEF]
"""
import contextlib
import glob
import os
import re
import shutil
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "..", "n5-clock", "fnxir2"))
import prova2 as P  # noqa: E402
import banco2 as B2  # noqa: E402
sys.path.insert(0, QUI)
import bench_generate  # noqa: E402

C = sys.modules["converti"]
bench_generate.patch(B2)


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

        def corse(sotto, altre=()):
            """converte, compila il riferimento (con altre opzioni di Verilator, se date) e confronta: 2 semi x 2 modi"""
            os.makedirs(os.path.join(cart, sotto))
            with opzioni_verilator(["--no-assert", *altre]):   # con ingressi a caso un "unique case" fa morire Verilator
                p = P.prepara(file_v, a[2], a[4].split(","), os.path.join(cart, sotto), defs)
            esiti = []
            for seme in (3, 5):
                for modo in ("v2", "v0"):
                    try:
                        P.corsa(p, modo, seme, 200, reset)
                        esiti.append("0 differenze")
                    except B2.Differenza as e:
                        esiti.append("DIFFERENZA " + str(e)[:150])
            return esiti
        try:
            esiti = corse("a")
        except C.ErroreConversione as e:
            print(a[0], a[1], "FERMATO:", str(e)[:300].replace("\n", " "))
            return
        except sys.modules["fnx"].ErroreFnx as e:
            if "ripetuto" not in str(e):
                raise
            print(a[0], a[1], "FERMATO: two registers with the same readable name (names.py will tell them apart):", e)
            return
        except B2.V.ErroreVerilator as e:
            m = re.search(r"%Error[^\n]*" + re.escape(os.path.join(cart, "sorgenti")) + r"\S*: (.*)", str(e))
            if not m and re.search(r"Verilator threw signal|Command Failed .*verilator_bin", str(e)):
                print(a[0], a[1], "SENZA RIFERIMENTO: Verilator muore sul file originale")
                return
            if not m:
                raise
            # Verilator stesso rifiuta il file originale (per esempio una porta con il nome del modulo): non c'e' con cosa confrontare
            print(a[0], a[1], "SENZA RIFERIMENTO:", m.group(1)[:200])
            return
        nota = ""
        if any(x != "0 differenze" for x in esiti):
            # il riferimento e' definito? -fno-expand cambia solo come Verilator scrive le fette di vettori larghi: se i valori
            # cambiano, Verilator sta leggendo memoria oltre la fine (PIANO.md 5.4, riferimento instabile)
            altri = corse("b", ["-fno-expand"])
            if altri != esiti:
                nota = " RIFERIMENTO INSTABILE, con -fno-expand: " + " / ".join(sorted(set(altri)))
            else:
                nota = undefined_reference(corse, cart, esiti)
        print(a[0], a[1], "|", " / ".join(sorted(set(esiti))), f"({len(esiti)} corse)" + nota)


def undefined_reference(run_all, folder, results):
    """Is the wrong value Verilator's own fault? For 4'd2 ** x on more than 32 bits Verilator writes `1U << x`, which C++ does not define
    from x = 32 on. The model is built again with gcc's check on shifts; it counts only if the bad line writes a register that differs."""
    names = {m.group(1) for r in results for m in re.finditer(r"(?:registro|uscita|memoria) (\S+?)(?:\[\d+\])? divers", r)}
    global SANITIZE
    SANITIZE = ["-fsanitize=shift-exponent"]
    log = os.path.join(folder, "ubsan.txt")
    saved = os.dup(2)
    fd = os.open(log, os.O_WRONLY | os.O_CREAT, 0o600)
    os.dup2(fd, 2)   # the check writes to the process's standard error
    try:
        run_all("c", ["-CFLAGS", SANITIZE[0]])
    finally:
        os.dup2(saved, 2)
        SANITIZE = []
    with open(log, errors="replace") as h:
        errors = re.findall(r"(\S+\.(?:cpp|h)):(\d+):\d+: runtime error: (shift exponent .*)", h.read())
    for path, line, what in errors:
        for q in glob.glob(os.path.join(folder, "c", "**", os.path.basename(path)), recursive=True):
            with open(q) as g:
                lines = g.readlines()[:int(line)]
            start = len(lines) - 1   # from the beginning of the statement that holds the shift, which can take many lines
            while start > 0 and not lines[start - 1].rstrip().endswith((";", "{", "}")): start -= 1
            near = "".join(lines[start:])
            if any(re.search(r"__DOT__" + re.escape(n.replace(".", "__DOT__")) + r"\b", near) for n in names):
                return " RIFERIMENTO INDEFINITO: " + what
    return ""


SANITIZE = []


@contextlib.contextmanager
def opzioni_verilator(altre):
    """aggiunge opzioni di riga di comando alle chiamate di Verilator che compilano il riferimento"""
    vera = subprocess.run

    def run(cmd, *b, **k):
        if altre and isinstance(cmd, list) and "--public-flat-rw" in cmd:
            cmd = cmd[:1] + list(altre) + cmd[1:]
        if isinstance(cmd, list) and cmd[0] == "g++":
            cmd = [bench_generate.library(x, os.path.dirname(cmd[-1])) if str(x).endswith("/vlib.cpp") else x for x in cmd] + SANITIZE
        return vera(cmd, *b, **k)
    subprocess.run = run
    try:
        yield
    finally:
        subprocess.run = vera


if __name__ == "__main__":
    main(sys.argv[1:])
