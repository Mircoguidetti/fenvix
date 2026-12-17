"""Occupazione massima della reservation station di Gemmini con il programma di prova, solo con Verilator (piano
PIANO-GEMMINI.md, "Nomi mai confrontati" (b)): a ogni ciclo conta le voci valide di load, execute e store e scrive il
massimo di ognuna e il ciclo in cui si raggiunge. Serve a dire quali voci il programma non riempie mai (i loro nomi
restano X in Verilator, e si dichiarano per gruppo). Il FIRRTL deve essere già passato da prepara_fir.py.
Uso: python3 -I occupazione_rs.py FIR ANNO CARTELLA USCITA.json [CICLI]"""
import json
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
FASE1 = os.path.join(QUI, "..", "fase1")
sys.path.insert(0, os.path.join(FASE1, "fnxir"))
sys.path.insert(0, os.path.join(FASE1, "banco"))
import converti  # noqa: E402
import verilator as V  # noqa: E402

TOP = "FnxRocketTop"
RESET = 20
VOCE = re.compile(r"reservation_station\.entries_(ld|ex|st)_(\d+)_valid$")


def main():
    fir, anno, cart, out = sys.argv[1:5]
    cicli = int(sys.argv[5]) if len(sys.argv) > 5 else 12500
    os.makedirs(cart, exist_ok=True)
    sv = os.path.join(cart, "rocket.sv")
    converti._esegui(converti.comando_firtool(fir, anno, True, "-o", sv))
    so = V.compila([sv], TOP, os.path.join(cart, "vl"), [("reset", 1)], [("io_vivo", 1)], "clock",
                   definizioni=("SYNTHESIS",), x_assign="0")
    vl = V.ModelloVerilator(so, TOP, [("reset", 1)], [("io_vivo", 1)], "clock")
    regs, _ = vl.stato_grezzo()
    voci = sorted(n for n in regs if VOCE.search(n))
    if not voci:
        sys.exit("nessuna voce entries_*_valid trovata nella reservation station")
    tipo = {n: VOCE.search(n).group(1) for n in voci}
    numero = {n: int(VOCE.search(n).group(2)) for n in voci}
    massimo = {t: (0, None) for t in ("ld", "ex", "st")}
    usate = {t: set() for t in ("ld", "ex", "st")}
    for k in range(cicli):
        vl.imposta({"reset": 1 if k < RESET else 0})
        vl.valuta()
        vl.fronte()
        if k < RESET:
            continue
        conta = {"ld": 0, "ex": 0, "st": 0}
        for n in voci:
            v = vl.lib.vl_leggi(n.encode())  # None se VPI non trova il nome
            if v is None:
                sys.exit(f"segnale {n} non letto da Verilator")
            if int(v.decode() or "0", 16):
                conta[tipo[n]] += 1
                usate[tipo[n]].add(numero[n])
        for t, c in conta.items():
            if c > massimo[t][0]:
                massimo[t] = (c, k + 1)
    r = {"cicli": cicli, "voci": {t: sum(1 for n in voci if tipo[n] == t) for t in ("ld", "ex", "st")},
         "occupazione_massima": {t: {"voci": c, "ciclo": k} for t, (c, k) in massimo.items()},
         "voci_mai_valide": {t: sorted(set(numero[n] for n in voci if tipo[n] == t) - usate[t])
                             for t in ("ld", "ex", "st")}}
    with open(out, "w") as f:
        json.dump(r, f, indent=1)
    print(json.dumps(r))


if __name__ == "__main__":
    main()
