"""Test S9 (memorie e porte): ogni forma di memoria del progetto (I1, J1, K2, K3, M1, N1, N2) contro Verilator.

Casi sulla strada firtool (FIRRTL -> firtool -> circt-opt -> converti.py; Verilator legge il Verilog di firtool):
  F_LAT0   lettura a latenza 0 con abilitazione (N1), scrittura a latenza 1;
  F_LAT1M  lettura a latenza 1, dato vettore con maschera per corsia (I1, M1);
  F_RW2    porta lettura-scrittura e porta di lettura a latenza 2, con maschere (J1, I1, M1);
  F_RESET  registro con reset sincrono e registro senza reset (valore iniziale X: confronto libero, P1).
  (Su questa versione di firtool il FIRRTL non ha "preset": la dichiarazione FIRRTL non conosce PresetAnnotation,
  MISURATO; il preset K2 si prova sulla strada Verilog, caso V_INIT.)
Casi sulla strada Verilog (circt-verilog -> pulizia -> circt-opt -> converti.py; Verilator legge lo stesso file):
  V_DIR    memorie con intervallo crescente [0:15], decrescente [15:0] e spostato [3:18] (K3);
  V_BYTE   scrittura di una parte di parola m[a][7:4] (M1 lato Verilog) e lettura combinatoria;
  V_INIT   valori iniziali `reg r = v` e `initial s = v` (preset, K2);
  V_CATENA array di fili in catena con generate, x[i] = x[i-1] + 1 (Q1b);
  V_HIER   memorie con lo stesso nome nel modulo principale e in due istanze (nome Verilator con il percorso);
  V_PEZZI  registro scritto a pezzi da due blocchi (CIRCT lo divide senza nome: non confrontato, avviso),
           memoria di profondità 1, registri di 1 bit con valore iniziale (preset true/false);
  V_ARR    array di fili costruito e letto con indice variabile, anche con mux sull'array (N2);
  V_ACCENTI lettere accentate prima della dichiarazione di una memoria (colonne di CIRCT in byte, rapporto 16);
  V_LOCALI variabili locali di funzioni e blocchi always scritte tutte prima di essere lette (forma permessa Q2e),
           funzione automatic con valore iniziale, funzione Verilog-2001 con begin ... end (Q2e-bis).
Ogni caso: interprete (modi "generato" e "tabella") contro i due Verilator (P1), ingressi casuali, N cicli.
Uso: python3 -I test/test_memorie.py [--cicli N]
"""
import json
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

TESTA = "FIRRTL version 4.0.0\n"

FIRRTL = {
    "F_LAT0": (TESTA + """circuit F_LAT0 :
  public module F_LAT0 :
    input clock : Clock
    input ren : UInt<1>
    input raddr : UInt<4>
    input wen : UInt<1>
    input waddr : UInt<4>
    input wdata : UInt<8>
    output rdata : UInt<8>
    mem m :
      data-type => UInt<8>
      depth => 16
      read-latency => 0
      write-latency => 1
      reader => r
      writer => w
      read-under-write => undefined
    connect m.r.clk, clock
    connect m.r.en, ren
    connect m.r.addr, raddr
    connect rdata, m.r.data
    connect m.w.clk, clock
    connect m.w.en, wen
    connect m.w.addr, waddr
    connect m.w.data, wdata
    connect m.w.mask, UInt<1>(1)
""", None),
    "F_LAT1M": (TESTA + """circuit F_LAT1M :
  public module F_LAT1M :
    input clock : Clock
    input valid : UInt<1>
    input write : UInt<1>
    input addr : UInt<4>
    input wdata : UInt<8>[2]
    input wmask : UInt<1>[2]
    output rdata : UInt<8>[2]
    mem m :
      data-type => UInt<8>[2]
      depth => 16
      read-latency => 1
      write-latency => 1
      reader => r
      writer => w
      read-under-write => undefined
    connect m.r.clk, clock
    connect m.r.en, and(valid, not(write))
    connect m.r.addr, addr
    connect rdata, m.r.data
    connect m.w.clk, clock
    connect m.w.en, and(valid, write)
    connect m.w.addr, addr
    connect m.w.data, wdata
    connect m.w.mask, wmask
""", None),
    "F_RW2": (TESTA + """circuit F_RW2 :
  public module F_RW2 :
    input clock : Clock
    input en : UInt<1>
    input wmode : UInt<1>
    input addr : UInt<3>
    input wdata : UInt<8>[2]
    input wmask : UInt<1>[2]
    output rdata : UInt<8>[2]
    input ren : UInt<1>
    input raddr : UInt<3>
    output rd2 : UInt<8>[2]
    mem m :
      data-type => UInt<8>[2]
      depth => 8
      read-latency => 2
      write-latency => 1
      readwriter => rw
      reader => r
      read-under-write => undefined
    connect m.rw.clk, clock
    connect m.rw.en, en
    connect m.rw.addr, addr
    connect m.rw.wmode, wmode
    connect m.rw.wdata, wdata
    connect m.rw.wmask, wmask
    connect rdata, m.rw.rdata
    connect m.r.clk, clock
    connect m.r.en, ren
    connect m.r.addr, raddr
    connect rd2, m.r.data
""", None),
    "F_RESET": (TESTA + """circuit F_RESET :
  public module F_RESET :
    input clock : Clock
    input reset : UInt<1>
    input a : UInt<8>
    output o : UInt<8>
    output p : UInt<8>
    regreset r : UInt<8>, clock, reset, UInt<8>(7)
    connect r, add(r, a)
    connect o, r
    reg q : UInt<8>, clock
    connect q, xor(q, a)
    connect p, q
""", None),
}

