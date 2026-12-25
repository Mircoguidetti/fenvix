#!/usr/bin/env python3
"""Are the assumptions of the proofs of fnx4_* true in the real machine? The random tests which the core v4 already has (core-v4/prove4.py: whole programs,
several FPGAs started at different moments, lots and credits late at random) run with core_env.sv bound to the three modules.

Usage: run_core_env.py [--full]   (a tenth of the cases without --full). Needs Verilator. Everything happens in a copy in $FV_BUILD/core-env: the originals are not touched.
Results: results/core-env.tsv: for every rule, how many times it was looked at and how many times the machine broke it."""
import collections, os, re, shutil, subprocess, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
LAB = HERE.parent.parent
WORK = Path(os.environ.get("FV_BUILD", "/tmp/fv-build")) / "core-env"
# left out: `comandi in corsa`, `errori`, `rifiuti` (they break the contract on purpose) and what does not run the machine
TESTS = ["circuiti", "partenze", "ricarica", "ingressi a flusso", "uscite lunghe", "periodi corti", "senza pause", "partenza piena", "stato in anticipo", "attimi", "limiti", "XSEND a caso"]


def main():
    lab = WORK / "lab" / "rtl-fpga"
    shutil.rmtree(WORK, ignore_errors=True)
    lab.mkdir(parents=True)
    for x in LAB.iterdir():
        if x.name != "core-v4":
            (lab / x.name).symlink_to(x)
    shutil.copytree(LAB / "core-v4", lab / "core-v4", ignore=shutil.ignore_patterns("costruito", "__pycache__"))
    with open(lab / "core-v4" / "rtl" / "fnx4_macchina.sv", "a") as f:
        f.write("\n" + (HERE / "core_env.sv").read_text())
    bench = lab / "core-v4" / "banco" / "banco4.cpp"      # the counts are printed by `final` blocks, which the bench never calls
    t = bench.read_text()
    assert t.count("struct Banco {\n") == 1
    bench.write_text(t.replace("struct Banco {\n", "struct Banco {\n    ~Banco() { for (auto &x : s) if (x.t) { fflush(stdout); x.t->final(); fflush(stdout); } }\n"))
    p = subprocess.run([sys.executable, "prove4.py", *([] if "--full" in sys.argv else ["--veloce"]), "--processi", "3", *TESTS], cwd=lab / "core-v4", capture_output=True, text=True,
                       env={**os.environ, "FNX4_CARTELLA": str(WORK / "built")})
    (WORK / "log.txt").write_text(p.stdout + p.stderr)
    seen, broken = collections.Counter(), collections.Counter()
    for mod, rule, a, b in re.findall(r"ENV (\w+) (\w+) (\d+) (\d+)", p.stdout):
        seen[mod, rule] += int(a); broken[mod, rule] += int(b)
    assert p.stdout.count("ENV") == sum(1 for x in p.stdout.splitlines() if re.fullmatch(r"ENV \w+ \w+ \d+ \d+", x)), "lines of two processes mixed"
    names = dict(re.findall(r"#(\w+ \w+) (.*)", (HERE / "core_env.sv").read_text()))
    last = [x for x in p.stdout.splitlines() if " casi, " in x]
    text = "module\trule\tlooked at\tbroken\twhat\n" + "".join(f"{m}\t{r}\t{seen[m, r]}\t{broken[m, r]}\t{names.get(f'{m} {r}', '')}\n" for m, r in seen)
    text += f"tests of the core: {last[-1] if last else 'DID NOT RUN'}\n"
    (TOP := HERE.parent / "results" / "core-env.tsv").write_text(text)
    print(text, end="")
    if not last:
        print((p.stdout + p.stderr)[-3000:])
    return bool(p.returncode or not seen or sum(broken.values()))


if __name__ == "__main__":
    sys.exit(main())
