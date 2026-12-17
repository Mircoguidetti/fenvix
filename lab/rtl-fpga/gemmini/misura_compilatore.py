"""L6: numeri del compilatore (compila_fpga da fuori, con due_rocket.misura come per Rocket) per Rocket + Gemmini
piccolo, Rocket + Gemmini di serie e la base Rocket grande con lo stesso bus a 128 bit.
Per ognuno: operazioni, registri e memorie in tutto e dentro Gemmini (mappa delle istanze), e a ogni k provato
VCPL, istruzioni, core × cicli per ciclo simulato (k × VCPL, costo di una copia) e copie per FPGA con 266 core.
Uso: venv/bin/python -I misura_compilatore.py CARTELLA_FNX USCITA.json [NOME:K1,K2,... ...]"""
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "idee-fable"))
import due_rocket  # noqa: E402
import knockout as KO  # noqa: E402

C = 266          # core per FPGA (STIMATO, come nei test di idee-fable)
_G = {}


def conta(f, m):
    dentro = lambda ist: "/gemmini" in ("/" + ist)
    nodi = sum(1 for v in f.nodi if dentro(m["nodi"][str(v)]))
    regs = sum(1 for r in f.regs.values() if dentro(m["registri"][r["nome"]]))
    mems = sum(1 for x in f.mems.values() if dentro(m["memorie"][x["nome"]]))
    return {"operazioni": len(f.nodi), "registri": len(f.regs), "memorie": len(f.mems),
            "operazioni_gemmini": nodi, "registri_gemmini": regs, "memorie_gemmini": mems}


def _uno(arg):
    cart, nome, k = arg
    if nome not in _G:
        _G[nome] = KO.fnx.leggi_testo(open(os.path.join(cart, nome + ".fnx")).read())
    return nome, k, due_rocket.misura(_G[nome], k)


def main():
    cart, out = sys.argv[1:3]
    piano = {}
    for a in sys.argv[3:]:
        nome, ks = a.split(":")
        piano[nome] = [int(x) for x in ks.split(",")]
    r = {"C": C, "conti": {}, "k": {n: {} for n in piano}}
    for nome in piano:
        f = KO.fnx.leggi_testo(open(os.path.join(cart, nome + ".fnx")).read())
        m = json.load(open(os.path.join(cart, nome + ".ist.json")))
        r["conti"][nome] = conta(f, m)
        print(nome, r["conti"][nome], flush=True)
    lavori = [(cart, n, k) for n, ks in piano.items() for k in ks]
    with ProcessPoolExecutor(2) as ex:
        for nome, k, x in ex.map(_uno, lavori):
            if x["sta"]:
                x["core_per_ciclo"] = k * x["vcpl"]
                x["copie_C"] = C // k
                x["velocita_C"] = (C // k) / x["vcpl"]
            r["k"][nome][str(k)] = x
            print(nome, k, json.dumps(x), flush=True)
            json.dump(r, open(out, "w"), indent=1, sort_keys=True)
    for nome in piano:
        ok = {k: x for k, x in r["k"][nome].items() if x["sta"]}
        if ok:
            r.setdefault("migliore", {})[nome] = {
                "k_minimo": min(ok, key=int),
                "costo_minimo_k": min(ok, key=lambda k: ok[k]["core_per_ciclo"]),
                "velocita_C_migliore_k": max(ok, key=lambda k: ok[k]["velocita_C"])}
    json.dump(r, open(out, "w"), indent=1, sort_keys=True)
    print(json.dumps(r.get("migliore"), indent=1))


if __name__ == "__main__":
    main()