VERILOG = {
    "V_DIR": """module V_DIR(input clk, input we, input [3:0] wa, ra, input [7:0] wd,
  output [7:0] o_asc, o_desc, o_off, output reg [7:0] q_asc);
  reg [7:0] m_asc [0:15];
  reg [7:0] m_desc [15:0];
  reg [7:0] m_off [3:18];
  always @(posedge clk) begin
    if (we) begin
      m_asc[wa] <= wd;
      m_desc[wa] <= wd ^ 8'h5a;
      m_off[wa + 5'd3] <= wd + 8'd1;
    end
    q_asc <= m_asc[ra];
  end
  assign o_asc = m_asc[ra];
  assign o_desc = m_desc[ra];
  assign o_off = m_off[ra + 5'd3];
endmodule
""",
    "V_BYTE": """module V_BYTE(input clk, input we, input sel, input [2:0] wa, ra, input [7:0] wd, output [7:0] o);
  reg [7:0] m [0:7];
  always @(posedge clk) begin
    if (we) begin
      if (sel) m[wa][7:4] <= wd[3:0];
      else m[wa][3:0] <= wd[7:4];
    end
  end
  assign o = m[ra];
endmodule
""",
    "V_INIT": """module V_INIT(input clk, input [7:0] a, output [7:0] o, output [7:0] o2);
  reg [7:0] r = 8'h5a;
  reg [7:0] s;
  initial s = 8'h33;
  always @(posedge clk) begin r <= r + a; s <= s ^ a; end
  assign o = r;
  assign o2 = s;
endmodule
""",
    "V_CATENA": """module V_CATENA(input clk, input [7:0] a, input [1:0] i, output [7:0] o, output [7:0] o3, output [7:0] q);
  wire [7:0] x [0:3];
  assign x[0] = a;
  genvar g;
  generate for (g = 1; g < 4; g = g + 1) begin : c
    assign x[g] = x[g-1] + 8'd1;
  end endgenerate
  assign o = x[i];
  assign o3 = x[3];
  reg [7:0] r = 8'd0;
  always @(posedge clk) r <= x[i] ^ r;
  assign q = r;
endmodule
""",
    "V_HIER": """module sotto(input clk, input we, input [1:0] wa, ra, input [3:0] wd, output [3:0] o);
  reg [3:0] m [0:3];
  always @(posedge clk) if (we) m[wa] <= wd;
  assign o = m[ra];
endmodule
module V_HIER(input clk, input we, input [1:0] wa, ra, input [3:0] wd, output [3:0] o, o0, o1);
  reg [3:0] m [0:3];
  always @(posedge clk) if (we) m[wa] <= ~wd;
  assign o = m[ra];
  sotto u0(.clk(clk), .we(we), .wa(wa), .ra(ra), .wd(wd), .o(o0));
  sotto u1(.clk(clk), .we(~we), .wa(ra), .ra(wa), .wd(wd + 4'd1), .o(o1));
endmodule
""",
    "V_PEZZI": """module V_PEZZI(input clk, input [3:0] a, b, input s, output [7:0] o, output [7:0] o1, output f, g);
  reg [7:0] r = 8'd0;
  always @(posedge clk) r[3:0] <= a;
  always @(posedge clk) r[7:4] <= b;
  reg [7:0] m1 [0:0];
  always @(posedge clk) if (s) m1[0] <= {a, b};
  reg bf = 1'b1;
  reg bg = 1'b0;
  always @(posedge clk) begin bf <= bf ^ s; bg <= bg | (a == b); end
  assign o = r;
  assign o1 = m1[0];
  assign f = bf;
  assign g = bg;
endmodule
""",
    "V_ARR": """module V_ARR(input clk, input [7:0] a, b, input [1:0] i, j, input c, output [7:0] o, output [7:0] q);
  wire [7:0] x [0:3];
  wire [7:0] y [0:3];
  assign x[0] = a; assign x[1] = b; assign x[2] = a + b; assign x[3] = a ^ b;
  assign y[0] = b; assign y[1] = a; assign y[2] = a - b; assign y[3] = ~a;
  assign o = c ? x[i] : y[j];
  wire [7:0] z [0:3];
  assign z = c ? x : y;
  reg [7:0] r = 8'd0;
  always @(posedge clk) r <= z[i] + r;
  assign q = r;
endmodule
""",
    "V_LOCALI": """module V_LOCALI(input clk, input [7:0] a, output reg [7:0] o, output reg [7:0] p, output reg [7:0] q);
  function [7:0] f1(input [7:0] x);
    reg [7:0] t;
    t = x + 8'd1;
    f1 = t ^ 8'h3c;
  endfunction
  function automatic [7:0] f2(input [7:0] x);
    logic [7:0] t = x;
    t = t + 8'd2;
    return t;
  endfunction
  always @(posedge clk) begin : blk
    logic [7:0] u;
    u = a ^ 8'h5;
    o <= f1(u);
    p <= f2(u) + o;
  end
  function [7:0] f3(input [7:0] x);
    reg [7:0] t;
    begin
      t = x - 8'd7;
      f3 = t + x;
    end
  endfunction
  always @(posedge clk) begin
    automatic logic [7:0] w = a + p;
    q <= w ^ f3(a);
  end
endmodule
""",
    "V_ACCENTI": """module V_ACCENTI(input clk, input [1:0] wa, ra, input [7:0] d, input we, output [7:0] o, output [7:0] p);
  /* èèèèèèèèèèèè */ reg [7:0] m [0:3]; // mm
  /* è */ reg [7:0] mm [0:3];
  always @(posedge clk) if (we) begin m[wa] <= d; mm[wa] <= ~d; end
  assign o = m[ra];
  assign p = mm[ra];
endmodule
""",
}


