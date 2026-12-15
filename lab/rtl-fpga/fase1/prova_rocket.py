"""Prova Rocket (S8): FIRRTL di rocket-chip -> FNX-IR -> interprete, confrontato ciclo per ciclo con Verilator.

Il FIRRTL e le annotazioni vengono dall'elaborazione di `FnxRocketTop` (rocket/FnxRocket.scala) con rocket-chip
052ab7b. Verilator legge il Verilog dello stesso firtool, con le stesse opzioni del convertitore (S8d:
--disable-annotation-unknown, disallowPackedArrays) e con SYNTHESIS definita: così toglie printf, assert e
inizializzazioni casuali, che il convertitore scarta anche lui (sv.*); i valori iniziali li dà --x-initial (P1).

Il modulo ha un solo ingresso, `reset` (memoria e periferiche sono dentro il modulo): il banco lo tiene alto nei primi
`--reset` cicli, poi basso, e lo rialza per `--reset` cicli a metà prova (prova del reset asincrono S8c-bis a metà).

Uso: python3 -I prova_rocket.py --fir F.fir --anno F.anno.json [--cicli N] [--modo generato|tabella] [--lavoro DIR]
Scrive in DIR: rocket.sv, rocket.fnx, hash.txt (hash dello stato per ciclo), risultato.txt.
"""
import argparse
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "fnxir"))
sys.path.insert(0, os.path.join(QUI, "banco"))
import converti  # noqa: E402
import interprete  # noqa: E402
import verilator as V  # noqa: E402
from confronto import confronta  # noqa: E402
import nomi_firtool  # noqa: E402


class BancoReset:
    """Solo l'ingresso reset: alto nei cicli [0, n) e [meta, meta + n), basso negli altri."""

    def __init__(self, n, meta):
        self.n, self.meta = n, meta
        self.finito = False

    def ingressi(self, k):
        return {"reset": 1 if k < self.n or self.meta <= k < self.meta + self.n else 0}

    def osserva(self, k, o):
        pass

    def usate(self, k, o):
        return {}  # il banco non legge le uscite


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--fir", required=True)
    p.add_argument("--anno", required=True)
    p.add_argument("--top", default="FnxRocketTop")
    p.add_argument("--cicli", type=int, default=20000)
    p.add_argument("--reset", type=int, default=20)
    p.add_argument("--modo", default="generato")
    p.add_argument("--lavoro", default="/tmp/prova_rocket")
    a = p.parse_args()
    os.makedirs(a.lavoro, exist_ok=True)

    t0 = time.time()
    sv = os.path.join(a.lavoro, "rocket.sv")
    converti._esegui([converti._strumento("firtool"), a.fir, *converti.opzioni_annotazioni(a.anno, True),
                      "--lowering-options=disallowPackedArrays", "-o", sv])
    testo, info = converti.mlir_da_firrtl(a.fir, a.anno, ignora_sconosciute=True)
    fnx, rapporto = converti.converti_testo(testo, "firrtl")
    nomi = nomi_firtool.leggi(a.fir, a.anno, ignora_sconosciute=True)  # S8g
    open(os.path.join(a.lavoro, "rocket.fnx"), "w").write(fnx.testo())
    t_conv = time.time() - t0
    if [n for _i, n, _w in fnx.ingressi] != ["reset"]:
        raise SystemExit(f"ingressi attesi: solo reset; trovati {[n for _i, n, _w in fnx.ingressi]}")

    ingressi = [(n, w) for _i, n, w in fnx.ingressi]
    uscite = [(n, fnx.larghezza(v)) for n, v in fnx.uscite]
    t0 = time.time()
    so0 = V.compila([sv], a.top, os.path.join(a.lavoro, "vl0"), ingressi, uscite, fnx.clock,
                    definizioni=("SYNTHESIS",), x_assign="0")
    so1 = V.compila([sv], a.top, os.path.join(a.lavoro, "vl1"), ingressi, uscite, fnx.clock,
                    definizioni=("SYNTHESIS",), x_assign="1", x_initial="unique")
    t_vl = time.time() - t0
    vl0 = V.ModelloVerilator(so0, a.top, ingressi, uscite, fnx.clock)
    vl1 = V.ModelloVerilator(so1, a.top, ingressi, uscite, fnx.clock, rand_reset=1)
    it = interprete.Interprete(fnx, a.modo)
    banco = BancoReset(a.reset, a.cicli // 2)
    t0 = time.time()
    with open(os.path.join(a.lavoro, "hash.txt"), "w") as reg:
        r = confronta(it, vl0, vl1, fnx, a.top, banco, a.cicli, "firrtl", registro=reg, nomi=nomi)
    t_sim = time.time() - t0
    righe = [
        f"Rocket {a.top} da {a.fir}, modo interprete {a.modo}",
        f"FNX-IR: {len(fnx.nodi)} operazioni, {len(fnx.regs)} registri, {len(fnx.mems)} memorie (MISURATO)",
        f"scartate: {rapporto['scartate']}; avvisi: {rapporto['avvisi']}; {info}",
        f"cicli confrontati: {r['cicli']} (stato e uscite uguali a ogni ciclo sui bit stretti, P1), hash finale "
        f"{r['hash_finale']}",
        f"registri confrontati: {r['registri_confrontati']}, memorie: {r['memorie_confrontate']}",
        f"solo in Verilator (non contano, H5): {len(r['solo_verilator'])}",
        f"bit-ciclo confrontati in modo stretto: {r['bit_ciclo_stretti']}, dipendenti da X (liberi, P1): "
        f"{r['bit_ciclo_x']}",
        f"mai confrontati in modo stretto (sempre X in Verilator): {len(r['mai_stretti'])}: "
        f"{sorted(r['mai_stretti'])[:40]}",
        f"tempi (MISURATO, questa macchina): conversione {t_conv:.1f} s, Verilator {t_vl:.1f} s, "
        f"confronto {t_sim:.1f} s ({r['cicli'] / t_sim:.0f} cicli/s per i tre simulatori insieme)",
    ]
    testo_r = "\n".join(righe) + "\n"
    open(os.path.join(a.lavoro, "risultato.txt"), "w").write(testo_r)
    print(testo_r)


if __name__ == "__main__":
    main()
