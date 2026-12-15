"""Test del banco di confronto (S9): il confronto deve accorgersi di ogni differenza. Prova "rossa": si guasta di
proposito l'interprete o il modello FNX-IR e si controlla che confronta() sollevi Differenza (o che la copertura dei
nomi H5 fallisca). Casi: V_DIR (memorie Verilog) e F_RW2 (memoria firtool con registri interni).
Uso: python3 -I test/test_banco.py
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, "..", "fnxir"))
sys.path.insert(0, os.path.join(QUI, "..", "banco"))
import converti  # noqa: E402
import fnx as fnx_mod  # noqa: E402
import interprete  # noqa: E402
import test_memorie as TM  # noqa: E402
import verilator as V  # noqa: E402
from confronto import Differenza, confronta  # noqa: E402


class Guasto:
    """Interprete che dopo il ciclo `da` riporta un valore sbagliato (uscita, registro o parola di memoria)."""

    def __init__(self, interp, tipo, nome, da=5):
        self.i, self.tipo, self.nome, self.da, self.k = interp, tipo, nome, da, 0

    def imposta(self, ingressi):
        self.i.imposta(ingressi)

    def valuta(self):
        o = dict(self.i.valuta())
        if self.tipo == "uscita" and self.k >= self.da:
            o[self.nome] ^= 1
        return o

    def fronte(self):
        self.i.fronte()
        self.k += 1

    def stato(self):
        s = self.i.stato()
        if self.k >= self.da:
            if self.tipo == "registro":
                s[self.nome] ^= 1
            elif self.tipo == "memoria":
                s[self.nome] = list(s[self.nome])
                s[self.nome][3] ^= 1
        return s


def prepara(nome):
    c = os.path.join("/tmp/test_banco", nome)
    os.makedirs(c, exist_ok=True)
    if nome in TM.FIRRTL:
        f_fir = os.path.join(c, nome + ".fir")
        open(f_fir, "w").write(TM.FIRRTL[nome][0])
        f_v = os.path.join(c, nome + ".sv")
        TM.firtool_sv(f_fir, None, f_v)
        mlir, _ = converti.mlir_da_firrtl(f_fir)
        strada = "firrtl"
    else:
        f_v = os.path.join(c, nome + ".v")
        open(f_v, "w").write(TM.VERILOG[nome])
        mlir, _ = converti.mlir_da_verilog([f_v], nome)
        strada = "verilog"
    fnx, _ = converti.converti_testo(mlir, strada)
    ingr = [(n, w) for _i, n, w in fnx.ingressi]
    usc = [(n, fnx.larghezza(v)) for n, v in fnx.uscite]
    so0 = V.compila([f_v], nome, os.path.join(c, "v0"), ingr, usc, fnx.clock, x_assign="0")
    so1 = V.compila([f_v], nome, os.path.join(c, "v1"), ingr, usc, fnx.clock, x_assign="1", x_initial="unique")
    return fnx, strada, ingr, usc, so0, so1


def deve_fallire(etichetta, fnx_interp, fnx_mappa, strada, nome, ingr, usc, so0, so1, guasto=None, cicli=400):
    vl0 = V.ModelloVerilator(so0, nome, ingr, usc, fnx_mappa.clock)
    vl1 = V.ModelloVerilator(so1, nome, ingr, usc, fnx_mappa.clock, rand_reset=1)
    interp = interprete.Interprete(fnx_interp, "tabella")
    if guasto:
        interp = Guasto(interp, *guasto)
    try:
        confronta(interp, vl0, vl1, fnx_mappa, nome, TM.BancoGenerico(ingr, 7), cicli, strada=strada)
        esito = f"FALLITO  {nome} {etichetta}: il guasto NON è stato visto"
    except Differenza as e:
        esito = f"ok       {nome} {etichetta}: {str(e)[:110]}"
    finally:
        vl0.chiudi()
        vl1.chiudi()
    print(esito, flush=True)
    return esito


def main():
    esiti = []
    for nome in ("V_DIR", "F_RW2"):
        fnx, strada, ingr, usc, so0, so1 = prepara(nome)
        args = (strada, nome, ingr, usc, so0, so1)
        testo = fnx.testo()
        u = usc[0][0]
        reg = next(d["nome"] for d in fnx.regs.values() if not d["interno"]) if any(
            not d["interno"] for d in fnx.regs.values()) else None
        mem = next(iter(fnx.mems.values()))["nome"]
        esiti.append(deve_fallire(f"uscita {u} guasta", fnx, fnx, *args, guasto=("uscita", u)))
        if reg:
            esiti.append(deve_fallire(f"registro {reg} guasto", fnx, fnx, *args, guasto=("registro", reg)))
        esiti.append(deve_fallire(f"memoria {mem} guasta", fnx, fnx, *args, guasto=("memoria", mem)))
        # guasto nel modello: la prima scrittura in memoria usa indirizzo + 1
        righe = testo.split("\n")
        j = next(k for k, r in enumerate(righe) if r.startswith("memw "))
        p = righe[j].split()
        uno = max(fnx.larghezze) + 1
        w_ind = fnx.larghezza(int(p[3][1:]))
        righe.insert(j, "")
        decl = [f"%{uno} = const {w_ind} #1", f"%{uno + 1} = add {w_ind} {p[3]} %{uno}"]
        k_out = next(k for k, r in enumerate(righe) if r.startswith(("next ", "memw ")))
        righe[k_out:k_out] = decl
        j = next(k for k, r in enumerate(righe) if r.startswith("memw "))
        righe[j] = f"memw {p[1]} {p[2]} %{uno + 1} {p[4]}"
        guasto = fnx_mod.leggi_testo("\n".join(righe))
        esiti.append(deve_fallire("scrittura in memoria all'indirizzo + 1", guasto, fnx, *args))
        # copertura dei nomi (H5): un registro rinominato non si trova in Verilator
        if reg:
            rin = fnx_mod.leggi_testo(testo.replace(f" {reg} ", f" {reg}_rinominato ", 1))
            esiti.append(deve_fallire("registro rinominato (copertura H5)", rin, rin, *args))
        # forma diversa da Verilator nel modello che usa il banco (revisione 22): profondità di una memoria
        # dimezzata, registro più largo di 4 bit, registro più stretto di 1 bit
        corto = fnx_mod.leggi_testo(testo)
        d_mem = next(iter(corto.mems.values()))
        d_mem["profondita"] //= 2
        esiti.append(deve_fallire(f"memoria {mem} con profondità dimezzata nel modello", fnx, corto, *args))
        if reg:
            for delta, cosa in ((4, "più largo di 4 bit"), (-1, "più stretto di 1 bit")):
                forma = fnx_mod.leggi_testo(testo)
                d_reg = next(d for d in forma.regs.values() if d["nome"] == reg)
                if d_reg["larghezza"] + delta < 1:
                    continue
                d_reg["larghezza"] += delta
                esiti.append(deve_fallire(f"registro {reg} {cosa} nel modello", fnx, forma, *args))
        # porte (H5): un'uscita più stretta in FNX-IR, o mancante, deve fermare la compilazione del banco
        f_v = os.path.join("/tmp/test_banco", nome, nome + (".sv" if strada == "firrtl" else ".v"))
        for etichetta, u2 in ((f"uscita {u} più stretta di 1 bit", [(u, usc[0][1] - 1)] + usc[1:]),
                              (f"uscita {u} mancante", usc[1:])):
            try:
                V.compila([f_v], nome, os.path.join("/tmp/test_banco", nome, "porte"), ingr, u2, fnx.clock)
                esiti.append(f"FALLITO  {nome} {etichetta}: la compilazione è riuscita")
            except V.ErroreVerilator as e:
                ok = "porte diverse" in str(e)
                esiti.append(f"{'ok      ' if ok else 'FALLITO '} {nome} {etichetta}: {str(e)[:110]}")
            print(esiti[-1], flush=True)
    falliti = sum(e.startswith("FALLITO") for e in esiti)
    esiti.append(f"{len(esiti) - falliti} guasti visti su {len(esiti)}")
    print(esiti[-1])
    open("/tmp/test_banco/risultato.txt", "w").write("\n".join(esiti) + "\n")
    return 1 if falliti else 0


if __name__ == "__main__":
    sys.exit(main())
