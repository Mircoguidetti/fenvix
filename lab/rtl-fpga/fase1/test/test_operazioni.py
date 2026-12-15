"""Test S9: ogni operazione di FNX-IR contro Verilator, con valori casuali, larghezze 1, 7, 32, 33, 64, 65, 128.

Per ogni larghezza si scrive un piccolo Verilog che usa tutte le operazioni, si converte con la catena vera
(circt-verilog -> pulizia -> circt-opt -> converti.py), e si confrontano interprete (modi "generato" e "tabella") e i
due Verilator (P1) per N cicli con ingressi casuali (compresi 0, 1, tutti 1 e il bit di segno, per i casi limite:
divisione per zero, spostamenti oltre la larghezza, segno).
Uso: python3 -I test/test_operazioni.py [--cicli N]
"""
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "fnxir"))
sys.path.insert(0, os.path.join(QUI, "..", "banco"))
import converti  # noqa: E402
import fnx as fnx_mod  # noqa: E402
import interprete  # noqa: E402
import verilator as V  # noqa: E402
from confronto import confronta  # noqa: E402

LARGHEZZE = [1, 7, 32, 33, 64, 65, 128]


def verilog(w):
    s = "$signed"
    righe = [f"module t{w}(input clk, input [{w-1}:0] a, b, input [7:0] n, input c,"]
    usc = {
        "o_and": ("a & b", w), "o_or": ("a | b", w), "o_xor": ("a ^ b", w), "o_not": ("~a", w),
        "o_add": ("a + b", w), "o_sub": ("a - b", w), "o_mul": ("a * b", w),
        "o_divu": ("a / b", w), "o_modu": ("a % b", w),
        "o_divs": (f"{s}(a) / {s}(b)", w), "o_mods": (f"{s}(a) % {s}(b)", w),
        "o_shl": ("a << n", w), "o_shru": ("a >> n", w), "o_shrs": (f"{s}(a) >>> n", w),
        "o_eq": ("a == b", 1), "o_ne": ("a != b", 1), "o_ult": ("a < b", 1), "o_ule": ("a <= b", 1),
        "o_ugt": ("a > b", 1), "o_uge": ("a >= b", 1), "o_slt": (f"{s}(a) < {s}(b)", 1),
        "o_sle": (f"{s}(a) <= {s}(b)", 1), "o_sgt": (f"{s}(a) > {s}(b)", 1), "o_sge": (f"{s}(a) >= {s}(b)", 1),
        "o_mux": ("c ? a : b", w), "o_cat": ("{a, b[0], a}", 2 * w + 1), "o_rep": ("{3{a}}", 3 * w),
        "o_ext": (f"a[{w-1}:{w//2}]", w - w // 2), "o_red": ("^a", 1), "o_rand": ("&a", 1),
        "o_cmp3": ("a === b", 1),
    }
    righe.append(",\n".join(f"  output [{ww-1}:0] {n}" for n, (_e, ww) in usc.items()) + ",")
    righe.append(f"  output reg [{w-1}:0] q);")
    for n, (e, ww) in usc.items():
        righe.append(f"  assign {n} = {e};")
    righe.append("  always @(posedge clk) q <= c ? a + b : q ^ b;")
    righe.append("endmodule")
    return "\n".join(righe) + "\n"


class BancoCasuale:
    def __init__(self, w, seme):
        self.w = w
        self.r = random.Random(seme)
        self.finito = False

    def valore(self):
        w = self.w
        speciali = [0, 1, (1 << w) - 1, 1 << (w - 1), (1 << (w - 1)) - 1]
        return self.r.choice(speciali) if self.r.random() < 0.3 else self.r.getrandbits(w)

    def ingressi(self, k):
        n = self.r.choice([0, 1, self.w - 1, self.w, self.w + 1, 255]) if self.r.random() < 0.3 \
            else self.r.getrandbits(8)
        return {"a": self.valore(), "b": self.valore(), "n": n, "c": self.r.getrandbits(1)}

    def osserva(self, k, o):
        pass

    def usate(self, k, o):
        return {}


def main():
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument("--cicli", type=int, default=2000)
    p.add_argument("--lavoro", default="/tmp/test_operazioni")
    a = p.parse_args()
    os.makedirs(a.lavoro, exist_ok=True)
    esito = []
    for w in LARGHEZZE:
        f_v = os.path.join(a.lavoro, f"t{w}.v")
        open(f_v, "w").write(verilog(w))
        testo, _ = converti.mlir_da_verilog([f_v], f"t{w}")
        fnx, rapporto = converti.converti_testo(testo, "verilog")
        if rapporto["avvisi"]:
            raise SystemExit(f"t{w}: avvisi del convertitore non attesi: {rapporto['avvisi']}")
        ops_usate = sorted({n[0] for n in fnx.nodi.values()})
        ingr = [(n, ww) for _i, n, ww in fnx.ingressi]
        usc = [(n, fnx.larghezza(v)) for n, v in fnx.uscite]
        so0 = V.compila([f_v], f"t{w}", os.path.join(a.lavoro, f"v0_{w}"), ingr, usc, fnx.clock, x_assign="0")
        so1 = V.compila([f_v], f"t{w}", os.path.join(a.lavoro, f"v1_{w}"), ingr, usc, fnx.clock, x_assign="1",
                        x_initial="unique")
        testo = fnx.testo()
        riletto = fnx_mod.leggi_testo(testo)  # andata e ritorno del testo (contratto FNX-IR)
        if riletto.testo() != testo:
            raise RuntimeError(f"larghezza {w}: il testo FNX-IR riletto è diverso")
        for modo in ("generato", "tabella"):
            vl0 = V.ModelloVerilator(so0, f"t{w}", ingr, usc, fnx.clock)
            vl1 = V.ModelloVerilator(so1, f"t{w}", ingr, usc, fnx.clock, rand_reset=1)
            modello = fnx if modo == "generato" else riletto
            r = confronta(interprete.Interprete(modello, modo), vl0, vl1, fnx, f"t{w}", BancoCasuale(w, w), a.cicli)
            vl0.chiudi()
            vl1.chiudi()
            if r["mai_stretti"]:
                raise RuntimeError(f"larghezza {w}: nomi mai confrontati in modo stretto {r['mai_stretti']}")
            esito.append(f"larghezza {w:3d}, {modo:8s}: {r['cicli']} cicli uguali, {len(usc)} uscite, "
                         f"operazioni FNX-IR usate: {' '.join(ops_usate)}")
            print(esito[-1], flush=True)
    open(os.path.join(a.lavoro, "risultato.txt"), "w").write("\n".join(esito) + "\n")


if __name__ == "__main__":
    main()
