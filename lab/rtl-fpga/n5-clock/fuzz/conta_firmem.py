"""Prova mirata del 22/12/2026, punto 1: nei casi accettati della famiglia "mem", la memoria è davvero tenuta intera
da circt-verilog (`seq.firmem`) o è un registro-array / divisa in registri? Rigenera il testo di ogni caso (stesso
seme e numero: il testo dipende solo da questi), rifà solo la conversione in MLIR (mlir_da_verilog, senza Verilator)
e conta le righe `seq.firmem` (senza le porte `seq.firmem.read_port` ...) e i registri-array `!hw.array`.
Uso (dalla cartella fuzz, dopo source $FNX_STRUMENTI/ambiente.sh):
  python3 -I conta_firmem.py CARTELLA_ESITI SEME FAMIGLIA [PROCESSI]
"""
import collections
import json
import multiprocessing
import os
import random
import re
import shutil
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import prova_mirata as M  # noqa: E402
import fuzz_n5  # noqa: E402,F401  (mette nel percorso fnxir2 e fase1/fnxir)


def uno(arg):
    k, seme, famiglia = arg
    import converti as C
    r = random.Random(seme * 1000003 + k)     # come fuzz_n5.un_caso
    testo, _usati, _forma = M.FAMIGLIE[famiglia](r)
    d = tempfile.mkdtemp(prefix="n5cf_")
    try:
        v = os.path.join(d, "q.v")
        with open(v, "w") as f:
            f.write(testo.replace("@SELF@", v))
        mlir, _info = C.mlir_da_verilog([v], "q")
        # mlir_da_verilog dà il MLIR in forma generica: `"seq.firmem"() ...`, `"seq.firreg"(...) ... -> !hw.array<..>`
        firmem = len(re.findall(r'"seq\.firmem"', mlir))
        array = len(re.findall(r'"seq\.(?:firreg|compreg)"[^\n]*-> !hw\.array<', mlir))
        return k, firmem, array
    finally:
        shutil.rmtree(d, ignore_errors=True)


def main(argv):
    cartella, seme, famiglia = argv[0], int(argv[1]), argv[2]
    par = int(argv[3]) if len(argv) > 3 else 2
    esiti = [json.loads(x) for x in open(os.path.join(cartella, "esiti.jsonl")) if x.strip()]
    accettati = sorted(d["caso"] for d in esiti if d["esito"] == "accettato_uguale")
    forme = {d["caso"]: d.get("forma") or [] for d in esiti}
    conta = collections.Counter()
    per_forma = collections.defaultdict(collections.Counter)
    with multiprocessing.Pool(par, maxtasksperchild=1) as pool:
        for k, firmem, array in pool.imap_unordered(uno, [(k, seme, famiglia) for k in accettati]):
            tipo = "firmem" if firmem else "registro-array" if array else "divisa o altro"
            conta[tipo] += 1
            for f in set(forme[k]):        # casi, non istruzioni (rilievo basso di gstack/57)
                per_forma[f][tipo] += 1
    print(f"{len(accettati)} casi accettati (seme {seme}, famiglia {famiglia}): " +
          ", ".join(f"{k} {v}" for k, v in sorted(conta.items())))
    print("casi accettati con almeno una seq.firmem, per scelta del generatore: " +
          ", ".join(f"{f} {c['firmem']}" for f, c in sorted(per_forma.items())))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