class BancoGenerico:
    """Ingressi casuali su tutte le porte; 'reset' (sincrono) alto nei primi 3 cicli, poi raro; 'preset' sempre 0."""

    def __init__(self, ingressi, seme):
        self.ingr = ingressi
        self.r = random.Random(seme)
        self.finito = False

    def ingressi(self, k):
        d = {}
        for n, w in self.ingr:
            if n == "reset":
                d[n] = 1 if k < 3 or self.r.random() < 0.02 else 0
            elif n == "preset":
                d[n] = 0
            else:
                d[n] = self.r.getrandbits(w)
        return d

    def osserva(self, k, o):
        pass

    def usate(self, k, o):
        return {}


def firtool_sv(f_fir, anno, f_sv):
    cmd = [converti._strumento("firtool"), f_fir, "--lowering-options=disallowPackedArrays", "-o", f_sv]
    if anno:
        cmd += ["--annotation-file", anno]
    converti._esegui(cmd)


# Nomi che restano X in Verilator per tutta la prova, per scelta del caso (registri senza reset né valore iniziale).
MAI_STRETTI_PERMESSI = {"F_RESET": {"q", "uscita p"}}
# Avvisi attesi per caso (tutti gli altri casi: nessun avviso).
# V_DIR: m_off ha l'indice ra + 3 a 5 bit su 16 elementi (sempre dentro, ma CIRCT lo restringe: avviso H6 prudente).
# avvisi attesi per caso: un pezzo di testo per ogni avviso, nello stesso numero (rapporto 16: non solo il conto)
AVVISI_ATTESI = {"V_PEZZI": ["registro senza nome"] * 3,
                 "V_DIR": ["m_off: lettura con un indice", "m_off: scrittura con un indice"]}


