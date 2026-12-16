"""Prove di C0 (lettura di array ad albero, fase2/COMPILATORE.md) oltre al caso V_ARR_N di test_memorie.py.

1. Fuori misura: un array di 5 e uno di 3 elementi letti con indici a 3 e 2 bit; per ogni indice l'interprete deve
   dare l'elemento giusto, e oltre la fine l'elemento 0 dell'array hw di CIRCT (la regola di prima di C0, che il
   Verilog non fissa: X, H6-ter). CIRCT gira gli array [0:N-1] (indice hw = N-1-i, MISURATO sull'MLIR di V_FUORI),
   quindi l'elemento 0 hw è l'ultimo del Verilog: x5[4] e x3[2]; prima di C0 l'interprete dava gli stessi valori.
2. Guasti: copia della fase 1 in una cartella nuova, un guasto nell'albero di converti.py, e V_ARR_N di
   test_memorie.py deve fallire. Guasti: bit dell'indice rovesciato; figli del mux scambiati; cache dei bit unica per
   tutti gli indici.
Uso: python3 -I test/test_albero_c0.py [--lavoro /tmp/test_albero_c0]
"""
import os
import shutil
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
FASE1 = os.path.dirname(QUI)
sys.path.insert(0, os.path.join(FASE1, "fnxir"))
import converti  # noqa: E402
import interprete  # noqa: E402

V_FUORI = """module V_FUORI(input [2:0] i, input [1:0] j, input [7:0] a, output [7:0] o5, output [7:0] o3);
  wire [7:0] x5 [0:4];
  wire [7:0] x3 [0:2];
  genvar g;
  generate
    for (g = 0; g < 5; g = g + 1) begin : a5 assign x5[g] = a + g * 3; end
    for (g = 0; g < 3; g = g + 1) begin : a3 assign x3[g] = a ^ (g + 1); end
  endgenerate
  assign o5 = x5[i];
  assign o3 = x3[j];
endmodule
"""

GUASTI = {
    "bit dell'indice rovesciato": ('bit[liv - 1] = f.op("extract", 1, [idx], [liv - 1])',
                                   'bit[liv - 1] = f.op("extract", 1, [idx], [wi - liv])'),
    "figli del mux scambiati": ('f.op("mux", w, [bit[liv - 1], alto, basso])',
                                'f.op("mux", w, [bit[liv - 1], basso, alto])'),
    "cache dei bit unica per tutti gli indici": ("self._bit_indice.setdefault(idx, {})",
                                                 "self._bit_indice.setdefault(0, {})"),
}


def prova_fuori_misura(lavoro):
    f_v = os.path.join(lavoro, "V_FUORI.v")
    open(f_v, "w").write(V_FUORI)
    fnx, rapporto = converti.converti_testo(converti.mlir_da_verilog([f_v], "V_FUORI")[0], "verilog")
    if sum("H6-ter" in m for m in rapporto["avvisi"]) != 2:
        raise RuntimeError(f"fuori misura: avvisi H6-ter attesi 2, avuti {rapporto['avvisi']}")
    for modo in ("generato", "tabella"):
        it = interprete.Interprete(fnx, modo)
        for a in (0, 0x5A, 0xFF):
            for k in range(8):
                it.imposta({"i": k, "j": k & 3, "a": a})
                o = it.valuta()
                att5 = (a + 3 * k) & 0xFF if k < 5 else (a + 12) & 0xFF
                att3 = a ^ ((k & 3) + 1) if (k & 3) < 3 else a ^ 3
                if (o["o5"], o["o3"]) != (att5, att3):
                    raise RuntimeError(f"fuori misura {modo} a={a:#x} k={k}: {o} invece di o5={att5:#x} o3={att3:#x}")
    print("fuori misura: 8 indici x 3 valori x 2 modi, giusti (elemento 0 hw oltre la fine)")


def prova_guasti(lavoro):
    sorgente = open(os.path.join(FASE1, "fnxir", "converti.py")).read()
    presi = 0
    for nome, (prima, dopo) in GUASTI.items():
        if sorgente.count(prima) != 1:
            raise RuntimeError(f"guasto {nome}: testo da cambiare trovato {sorgente.count(prima)} volte")
        copia = os.path.join(lavoro, "guasto_" + str(presi))
        shutil.rmtree(copia, ignore_errors=True)
        for d in ("fnxir", "banco", "test"):
            shutil.copytree(os.path.join(FASE1, d), os.path.join(copia, d),
                            ignore=shutil.ignore_patterns("__pycache__", "obj_dir"))
        open(os.path.join(copia, "fnxir", "converti.py"), "w").write(sorgente.replace(prima, dopo))
        r = subprocess.run([sys.executable, "-I", os.path.join(copia, "test", "test_memorie.py"), "--solo", "V_ARR_N",
                            "--cicli", "300", "--lavoro", os.path.join(copia, "lavoro")],
                           capture_output=True, text=True)
        if r.returncode == 0:
            raise RuntimeError(f"guasto non preso: {nome}")
        ultima = (r.stderr.strip().splitlines() or ["?"])[-1]
        print(f"guasto preso: {nome}: {ultima[:160]}")
        presi += 1
    print(f"guasti presi: {presi} su {len(GUASTI)}")


def main():
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument("--lavoro", default="/tmp/test_albero_c0")
    a = p.parse_args()
    os.makedirs(a.lavoro, exist_ok=True)
    prova_fuori_misura(a.lavoro)
    prova_guasti(a.lavoro)


if __name__ == "__main__":
    main()
