"""Prova del divisore v0 (S7, D5 e D6 in docs/rtl-fpga/fase1/gstack/19-plan-eng-review-divisore.md) su circuiti veri.

PicoRV32 con il suo firmware (banco_pico) e Rocket piccolo con il programma di prova (S8h, banco a solo reset):
esecuzione a pezzi contro l'interprete intero ("generato"), stessi ingressi del banco, stesse uscite e stato
completo uguale a ogni ciclo; poi i numeri per la fase 2 per k = 2, 4, 8 (MISURATI).
Uso (KaHyPar è nel venv): /home/claude/strumenti/venv/bin/python -I prova_divisore.py pico|rocket [--cicli N]
  rocket vuole --fir e --anno (FIRRTL di FnxTinyProvaConfig).
"""
import argparse
import os
import resource
import subprocess
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, "fnxir"))
sys.path.insert(0, os.path.join(QUI, "banco"))
import a_pezzi  # noqa: E402
import converti  # noqa: E402
import divisore  # noqa: E402
import interprete  # noqa: E402

STRUMENTI = os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti")


def circuito(a):
    if a.circuito == "pico":
        from banco_pico import BancoPico
        subprocess.run(["bash", os.path.join(QUI, "banco", "firmware", "compila.sh"), os.path.join(a.lavoro, "fw")],
                       capture_output=True, text=True, check=True)
        firmware = open(os.path.join(a.lavoro, "fw", "firmware.bin"), "rb").read()
        pico = os.path.join(STRUMENTI, "src-picorv32", "picorv32.v")
        fnx, _r = converti.converti_testo(converti.mlir_da_verilog([pico], "picorv32")[0], "verilog")
        return fnx, lambda: BancoPico(firmware)
    from prova_rocket import BancoReset
    fnx, _r = converti.converti_testo(converti.mlir_da_firrtl(a.fir, a.anno, ignora_sconosciute=True)[0], "firrtl")
    return fnx, lambda: BancoReset(a.reset, 10 ** 9)  # un solo reset all'inizio


def main():
    p = argparse.ArgumentParser()
    p.add_argument("circuito", choices=["pico", "rocket"])
    p.add_argument("--cicli", type=int, default=2000)
    p.add_argument("--fir")
    p.add_argument("--anno")
    p.add_argument("--reset", type=int, default=20)
    p.add_argument("--lavoro", default="/tmp/prova_divisore")
    a = p.parse_args()
    if a.circuito == "rocket" and not a.fir:
        p.error("rocket vuole --fir (e --anno)")
    os.makedirs(a.lavoro, exist_ok=True)
    fnx, nuovo_banco = circuito(a)
    righe = [f"{a.circuito}: {len(fnx.nodi)} operazioni, {len(fnx.regs)} registri, {len(fnx.mems)} memorie; "
             f"{a.cicli} cicli per k"]
    for k in (2, 4, 8):
        d = divisore.dividi(fnx, k)
        ap = a_pezzi.APezzi(fnx, d)
        ref = interprete.Interprete(fnx, "generato")
        banco = nuovo_banco()
        giri, scambi, bit = set(), set(), set()
        t0 = time.time()
        for c in range(a.cicli):
            ing = banco.ingressi(c)
            ap.imposta(ing)
            ref.imposta(ing)
            o_ref = ref.valuta()
            if ap.valuta() != o_ref:
                raise SystemExit(f"k={k} ciclo {c}: uscite diverse")
            banco.osserva(c, o_ref)
            ap.fronte()
            ref.fronte()
            if ap.R != ref.R or ap.M != ref.M:
                raise SystemExit(f"k={k} ciclo {c}: stato diverso")
            giri.add(ap.giri)
            scambi.add(ap.valori_scambiati)
            bit.add(ap.bit_scambiati)
        t_prova = time.time() - t0
        righe.append(
            f"k={k}: {a.cicli} cicli uguali all'interprete (stato completo); km1 {d.km1}; squilibrio "
            f"{d.squilibrio:.3f} (pesi {d.peso_pezzi}); giri per ciclo {sorted(giri)} (statici {ap.giri_statici}); "
            f"valori scambiati per ciclo {sorted(scambi)}; bit scambiati per ciclo {sorted(bit)}; bit di memoria per "
            f"pezzo {d.bit_memoria_pezzi}; KaHyPar {d.secondi:.2f} s; prova {t_prova:.0f} s")
        print(righe[-1], flush=True)
    righe.append(f"memoria massima del processo: {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1e6:.2f} GB "
                 f"(MISURATO)")
    print(righe[-1])
    open(os.path.join(a.lavoro, f"risultato_{a.circuito}.txt"), "w").write("\n".join(righe) + "\n")


if __name__ == "__main__":
    main()
