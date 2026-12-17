"""Conta le classi di emulatore nelle aziende di chip AI (revisione 17/12/2026).
Uso: cd calcoli; python3 -I conta_emu.py ../dati/emulatore-13.csv ../dati/emulatore-usa-canada.csv ../dati/emulatore-resto-del-mondo.csv
Cosa si conta: una riga = un'azienda che progetta chip AI; le righe con "(big tech)" nel nome sono contate a parte.
Classi: P prova di uso proprio; A l'annuncio chiede o nomina l'emulazione; F solo prototipo FPGA;
N annunci di verifica letti, emulazione mai nominata; X niente trovato sul flusso di verifica."""
import sys

def leggi(nome):
    righe = []
    with open(nome, encoding="utf-8") as f:
        intest = f.readline().rstrip("\n").split(";")
        for r in f:
            c = r.rstrip("\n").split(";")
            righe.append(dict(zip(intest, c)))
    return righe

def presto(fase):
    t = fase.lower()
    return t.startswith("seed") or t.startswith("series a") or t.startswith("series b") or t in ("a", "b", "seed")

gruppi = {}
for nome in sys.argv[1:]:
    gruppi[nome.split("/")[-1]] = leggi(nome)

tutte = []
for g, righe in gruppi.items():
    for r in righe:
        r["_file"] = g
        tutte.append(r)
big = [r for r in tutte if "(big tech)" in r["azienda"]]
az = [r for r in tutte if "(big tech)" not in r["azienda"]]
K = "emulatore(P/A/F/N/X)"

def conta(insieme, titolo):
    n = {k: 0 for k in "PAFNX"}
    for r in insieme:
        n[r[K]] += 1
    tot = len(insieme)
    info = tot - n["X"]
    print(f"{titolo}: {tot} aziende; P {n['P']}, A {n['A']}, F {n['F']}, N {n['N']}, X {n['X']}")
    if info:
        pa = n["P"] + n["A"]
        print(f"  con dati sul flusso (senza X): {info}; P+A {pa} = {100*pa/info:.1f}%; N {n['N']} = {100*n['N']/info:.1f}%; F {n['F']}")
    return n

conta([r for r in az if r["_file"] == "emulatore-13.csv"], "le 13 di Mirco")
conta([r for r in az if r["_file"] != "emulatore-13.csv"], "le altre (non big tech)")
conta(az, "tutte (non big tech)")
conta(big, "big tech")
conta([r for r in az if presto(r["fase_finanziamento"])], "fase seed/A/B (dichiarata nel file)")
ver = [r["azienda"] for r in az if r["verilator"] == "1"]
coc = [r["azienda"] for r in az if r["cocotb"] == "1"]
print(f"Verilator nominato: {len(ver)} su {len(az)} -> {','.join(ver)}")
print(f"cocotb nominato: {len(coc)} su {len(az)} -> {','.join(coc)}")
print("N (senza emulazione nominata): " + ",".join(r["azienda"] for r in az if r[K] == "N"))
print("presto (seed/A/B): " + ",".join(r["azienda"] + "=" + r[K] for r in az if presto(r["fase_finanziamento"])))
# Gruppo N: quali strumenti nominano (colonne simulatori_nominati e uvm)
grN = [r for r in az if r[K] == "N"]
comm = [r["azienda"] for r in grN if any(x in r["simulatori_nominati"] for x in ("VCS", "Xcelium", "Questa", "Cadence"))]
uvm = [r["azienda"] for r in grN if r["uvm"] in ("1", "si")]
print(f"gruppo N: {len(grN)}; simulatore commerciale nominato (anche generico Cadence/Synopsys): {len(comm)} -> {','.join(comm)}")
print(f"gruppo N: UVM chiesto: {len(uvm)} su {len(grN)}")
