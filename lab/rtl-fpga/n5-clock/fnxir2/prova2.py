"""Prova di un chip a più clock contro Verilator nei 3 modi di D8 (T4, T6).

  modo "v2": Interprete2 sulla v2            contro Verilator copia 0 (stretto)
  modo "v0": interprete v0 sul .fnx abbassato contro Verilator copia 0 (stretto)
Uso:
  python3 -I prova2.py --top due file.v [...] --clock clka=2 --clock clkb=6@1 [--reset rst] [--semi 1,2,3]
                       [--tick 2000] [--cartella DIR]
"""
import argparse
import os
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, "..", "..", "fase1", "fnxir"))
import converti2 as C2  # noqa: E402
import abbassa as AB  # noqa: E402
import banco2 as B2  # noqa: E402
import interprete2 as I2  # noqa: E402
import interprete as I0  # noqa: E402
import converti as C  # noqa: E402


def prepara(file_v, top, clock_testi, cartella, definizioni=()):
    clock = C2.leggi_clock(clock_testi)
    testo, _info = C.mlir_da_verilog(file_v, top, definizioni)
    forme = C2._forme_negedge(file_v, top, definizioni)
    f2, rapporto = C2.converti2_testo(testo, "verilog", clock, forme)
    g, info = AB.abbassa(f2)
    ingressi = [(n, w) for _i, n, w in f2.ingressi]
    uscite = [(n, f2.larghezza(v)) for n, v in f2.uscite]
    # i clock non usati da nessun registro sono tolti da Fnx2 ma il modulo li ha: li mette a 0 il banco
    clock_banco = dict(f2.clocks)
    for n, pf in clock.items():
        clock_banco.setdefault(n, pf)
    so0 = B2.compila2(file_v, top, os.path.join(cartella, "vl0"), ingressi, uscite, clock_banco, definizioni)
    so1 = B2.compila2(file_v, top, os.path.join(cartella, "vl1"), ingressi, uscite, clock_banco, definizioni,
                      x_assign="1", x_initial="unique")
    return {"f2": f2, "g": g, "info": info, "ingressi": ingressi, "uscite": uscite, "clock_banco": clock_banco,
            "so0": so0, "so1": so1, "top": top, "rapporto": rapporto}


def prepara_firrtl(file_fir, top, clock_testi, cartella, cella=None):
    """Strada FIRRTL: MLIR da firtool per il convertitore, Verilog da firtool (stesse opzioni) per Verilator; la
    cella delle porte di clock (D12) va a Verilator così com'è."""
    clock = C2.leggi_clock(clock_testi)
    testo, _info = C.mlir_da_firrtl(file_fir)
    f2, rapporto = C2.converti2_testo(testo, "firrtl", clock, None, cella)
    g, info = AB.abbassa(f2)
    os.makedirs(cartella, exist_ok=True)
    sv = os.path.join(cartella, top + ".sv")
    C._esegui(C.comando_firtool(file_fir, None, False, "-o", sv))
    file_v = [sv] + ([cella] if cella else [])
    ingressi = [(n, w) for _i, n, w in f2.ingressi]
    uscite = [(n, f2.larghezza(v)) for n, v in f2.uscite]
    clock_banco = dict(f2.clocks)
    for n, pf in clock.items():
        clock_banco.setdefault(n, pf)
    so0 = B2.compila2(file_v, top, os.path.join(cartella, "vl0"), ingressi, uscite, clock_banco)
    so1 = B2.compila2(file_v, top, os.path.join(cartella, "vl1"), ingressi, uscite, clock_banco,
                      x_assign="1", x_initial="unique")
    return {"f2": f2, "g": g, "info": info, "ingressi": ingressi, "uscite": uscite, "clock_banco": clock_banco,
            "so0": so0, "so1": so1, "top": top, "rapporto": rapporto, "strada": "firrtl", "file_v": file_v}


