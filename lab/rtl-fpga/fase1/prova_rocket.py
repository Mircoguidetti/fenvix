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


def controllo_atteso(n=48):
    """S8h: lo stesso calcolo di rocket/prova/main.c, in Python (aritmetica a 32 bit)."""
    m = 0xFFFFFFFF
    x, a = 12345, []
    for _ in range(n):
        x = (x * 1103515245 + 12345) & m
        a.append(x >> 7)
    a.sort()
    s = 0
    for i, v in enumerate(a):
        s = (s * 31 + (v ^ (v // (i + 1))) + v % 97) & m
    cont = 7
    for v in a:
        cont = (cont + (v & 0xFF)) & m
    return s ^ cont


def controllo_fpu():
    """L4 (idee-fable/LAVORO-COMUNE.md): il tratto -DFPU di rocket/prova/main.c in Python. Un arrotondamento IEEE 754
    al più vicino per operazione (-ffp-contract=off); float = double arrotondato a 32 bit dopo ogni operazione, esatto
    per + - * / e radice (53 >= 2 * 24 + 2)."""
    import math
    import struct

    def f32(v):
        return struct.unpack("<f", struct.pack("<f", v))[0]
    va, vb, vc = 1.1, 2.3, 0.7               # uguali a rocket/prova/main.c (-DFPU): cambiarli insieme
    fa, fb, fc = f32(1.7), f32(0.9), f32(3.1)
    x, y = va, fa
    for i in range(24):
        x = x * vb + vc
        x = x / (vb + float(i))
        x = math.sqrt(x + va) - vc
        y = f32(f32(y * fb) + fc)
        y = f32(y / f32(fb + f32(float(i))))
        y = f32(f32(math.sqrt(f32(y + fa))) - fc)
    ud = struct.unpack("<Q", struct.pack("<d", x))[0]
    uf = struct.unpack("<I", struct.pack("<f", y))[0]
    return (ud & 0xFFFFFFFF) ^ (ud >> 32) ^ uf


MEMORIA_MMIO = "mmio_mem/srams/mem"  # SimAXIMem sulla porta MMIO (0x60000000, 4 KB, parole da 64 bit)


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--fir", required=True)
    p.add_argument("--anno", required=True)
    p.add_argument("--top", default="FnxRocketTop")
    p.add_argument("--cicli", type=int, default=20000)
    p.add_argument("--reset", type=int, default=20)
    p.add_argument("--modo", default="generato")
    p.add_argument("--lavoro", default="/tmp/prova_rocket")
    p.add_argument("--controllo", action="store_true",
                   help="S8h: la ROM ha il programma di prova; alla fine controlla il valore scritto in MMIO")
    p.add_argument("--fpu", action="store_true",
                   help="L4: la ROM ha anche il tratto in virgola mobile (compila.sh 64fpu): controllo con controllo_fpu")
    p.add_argument("--mai-stretti-permessi",
                   help="file con i nomi che possono restare sempre X in Verilator (uno per riga, # commento); un "
                        "nome mai confrontato in modo stretto che non c'è ferma la prova (come prova_pico)")
    a = p.parse_args()
    if a.fpu and not a.controllo:
        p.error("--fpu serve solo con --controllo")
    if a.controllo and not a.mai_stretti_permessi:
        p.error("--controllo vuole anche --mai-stretti-permessi (prova di fine fase: tutti i controlli)")
    permessi = None
    if a.mai_stretti_permessi:
        with open(a.mai_stretti_permessi) as f:
            permessi = {x.split("#", 1)[0].strip() for x in f} - {""}
    os.makedirs(a.lavoro, exist_ok=True)

    t0 = time.time()
    print("PASSO: firtool e conversione", flush=True)  # S8k: se un tetto ferma la prova, si sa a che passo era
    sv = os.path.join(a.lavoro, "rocket.sv")
    converti._esegui(converti.comando_firtool(a.fir, a.anno, True, "-o", sv))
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
    print(f"PASSO: compilazione Verilator (conversione {t_conv:.1f} s)", flush=True)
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
    print(f"PASSO: confronto (Verilator {t_vl:.1f} s)", flush=True)
    with open(os.path.join(a.lavoro, "hash.txt"), "w") as reg:
        r = confronta(it, vl0, vl1, fnx, a.top, banco, a.cicli, "firrtl", registro=reg, nomi=nomi)
    t_sim = time.time() - t0
    esito_prog = None
    if a.controllo:
        parole = it.stato()[MEMORIA_MMIO]
        fine, valore = parole[0] & 0xFFFFFFFF, parole[0] >> 32
        atteso = controllo_atteso() ^ (controllo_fpu() if a.fpu else 0)
        esito_prog = (f"programma di prova: segno di fine {fine:#x} (atteso 0xc0ffee01), valore di controllo "
                      f"{valore:#x} (atteso da Python {atteso:#x}), mcycle {parole[2] & 0xFFFFFFFF}, "
                      f"minstret {parole[2] >> 32} (ultimo giro, dopo il secondo reset)")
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
        f"mai confrontati in modo stretto (sempre X in Verilator): {len(r['mai_stretti'])} (elenco intero in "
        f"mai_stretti.txt): {sorted(r['mai_stretti'])[:40]}",
        f"tempi (MISURATO, questa macchina): conversione {t_conv:.1f} s, Verilator {t_vl:.1f} s, "
        f"confronto {t_sim:.1f} s ({r['cicli'] / t_sim:.2f} cicli/s per i tre simulatori insieme)",
    ]
    if esito_prog:
        righe.append(esito_prog)
    with open(os.path.join(a.lavoro, "mai_stretti.txt"), "w") as f:
        f.write("".join(n + "\n" for n in sorted(r["mai_stretti"])))
    non_dichiarati = sorted(set(r["mai_stretti"]) - permessi) if permessi is not None else []
    if permessi is None:
        righe.append("nomi mai confrontati in modo stretto: nessun elenco dato, non controllati")
    else:
        righe.append(f"nomi mai confrontati in modo stretto: {len(r['mai_stretti'])}, dichiarati in "
                     f"{a.mai_stretti_permessi}: {len(permessi)}, non dichiarati: {len(non_dichiarati)} "
                     f"{non_dichiarati[:40]}")
    testo_r = "\n".join(righe) + "\n"
    open(os.path.join(a.lavoro, "risultato.txt"), "w").write(testo_r)
    print(testo_r)
    if non_dichiarati:
        print(f"ERRORE: nomi mai confrontati in modo stretto non dichiarati: {len(non_dichiarati)}")
        sys.exit(1)
    if a.controllo and not (fine == 0xC0FFEE01 and valore == atteso):
        sys.exit(1)


if __name__ == "__main__":
    main()