def prova(nome, strada, file_v, testo_mlir, cartella, cicli, esito):
    fnx, rapporto = converti.converti_testo(testo_mlir, strada)
    # andata e ritorno del testo (contratto FNX-IR): il modo "tabella" gira sul modello riletto dal testo
    testo = fnx.testo()
    riletto = fnx_mod.leggi_testo(testo)
    if riletto.testo() != testo:
        raise RuntimeError(f"{nome}: il testo FNX-IR riletto è diverso")
    ops_usate = sorted({n[0] for n in fnx.nodi.values()})
    ingr = [(n, w) for _i, n, w in fnx.ingressi]
    usc = [(n, fnx.larghezza(v)) for n, v in fnx.uscite]
    so0 = V.compila([file_v], nome, os.path.join(cartella, "v0"), ingr, usc, fnx.clock, x_assign="0")
    so1 = V.compila([file_v], nome, os.path.join(cartella, "v1"), ingr, usc, fnx.clock, x_assign="1",
                    x_initial="unique")
    for modo in ("generato", "tabella"):
        vl0 = V.ModelloVerilator(so0, nome, ingr, usc, fnx.clock)
        vl1 = V.ModelloVerilator(so1, nome, ingr, usc, fnx.clock, rand_reset=1)
        modello = fnx if modo == "generato" else riletto
        r = confronta(interprete.Interprete(modello, modo), vl0, vl1, fnx, nome, BancoGenerico(ingr, 7), cicli,
                      strada="firrtl" if strada == "firrtl" else "verilog")
        attesi = AVVISI_ATTESI.get(nome, [])
        if len(rapporto["avvisi"]) != len(attesi) or any(sum(a in x for x in rapporto["avvisi"]) !=
                                                         attesi.count(a) for a in attesi):
            raise RuntimeError(f"{nome}: avvisi {rapporto['avvisi']}")
        if r["bit_ciclo_stretti"] == 0 or set(r["mai_stretti"]) != MAI_STRETTI_PERMESSI.get(nome, set()):
            raise RuntimeError(f"{nome}: nomi mai confrontati in modo stretto {r['mai_stretti']} (attesi "
                               f"{sorted(MAI_STRETTI_PERMESSI.get(nome, set()))}): la prova non controllerebbe niente")
        vl0.chiudi()
        vl1.chiudi()
        esito.append(f"{nome:9s} {modo:8s}: {r['cicli']} cicli uguali, {len(fnx.regs)} registri, "
                     f"{len(fnx.mems)} memorie confrontate al 100%, bit-ciclo stretti {r['bit_ciclo_stretti']}, "
                     f"X {r['bit_ciclo_x']}, avvisi {rapporto['avvisi']}, "
                     f"operazioni: {' '.join(ops_usate)}")
        print(esito[-1], flush=True)


def main():
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument("--cicli", type=int, default=3000)
    p.add_argument("--lavoro", default="/tmp/test_memorie")
    p.add_argument("--solo", default="")
    a = p.parse_args()
    os.makedirs(a.lavoro, exist_ok=True)
    esito = []
    for nome, (testo, anno) in FIRRTL.items():
        if a.solo and nome != a.solo:
            continue
        c = os.path.join(a.lavoro, nome)
        os.makedirs(c, exist_ok=True)
        f_fir = os.path.join(c, nome + ".fir")
        open(f_fir, "w").write(testo)
        f_anno = None
        if anno:
            f_anno = os.path.join(c, nome + ".anno.json")
            json.dump(anno, open(f_anno, "w"))
        f_sv = os.path.join(c, nome + ".sv")
        firtool_sv(f_fir, f_anno, f_sv)
        mlir, _ = converti.mlir_da_firrtl(f_fir, f_anno)
        prova(nome, "firrtl", f_sv, mlir, c, a.cicli, esito)
    for nome, testo in VERILOG.items():
        if a.solo and nome != a.solo:
            continue
        c = os.path.join(a.lavoro, nome)
        os.makedirs(c, exist_ok=True)
        f_v = os.path.join(c, nome + ".v")
        open(f_v, "w").write(testo)
        mlir, _ = converti.mlir_da_verilog([f_v], nome)
        prova(nome, "verilog", f_v, mlir, c, a.cicli, esito)
    open(os.path.join(a.lavoro, "risultato.txt"), "w").write("\n".join(esito) + "\n")


if __name__ == "__main__":
    main()