def nuovo_interprete(p, modo):
    if modo == "v2":
        return I2.Interprete2(p["f2"])
    return B2.InterpreteV0Abbassato(I0.Interprete(p["g"], "tabella"), p["info"]["attivi"],
                                    p["info"]["periodo_comune"])


def prepara_senza_pfrw(p, file_v, cartella, definizioni=()):
    p["so_senza"] = B2.compila_senza_pfrw(file_v, p["top"], os.path.join(cartella, "vl_senza"), p["ingressi"],
                                          p["uscite"], p["clock_banco"], definizioni)


def corsa_senza_pfrw(p, modo, seme, n_tick, reset=(), p_reset=0.05, iniziali=None):
    vl = B2.ModelloVerilator2(p["so_senza"], p["top"], p["ingressi"], p["uscite"], p["clock_banco"], 0)
    banco = B2.BancoCasuale(p["ingressi"], seme, reset, p_reset, iniziali)
    try:
        return B2.confronta_uscite(nuovo_interprete(p, modo), vl, p["f2"], banco, n_tick)
    finally:
        vl.chiudi()


def corsa(p, modo, seme, n_tick, reset=(), p_reset=0.05, interp=None, iniziali=None, maschera_p1=False):
    """Una corsa; ritorna il dizionario dei risultati o solleva Differenza."""
    if interp is None:
        interp = nuovo_interprete(p, modo)
    vl0 = B2.ModelloVerilator2(p["so0"], p["top"], p["ingressi"], p["uscite"], p["clock_banco"], 0)
    vl1 = B2.ModelloVerilator2(p["so1"], p["top"], p["ingressi"], p["uscite"], p["clock_banco"], 1)
    banco = B2.BancoCasuale(p["ingressi"], seme, reset, p_reset, iniziali)
    try:
        return B2.confronta2(interp, vl0, vl1, p["f2"], p["top"], banco, n_tick, p.get("strada", "verilog"),
                             maschera_p1=maschera_p1)
    finally:
        vl0.chiudi()
        vl1.chiudi()


def main(argv):
    a = argparse.ArgumentParser()
    a.add_argument("file", nargs="+")
    a.add_argument("--top", required=True)
    a.add_argument("--clock", action="append", required=True)
    a.add_argument("--reset", action="append", default=[])
    a.add_argument("--semi", default="1,2,3")
    a.add_argument("--tick", type=int, default=2000)
    a.add_argument("--cartella")
    a.add_argument("--maschera-p1", action="store_true",
                   help="piano B di D9: bit che dipendono da X liberi sui registri senza reset asincrono e non in discesa")
    x = a.parse_args(argv)
    cartella = x.cartella or tempfile.mkdtemp(prefix="n5prova_")
    p = prepara([os.path.abspath(f) for f in x.file], x.top, x.clock, cartella)
    print(f"{x.top}: clock {p['f2'].clocks}, periodo comune {p['info']['periodo_comune']}, "
          f"{p['info']['tick_attivi']} tick attivi, contatore {p['info']['contatore_bit']} bit")
    fermate = 0
    for seme in [int(s) for s in x.semi.split(",")]:
        for modo in ("v2", "v0"):
            try:
                r = corsa(p, modo, seme, x.tick, x.reset, maschera_p1=x.maschera_p1)
                print(f"  seme {seme} modo {modo}: 0 differenze in {r['tick_attivi']} tick attivi (fino al tick "
                      f"base {r['ultimo_tick_base']}), {r['registri_confrontati']} registri, "
                      f"{r['memorie_confrontate']} memorie, hash {r['hash_finale']}, stati diversi "
                      f"{r['stati_diversi']}" + (f", maschera P1 su {len(r['maschera_p1'])} nomi, bit-tick liberi "
                                                 f"{r['bit_tick_liberi_p1']}" if x.maschera_p1 else
                                                 f"; copia 1 diversa: {r['copia1_diversa']}"))
            except B2.Differenza as e:
                fermate += 1
                print(f"  seme {seme} modo {modo}: DIFFERENZA: {e}")
    return 1 if fermate else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
