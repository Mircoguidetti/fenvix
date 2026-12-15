"""Test del divisore v0 (S7, D5 in docs/rtl-fpga/fase1/gstack/19-plan-eng-review-divisore.md).

Per ogni caso di test_memorie (FIRRTL e Verilog, quelli che il convertitore accetta) e k = 2, 4, 8: esecuzione a pezzi
contro l'interprete intero, ingressi casuali, stesse uscite e stesso stato completo (registri anche interni e memorie)
a ogni ciclo; giri misurati uguali ai giri statici. Casi rossi: un valore tolto dalla coda dei giri, o da quella del fronte, deve fermare l'esecuzione.
Uso (KaHyPar è nel venv): /home/claude/strumenti/venv/bin/python -I test/test_divisore.py [--cicli N]
"""
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "fnxir"))
sys.path.insert(0, QUI)
import a_pezzi  # noqa: E402
import converti  # noqa: E402
import divisore  # noqa: E402
import interprete  # noqa: E402
import test_memorie as TM  # noqa: E402


def confronta(fnx, k, cicli, seme=7):
    d = divisore.dividi(fnx, k)
    ap = a_pezzi.APezzi(fnx, d)
    ref = interprete.Interprete(fnx, "tabella")
    banco = TM.BancoGenerico([(n, w) for _i, n, w in fnx.ingressi], seme)
    for c in range(cicli):
        ing = banco.ingressi(c)
        ap.imposta(ing)
        ref.imposta(ing)
        if ap.valuta() != ref.valuta():
            raise RuntimeError(f"k={k} ciclo {c}: uscite diverse")
        if ap.giri != ap.giri_statici:
            raise RuntimeError(f"k={k} ciclo {c}: giri {ap.giri}, statici {ap.giri_statici}")
        ap.fronte()
        ref.fronte()
        if ap.R != ref.R or ap.M != ref.M:
            raise RuntimeError(f"k={k} ciclo {c}: stato diverso")
    return d, ap


def caso_rosso(fnx):
    """Un valore che attraversa i pezzi tolto dalla coda: l'esecuzione deve fermarsi (D4)."""
    d = divisore.dividi(fnx, 2)
    ap = a_pezzi.APezzi(fnx, d)
    if not ap.serve_valuta:
        return None
    x = next(iter(v for v in ap.serve_valuta if v in fnx.nodi))
    del ap.serve_valuta[x]
    try:
        ap.valuta()
        ap.fronte()
    except a_pezzi.ErroreAPezzi as e:
        return str(e)
    raise RuntimeError("valore tolto dalla coda, ma l'esecuzione non si è fermata")


def caso_rosso_fronte(fnx):
    """Un next o una scrittura che arriva al pezzo padrone solo con l'ultimo scambio, tolto dalla coda del fronte:
    il fronte deve fermarsi (review 20)."""
    d = divisore.dividi(fnx, 2)
    ap = a_pezzi.APezzi(fnx, d)
    x = next((v for v, ps in ap.serve_fronte.items() if not (ap.serve_valuta.get(v, set()) & ps)), None)
    if x is None:
        return None
    del ap.serve_fronte[x]
    ap.valuta()
    try:
        ap.fronte()
    except a_pezzi.ErroreAPezzi as e:
        return str(e)
    raise RuntimeError("valore del fronte tolto dalla coda, ma il fronte non si è fermato")


def main():
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument("--cicli", type=int, default=500)
    p.add_argument("--lavoro", default="/tmp/test_divisore")
    a = p.parse_args()
    os.makedirs(a.lavoro, exist_ok=True)
    casi = []
    for nome, (testo, anno) in TM.FIRRTL.items():
        f = os.path.join(a.lavoro, nome + ".fir")
        open(f, "w").write(testo)
        f_anno = None
        if anno:
            import json
            f_anno = os.path.join(a.lavoro, nome + ".anno.json")
            json.dump(anno, open(f_anno, "w"))
        casi.append((nome, converti.mlir_da_firrtl(f, f_anno)[0], "firrtl"))
    for nome, testo in TM.VERILOG.items():
        f = os.path.join(a.lavoro, nome + ".v")
        open(f, "w").write(testo)
        casi.append((nome, converti.mlir_da_verilog([f], nome)[0], "verilog"))
    righe, rosso_fatto, rosso_fronte_fatto = [], False, False
    for nome, mlir, strada in casi:
        fnx, _r = converti.converti_testo(mlir, strada)
        for k in (2, 4, 8):
            d, ap = confronta(fnx, k, a.cicli)
            righe.append(f"{nome:16s} k={k}: {a.cicli} cicli uguali, km1 {d.km1}, squilibrio {d.squilibrio:.3f}, "
                         f"giri {ap.giri}, valori scambiati per ciclo {ap.valori_scambiati}")
            print(righe[-1], flush=True)
        if not rosso_fatto:
            msg = caso_rosso(fnx)
            if msg:
                righe.append(f"caso rosso su {nome}: fermato ({msg})")
                print(righe[-1])
                rosso_fatto = True
        if not rosso_fronte_fatto:
            msg = caso_rosso_fronte(fnx)
            if msg:
                righe.append(f"caso rosso del fronte su {nome}: fermato ({msg})")
                print(righe[-1])
                rosso_fronte_fatto = True
    if not rosso_fatto or not rosso_fronte_fatto:
        raise RuntimeError("nessun caso con valori che attraversano i pezzi per i casi rossi")
    righe.append(f"{len(casi)} casi x 3 valori di k: tutti uguali all'interprete")
    print(righe[-1])
    open(os.path.join(a.lavoro, "risultato.txt"), "w").write("\n".join(righe) + "\n")


if __name__ == "__main__":
    main()
