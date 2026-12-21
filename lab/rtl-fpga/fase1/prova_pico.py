"""Prova PicoRV32: Verilog -> FNX-IR -> interprete, confrontato ciclo per ciclo con Verilator (stesso banco).

Uso: python3 -I prova_pico.py [--cicli N] [--modo generato|tabella] [--lavoro CARTELLA]
Scrive in CARTELLA: pico.fnx, pico.mlir, hash.txt (hash dello stato per ciclo), risultato.txt.
"""
import argparse
import os
import subprocess
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "fnxir"))
sys.path.insert(0, os.path.join(QUI, "banco"))
import converti  # noqa: E402
import interprete  # noqa: E402
import verilator as V  # noqa: E402
from banco_pico import BancoPico  # noqa: E402
from confronto import confronta  # noqa: E402

STRUMENTI = os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti")
PICO = os.path.join(STRUMENTI, "src-picorv32", "picorv32.v")


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--cicli", type=int, default=1000000)  # si ferma prima, quando il firmware finisce (circa 621.000)
    p.add_argument("--modo", default="generato")
    p.add_argument("--lavoro", default="/tmp/prova_pico")
    a = p.parse_args()
    os.makedirs(a.lavoro, exist_ok=True)
    subprocess.run(["bash", os.path.join(QUI, "banco", "firmware", "compila.sh"), os.path.join(a.lavoro, "fw")],
                   capture_output=True, text=True, check=True)
    firmware = open(os.path.join(a.lavoro, "fw", "firmware.bin"), "rb").read()

    t0 = time.time()
    testo, info = converti.mlir_da_verilog([PICO], "picorv32")
    open(os.path.join(a.lavoro, "pico.mlir"), "w").write(testo)
    fnx, rapporto = converti.converti_testo(testo, "verilog")
    open(os.path.join(a.lavoro, "pico.fnx"), "w").write(fnx.testo())
    t_conv = time.time() - t0

    ingressi = [(n, w) for _i, n, w in fnx.ingressi]
    uscite = [(n, fnx.larghezza(v)) for n, v in fnx.uscite]
    t0 = time.time()
    so0 = V.compila([PICO], "picorv32", os.path.join(a.lavoro, "vl0"), ingressi, uscite, fnx.clock, x_assign="0")
    so1 = V.compila([PICO], "picorv32", os.path.join(a.lavoro, "vl1"), ingressi, uscite, fnx.clock, x_assign="1",
                    x_initial="unique")
    t_vl = time.time() - t0
    vl0 = V.ModelloVerilator(so0, "picorv32", ingressi, uscite, fnx.clock)
    vl1 = V.ModelloVerilator(so1, "picorv32", ingressi, uscite, fnx.clock, rand_reset=1)
    it = interprete.Interprete(fnx, a.modo)
    banco = BancoPico(firmware)
    t0 = time.time()
    with open(os.path.join(a.lavoro, "hash.txt"), "w") as reg:
        r = confronta(it, vl0, vl1, fnx, "picorv32", banco, a.cicli, "verilog", registro=reg)
    t_sim = time.time() - t0
    righe = [
        f"PicoRV32 (commit ef203c2), firmware {len(firmware)} byte, modo interprete {a.modo}",
        f"FNX-IR: {len(fnx.nodi)} operazioni, {len(fnx.regs)} registri, {len(fnx.mems)} memorie (MISURATO)",
        f"pulizia S2: {info}; scartate: {rapporto['scartate']}; avvisi: {rapporto['avvisi']}",
        f"cicli confrontati: {r['cicli']} (stato e uscite uguali a ogni ciclo sui bit stretti, P1), hash finale "
        f"{r['hash_finale']}",
        f"registri confrontati: {r['registri_confrontati']}, memorie: {r['memorie_confrontate']} (copertura 100%)",
        f"solo in Verilator (non contano, H5): {len(r['solo_verilator'])}",
        f"bit-ciclo confrontati in modo stretto: {r['bit_ciclo_stretti']}, dipendenti da X (liberi, P1): "
        f"{r['bit_ciclo_x']}",
        f"uscita del firmware: {banco.testo!r}, valore di fine: {banco.fine}, accessi alla memoria: {banco.accessi}",
        f"tempi (MISURATO, questa macchina): conversione {t_conv:.1f} s, Verilator {t_vl:.1f} s, "
        f"confronto {t_sim:.1f} s ({r['cicli'] / t_sim:.0f} cicli/s per i tre simulatori insieme)",
    ]
    # nomi mai confrontati in modo stretto (sempre X in Verilator): devono essere quelli dichiarati qui, con il motivo
    # (rapporto 16). pcpi_insn <= WITH_PCPI ? ... : 'bx (WITH_PCPI=0); trace_data <= 'bx (ENABLE_TRACE=0).
    # N5 giro 10: il convertitore dà 0 ai registri semplici senza valore iniziale, e circt-verilog non toglie più i
    # registri trace_data e current_pc (current_pc = 'bx alla riga 1974 di picorv32.v): sono sempre X in Verilator
    # (MISURATO con questo programma). Dal giro 11 pcpi_insn ed eoi non hanno lo 0 (porte dichiarate prima di un
    # `ifdef` nell'intestazione del modulo) e circt-verilog li sostituisce con 0, come prima del giro 10.
    permessi = {"uscita pcpi_insn", "uscita trace_data", "trace_data", "current_pc"}
    righe.append(f"mai confrontati in modo stretto (sempre X in Verilator): {sorted(r['mai_stretti'])}; dichiarati: "
                 f"{sorted(permessi)}")
    if set(r["mai_stretti"]) - permessi:
        righe.append(f"ERRORE: nomi mai confrontati non dichiarati: {sorted(set(r['mai_stretti']) - permessi)}")
    if banco.fine is None:
        righe.append("ATTENZIONE: il firmware non è arrivato alla fine nei cicli dati")
    testo_r = "\n".join(righe) + "\n"
    open(os.path.join(a.lavoro, "risultato.txt"), "w").write(testo_r)
    print(testo_r)
    if set(r["mai_stretti"]) - permessi or banco.fine is None:
        sys.exit(1)


if __name__ == "__main__":
    main()
