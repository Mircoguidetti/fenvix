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
import bench_all  # noqa: E402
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
            """converts, builds the reference (with other Verilator options, if given) and compares: 2 seeds x 2 modes.
            Returns {(seed, mode): (differences, trace)} and the pieces of registers that nobody compares"""
            os.makedirs(os.path.join(cart, sotto))
            with opzioni_verilator(["--no-assert", *altre]):   # con ingressi a caso un "unique case" fa morire Verilator
                p = P.prepara(file_v, a[2], a[4].split(","), os.path.join(cart, sotto), defs)
            out, alone = {}, []
            for seme in (3, 5):
                for modo in ("v2", "v0"):
                    try:
                        bad, trace, alone = bench_all.run(P, B2, p, modo, seme, 200, reset)
                        out[seme, modo] = [(d, bench_all.text(d)) for d in bad], trace
                    except B2.Differenza as e:   # nothing to compare: a missing name, a clock edge out of place
                        out[seme, modo] = [((0, 0, "", "", 0, 0), "DIFFERENZA " + str(e)[:150])], []
            return out, alone
        try:
            runs, alone = corse("a")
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
        bad = {bench_all.plain(d[3]) for x, _ in runs.values() for d, _ in x}
        notes = []
        if bad - {""}:
            # is the reference defined? -fno-expand only changes how Verilator writes the slices of wide vectors: a value that changes
            # with it, from the same state and the same inputs, is memory read past the end (PIANO.md 5.4, unstable reference)
            other, _ = corse("b", ["-fno-expand"])
            loose = bad & {bench_all.plain(n) for r in runs for n in bench_all.unstable(runs[r][1], other[r][1])}
            if loose: notes.append("RIFERIMENTO INSTABILE: " + ", ".join(sorted(loose))); bad -= loose
        if bad - {""}:
            undefined, what = undefined_reference(corse, cart, bad)
            if undefined: notes.append(f"RIFERIMENTO INDEFINITO: {', '.join(sorted(undefined))}: {what}"); bad -= undefined
        if alone: notes.append(f"NOT COMPARED: {len(alone)} ({', '.join(alone[:3])})")
        first = []   # one line for every run and register that is really different
        for x, _ in runs.values():
            seen = set()
            for d, line in x:
                n = bench_all.plain(d[3])
                if n in bad and n not in seen: seen.add(n); first.append(line)
        lines = sorted(set(first))
        print(a[0], a[1], "|", " / ".join(lines[:6]) + (f" / and {len(lines) - 6} more" if len(lines) > 6 else "") if lines else "0 differenze", f"({len(runs)} corse)", *notes)


def undefined_reference(run_all, folder, names):
    """Is the wrong value Verilator's own fault? For 4'd2 ** x on more than 32 bits Verilator writes `1U << x`, which C++ does not define
    from x = 32 on. The model is built again with gcc's check on shifts; a register is excused only if a bad line writes that register.
    Returns the excused names and the last message."""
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
        errors = set(re.findall(r"(\S+\.(?:cpp|h)):(\d+):\d+: runtime error: (shift exponent .*)", h.read()))
    out, message = set(), ""
    for path, line, what in sorted(errors):
        for q in glob.glob(os.path.join(folder, "c", "**", os.path.basename(path)), recursive=True):
            with open(q) as g:
                lines = g.readlines()[:int(line)]
            start = len(lines) - 1   # from the beginning of the statement that holds the shift, which can take many lines
            while start > 0 and not lines[start - 1].rstrip().endswith((";", "{", "}")): start -= 1
            near = "".join(lines[start:])
            found = {n for n in names if re.search(r"__DOT__" + re.escape(n.replace("/", ".").replace(".", "__DOT__")) + r"\b", near)}
            if found: out |= found; message = what
    return out, message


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
